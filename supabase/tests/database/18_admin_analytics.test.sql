-- Admin analytics: a range of days, compared with the period before, with trend, top dishes and hours.
begin;
create extension if not exists pgtap with schema extensions;
select plan(14);

insert into auth.users (id, email) values
  ('a1111111-1111-1111-1111-111111111111', 'boss@example.com'),
  ('c3333333-3333-3333-3333-333333333333', 'guest@example.com');
update public.profiles set user_type = 'admin' where id = 'a1111111-1111-1111-1111-111111111111';
select private.credit_wallet('c3333333-3333-3333-3333-333333333333', 'card_top_up', 50000, 0, 'pi_a', 'key-an-credit', null);

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"c3333333-3333-3333-3333-333333333333","role":"authenticated"}', true);
create temp table today_order on commit drop as
  select public.place_order('[{"item_id":"karak","quantity":3}]'::jsonb, 'key-an-1') as r;
create temp table old_order on commit drop as
  select public.place_order('[{"item_id":"burger","quantity":1}]'::jsonb, 'key-an-2') as r;
select throws_ok($$ select public.admin_range_report(current_date, current_date) $$, 'PT403', 'FORBIDDEN',
  'a guest cannot see analytics');
reset role;
-- The burger order happened yesterday, so it belongs to the previous period of a one-day range.
update public.orders set created_at = created_at - interval '1 day 1 minute'
  where id = (select (r -> 'orders' -> 0 ->> 'id')::uuid from old_order);
set local role authenticated;

select set_config('request.jwt.claims', '{"sub":"a1111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
create temp table d on commit drop as
  select public.admin_range_report((now() at time zone 'Asia/Dubai')::date, (now() at time zone 'Asia/Dubai')::date) as r;
select is((select r ->> 'bucket' from d), 'hour', 'one day is shown by the hour');
select is((select jsonb_array_length(r -> 'series') from d), 24, 'with all 24 hours, empty ones too');
select is((select jsonb_array_length(r -> 'peak_hours') from d), 24, 'and the busiest hours of the day');
select is((select r -> 'totals' from d),
  public.admin_day_report((now() at time zone 'Asia/Dubai')::date) -> 'totals', 'the same totals as the day report');
select is((select (r -> 'totals' ->> 'order_count')::int from d), 1, 'today has the karak order');
select is((select (r -> 'previous' ->> 'order_count')::int from d), 1, 'yesterday, the period before, has the burger');
select is((select (r ->> 'so_far')::boolean from d), true, 'today is compared so far, up to this time yesterday');
select is((select sum((p ->> 'sales_fils')::bigint)::bigint from d, jsonb_array_elements(r -> 'series') p),
  (select (r -> 'totals' ->> 'wallet_sales_fils')::bigint + (r -> 'totals' ->> 'cash_sales_fils')::bigint from d),
  'the trend adds up to the sales');
select is((select sum((p ->> 'previous_sales_fils')::bigint)::bigint from d, jsonb_array_elements(r -> 'series') p),
  (select (r -> 'previous' ->> 'wallet_sales_fils')::bigint from d), 'and the previous line to the previous sales');
select is((select r -> 'top_items' -> 0 ->> 'quantity' from d), '3', 'top dishes count what was sold');
select is((select r -> 'by_area' -> 0 ->> 'label' from d), 'Food and drinks', 'sales are split by area');

select is((select jsonb_array_length(public.admin_range_report(current_date - 6, current_date) -> 'series')), 7,
  'a week is shown by the day');
select throws_ok($$ select public.admin_range_report(current_date - 500, current_date) $$, 'PT400', 'VALIDATION_FAILED',
  'a range of more than 400 days is refused');

select * from finish();
rollback;
