-- Admin panel (step 22): roles, admin cash top-ups, shift sign-off, a blind drawer count for staff,
-- admin cancel of a cash order after its shift closed, a day report for finance, and an audit row for
-- every catalog, offer and setting change. Reads (users, wallets, orders, menu) use the existing admin
-- RLS policies; every write that moves money or a role goes through a function here.

alter table public.shifts
  add column signed_off_at timestamptz,
  add column signed_off_by uuid references public.profiles (id) on delete set null,
  add column sign_off_note text check (char_length(sign_off_note) <= 200);
-- No function approved a shift before this migration; a hand-approved row keeps its end time.
update public.shifts set signed_off_at = coalesce(ended_at, now()) where status = 'approved';
alter table public.shifts
  add constraint shifts_signed_off_when_approved check ((status = 'approved') = (signed_off_at is not null));

-- Blind count: staff may read their own shifts but not the expected cash; the functions give admins all.
revoke select on public.shifts from authenticated;
grant select (id, staff_id, station, opening_fils, started_at, ended_at, counts, counted_fils, status,
  signed_off_at, signed_off_by, sign_off_note) on public.shifts to authenticated;

create index shifts_signed_off_by_idx on public.shifts (signed_off_by);
create index shifts_waiting_idx on public.shifts (ended_at) where status = 'submitted';
-- The day report reads one day of each by time.
create index shifts_started_idx on public.shifts (started_at);
create index wallet_entries_created_idx on public.wallet_entries (created_at);
create index orders_created_idx on public.orders (created_at);
create index points_entries_earned_created_idx on public.points_entries (created_at) include (points)
  where kind = 'earned';

-- The full shift, for the server and for admins. A cash order cancelled after its shift ended stays in
-- the shift's totals: its cash was in the drawer when it was counted.
create function private.shift_totals(p_shift public.shifts)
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
    select coalesce(sum(o.total_fils) filter (where o.payment = 'cash'), 0)::bigint as cash_orders,
      (count(*) filter (where o.payment = 'cash'))::int as cash_order_count,
      coalesce(sum(o.total_fils) filter (where o.payment = 'wallet'), 0)::bigint as wallet_orders,
      count(*)::int as order_count
    from public.orders o where o.shift_id = p_shift.id
      and (o.status::text <> 'cancelled' or (p_shift.ended_at is not null and o.cancelled_at > p_shift.ended_at))
  )
  select jsonb_build_object(
    'id', p_shift.id, 'station', p_shift.station, 'station_label', private.station_label(p_shift.station),
    'staff_id', p_shift.staff_id,
    'staff_name', (select coalesce(nullif(p.full_name, ''), p.email) from public.profiles p where p.id = p_shift.staff_id),
    'opening_fils', p_shift.opening_fils, 'started_at', p_shift.started_at, 'ended_at', p_shift.ended_at,
    'status', p_shift.status, 'cash_top_ups_fils', t.top_ups, 'cash_top_up_count', t.top_up_count,
    'cash_orders_fils', c.cash_orders, 'cash_order_count', c.cash_order_count,
    'wallet_orders_fils', c.wallet_orders, 'order_count', c.order_count,
    'expected_fils', coalesce(p_shift.expected_fils, p_shift.opening_fils + t.top_ups + c.cash_orders),
    'counted_fils', p_shift.counted_fils,
    'difference_fils', p_shift.counted_fils - p_shift.expected_fils,
    'signed_off_at', p_shift.signed_off_at, 'sign_off_note', p_shift.sign_off_note,
    'signed_off_by_name', (select coalesce(nullif(p.full_name, ''), p.email) from public.profiles p
      where p.id = p_shift.signed_off_by))
  from t, c;
$$;

-- What a caller sees: staff count blind, so the expected cash and the difference are for admins only,
-- and while the shift is open neither are the cash totals that add up to it (counts stay).
create or replace function private.shift_json(p_shift public.shifts)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select case
    when (select private.is_admin()) then j
    when p_shift.status = 'open' then j - 'expected_fils' - 'difference_fils' - 'cash_top_ups_fils' - 'cash_orders_fils'
    else j - 'expected_fils' - 'difference_fils' end
  from (select private.shift_totals(p_shift) as j) x;
