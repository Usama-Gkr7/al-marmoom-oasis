-- Settings: signed-in users read, only admins change, and the starting values are in place.
begin;
create extension if not exists pgtap with schema extensions;
select plan(15);

select is((select value from public.settings where key = 'points_per_aed'), '1'::jsonb, 'points_per_aed is 1');
select is((select value from public.settings where key = 'wallet_pin_above_fils'), '20000'::jsonb, 'wallet_pin_above_fils is 20000');
select is((select value from public.settings where key = 'cash_top_up_manager_above_fils'), '200000'::jsonb, 'cash_top_up_manager_above_fils is 200000');
select is((select value from public.settings where key = 'late_order_warning_minutes'), '15'::jsonb, 'late_order_warning_minutes is 15');
select is((select value from public.settings where key = 'bonus_credit_expiry_days'), '30'::jsonb, 'bonus_credit_expiry_days is 30');

insert into auth.users (id, email) values
  ('11111111-1111-1111-1111-111111111111', 'guest@example.com'),
  ('33333333-3333-3333-3333-333333333333', 'admin@example.com');
update public.profiles set user_type = 'admin' where id = '33333333-3333-3333-3333-333333333333';

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select ok((select count(*) from public.settings) >= 7, 'a guest reads settings');
update public.settings set value = '99' where key = 'points_per_aed';
select is((select value from public.settings where key = 'points_per_aed'), '1'::jsonb, 'a guest''s change does nothing');
select throws_ok($$ insert into public.settings (key, value) values ('new_key', '1') $$, '42501', null, 'a guest cannot add a setting');
select throws_ok($$ delete from public.settings $$, '42501', null, 'a guest cannot delete settings');

select set_config('request.jwt.claims', '{"sub":"33333333-3333-3333-3333-333333333333","role":"authenticated"}', true);
update public.settings set value = '2', sample = false where key = 'points_per_aed';
select is((select value from public.settings where key = 'points_per_aed'), '2'::jsonb, 'an admin changes a setting');
select is((select updated_by from public.settings where key = 'points_per_aed'),
  '33333333-3333-3333-3333-333333333333'::uuid, 'the change is signed with the admin''s id');
select throws_ok($$ update public.settings set value = '"abc"' where key = 'points_per_aed' $$, '23514', null,
  'a setting must be a number');
select throws_ok($$ update public.settings set value = '-1' where key = 'wallet_pin_above_fils' $$, '23514', null,
  'a setting cannot be negative');
select throws_ok(
  $$ update public.settings set updated_by = '11111111-1111-1111-1111-111111111111' where key = 'points_per_aed' $$,
  '42501', null, 'nobody can forge who changed a setting');

set local role anon;
select set_config('request.jwt.claims', '{"role":"anon"}', true);
select throws_ok('select count(*) from public.settings', '42501', null, 'anon cannot read settings');

select * from finish();
rollback;
