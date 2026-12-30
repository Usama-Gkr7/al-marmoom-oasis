-- Ride and henna tickets have their own cancel reasons; food keeps its own. An admin adds a new ride.
begin;
create extension if not exists pgtap with schema extensions;
select plan(8);

insert into auth.users (id, email) values
  ('11111111-1111-1111-1111-111111111111', 'sara@example.com'),
  ('22222222-2222-2222-2222-222222222222', 'aisha@example.com'),
  ('33333333-3333-3333-3333-333333333333', 'admin@example.com');
update public.profiles set user_type = 'staff' where id = '22222222-2222-2222-2222-222222222222';
update public.profiles set user_type = 'admin' where id = '33333333-3333-3333-3333-333333333333';
select private.credit_wallet('11111111-1111-1111-1111-111111111111', 'card_top_up', 50000, 0, 'pi_t', 'key-t-credit', null);

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
create temp table t on commit drop as
  select public.place_order('[{"item_id":"horse","minutes":30,"quantity":1}]'::jsonb, 'key-ticket-1') as r;
create temp table f on commit drop as
  select public.place_order('[{"item_id":"karak","quantity":1}]'::jsonb, 'key-ticket-2') as r;
grant select on t, f to authenticated;

select set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
select throws_ok($$ select public.cancel_order((select (r -> 'orders' -> 0 ->> 'id')::uuid from t), 'Dish ran out', null) $$,
  'PT400', 'VALIDATION_FAILED', 'a ride ticket cannot be cancelled for a food reason');
select throws_ok($$ select public.cancel_order((select (r -> 'orders' -> 0 ->> 'id')::uuid from f), 'Weather or safety', null) $$,
  'PT400', 'VALIDATION_FAILED', 'a food order cannot be cancelled for a ride reason');
select is((public.cancel_order((select (r -> 'orders' -> 0 ->> 'id')::uuid from t), 'Weather or safety', 'Sandstorm')
  ->> 'cancel_reason'), 'Weather or safety', 'a ride ticket is cancelled for a ride reason');
select is((public.cancel_order((select (r -> 'orders' -> 0 ->> 'id')::uuid from f), 'Dish ran out', null)
  ->> 'cancel_reason'), 'Dish ran out', 'food keeps its reasons');

-- Staff cannot add rides; an admin can, and guests then see it.
select throws_ok($$ insert into public.activities (id, name, kind, station) values ('sunset', 'Sunset ride', 'ride', 'Stables') $$,
  '42501', null, 'staff cannot add a ride');
select set_config('request.jwt.claims', '{"sub":"33333333-3333-3333-3333-333333333333","role":"authenticated"}', true);
insert into public.activities (id, name, kind, station, unit_name, unit_label)
  values ('bridal-henna', 'Bridal henna', 'henna', 'Henna corner', 'hand', 'Per hand');
insert into public.activity_options (activity_id, minutes, price_fils) values ('bridal-henna', null, 15000);
select is((select count(*)::int from public.activity_options where activity_id = 'bridal-henna'), 1, 'an admin adds a henna session');

select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select is((public.place_order('[{"item_id":"bridal-henna","quantity":2}]'::jsonb, 'key-ticket-3') -> 'orders' -> 0 ->> 'total_fils')::int,
  30000, 'a guest books it at the server price');

-- Stopped by the admin: no new tickets, whatever the app still shows.
select set_config('request.jwt.claims', '{"sub":"33333333-3333-3333-3333-333333333333","role":"authenticated"}', true);
update public.activities set active = false where id = 'bridal-henna';
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select throws_ok($$ select public.place_order('[{"item_id":"bridal-henna","quantity":1}]'::jsonb, 'key-ticket-4') $$,
  'PT404', 'NOT_FOUND', 'a stopped henna session cannot be booked');

select * from finish();
rollback;