$$;

revoke execute on function private.shift_totals(public.shifts) from public, anon, authenticated;

create or replace function private.end_shift(p_counts jsonb)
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
  v_expected := (private.shift_totals(v_shift) ->> 'expected_fils')::bigint;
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

create or replace function private.cancel_order(p_order uuid, p_reason text, p_note text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor uuid := (select auth.uid());
  v_role text := coalesce(private.current_user_type()::text, 'guest');
  v_note text := nullif(btrim(coalesce(p_note, '')), '');
  v_order public.orders;
  v_pay public.wallet_entries;
  v_bonus bigint := 0;
  v_paid bigint := 0;
  v_shift public.shifts;
  v_share_before bigint;
  v_aed text;
  v_cash_by_admin boolean := false;
begin
  if v_role not in ('staff', 'kitchen', 'admin') then
    perform private.app_error('FORBIDDEN', 'Only staff can cancel an order.');
  end if;
  if p_reason is null or p_reason not in ('Dish ran out', 'Guest changed their mind', 'Kitchen problem',
       'Wrong order taken') or char_length(v_note) > 120 then
    perform private.app_error('VALIDATION_FAILED', 'Pick a reason (and keep the note under 120 characters).');
  end if;
  select * into v_order from public.orders where id = p_order for update;
  if not found then
    perform private.app_error('NOT_FOUND', 'This order does not exist.', jsonb_build_object('order_id', p_order));
  end if;
  -- A second tap on the same order returns it as it is: nothing is refunded twice.
  if v_order.status::text = 'cancelled' then
    return private.order_json(v_order);
  end if;
  if v_order.status not in ('paid', 'cooking') then
    perform private.app_error('INVALID_STATUS', 'Only an order that is not ready yet can be cancelled.',
      jsonb_build_object('status', v_order.status));
  end if;
  if v_role = 'staff' and v_order.status = 'cooking' then
    perform private.app_error('INVALID_STATUS', 'The kitchen has started cooking. Ask the kitchen to cancel it.',
      jsonb_build_object('status', v_order.status));
  end if;
  -- A cash order is handed back from the drawer it went into, so its shift must still be open; the
  -- shift lock makes ending the shift wait, so the count never misses or double-counts it.
  if v_order.payment = 'cash' then
    select * into v_shift from public.shifts where id = v_order.shift_id;
    perform pg_advisory_xact_lock(hashtextextended('shift:' || v_shift.staff_id::text, 0));
    -- After the shift closed the drawer is counted and gone: only an admin cancels, and the cash is
    -- handed back by that admin, outside any drawer (the shift keeps the order in its totals).
    if (select status from public.shifts where id = v_order.shift_id) <> 'open' then
      if v_role <> 'admin' then
        perform private.app_error('SHIFT_CLOSED', 'This shift is closed. Ask an admin to cancel this cash order.');
      end if;
      v_cash_by_admin := true;
    end if;
  end if;

  if v_order.payment = 'wallet' then
    perform private.lock_wallet(v_order.user_id);
    select * into v_pay from public.wallet_entries where id = v_order.wallet_entry_id and kind = 'order_payment';
    if not found then
      perform private.app_error('NOT_FOUND', 'The payment for this order was not found. Ask an admin.');
    end if;
    -- One payment can cover a food order and tickets. Each order's bonus share is the step in a
    -- running total (orders by id), so the shares of all orders add up to exactly the bonus spent.
    select coalesce(sum(o.total_fils), 0) into v_share_before from public.orders o
    where o.wallet_entry_id = v_order.wallet_entry_id and o.id < v_order.id;
    v_bonus := floor((-v_pay.bonus_fils)::numeric * (v_share_before + v_order.total_fils)
                 / -(v_pay.paid_fils + v_pay.bonus_fils))
             - floor((-v_pay.bonus_fils)::numeric * v_share_before / -(v_pay.paid_fils + v_pay.bonus_fils));
    v_paid := v_order.total_fils - v_bonus;
    -- Keys with a random part, so no key a client chose can ever block or fake a cancel refund.
    if v_paid > 0 then
      insert into public.wallet_entries (user_id, kind, paid_fils, reference, idempotency_key, created_by)
      values (v_order.user_id, 'order_refund', v_paid, 'Order ' || v_order.number || ' cancelled',
        'cancel:' || gen_random_uuid(), v_actor);
    end if;
    if v_bonus > 0 then
      insert into public.wallet_entries (user_id, kind, bonus_fils, bonus_expires_at, reference, idempotency_key,
        created_by)
      values (v_order.user_id, 'bonus_credit', v_bonus,
        now() + make_interval(days => private.setting_number('bonus_credit_expiry_days', 30)::integer),
        'Order ' || v_order.number || ' cancelled', 'cancel:' || gen_random_uuid(), v_actor);
    end if;
    if v_order.points > 0 then
      insert into public.points_entries (user_id, kind, points, reference, idempotency_key, created_by)
      values (v_order.user_id, 'adjustment', -v_order.points, 'Order ' || v_order.number || ' cancelled',
        'cancel:' || gen_random_uuid(), v_actor);
    end if;
  end if;

  update public.orders set status = 'cancelled', cancelled_at = clock_timestamp(), cancelled_by = v_actor,
    cancel_reason = p_reason, cancel_note = v_note
  where id = p_order returning * into v_order;

  if v_order.user_id is not null then
    v_aed := regexp_replace(to_char(v_order.total_fils / 100.0, 'FM999,999,990.00'), '\.00$', '');
    insert into public.notifications (user_id, kind, title, body, data, push)
    values (v_order.user_id, case when v_order.type = 'activity' then 'ticket' else 'order' end,
      case when v_order.type = 'activity' then 'Ticket ' else 'Order ' end || v_order.number || ' cancelled',
      'AED ' || v_aed || ' is back in your wallet. Reason: ' || lower(p_reason) || '.',
      jsonb_build_object('order_id', v_order.id, 'number', v_order.number, 'status', 'cancelled'), true);
  end if;
  insert into public.audit_log (actor, action, target_user, details)
  values (v_actor, 'order.cancel', v_order.user_id, jsonb_build_object('order_id', v_order.id,
    'number', v_order.number, 'reason', p_reason, 'note', v_note, 'total_fils', v_order.total_fils,
    'payment', v_order.payment, 'refund_paid_fils', v_paid, 'refund_bonus_fils', v_bonus,
    'cash_handed_back_by_admin', v_cash_by_admin));
  return private.order_json(v_order);
end;
$$;


-- Admin sets a user's role. An admin cannot change their own role, so the last admin can never lock
-- everyone out.
create function private.admin_set_user_type(p_user uuid, p_type public.user_type)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor uuid := (select auth.uid());
  v_old public.user_type;
begin
  -- One role change at a time, so two admins can never demote each other at once and leave none.
  perform pg_advisory_xact_lock(hashtextextended('admin:roles', 0));
  if not (select private.is_admin()) then
    perform private.app_error('FORBIDDEN', 'Only an admin can change a role.');
  end if;
  if p_type is null then
    perform private.app_error('VALIDATION_FAILED', 'Pick a role.');
  end if;
  if p_user = v_actor then
    perform private.app_error('VALIDATION_FAILED', 'You cannot change your own role. Ask another admin.');
  end if;
  select user_type into v_old from public.profiles where id = p_user for update;
  if not found then
    perform private.app_error('NOT_FOUND', 'This user does not exist.');
  end if;
  -- Without the staff role they could never count and end an open shift.
  perform pg_advisory_xact_lock(hashtextextended('shift:' || p_user::text, 0));
  if p_type not in ('staff', 'admin') and exists (select 1 from public.shifts where staff_id = p_user and status = 'open') then
    perform private.app_error('VALIDATION_FAILED', 'This person has a shift open. They end it first.');
  end if;
  if v_old <> p_type then
    update public.profiles set user_type = p_type where id = p_user;
    insert into public.audit_log (actor, action, target_user, details)
    values (v_actor, 'user.role', p_user, jsonb_build_object('from', v_old, 'to', p_type));
  end if;
  return jsonb_build_object('user_id', p_user, 'user_type', p_type);
end;
$$;

-- Admin adds cash to a guest's wallet, for amounts above the staff limit. Whole dirhams; the wallet
-- maximum still applies (credit_wallet). It belongs to no drawer.
create function private.admin_cash_top_up(p_user uuid, p_amount_fils bigint, p_idempotency_key text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor uuid := (select auth.uid());
begin
  if not (select private.is_admin()) then
    perform private.app_error('FORBIDDEN', 'Only an admin can add this cash.');
  end if;
  if p_amount_fils is null or p_amount_fils < 100 or p_amount_fils % 100 <> 0 then
    perform private.app_error('VALIDATION_FAILED', 'Enter the cash in whole dirhams.');
  end if;
  if not exists (select 1 from public.profiles where id = p_user and user_type = 'guest') then
    perform private.app_error('NOT_FOUND', 'This guest does not exist.');
  end if;
  -- Shifts count every cash top-up their person took; an admin's own shift would count this one too.
  perform pg_advisory_xact_lock(hashtextextended('shift:' || v_actor::text, 0));
  if exists (select 1 from public.shifts where staff_id = v_actor and status = 'open') then
    perform private.app_error('VALIDATION_FAILED', 'End your own shift first: this cash belongs to no drawer.');
  end if;
  -- credit_wallet writes the audit row, once per key.
  return private.credit_wallet(p_user, 'cash_top_up', p_amount_fils, 0, 'Cash added by Al Marmoom',
    p_idempotency_key, v_actor);
end;
$$;

-- Admin signs off a counted shift, once.
create function private.admin_sign_off_shift(p_shift uuid, p_note text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor uuid := (select auth.uid());
  v_note text := nullif(btrim(coalesce(p_note, '')), '');
  v_shift public.shifts;
begin
  if not (select private.is_admin()) then
    perform private.app_error('FORBIDDEN', 'Only an admin can sign off a shift.');
  end if;
  if char_length(v_note) > 200 then
    perform private.app_error('VALIDATION_FAILED', 'Keep the note under 200 characters.');
  end if;
  select * into v_shift from public.shifts where id = p_shift for update;
  if not found then
    perform private.app_error('NOT_FOUND', 'This shift does not exist.');
  end if;
  if v_shift.status = 'open' then
    perform private.app_error('INVALID_STATUS', 'This shift is still open. Staff end it first.');
  end if;
  if v_shift.status = 'approved' then
    perform private.app_error('INVALID_STATUS', 'This shift is already signed off.');
  end if;
  if v_shift.staff_id = v_actor then
    perform private.app_error('VALIDATION_FAILED', 'Another admin signs off your own shift.');
  end if;
  update public.shifts set status = 'approved', signed_off_at = clock_timestamp(), signed_off_by = v_actor,
    sign_off_note = v_note
  where id = p_shift returning * into v_shift;
  insert into public.audit_log (actor, action, target_user, details)
  values (v_actor, 'shift.sign_off', v_shift.staff_id, jsonb_build_object('shift_id', v_shift.id,
    'expected_fils', v_shift.expected_fils, 'counted_fils', v_shift.counted_fils,
    'difference_fils', v_shift.counted_fils - v_shift.expected_fils, 'note', v_note));
  return private.shift_json(v_shift);
end;
$$;

-- One Dubai day of money for finance: totals, top-ups, refunds, orders and shifts.
create function private.admin_day_report(p_day date)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_from timestamptz := p_day::timestamp at time zone 'Asia/Dubai';
  v_to timestamptz := (p_day + 1)::timestamp at time zone 'Asia/Dubai';
begin
  if not (select private.is_admin()) then
    perform private.app_error('FORBIDDEN', 'Only an admin can see the money report.');
  end if;
  if p_day is null then
    perform private.app_error('VALIDATION_FAILED', 'Pick a day.');
  end if;
  return (
    with e as (
      select e.*, coalesce(nullif(g.full_name, ''), g.email) as guest, g.email as guest_email,
        coalesce(nullif(b.full_name, ''), b.email) as by_name, b.user_type::text as by_type
      from public.wallet_entries e
      join public.profiles g on g.id = e.user_id
      left join public.profiles b on b.id = e.created_by
      where e.created_at >= v_from and e.created_at < v_to
    ), o as (
      select o.*, coalesce(nullif(g.full_name, ''), g.email, o.guest_name) as guest, g.email as guest_email,
        coalesce(nullif(b.full_name, ''), b.email) as by_name
      from public.orders o
      left join public.profiles g on g.id = o.user_id
      left join public.profiles b on b.id = o.placed_by and o.placed_by is distinct from o.user_id
      where o.created_at >= v_from and o.created_at < v_to
    ), kept as (select * from o where status::text <> 'cancelled')
    select jsonb_build_object(
      'day', p_day,
      'totals', jsonb_build_object(
        'card_top_ups_fils', (select coalesce(sum(paid_fils), 0) from e where kind in ('card_top_up', 'test_top_up')),
        'cash_top_ups_fils', (select coalesce(sum(paid_fils), 0) from e where kind = 'cash_top_up'),
        'wallet_sales_fils', (select coalesce(sum(total_fils), 0) from kept where payment = 'wallet'),
        'cash_sales_fils', (select coalesce(sum(total_fils), 0) from kept where payment = 'cash'),
        'order_count', (select count(*) from kept),
        'average_order_fils', (select coalesce(round(avg(total_fils)), 0) from kept),
        -- Admin refunds take money out (negative), cancel refunds put it back (positive): both are refunds.
        'refunds_fils', (select coalesce(sum(abs(paid_fils)), 0) from e where kind in ('refund', 'order_refund')),
        'cash_handed_back_fils', (select coalesce(sum(x.total_fils), 0) from public.orders x
          join public.shifts s on s.id = x.shift_id
          where x.payment = 'cash' and x.status::text = 'cancelled' and x.cancelled_at > s.ended_at
            and x.cancelled_at >= v_from and x.cancelled_at < v_to),
        'cancelled_count', (select count(*) from o where status::text = 'cancelled'),
        'cancelled_fils', (select coalesce(sum(total_fils), 0) from o where status::text = 'cancelled'),
        'points_issued', (select coalesce(sum(points), 0) from public.points_entries p
          where p.kind = 'earned' and p.created_at >= v_from and p.created_at < v_to)),
      'top_ups', coalesce((select jsonb_agg(jsonb_build_object('id', id, 'created_at', created_at, 'kind', kind,
          'amount_fils', paid_fils, 'guest', guest, 'guest_email', guest_email, 'by', by_name, 'by_type', by_type,
          'reference', reference) order by created_at desc)
        from e where kind in ('card_top_up', 'test_top_up', 'cash_top_up')), '[]'),
      'refunds', coalesce((select jsonb_agg(jsonb_build_object('id', id, 'created_at', created_at, 'kind', kind,
          'amount_fils', abs(paid_fils), 'guest', guest, 'guest_email', guest_email, 'by', by_name,
          'reference', reference) order by created_at desc)
        from e where kind in ('refund', 'order_refund')), '[]'),
      'orders', coalesce((select jsonb_agg(private.order_json(x) || jsonb_build_object('guest', y.guest,
          'guest_email', y.guest_email, 'placed_by_name', y.by_name) order by y.created_at desc)
        from (select id, guest, guest_email, by_name, created_at from o order by created_at desc limit 1000) y
        join public.orders x on x.id = y.id), '[]'),
      -- The day's shifts, and any older shift still waiting for sign-off.
      'shifts', coalesce((select jsonb_agg(private.shift_json(s) order by s.started_at)
        from public.shifts s where (s.started_at >= v_from and s.started_at < v_to) or s.status = 'submitted'), '[]'),
      'orders_truncated', (select count(*) > 1000 from o),
      'waiting_sign_off', (select count(*) from public.shifts where status = 'submitted'),
      'live', jsonb_build_object(
        'paid', (select count(*) from public.orders where status = 'paid'),
        'cooking', (select count(*) from public.orders where status = 'cooking'),
        'ready', (select count(*) from public.orders where status = 'ready')))
  );
end;
$$;

revoke execute on function private.admin_set_user_type(uuid, public.user_type),
  private.admin_cash_top_up(uuid, bigint, text), private.admin_sign_off_shift(uuid, text),
  private.admin_day_report(date) from public, anon;
grant execute on function private.admin_set_user_type(uuid, public.user_type),
  private.admin_cash_top_up(uuid, bigint, text), private.admin_sign_off_shift(uuid, text),
  private.admin_day_report(date) to authenticated;

create function public.admin_set_user_type(p_user uuid, p_type public.user_type) returns jsonb
language sql security invoker set search_path = '' as $$ select private.admin_set_user_type(p_user, p_type); $$;
create function public.admin_cash_top_up(p_user uuid, p_amount_fils bigint, p_idempotency_key text) returns jsonb
language sql security invoker set search_path = ''
as $$ select private.admin_cash_top_up(p_user, p_amount_fils, p_idempotency_key); $$;
create function public.admin_sign_off_shift(p_shift uuid, p_note text) returns jsonb
language sql security invoker set search_path = '' as $$ select private.admin_sign_off_shift(p_shift, p_note); $$;
create function public.admin_day_report(p_day date) returns jsonb
language sql security invoker set search_path = '' as $$ select private.admin_day_report(p_day); $$;

revoke execute on function public.admin_set_user_type(uuid, public.user_type),
  public.admin_cash_top_up(uuid, bigint, text), public.admin_sign_off_shift(uuid, text),
  public.admin_day_report(date) from public, anon;
grant execute on function public.admin_set_user_type(uuid, public.user_type),
  public.admin_cash_top_up(uuid, bigint, text), public.admin_sign_off_shift(uuid, text),
  public.admin_day_report(date) to authenticated;

-- Every change an admin makes to the menu, rides, offers or settings leaves an audit row.
create function private.audit_admin_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row jsonb := to_jsonb(coalesce(new, old));
  v_changes jsonb;
begin
  -- Migrations and seeds run with no signed-in user; only people's changes are audited.
  if (select auth.uid()) is null then
    return null;
  end if;
  if tg_op = 'UPDATE' then
    select coalesce(jsonb_object_agg(n.key, jsonb_build_object('from', to_jsonb(old) -> n.key, 'to', n.value)), '{}')
    into v_changes
    from jsonb_each(to_jsonb(new)) n
    where n.key not in ('updated_at', 'updated_by') and n.value is distinct from to_jsonb(old) -> n.key;
    -- Nothing changed, or only the kitchen's sold-out switch, which set_sold_out already audits.
    if v_changes = '{}' or (select array_agg(k) from jsonb_object_keys(v_changes) k) = array['sold_out'] then
      return null;
    end if;
  else
    v_changes := v_row;
  end if;
  insert into public.audit_log (actor, action, details)
  values ((select auth.uid()), tg_table_name || '.' || lower(tg_op),
    jsonb_build_object('id', coalesce(v_row ->> 'id', v_row ->> 'key'), 'changes', v_changes));
  return null;
end;
$$;

revoke execute on function private.audit_admin_change() from public, anon, authenticated;

create trigger menu_items_audit after insert or update or delete on public.menu_items
  for each row execute function private.audit_admin_change();
create trigger activities_audit after insert or update or delete on public.activities
  for each row execute function private.audit_admin_change();
create trigger promos_audit after insert or update or delete on public.promos
  for each row execute function private.audit_admin_change();
create trigger settings_audit after update on public.settings
  for each row execute function private.audit_admin_change();
create trigger activity_options_audit after insert or update or delete on public.activity_options
  for each row execute function private.audit_admin_change();

-- Offers and ride prices change live in the guest app, like dishes already do.
do $$
declare
  v_table text;
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    foreach v_table in array array['promos', 'activity_options'] loop
      if not exists (select 1 from pg_publication_tables
                     where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = v_table) then
        execute format('alter publication supabase_realtime add table public.%I', v_table);
      end if;
    end loop;
  end if;
end $$;
