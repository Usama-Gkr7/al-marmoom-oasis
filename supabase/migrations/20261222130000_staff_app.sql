-- Staff app: shifts with a cash count, cash top-ups at the counter, orders taken by staff (charged to a
-- guest's wallet after scanning their My QR, or paid in cash by a walk-in guest with no app), and the
-- profile in Realtime so the app switches screens the moment an admin changes someone's role.
-- My QR now carries a short-lived, single-use code from the server, so a charge proves the guest was there.

-- Shifts: one open shift per staff member; every cash top-up and cash order belongs to it.
create table public.shifts (
  id uuid primary key default gen_random_uuid(),
  staff_id uuid not null references public.profiles (id) on delete restrict,
  station text not null check (station in ('cafe', 'camel', 'stables', 'henna')),
  opening_fils bigint not null check (opening_fils between 0 and 10000000),
  started_at timestamptz not null default now(),
  ended_at timestamptz,
  -- Drawer count at the end: {"<note or coin value in fils>": count} and its total.
  counts jsonb,
  counted_fils bigint check (counted_fils between 0 and 100000000),
  expected_fils bigint,
  -- open, submitted (counted, waiting for an admin), approved (admin signed it off).
  status text not null default 'open' check (status in ('open', 'submitted', 'approved')),
  check ((status = 'open') = (ended_at is null)),
  check ((status = 'open') = (counted_fils is null)),
  check ((status = 'open') = (expected_fils is null))
);

create unique index shifts_one_open_idx on public.shifts (staff_id) where status = 'open';
create index shifts_staff_started_idx on public.shifts (staff_id, started_at desc);

alter table public.shifts enable row level security;
revoke all on public.shifts from anon, authenticated;
grant select on public.shifts to authenticated;
grant all on public.shifts to service_role;

create policy "Staff read their own shifts; admins read all" on public.shifts for select
  to authenticated
  using (staff_id = (select auth.uid()) or (select private.is_admin()));

-- Orders taken by staff. A walk-in cash order has no guest account: no wallet, no points, a name only.
alter table public.orders alter column user_id drop not null;
alter table public.orders
  add column payment text not null default 'wallet' check (payment in ('wallet', 'cash')),
  add column placed_by uuid references public.profiles (id) on delete restrict,
  add column guest_name text check (char_length(guest_name) between 1 and 60),
  add column shift_id uuid references public.shifts (id) on delete restrict,
  add constraint orders_cash_has_no_wallet check ((payment = 'cash') = (user_id is null)),
  add constraint orders_cash_has_name check (payment = 'wallet' or guest_name is not null),
  add constraint orders_cash_is_staff_only check (payment = 'wallet'
    or (placed_by is not null and wallet_entry_id is null and points = 0));

create index orders_shift_idx on public.orders (shift_id) where shift_id is not null;
create index orders_placed_by_key_idx on public.orders (placed_by, idempotency_key) where placed_by is not null;
create index wallet_entries_cash_by_staff_idx on public.wallet_entries (created_by, created_at)
  where kind = 'cash_top_up';

-- Staff see who an order is for without reading guest profiles: the name is kept on the order.
update public.orders o set guest_name = left(nullif(btrim(p.full_name), ''), 60)
  from public.profiles p where p.id = o.user_id and o.guest_name is null;

-- My QR codes: the guest's app asks for one, staff scan it once. Only a hash is kept.
create table public.qr_tokens (
  token_hash text primary key,
  user_id uuid not null references public.profiles (id) on delete cascade,
  expires_at timestamptz not null,
  used_by uuid references public.profiles (id) on delete set null,
  used_key text,
  used_at timestamptz
);
create index qr_tokens_user_expires_idx on public.qr_tokens (user_id, expires_at);
alter table public.qr_tokens enable row level security;
revoke all on public.qr_tokens from anon, authenticated;
grant all on public.qr_tokens to service_role;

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
    'payment', p_order.payment, 'guest_name', p_order.guest_name,
    'order_items', coalesce((select jsonb_agg(jsonb_build_object(
        'item_id', i.item_id, 'name', i.name, 'unit_price_fils', i.unit_price_fils,
        'quantity', i.quantity, 'minutes', i.minutes, 'art', i.art, 'photo', i.photo,
        'unit_name', i.unit_name, 'note', i.note) order by i.id)
      from public.order_items i where i.order_id = p_order.id), '[]'::jsonb));
$$;

