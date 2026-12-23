-- Shifts told apart in the staff history: every shift a staff member worked on a day, with its
-- station, times, cash and counter orders, and each top-up and order tagged with the shift it
-- belongs to. A shift also reports its counter orders paid from wallets.

create or replace function private.shift_json(p_shift public.shifts)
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
  )
  select jsonb_build_object(
    'id', p_shift.id, 'station', p_shift.station, 'station_label', private.station_label(p_shift.station),
    'opening_fils', p_shift.opening_fils, 'started_at', p_shift.started_at, 'ended_at', p_shift.ended_at,
    'status', p_shift.status, 'cash_top_ups_fils', t.top_ups, 'cash_top_up_count', t.top_up_count,
    'cash_orders_fils', c.cash_orders, 'cash_order_count', c.cash_order_count,
    'wallet_orders_fils', c.wallet_orders, 'order_count', c.order_count,
    'expected_fils', coalesce(p_shift.expected_fils, p_shift.opening_fils + t.top_ups + c.cash_orders),
    'counted_fils', p_shift.counted_fils,
    'difference_fils', p_shift.counted_fils - p_shift.expected_fils)
  from t, c;
$$;

create or replace function private.staff_history(p_day date)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_staff uuid := private.require_staff();
  v_from timestamptz;
  v_top_ups jsonb;
  v_orders jsonb;
  v_shifts jsonb;
begin
  if p_day is null or p_day not between current_date - 400 and current_date + 1 then
    perform private.app_error('VALIDATION_FAILED', 'Pick a day in the last year.');
  end if;
  v_from := p_day::timestamp at time zone 'Asia/Dubai';
  select coalesce(jsonb_agg(private.shift_json(s) order by s.started_at), '[]')
    into v_shifts
  from public.shifts s
  where s.staff_id = v_staff and s.started_at >= v_from and s.started_at < v_from + interval '1 day';
  select coalesce(jsonb_agg(jsonb_build_object('id', e.id, 'created_at', e.created_at, 'amount_fils', e.paid_fils,
      'guest_name', p.full_name, 'guest_email', p.email, 'reference', e.reference,
      'shift_id', (select s.id from public.shifts s where s.staff_id = v_staff and e.created_at >= s.started_at
        and (s.ended_at is null or e.created_at <= s.ended_at) order by s.started_at desc limit 1))
      order by e.created_at desc), '[]')
    into v_top_ups
  from public.wallet_entries e join public.profiles p on p.id = e.user_id
  where e.kind = 'cash_top_up' and e.created_by = v_staff
    and e.created_at >= v_from and e.created_at < v_from + interval '1 day';
  select coalesce(jsonb_agg(private.order_json(o) || jsonb_build_object('guest_email', p.email, 'shift_id', o.shift_id)
      order by o.created_at desc), '[]')
    into v_orders
  from public.orders o left join public.profiles p on p.id = o.user_id
  where o.placed_by = v_staff and o.user_id is distinct from v_staff
    and o.created_at >= v_from and o.created_at < v_from + interval '1 day';
  return jsonb_build_object('day', p_day, 'shifts', v_shifts, 'top_ups', v_top_ups, 'orders', v_orders);
end;
$$;
