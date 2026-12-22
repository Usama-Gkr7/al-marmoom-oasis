-- Kitchen notes and the food preparation time.
-- A dish can offer a few choices (for example a spice level); the guest's pick travels with the
-- order line to the kitchen. It never changes the price, which still comes from the catalog.
-- The preparation time lets the guest app show an estimated ready time; admins change it.

-- Up to 6 choices of 1 to 40 characters each, so every choice also fits order_items.note.
alter table public.menu_items add column choices text[] not null default '{}'
  constraint menu_items_choices_valid check (cardinality(choices) <= 6
    and array_position(choices, null) is null
    and array_position(choices, '') is null
    and array_to_string(choices, E'\n') !~ '[^\n]{41}');

alter table public.order_items add column note text
  constraint order_items_note_length check (note is null or char_length(note) between 1 and 40);

-- Sample spice levels for the grilled and spiced mains, until the kitchen confirms them.
update public.menu_items set choices = '{Mild,Medium,Hot}' where id in ('burger', 'mashakik', 'machboos');

insert into public.settings (key, value, description, sample) values
  ('food_prep_minutes', '15', 'Usual minutes from payment until a food order is ready (estimate shown to guests)', true)
on conflict (key) do nothing;

create or replace function private.order_json(p_order public.orders)
returns jsonb
language sql
stable
set search_path = ''
as $$
  select jsonb_build_object(
    'id', p_order.id, 'number', p_order.number, 'type', p_order.type, 'status', p_order.status,
    'total_fils', p_order.total_fils, 'points', p_order.points, 'station', p_order.station,
    'queue_position', p_order.queue_position, 'created_at', p_order.created_at,
    'order_items', coalesce((select jsonb_agg(jsonb_build_object(
        'item_id', i.item_id, 'name', i.name, 'unit_price_fils', i.unit_price_fils,
        'quantity', i.quantity, 'minutes', i.minutes, 'art', i.art, 'photo', i.photo,
        'unit_name', i.unit_name, 'note', i.note) order by i.id)
      from public.order_items i where i.order_id = p_order.id), '[]'::jsonb));
$$;