create or replace function private.on_order_status_changed()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_profile public.profiles;
  v_data jsonb := jsonb_build_object('order_id', new.id, 'number', new.number, 'status', new.status);
begin
  -- Walk-in cash orders have no guest account to tell.
  if new.user_id is null then
    return null;
  end if;
  select * into v_profile from public.profiles where id = new.user_id;
  if new.type = 'food' and new.status = 'cooking' then
    insert into public.notifications (user_id, kind, title, body, data, push)
    values (new.user_id, 'order', 'We''re preparing ' || new.number, 'We''ll tell you when it''s ready.', v_data, false);
  elsif new.type = 'food' and new.status = 'ready' then
    insert into public.notifications (user_id, kind, title, body, data, push)
    values (new.user_id, 'order', 'Your order ' || new.number || ' is ready', 'Collect it at the counter.', v_data,
      v_profile.notify_orders);
  elsif new.type = 'activity' and new.status = 'ready' then
    insert into public.notifications (user_id, kind, title, body, data, push)
    values (new.user_id, 'ticket', 'Ticket ' || new.number || ' is ready',
      'Please go to ' || coalesce(new.station, 'the activity desk') || '.', v_data, v_profile.notify_rides);
  end if;
  return null;
end;
$$;

-- The shared order engine. Never called by apps: the guest and staff functions below check who
-- may order, then call it.
create function private.place_order_core(
  p_user uuid,
  p_lines jsonb,
  p_idempotency_key text,
  p_actor uuid,
  p_payment text,
  p_guest_name text,
  p_shift uuid
)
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
  v_ids uuid[];
  v_aed text;
