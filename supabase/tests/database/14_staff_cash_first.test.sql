-- A walk-in cash order as the first order in a fresh session (no wallet record seen yet).
begin;
create extension if not exists pgtap with schema extensions;
select plan(1);
insert into auth.users (id, email) values ('22222222-2222-2222-2222-222222222222', 'aisha@example.com');
update public.profiles set full_name = 'Aisha Staff', user_type = 'staff' where id = '22222222-2222-2222-2222-222222222222';
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
select public.start_shift('cafe', 0);
select lives_ok($$ select public.staff_cash_order('Walk-in', '[{"item_id":"karak","quantity":1}]'::jsonb, 'key-first-cash') $$,
  'a cash order works as the first order in a session');
select * from finish();
rollback;