create or replace function private.place_order(p_user uuid, p_lines jsonb, p_idempotency_key text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_line jsonb;
  v_qty numeric;
  v_minutes numeric;
  v_menu public.menu_items;
  v_act public.activities;
  v_price integer;
  -- Priced lines: {grp, item_id, name, price, qty, minutes, art, photo, unit_name, activity_id, station}
  v_priced jsonb := '[]'::jsonb;
  v_groups text[] := '{}';
  v_grp text;
  v_numbers text[] := '{}';
  v_totals bigint[] := '{}';
  v_total bigint := 0;
  v_debit jsonb;
  v_points integer;
  v_given integer := 0;
  v_share integer;
  v_order public.orders;
  v_first jsonb;
  v_i integer;
  v_wallet record;
begin
  -- Only for the signed-in guest, even if this function is reached directly.
  if p_user is null or p_user is distinct from (select auth.uid()) then
    perform private.app_error('FORBIDDEN', 'Please sign in again.');
  end if;
  if coalesce(jsonb_typeof(p_lines), '') <> 'array'
     or coalesce(char_length(p_idempotency_key), 0) not between 8 and 100 then
    perform private.app_error('VALIDATION_FAILED', 'Your order is not valid.');
  end if;
  if jsonb_array_length(p_lines) not between 1 and 30 then
    perform private.app_error('VALIDATION_FAILED', 'Your order is empty or too large.');
  end if;

  perform private.lock_wallet(p_user);

  -- A repeated request returns the orders it already made and takes nothing more; the same key with
  -- different lines is refused.
  if exists (select 1 from public.orders where user_id = p_user and idempotency_key = p_idempotency_key) then
    if (select jsonb_agg(x order by x) from (select jsonb_build_object('i', l ->> 'item_id',
          'm', l -> 'minutes', 'q', l -> 'quantity', 'n', l ->> 'note') x from jsonb_array_elements(p_lines) l) a)
       is distinct from
       (select jsonb_agg(x order by x) from (select jsonb_build_object('i', i.item_id,
          'm', to_jsonb(i.minutes), 'q', to_jsonb(i.quantity), 'n', i.note) x
          from public.order_items i join public.orders o on o.id = i.order_id
          where o.user_id = p_user and o.idempotency_key = p_idempotency_key) b) then
      perform private.app_error('IDEMPOTENCY_CONFLICT', 'This request was already used for a different order.');
    end if;
    return jsonb_build_object(
      'orders', (select jsonb_agg(private.order_json(o) order by o.created_at, length(o.number), o.number)
        from public.orders o where o.user_id = p_user and o.idempotency_key = p_idempotency_key),
      'balance_fils', (select paid + bonus from private.wallet_total(p_user)));
  end if;

  -- Price every line from the catalog; the app sends no prices.
  for v_line in select value from jsonb_array_elements(p_lines) loop
    if jsonb_typeof(v_line) <> 'object' or jsonb_typeof(v_line -> 'item_id') is distinct from 'string'
       or jsonb_typeof(v_line -> 'quantity') is distinct from 'number'
       or coalesce(jsonb_typeof(v_line -> 'minutes'), 'null') not in ('number', 'null')
       or coalesce(jsonb_typeof(v_line -> 'note'), 'null') not in ('string', 'null') then
      perform private.app_error('VALIDATION_FAILED', 'Something in your order is not valid.');
    end if;
    v_qty := (v_line ->> 'quantity')::numeric;
    v_minutes := (v_line ->> 'minutes')::numeric;
    if v_qty not between 1 and 20 or v_qty <> trunc(v_qty)
       or v_minutes not between 1 and 100000 or v_minutes <> trunc(v_minutes) then
      perform private.app_error('VALIDATION_FAILED', 'Each item can be ordered 1 to 20 times.',
        jsonb_build_object('item_id', v_line ->> 'item_id', 'quantity', v_qty));
    end if;

    select * into v_menu from public.menu_items where id = v_line ->> 'item_id' and active;
    if found then
      if v_menu.sold_out then
        perform private.app_error('SOLD_OUT', v_menu.name || ' is sold out right now.',
          jsonb_build_object('item_id', v_menu.id, 'name', v_menu.name));
      end if;
      -- A note for the kitchen must be one of the dish's own choices (for example a spice level).
      if v_line ->> 'note' is not null and not coalesce((v_line ->> 'note') = any (v_menu.choices), false) then
        perform private.app_error('VALIDATION_FAILED', 'Please pick one of the options for ' || v_menu.name || '.',
          jsonb_build_object('item_id', v_menu.id));
      end if;
      v_priced := v_priced || jsonb_build_object('grp', 'food', 'item_id', v_menu.id, 'name', v_menu.name,
        'price', v_menu.price_fils, 'qty', v_qty, 'art', v_menu.art, 'photo', v_menu.photo,
        'note', v_line ->> 'note');
      continue;
    end if;

    select * into v_act from public.activities where id = v_line ->> 'item_id' and active;
    select o.price_fils into v_price from public.activity_options o
      where o.activity_id = v_act.id and o.minutes is not distinct from v_minutes::integer;
    if v_act.id is null or v_price is null then
      perform private.app_error('NOT_FOUND', 'This item is no longer available.',
        jsonb_build_object('item_id', v_line ->> 'item_id', 'minutes', v_minutes));
    end if;
    if v_line ->> 'note' is not null then
      perform private.app_error('VALIDATION_FAILED', 'Rides and henna take no kitchen note.',
        jsonb_build_object('item_id', v_act.id));
    end if;
    if v_act.sold_out then
      perform private.app_error('SOLD_OUT', v_act.name || ' is not available right now.',
        jsonb_build_object('item_id', v_act.id, 'name', v_act.name));
    end if;
    v_priced := v_priced || jsonb_build_object('grp', 'act' || jsonb_array_length(v_priced), 'item_id', v_act.id,
      'name', case when v_minutes is null then v_act.name else v_act.name || ' · ' || v_minutes || ' min' end,
      'price', v_price, 'qty', v_qty, 'minutes', v_minutes, 'art', v_act.art, 'photo', v_act.photo,
      'unit_name', v_act.unit_name, 'activity_id', v_act.id, 'station', v_act.station);
  end loop;

  -- One food order, then one ticket per activity line, each with its number and total.
  for v_grp in
    select g from (select distinct l ->> 'grp' as g, min(ord) over (partition by l ->> 'grp') as first_at
      from jsonb_array_elements(v_priced) with ordinality as e(l, ord)) x
    order by (g <> 'food'), first_at
  loop
    v_groups := v_groups || v_grp;
    v_totals := v_totals || (select sum((l ->> 'price')::bigint * (l ->> 'qty')::bigint)
      from jsonb_array_elements(v_priced) l where l ->> 'grp' = v_grp);
  end loop;
  select sum(t) into v_total from unnest(v_totals) t;

  -- Refuse an order the wallet cannot cover before taking order numbers, so failed tries use none.
  select * into v_wallet from private.wallet_total(p_user);
  if v_wallet.paid + v_wallet.bonus < v_total then
    perform private.app_error('INSUFFICIENT_BALANCE', 'Not enough balance.',
      jsonb_build_object('balance_fils', v_wallet.paid + v_wallet.bonus, 'amount_fils', v_total,
        'missing_fils', v_total - (v_wallet.paid + v_wallet.bonus)));
  end if;
  for v_i in 1 .. array_length(v_groups, 1) loop
    v_numbers := v_numbers || ((case when v_groups[v_i] = 'food' then 'A' else 'R' end)
      || nextval('public.order_number_seq'));
  end loop;

  v_debit := private.debit_wallet(p_user, v_total,
    'Order ' || (select string_agg('#' || n, ', ') from unnest(v_numbers) n), p_idempotency_key, p_user);
  v_points := (v_debit ->> 'points')::integer;

  for v_i in 1 .. array_length(v_groups, 1) loop
    -- Points earned on this payment, shared by order value; the rounding remainder goes to the last order.
    v_share := case when v_total = 0 then 0 else floor(v_points * v_totals[v_i]::numeric / v_total)::integer end;
    if v_i = array_length(v_groups, 1) then v_share := v_points - v_given; end if;
    v_given := v_given + v_share;
    select l into v_first from jsonb_array_elements(v_priced) l where l ->> 'grp' = v_groups[v_i] limit 1;
    if v_first ? 'activity_id' then
      -- One queue per activity: tickets bought at the same moment get different places.
      perform pg_advisory_xact_lock(hashtextextended('activity:' || (v_first ->> 'activity_id'), 0));
    end if;

    insert into public.orders (user_id, number, type, total_fils, points, activity_id, station,
      queue_position, wallet_entry_id, idempotency_key)
    values (p_user, v_numbers[v_i], case when v_groups[v_i] = 'food' then 'food' else 'activity' end::public.order_type,
      v_totals[v_i], v_share, v_first ->> 'activity_id', v_first ->> 'station',
      -- Riders (or hands) ahead in line on paid tickets for the same activity.
      case when v_first ? 'activity_id' then (select coalesce(sum(i.quantity), 0) from public.orders q
        join public.order_items i on i.order_id = q.id
        where q.activity_id = v_first ->> 'activity_id' and q.status = 'paid') else 0 end,
      (v_debit ->> 'entry_id')::bigint, p_idempotency_key)
    returning * into v_order;

    insert into public.order_items (order_id, item_id, name, unit_price_fils, quantity, minutes, art, photo, unit_name,
      note)
    select v_order.id, l ->> 'item_id', l ->> 'name', (l ->> 'price')::integer, (l ->> 'qty')::integer,
      (l ->> 'minutes')::integer, coalesce(l ->> 'art', ''), l ->> 'photo', l ->> 'unit_name', l ->> 'note'
    from jsonb_array_elements(v_priced) with ordinality as e(l, ord)
    where l ->> 'grp' = v_groups[v_i] order by ord;
  end loop;

  return jsonb_build_object(
    'orders', (select jsonb_agg(private.order_json(o) order by o.created_at, length(o.number), o.number)
      from public.orders o where o.user_id = p_user and o.idempotency_key = p_idempotency_key),
    'balance_fils', (v_debit ->> 'balance_fils')::bigint);
end;
$$;
