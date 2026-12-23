-- Compare a range that runs to now with the same stretch of the period before ("so far"): today until
-- 10:30 against yesterday until 10:30, not against all of yesterday. The trend still shows the whole
-- previous period; the app stops this period's line at the current hour or day.

create or replace function private.admin_range_report(p_from date, p_to date)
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
  v_prev_to timestamptz;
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
  -- A range that runs to now (today) is compared with the same stretch of the period before, so the
  -- morning is not measured against all of yesterday.
  v_prev_to := v_prev_from + (least(now(), v_to) - v_from);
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
      'previous', private.admin_period_totals(v_prev_from, v_prev_to),
      'so_far', now() < v_to,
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

