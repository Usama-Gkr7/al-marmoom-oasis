-- Profiles: a guest profile for every new user, own-row access only, role changes blocked.
begin;
create extension if not exists pgtap with schema extensions;
select plan(18);

insert into auth.users (id, email) values
  ('11111111-1111-1111-1111-111111111111', 'a@example.com'),
  ('22222222-2222-2222-2222-222222222222', 'b@example.com'),
  ('33333333-3333-3333-3333-333333333333', 'admin@example.com');
update public.profiles set user_type = 'admin' where id = '33333333-3333-3333-3333-333333333333';

select is(
  (select user_type::text from public.profiles where id = '11111111-1111-1111-1111-111111111111'),
  'guest', 'a new auth user gets a guest profile');
select is(
  (select email from public.profiles where id = '11111111-1111-1111-1111-111111111111'),
  'a@example.com', 'the profile keeps the sign-in email');

insert into auth.users (id, email) values ('44444444-4444-4444-4444-444444444444', null);
select is(
  (select email from public.profiles where id = '44444444-4444-4444-4444-444444444444'),
  '', 'a user without an email still gets a profile');
update auth.users set email = 'a.new@example.com' where id = '11111111-1111-1111-1111-111111111111';
select is(
  (select email from public.profiles where id = '11111111-1111-1111-1111-111111111111'),
  'a.new@example.com', 'a changed sign-in email is copied to the profile');

select ok(not has_function_privilege('anon', 'private.is_admin()', 'execute'), 'anon cannot run private.is_admin');
select ok(not has_function_privilege('authenticated', 'private.handle_new_user()', 'execute'),
  'signed-in users cannot run the sign-up trigger function');

-- Acting as user A.
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);

select is((select count(*)::int from public.profiles), 1, 'user A sees only their own profile');
select is(
  (select count(*)::int from public.profiles where id = '22222222-2222-2222-2222-222222222222'),
  0, 'user A cannot read user B''s profile');
select lives_ok(
  $$ update public.profiles set full_name = 'Sara Al Mansoori', mobile = '+971500000000'
     where id = '11111111-1111-1111-1111-111111111111' $$,
  'user A edits their own name and mobile');
select throws_ok(
  $$ update public.profiles set user_type = 'admin' where id = '11111111-1111-1111-1111-111111111111' $$,
  '42501', null, 'user A cannot change their own user_type');
select throws_ok(
  $$ update public.profiles set email = 'x@example.com' where id = '11111111-1111-1111-1111-111111111111' $$,
  '42501', null, 'user A cannot change their profile email');
select throws_ok(
  $$ insert into public.profiles (id, email) values ('55555555-5555-5555-5555-555555555555', 'x@example.com') $$,
  '42501', null, 'user A cannot create a profile');
select throws_ok(
  $$ delete from public.profiles where id = '11111111-1111-1111-1111-111111111111' $$,
  '42501', null, 'user A cannot delete a profile');

update public.profiles set full_name = 'Hacked' where id = '22222222-2222-2222-2222-222222222222';
reset role;
select is(
  (select full_name from public.profiles where id = '22222222-2222-2222-2222-222222222222'),
  null, 'user A''s update of user B''s profile changes nothing');

-- Acting as the admin.
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"33333333-3333-3333-3333-333333333333","role":"authenticated"}', true);
select is((select count(*)::int from public.profiles), 4, 'an admin reads every profile');
select throws_ok(
  $$ update public.profiles set user_type = 'staff' where id = '11111111-1111-1111-1111-111111111111' $$,
  '42501', null, 'an admin cannot change user_type directly either (feature 22 adds a function)');

-- A signed-in user with no profile row is not an admin.
select set_config('request.jwt.claims', '{"sub":"99999999-9999-9999-9999-999999999999","role":"authenticated"}', true);
select is(private.is_admin(), false, 'a user without a profile is not an admin');

-- Signed out.
set local role anon;
select set_config('request.jwt.claims', '{"role":"anon"}', true);
select throws_ok('select count(*) from public.profiles', '42501', null, 'anon cannot read profiles');

select * from finish();
rollback;
