-- Admin points adjustment: admin only, a reason, never below zero, once per key, audited.
begin;
create extension if not exists pgtap with schema extensions;
select plan(12);

insert into auth.users (id, email) values
  ('a1111111-1111-1111-1111-111111111111', 'boss@example.com'),
  ('b2222222-2222-2222-2222-222222222222', 'counter@example.com'),
  ('c3333333-3333-3333-3333-333333333333', 'guest@example.com');
update public.profiles set user_type = 'admin', full_name = 'Boss' where id = 'a1111111-1111-1111-1111-111111111111';
update public.profiles set user_type = 'staff', full_name = 'Counter' where id = 'b2222222-2222-2222-2222-222222222222';

set local role authenticated;

-- Staff and guests are refused.
select set_config('request.jwt.claims', '{"sub":"b2222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
select throws_ok($$ select public.admin_adjust_points('c3333333-3333-3333-3333-333333333333', 100, 'Welcome', 'key-pts-1') $$,
  'PT403', 'FORBIDDEN', 'staff cannot adjust points');
select set_config('request.jwt.claims', '{"sub":"c3333333-3333-3333-3333-333333333333","role":"authenticated"}', true);
select throws_ok($$ select public.admin_adjust_points('c3333333-3333-3333-3333-333333333333', 100, 'Welcome', 'key-pts-1') $$,
  'PT403', 'FORBIDDEN', 'a guest cannot give themselves points');

-- Admin.
select set_config('request.jwt.claims', '{"sub":"a1111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select throws_ok($$ select public.admin_adjust_points('c3333333-3333-3333-3333-333333333333', 0, 'Welcome', 'key-pts-0') $$,
  'PT400', 'VALIDATION_FAILED', 'a change of zero is refused');
select throws_ok($$ select public.admin_adjust_points('c3333333-3333-3333-3333-333333333333', 100, '  ', 'key-pts-r') $$,
  'PT400', 'VALIDATION_FAILED', 'a reason is required');
select throws_ok($$ select public.admin_adjust_points('c3333333-3333-3333-3333-333333333333', 1000001, 'Typo', 'key-pts-big') $$,
  'PT400', 'VALIDATION_FAILED', 'a change is capped');
select throws_ok($$ select public.admin_adjust_points('b2222222-2222-2222-2222-222222222222', 100, 'Welcome', 'key-pts-s') $$,
  'PT404', 'NOT_FOUND', 'only guests hold points');

select is((public.admin_adjust_points('c3333333-3333-3333-3333-333333333333', 500, 'Welcome gift', 'key-pts-1') ->> 'points')::int,
  500, 'an admin adds points');
select is((public.admin_adjust_points('c3333333-3333-3333-3333-333333333333', 500, 'Welcome gift', 'key-pts-1') ->> 'points')::int,
  500, 'the same key adds them once');
select is((public.admin_adjust_points('c3333333-3333-3333-3333-333333333333', -200, 'Added by mistake', 'key-pts-2') ->> 'points')::int,
  300, 'an admin removes points');
select throws_ok($$ select public.admin_adjust_points('c3333333-3333-3333-3333-333333333333', -301, 'Too many', 'key-pts-3') $$,
  'PT400', 'VALIDATION_FAILED', 'points never go below zero');
select is((select points from public.wallet_balances where user_id = 'c3333333-3333-3333-3333-333333333333'),
  300::bigint, 'the balance view agrees');
select is((select count(*)::int from public.audit_log where action = 'points.adjust'), 2, 'each adjustment is audited once');

select * from finish();
rollback;