begin
  -- Callers check who may order; this only refuses a payment that does not match its payer.
  if p_payment not in ('wallet', 'cash') or (p_payment = 'wallet') = (p_user is null) or p_actor is null then
    perform private.app_error('VALIDATION_FAILED', 'Your order is not valid.');
  end if;
  if coalesce(jsonb_typeof(p_lines), '') <> 'array'
     or coalesce(char_length(p_idempotency_key), 0) not between 8 and 100 then
    perform private.app_error('VALIDATION_FAILED', 'Your order is not valid.');
  end if;
  if jsonb_array_length(p_lines) not between 1 and 30 then
    perform private.app_error('VALIDATION_FAILED', 'Your order is empty or too large.');
  end if;

  -- One guest's wallet, or one staff member's cash orders, changes one request at a time.
  if p_payment = 'wallet' then
    perform private.lock_wallet(p_user);
  else
    perform pg_advisory_xact_lock(hashtextextended('cash-orders:' || p_actor::text, 0));
  end if;

  -- A repeated request returns the orders it already made and takes nothing more; the same key with
  -- different lines (or, for cash, a different name) is refused. Wallet orders are matched by guest,
  -- cash orders by the staff member; two branches so each lookup uses its index.
  if p_user is not null then
    select array_agg(o.id) into v_ids from public.orders o
    where o.user_id = p_user and o.idempotency_key = p_idempotency_key;
  else
    select array_agg(o.id) into v_ids from public.orders o
    where o.placed_by = p_actor and o.user_id is null and o.idempotency_key = p_idempotency_key;
  end if;
  if v_ids is not null then
    if (select jsonb_agg(x order by x) from (select jsonb_build_object('i', l ->> 'item_id',
          'm', l -> 'minutes', 'q', l -> 'quantity', 'n', l ->> 'note') x from jsonb_array_elements(p_lines) l) a)
       is distinct from
       (select jsonb_agg(x order by x) from (select jsonb_build_object('i', i.item_id,
          'm', to_jsonb(i.minutes), 'q', to_jsonb(i.quantity), 'n', i.note) x
          from public.order_items i where i.order_id = any (v_ids)) b)
       or (p_user is null and exists (select 1 from public.orders o where o.id = any (v_ids)
             and o.guest_name is distinct from p_guest_name)) then
      perform private.app_error('IDEMPOTENCY_CONFLICT', 'This request was already used for a different order.');
    end if;
    return jsonb_build_object(
      'orders', (select jsonb_agg(private.order_json(o) order by o.created_at, length(o.number), o.number)
        from public.orders o where o.id = any (v_ids)),
      'balance_fils', case when p_user is not null then (select paid + bonus from private.wallet_total(p_user)) end);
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
  if p_payment = 'wallet' then
    select * into v_wallet from private.wallet_total(p_user);
    if v_wallet.paid + v_wallet.bonus < v_total then
      perform private.app_error('INSUFFICIENT_BALANCE', 'Not enough balance.',
        jsonb_build_object('balance_fils', v_wallet.paid + v_wallet.bonus, 'amount_fils', v_total,
          'missing_fils', v_total - (v_wallet.paid + v_wallet.bonus)));
    end if;
  end if;
  for v_i in 1 .. array_length(v_groups, 1) loop
    v_numbers := v_numbers || ((case when v_groups[v_i] = 'food' then 'A' else 'R' end)
      || nextval('public.order_number_seq'));
  end loop;

  -- Cash taken at the counter earns no points and touches no wallet.
  if p_payment = 'wallet' then
    v_debit := private.debit_wallet(p_user, v_total,
      'Order ' || (select string_agg('#' || n, ', ') from unnest(v_numbers) n), p_idempotency_key, p_actor);
    v_points := (v_debit ->> 'points')::integer;
  else
    v_points := 0;
  end if;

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
      queue_position, wallet_entry_id, idempotency_key, payment, placed_by, guest_name, shift_id)
    values (p_user, v_numbers[v_i], case when v_groups[v_i] = 'food' then 'food' else 'activity' end::public.order_type,
      v_totals[v_i], v_share, v_first ->> 'activity_id', v_first ->> 'station',
      -- Riders (or hands) ahead in line on paid tickets for the same activity.
      case when v_first ? 'activity_id' then (select coalesce(sum(i.quantity), 0) from public.orders q
        join public.order_items i on i.order_id = q.id
        where q.activity_id = v_first ->> 'activity_id' and q.status = 'paid') else 0 end,
      (v_debit ->> 'entry_id')::bigint, p_idempotency_key, p_payment, p_actor,
      coalesce(p_guest_name, (select left(nullif(btrim(full_name), ''), 60) from public.profiles where id = p_user)),
      p_shift)
    returning * into v_order;
    v_ids := v_ids || v_order.id;

    insert into public.order_items (order_id, item_id, name, unit_price_fils, quantity, minutes, art, photo, unit_name,
      note)
    select v_order.id, l ->> 'item_id', l ->> 'name', (l ->> 'price')::integer, (l ->> 'qty')::integer,
      (l ->> 'minutes')::integer, coalesce(l ->> 'art', ''), l ->> 'photo', l ->> 'unit_name', l ->> 'note'
    from jsonb_array_elements(v_priced) with ordinality as e(l, ord)
    where l ->> 'grp' = v_groups[v_i] order by ord;
  end loop;

  -- Orders taken by staff are logged, and a guest charged at the counter is told at once.
  if p_actor is distinct from p_user then
    insert into public.audit_log (actor, action, target_user, details)
    values (p_actor, 'order.staff', p_user, jsonb_build_object('order_ids', to_jsonb(v_ids), 'total_fils', v_total,
      'payment', p_payment, 'shift_id', p_shift));
  end if;
  if p_payment = 'wallet' and p_actor is distinct from p_user then
    v_aed := regexp_replace(to_char(v_total / 100.0, 'FM999,999,990.00'), '\.00$', '');
    insert into public.notifications (user_id, kind, title, body, data, push)
    values (p_user, 'wallet', 'AED ' || v_aed || ' paid at the counter',
      'Order ' || (select string_agg('#' || n, ', ') from unnest(v_numbers) n)
        || '. Not you? Tell a member of staff.',
      jsonb_build_object('order_ids', to_jsonb(v_ids)), true);
  end if;

  return jsonb_build_object(
    'orders', (select jsonb_agg(private.order_json(o) order by o.created_at, length(o.number), o.number)
      from public.orders o where o.id = any (v_ids)),
    'balance_fils', (v_debit ->> 'balance_fils')::bigint);
end;
$$;

revoke execute on function private.place_order_core(uuid, jsonb, text, uuid, text, text, uuid)
  from public, anon, authenticated;

