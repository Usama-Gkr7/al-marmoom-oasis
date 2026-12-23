-- Admin analytics: the same money totals for any range of Dubai days (today, last 7 days, a custom
-- range), compared with the period just before, plus a sales trend, top dishes, sales by area,
-- top-ups by method and the busiest hours. The day report and the range report share one totals
-- function, so their numbers always agree.

create function private.admin_period_totals(p_from timestamptz, p_to timestamptz)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  with e as (
    select kind, paid_fils from public.wallet_entries where created_at >= p_from and created_at < p_to
  ), o as (
    select total_fils, payment, status::text as status from public.orders where created_at >= p_from and created_at < p_to
  ), kept as (select * from o where status <> 'cancelled')
  select jsonb_build_object(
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
        and x.cancelled_at >= p_from and x.cancelled_at < p_to),
    'cancelled_count', (select count(*) from o where status = 'cancelled'),
    'cancelled_fils', (select coalesce(sum(total_fils), 0) from o where status = 'cancelled'),
    'points_issued', (select coalesce(sum(points), 0) from public.points_entries p
      where p.kind = 'earned' and p.created_at >= p_from and p.created_at < p_to));
$$;

revoke execute on function private.admin_period_totals(timestamptz, timestamptz) from public, anon, authenticated;

create or replace function private.admin_day_report(p_day date)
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
    )
    select jsonb_build_object(
      'day', p_day,
      'totals', private.admin_period_totals(v_from, v_to),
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

-- One range of Dubai days, both ends included (at most 400 days). Buckets: hours for one day, days
-- up to 62 days, months beyond. The previous period has the same length and ends the day before.
create function private.admin_range_report(p_from date, p_to date)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_days integer := p_to - p_from + 1;
  v_bucket text;
  v_step interval;
  v_from timestamptz;
  v_to timestamptz;
  v_prev_from timestamptz;
begin
  if not (select private.is_admin()) then
    perform private.app_error('FORBIDDEN', 'Only an admin can see the money report.');
  end if;
  if p_from is null or p_to is null or p_to < p_from or v_days > 400 then
    perform private.app_error('VALIDATION_FAILED', 'Pick a range of up to 400 days.');
  end if;
  v_bucket := case when v_days = 1 then 'hour' when v_days <= 62 then 'day' else 'month' end;
  v_step := ('1 ' || v_bucket)::interval;
  v_from := p_from::timestamp at time zone 'Asia/Dubai';
  v_to := (p_to + 1)::timestamp at time zone 'Asia/Dubai';
  v_prev_from := (p_from - v_days)::timestamp at time zone 'Asia/Dubai';
  return (
    with kept as (
      select o.id, o.type, o.station, o.total_fils, o.payment, o.created_at,
        o.created_at >= v_from as current
      from public.orders o
      where o.created_at >= v_prev_from and o.created_at < v_to and o.status::text <> 'cancelled'
    ), tops as (
      select e.kind, e.paid_fils, e.created_at, e.created_at >= v_from as current
      from public.wallet_entries e
      where e.created_at >= v_prev_from and e.created_at < v_to
        and e.kind in ('card_top_up', 'test_top_up', 'cash_top_up')
    ), buckets as (
      -- Every bucket of the range, empty ones too, and the matching bucket of the previous period.
      select n, b as at, b - (v_from - v_prev_from) as prev_at
      from generate_series(date_trunc(v_bucket, p_from::timestamp), (p_to + 1)::timestamp - interval '1 second', v_step)
        with ordinality as g(b, n)
    ), local_kept as (
      select *, date_trunc(v_bucket, created_at at time zone 'Asia/Dubai') as at from kept
    ), local_tops as (
      select *, date_trunc(v_bucket, created_at at time zone 'Asia/Dubai') as at from tops
    )
    select jsonb_build_object(
      'from', p_from, 'to', p_to, 'bucket', v_bucket,
      'totals', private.admin_period_totals(v_from, v_to),
      'previous', private.admin_period_totals(v_prev_from, v_from),
      'series', coalesce((select jsonb_agg(jsonb_build_object(
          'at', to_char(b.at, 'YYYY-MM-DD"T"HH24:MI:SS'),
          'sales_fils', (select coalesce(sum(k.total_fils), 0) from local_kept k where k.current and k.at = b.at),
          'orders', (select count(*) from local_kept k where k.current and k.at = b.at),
          'top_ups_fils', (select coalesce(sum(t.paid_fils), 0) from local_tops t where t.current and t.at = b.at),
          'previous_sales_fils', (select coalesce(sum(k.total_fils), 0) from local_kept k
            where not k.current and k.at = date_trunc(v_bucket, b.prev_at))) order by b.n)
        from buckets b), '[]'),
      'top_items', coalesce((select jsonb_agg(t order by t.sales_fils desc) from (
          select i.name, sum(i.quantity)::int as quantity, sum(i.unit_price_fils * i.quantity)::bigint as sales_fils
          from public.order_items i join kept k on k.id = i.order_id
          where k.current group by i.name order by 3 desc limit 8) t), '[]'),
      'by_area', coalesce((select jsonb_agg(a order by a.sales_fils desc) from (
          select case when k.type = 'food' then 'Food and drinks'
                      else coalesce(nullif(k.station, ''), 'Activities') end as label,
            sum(k.total_fils)::bigint as sales_fils, count(*)::int as orders
          from kept k where k.current group by 1) a), '[]'),
      'top_ups_by_method', jsonb_build_object(
        'card', (select coalesce(sum(paid_fils), 0) from tops where current and kind = 'card_top_up'),
        'test', (select coalesce(sum(paid_fils), 0) from tops where current and kind = 'test_top_up'),
        'cash', (select coalesce(sum(paid_fils), 0) from tops where current and kind = 'cash_top_up')),
      'peak_hours', (select jsonb_agg(coalesce(c.n, 0) order by h.h) from generate_series(0, 23) h(h)
        left join (select extract(hour from created_at at time zone 'Asia/Dubai')::int as h, count(*)::int as n
                   from kept where current group by 1) c on c.h = h.h),
      'waiting_sign_off', (select count(*) from public.shifts where status = 'submitted'),
      'live', jsonb_build_object(
        'paid', (select count(*) from public.orders where status = 'paid'),
        'cooking', (select count(*) from public.orders where status = 'cooking'),
        'ready', (select count(*) from public.orders where status = 'ready')))
  );
end;
$$;

revoke execute on function private.admin_range_report(date, date) from public, anon;
grant execute on function private.admin_range_report(date, date) to authenticated;

create function public.admin_range_report(p_from date, p_to date) returns jsonb
language sql security invoker set search_path = '' as $$ select private.admin_range_report(p_from, p_to); $$;
revoke execute on function public.admin_range_report(date, date) from public, anon;
grant execute on function public.admin_range_report(date, date) to authenticated;
