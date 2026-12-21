-- Orders: the guest sends only what they want (item, ride length, quantity). The server prices every
-- line from the catalog, takes the money with debit_wallet (bonus first, points on paid money) and
-- records the orders, all in one transaction. Food becomes one order; each activity line its own ticket.

create type public.order_type as enum ('food', 'activity');
create type public.order_status as enum ('paid', 'cooking', 'ready', 'served');

create sequence public.order_number_seq start 101;

create table public.orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete restrict,
  -- Short number shown to guests and staff: A123 for food, R124 for activity tickets.
  number text not null unique check (number ~ '^[AR][0-9]{1,12}$'),
  type public.order_type not null,
  status public.order_status not null default 'paid',
  total_fils bigint not null check (total_fils >= 0),
  points integer not null default 0 check (points >= 0),
  activity_id text references public.activities (id) on update cascade on delete restrict,
  station text,
  -- Activity tickets: guests ahead in line when the ticket was bought.
  queue_position integer not null default 0 check (queue_position >= 0),
  wallet_entry_id bigint references public.wallet_entries (id),
  idempotency_key text not null check (char_length(idempotency_key) between 8 and 100),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check ((type = 'activity') = (activity_id is not null))
);

create index orders_user_created_idx on public.orders (user_id, created_at desc);
create index orders_user_key_idx on public.orders (user_id, idempotency_key);
create index orders_active_idx on public.orders (status, created_at) where status <> 'served';
create index orders_activity_status_idx on public.orders (activity_id, status);
create index orders_wallet_entry_idx on public.orders (wallet_entry_id);

create trigger orders_set_updated_at before update on public.orders
  for each row execute function private.set_updated_at();

create table public.order_items (
  id bigint generated always as identity primary key,
  order_id uuid not null references public.orders (id) on delete cascade,
  item_id text not null,
  name text not null,
  unit_price_fils integer not null check (unit_price_fils >= 0),
  quantity integer not null check (quantity between 1 and 20),
  minutes integer check (minutes > 0),
  art text not null default '',
  photo text,
  unit_name text
);

create index order_items_order_idx on public.order_items (order_id);

alter table public.orders enable row level security;
alter table public.order_items enable row level security;

-- Guests see their own orders; staff, kitchen and admins see every order (counter, board, panel).
create policy "Guests read own orders; staff read all" on public.orders for select
  to authenticated
  using (user_id = (select auth.uid()) or (select private.current_user_type()) <> 'guest');
create policy "Guests read own order items; staff read all" on public.order_items for select
  to authenticated
  using (exists (select 1 from public.orders o where o.id = order_items.order_id
    and (o.user_id = (select auth.uid()) or (select private.current_user_type()) <> 'guest')));

revoke all on public.orders, public.order_items from anon, authenticated;
grant select on public.orders, public.order_items to authenticated, service_role;
revoke all on sequence public.order_number_seq from anon, authenticated;

-- One order with its lines, in the shape the app reads.
create function private.order_json(p_order public.orders)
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
        'unit_name', i.unit_name) order by i.id)
      from public.order_items i where i.order_id = p_order.id), '[]'::jsonb));
$$;

create function private.place_order(p_user uuid, p_lines jsonb, p_idempotency_key text)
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
          'm', l -> 'minutes', 'q', l -> 'quantity') x from jsonb_array_elements(p_lines) l) a)
       is distinct from
       (select jsonb_agg(x order by x) from (select jsonb_build_object('i', i.item_id,
          'm', to_jsonb(i.minutes), 'q', to_jsonb(i.quantity)) x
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
       or coalesce(jsonb_typeof(v_line -> 'minutes'), 'null') not in ('number', 'null') then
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
      v_priced := v_priced || jsonb_build_object('grp', 'food', 'item_id', v_menu.id, 'name', v_menu.name,
        'price', v_menu.price_fils, 'qty', v_qty, 'art', v_menu.art, 'photo', v_menu.photo);
      continue;
    end if;

    select * into v_act from public.activities where id = v_line ->> 'item_id' and active;
    select o.price_fils into v_price from public.activity_options o
      where o.activity_id = v_act.id and o.minutes is not distinct from v_minutes::integer;
    if v_act.id is null or v_price is null then
      perform private.app_error('NOT_FOUND', 'This item is no longer available.',
        jsonb_build_object('item_id', v_line ->> 'item_id', 'minutes', v_minutes));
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

    insert into public.order_items (order_id, item_id, name, unit_price_fils, quantity, minutes, art, photo, unit_name)
    select v_order.id, l ->> 'item_id', l ->> 'name', (l ->> 'price')::integer, (l ->> 'qty')::integer,
      (l ->> 'minutes')::integer, coalesce(l ->> 'art', ''), l ->> 'photo', l ->> 'unit_name'
    from jsonb_array_elements(v_priced) with ordinality as e(l, ord)
    where l ->> 'grp' = v_groups[v_i] order by ord;
  end loop;

  return jsonb_build_object(
    'orders', (select jsonb_agg(private.order_json(o) order by o.created_at, length(o.number), o.number)
      from public.orders o where o.user_id = p_user and o.idempotency_key = p_idempotency_key),
    'balance_fils', (v_debit ->> 'balance_fils')::bigint);
end;
$$;

revoke execute on function private.place_order(uuid, jsonb, text) from public, anon;
grant execute on function private.place_order(uuid, jsonb, text) to authenticated;
revoke execute on function private.order_json(public.orders) from public, anon, authenticated;

-- The signed-in guest orders for themselves: the user comes from the session, never the request.
create function public.place_order(p_lines jsonb, p_idempotency_key text)
returns jsonb
language sql
security invoker
set search_path = ''
as $$
  select private.place_order((select auth.uid()), p_lines, p_idempotency_key);
$$;

revoke execute on function public.place_order(jsonb, text) from public, anon;
grant execute on function public.place_order(jsonb, text) to authenticated;