-- The signed-in guest orders from their own wallet.
create or replace function private.place_order(p_user uuid, p_lines jsonb, p_idempotency_key text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
begin
  if p_user is null or p_user is distinct from (select auth.uid()) then
    perform private.app_error('FORBIDDEN', 'Please sign in again.');
  end if;
  return private.place_order_core(p_user, p_lines, p_idempotency_key, p_user, 'wallet', null, null);
end;
$$;

-- ---- Staff helpers ----

-- The caller's id when they are staff (or an admin helping out); refuses everyone else.
create function private.require_staff()
returns uuid
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if coalesce(private.current_user_type()::text, 'guest') not in ('staff', 'admin') then
    perform private.app_error('FORBIDDEN', 'Only staff can do this.');
  end if;
  return (select auth.uid());
end;
$$;

create function private.station_label(p_station text)
returns text
language sql
immutable
set search_path = ''
as $$
  select case p_station when 'cafe' then 'Café counter' when 'camel' then 'Camel station'
    when 'stables' then 'Stables' when 'henna' then 'Henna corner' else p_station end;
$$;

-- The staff member's open shift, or an error asking them to start one. Takes the shift lock first, so
-- ending a shift waits for any top-up or cash order in flight and the count includes it.
create function private.open_shift(p_staff uuid)
returns public.shifts
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_shift public.shifts;
begin
  perform pg_advisory_xact_lock(hashtextextended('shift:' || p_staff::text, 0));
  select * into v_shift from public.shifts where staff_id = p_staff and status = 'open';
  if not found then
    perform private.app_error('NO_SHIFT', 'Start your shift first.');
  end if;
  return v_shift;
end;
$$;

-- A shift as the app shows it, with the cash that should be in the drawer:
-- opening float + cash top-ups this staff member added + cash orders taken in the shift.
create function private.shift_json(p_shift public.shifts)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  with t as (
    select coalesce(sum(e.paid_fils), 0)::bigint as top_ups, count(*)::int as top_up_count
    from public.wallet_entries e
    where e.kind = 'cash_top_up' and e.created_by = p_shift.staff_id and e.created_at >= p_shift.started_at
      and (p_shift.ended_at is null or e.created_at <= p_shift.ended_at)
  ), c as (
    select coalesce(sum(o.total_fils), 0)::bigint as cash_orders, count(*)::int as cash_order_count
    from public.orders o where o.shift_id = p_shift.id and o.payment = 'cash'
  )
  select jsonb_build_object(
    'id', p_shift.id, 'station', p_shift.station, 'station_label', private.station_label(p_shift.station),
    'opening_fils', p_shift.opening_fils, 'started_at', p_shift.started_at, 'ended_at', p_shift.ended_at,
    'status', p_shift.status, 'cash_top_ups_fils', t.top_ups, 'cash_top_up_count', t.top_up_count,
    'cash_orders_fils', c.cash_orders, 'cash_order_count', c.cash_order_count,
    'expected_fils', coalesce(p_shift.expected_fils, p_shift.opening_fils + t.top_ups + c.cash_orders),
    'counted_fils', p_shift.counted_fils,
    'difference_fils', p_shift.counted_fils - p_shift.expected_fils)
  from t, c;
$$;

-- ---- Staff actions ----

-- Starts a shift at a station with the cash counted into the drawer. A second tap returns the open shift.
create function private.start_shift(p_station text, p_opening_fils bigint)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_staff uuid := private.require_staff();
  v_shift public.shifts;
begin
  if p_station is null or p_station not in ('cafe', 'camel', 'stables', 'henna')
     or p_opening_fils is null or p_opening_fils not between 0 and 10000000 then
    perform private.app_error('VALIDATION_FAILED', 'Pick a station and enter the opening cash.');
  end if;
  perform pg_advisory_xact_lock(hashtextextended('shift:' || v_staff::text, 0));
  select * into v_shift from public.shifts where staff_id = v_staff and status = 'open';
  if not found then
    insert into public.shifts (staff_id, station, opening_fils) values (v_staff, p_station, p_opening_fils)
      returning * into v_shift;
    insert into public.audit_log (actor, action, target_user, details)
    values (v_staff, 'shift.start', v_staff, jsonb_build_object('shift_id', v_shift.id, 'station', p_station,
      'opening_fils', p_opening_fils));
  end if;
  return private.shift_json(v_shift);
end;
$$;

-- The caller's open shift, or null.
create function private.current_shift()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_staff uuid := private.require_staff();
  v_shift public.shifts;
begin
  select * into v_shift from public.shifts where staff_id = v_staff and status = 'open';
  return case when found then private.shift_json(v_shift) end;
end;
$$;

-- Ends the shift with the drawer count: how many of each note and coin. The server adds it up and keeps
-- the difference for an admin to review.
create function private.end_shift(p_counts jsonb)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_staff uuid := private.require_staff();
  v_shift public.shifts;
  v_expected bigint;
  v_counted bigint;
begin
  -- Notes from AED 1,000 down, and the 1 dirham, 50 and 25 fils coins; 0 to 10,000 of each.
  if coalesce(jsonb_typeof(p_counts), '') <> 'object' or exists (
       select 1 from jsonb_each(p_counts) c
       where c.key not in ('100000', '50000', '20000', '10000', '5000', '2000', '1000', '500', '100', '50', '25')
          or jsonb_typeof(c.value) <> 'number' or (c.value)::text !~ '^[0-9]{1,5}$' or (c.value)::text::int > 10000) then
    perform private.app_error('VALIDATION_FAILED', 'Enter the cash counted in the drawer.');
  end if;
  select coalesce(sum(c.key::bigint * (c.value)::text::bigint), 0) into v_counted from jsonb_each(p_counts) c;
  v_shift := private.open_shift(v_staff);
  v_expected := (private.shift_json(v_shift) ->> 'expected_fils')::bigint;
  -- clock_timestamp: after any top-up that held the lock before us, unlike now().
  update public.shifts set status = 'submitted', ended_at = clock_timestamp(), counts = p_counts,
    counted_fils = v_counted, expected_fils = v_expected
  where id = v_shift.id returning * into v_shift;
  insert into public.audit_log (actor, action, target_user, details)
  values (v_staff, 'shift.end', v_staff, jsonb_build_object('shift_id', v_shift.id, 'expected_fils', v_expected,
    'counted_fils', v_counted, 'difference_fils', v_counted - v_expected));
  return private.shift_json(v_shift);
end;
$$;

-- Finds guests for a cash top-up by the start of a name, a full email or 7+ mobile digits; at most 10,
-- with the mobile masked. Needs an open shift; every search is logged and limited to 30 a minute.
create function private.staff_find_guest(p_query text)
returns jsonb
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_staff uuid := private.require_staff();
  v_q text := btrim(coalesce(p_query, ''));
  v_digits text;
  v_like text;
begin
  perform private.open_shift(v_staff);
  if char_length(v_q) not between 3 and 100 then
    perform private.app_error('VALIDATION_FAILED', 'Type at least 3 letters or digits.');
  end if;
  if (select count(*) from public.audit_log where target_user = v_staff and action = 'guest.search'
      and created_at > now() - interval '1 minute') >= 30 then
    perform private.app_error('RATE_LIMITED', 'Too many searches. Wait a minute and try again.');
  end if;
  insert into public.audit_log (actor, action, target_user, details)
  values (v_staff, 'guest.search', v_staff, jsonb_build_object('query', left(v_q, 100)));
  v_digits := regexp_replace(v_q, '\D', '', 'g');
  v_like := replace(replace(replace(lower(v_q), '\', '\\'), '%', '\%'), '_', '\_') || '%';
  return coalesce((select jsonb_agg(g order by g ->> 'full_name') from (
    select jsonb_build_object('id', p.id, 'full_name', p.full_name,
      'mobile', case when p.mobile is null then null
        else '••• ' || right(regexp_replace(p.mobile, '\D', '', 'g'), 4) end) as g
    from public.profiles p
    where p.user_type = 'guest' and (
      (char_length(v_digits) >= 7 and v_digits = regexp_replace(v_q, '[\s+()-]', '', 'g')
        and regexp_replace(coalesce(p.mobile, ''), '\D', '', 'g') like '%' || v_digits || '%')
      or lower(p.full_name) like v_like
      or lower(p.full_name) like '% ' || v_like
      or lower(p.email) = lower(v_q))
    order by p.full_name
    limit 10) x), '[]'::jsonb);
end;
$$;

-- ---- My QR ----

-- A fresh My QR code for the signed-in guest: valid for 2 minutes and for one charge.
-- shortcut: fixed 2 minute life, move it to settings if the business wants it tunable.
create function private.my_qr_code()
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user uuid := (select auth.uid());
  v_token text := replace(gen_random_uuid()::text, '-', '') || replace(gen_random_uuid()::text, '-', '');
  v_expires timestamptz := now() + interval '2 minutes';
begin
  if v_user is null or not exists (select 1 from public.profiles where id = v_user) then
    perform private.app_error('FORBIDDEN', 'Please sign in again.');
  end if;
  delete from public.qr_tokens where user_id = v_user and expires_at < now() - interval '1 day';
  insert into public.qr_tokens (token_hash, user_id, expires_at)
  values (encode(sha256(convert_to(v_token, 'UTF8')), 'hex'), v_user, v_expires);
  return jsonb_build_object('code', 'AMO:' || v_token, 'expires_at', v_expires);
end;
$$;

-- The guest behind a scanned My QR code. With p_key it also uses the code up; the same staff member
-- retrying the same order (same key) still gets through after that.
create function private.qr_guest(p_code text, p_staff uuid, p_key text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_token text := substring(btrim(coalesce(p_code, '')) from '^AMO:([0-9a-f]{64})$');
  v_row public.qr_tokens;
begin
  if v_token is null then
    perform private.app_error('VALIDATION_FAILED', 'This is not an Al Marmoom QR code.');
  end if;
  select * into v_row from public.qr_tokens
  where token_hash = encode(sha256(convert_to(v_token, 'UTF8')), 'hex') for update;
  if not found
     or (v_row.used_at is null and v_row.expires_at < now())
     or (v_row.used_at is not null and (v_row.used_by is distinct from p_staff or v_row.used_key is distinct from p_key)) then
    perform private.app_error('QR_EXPIRED', 'This code has expired. Ask the guest to open My QR again.');
  end if;
  if p_key is not null and v_row.used_at is null then
    update public.qr_tokens set used_by = p_staff, used_key = p_key, used_at = now()
    where token_hash = v_row.token_hash;
  end if;
  return v_row.user_id;
end;
$$;

-- Who a scanned My QR code belongs to, with their balance, before staff take the order.
create function private.staff_scan_guest(p_code text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_staff uuid := private.require_staff();
  v_guest uuid;
begin
  perform private.open_shift(v_staff);
  v_guest := private.qr_guest(p_code, v_staff, null);
  return (select jsonb_build_object('id', p.id, 'full_name', p.full_name,
      'mobile', case when p.mobile is null then null
        else '••• ' || right(regexp_replace(p.mobile, '\D', '', 'g'), 4) end,
      'balance_fils', b.balance_fils, 'points', b.points)
    from public.profiles p join public.wallet_balances b on b.user_id = p.id
    where p.id = v_guest and p.user_type = 'guest');
end;
$$;

-- Adds cash the guest handed over to their wallet. Larger amounts than the setting need an admin.
create function private.staff_cash_top_up(p_guest uuid, p_amount_fils bigint, p_idempotency_key text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_staff uuid := private.require_staff();
  v_shift public.shifts;
  v_max bigint := private.setting_number('cash_top_up_manager_above_fils', 200000)::bigint;
begin
  v_shift := private.open_shift(v_staff);
  if p_amount_fils is null or p_amount_fils < 100 or p_amount_fils <> trunc(p_amount_fils / 100.0) * 100 then
    perform private.app_error('VALIDATION_FAILED', 'Enter the cash in whole dirhams.');
  end if;
  if p_amount_fils > v_max then
    perform private.app_error('CASH_LIMIT_EXCEEDED', 'Cash top-ups over this amount are added by an admin.',
      jsonb_build_object('amount_fils', p_amount_fils, 'max_fils', v_max));
  end if;
  if not exists (select 1 from public.profiles where id = p_guest and user_type = 'guest') then
    perform private.app_error('NOT_FOUND', 'This guest does not exist.');
  end if;
  return private.credit_wallet(p_guest, 'cash_top_up', p_amount_fils, 0,
    'Cash at ' || private.station_label(v_shift.station), p_idempotency_key, v_staff);
end;
$$;

-- An order taken at the counter for a guest whose My QR was just scanned, paid from their wallet.
create function private.staff_order_for_guest(p_code text, p_lines jsonb, p_idempotency_key text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_staff uuid := private.require_staff();
  v_shift public.shifts;
  v_guest uuid;
begin
  v_shift := private.open_shift(v_staff);
  if coalesce(char_length(p_idempotency_key), 0) not between 8 and 100 then
    perform private.app_error('VALIDATION_FAILED', 'Your order is not valid.');
  end if;
  v_guest := private.qr_guest(p_code, v_staff, p_idempotency_key);
  if not exists (select 1 from public.profiles where id = v_guest and user_type = 'guest') then
    perform private.app_error('NOT_FOUND', 'This guest does not exist.');
  end if;
  return private.place_order_core(v_guest, p_lines, p_idempotency_key, v_staff, 'wallet', null, v_shift.id);
end;
$$;

-- A walk-in guest with no app pays cash: the order carries their name and goes to the kitchen.
create function private.staff_cash_order(p_guest_name text, p_lines jsonb, p_idempotency_key text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_staff uuid := private.require_staff();
  v_shift public.shifts;
  v_name text := btrim(coalesce(p_guest_name, ''));
begin
  v_shift := private.open_shift(v_staff);
  if char_length(v_name) not between 1 and 60 then
    perform private.app_error('VALIDATION_FAILED', 'Enter the guest''s name.');
  end if;
  return private.place_order_core(null, p_lines, p_idempotency_key, v_staff, 'cash', v_name, v_shift.id);
end;
$$;

revoke execute on function private.require_staff(), private.open_shift(uuid), private.shift_json(public.shifts),
  private.station_label(text), private.qr_guest(text, uuid, text) from public, anon, authenticated;
revoke execute on function private.start_shift(text, bigint), private.current_shift(), private.end_shift(jsonb),
  private.staff_find_guest(text), private.staff_scan_guest(text), private.staff_cash_top_up(uuid, bigint, text),
  private.staff_order_for_guest(text, jsonb, text), private.staff_cash_order(text, jsonb, text),
  private.my_qr_code() from public, anon;
grant execute on function private.start_shift(text, bigint), private.current_shift(), private.end_shift(jsonb),
  private.staff_find_guest(text), private.staff_scan_guest(text), private.staff_cash_top_up(uuid, bigint, text),
  private.staff_order_for_guest(text, jsonb, text), private.staff_cash_order(text, jsonb, text),
  private.my_qr_code() to authenticated;

-- Public entry points for the app; each runs as the caller and the private function checks the role.
create function public.start_shift(p_station text, p_opening_fils bigint) returns jsonb
language sql security invoker set search_path = '' as $$ select private.start_shift(p_station, p_opening_fils); $$;
create function public.current_shift() returns jsonb
language sql security invoker set search_path = '' as $$ select private.current_shift(); $$;
create function public.end_shift(p_counts jsonb) returns jsonb
language sql security invoker set search_path = '' as $$ select private.end_shift(p_counts); $$;
create function public.staff_find_guest(p_query text) returns jsonb
language sql security invoker set search_path = '' as $$ select private.staff_find_guest(p_query); $$;
create function public.staff_scan_guest(p_code text) returns jsonb
language sql security invoker set search_path = '' as $$ select private.staff_scan_guest(p_code); $$;
create function public.staff_cash_top_up(p_guest uuid, p_amount_fils bigint, p_idempotency_key text) returns jsonb
language sql security invoker set search_path = ''
as $$ select private.staff_cash_top_up(p_guest, p_amount_fils, p_idempotency_key); $$;
create function public.staff_order_for_guest(p_code text, p_lines jsonb, p_idempotency_key text) returns jsonb
language sql security invoker set search_path = ''
as $$ select private.staff_order_for_guest(p_code, p_lines, p_idempotency_key); $$;
create function public.staff_cash_order(p_guest_name text, p_lines jsonb, p_idempotency_key text) returns jsonb
language sql security invoker set search_path = ''
as $$ select private.staff_cash_order(p_guest_name, p_lines, p_idempotency_key); $$;
create function public.my_qr_code() returns jsonb
language sql security invoker set search_path = '' as $$ select private.my_qr_code(); $$;

revoke execute on function public.start_shift(text, bigint), public.current_shift(), public.end_shift(jsonb),
  public.staff_find_guest(text), public.staff_scan_guest(text), public.staff_cash_top_up(uuid, bigint, text),
  public.staff_order_for_guest(text, jsonb, text), public.staff_cash_order(text, jsonb, text),
  public.my_qr_code() from public, anon;
grant execute on function public.start_shift(text, bigint), public.current_shift(), public.end_shift(jsonb),
  public.staff_find_guest(text), public.staff_scan_guest(text), public.staff_cash_top_up(uuid, bigint, text),
  public.staff_order_for_guest(text, jsonb, text), public.staff_cash_order(text, jsonb, text),
  public.my_qr_code() to authenticated;

-- The app follows the signed-in user's own profile live, so a role change switches screens at once.
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime')
     and not exists (select 1 from pg_publication_tables
                     where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'profiles') then
    alter publication supabase_realtime add table public.profiles;
  end if;
end $$;
