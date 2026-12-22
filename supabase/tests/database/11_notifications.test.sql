-- Notifications, push tokens and order status changes.
begin;
create extension if not exists pgtap with schema extensions;
select plan(27);

insert into auth.users (id, email) values
  ('11111111-1111-1111-1111-111111111111', 'guest@example.com'),
  ('22222222-2222-2222-2222-222222222222', 'other@example.com'),
  ('33333333-3333-3333-3333-333333333333', 'kitchen@example.com');
update public.profiles set user_type = 'kitchen' where id = '33333333-3333-3333-3333-333333333333';
select private.credit_wallet('11111111-1111-1111-1111-111111111111', 'card_top_up', 50000, 0, 'pi_1', 'key-n-credit', null);

-- The guest orders a burger and a 30-minute horse ride.
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
create temp table placed on commit drop as
  select public.place_order('[{"item_id":"burger","quantity":1},{"item_id":"horse","minutes":30,"quantity":1}]'::jsonb,
    'key-n-order') as r;
grant select on placed to authenticated;
select is((select count(*)::int from public.notifications), 1, 'the guest already has one notification: money added by card');
select is((select push from public.notifications), false, 'money the guest added themselves is not pushed');

-- Guests cannot move orders.
select throws_ok($$ select public.set_order_status((select (r -> 'orders' -> 0 ->> 'id')::uuid from placed), 'ready') $$,
  'PT403', 'FORBIDDEN', 'a guest cannot change an order''s status');

-- The kitchen moves the food order along.
select set_config('request.jwt.claims', '{"sub":"33333333-3333-3333-3333-333333333333","role":"authenticated"}', true);
select is((select public.set_order_status((select (r -> 'orders' -> 0 ->> 'id')::uuid from placed), 'cooking') ->> 'status'),
  'cooking', 'the kitchen starts cooking');
select is((select public.set_order_status((select (r -> 'orders' -> 0 ->> 'id')::uuid from placed), 'ready') ->> 'status'),
  'ready', 'the kitchen marks the food ready');
select throws_ok($$ select public.set_order_status((select (r -> 'orders' -> 0 ->> 'id')::uuid from placed), 'cooking') $$,
  'PT409', 'INVALID_STATUS', 'an order cannot go back a step');
select throws_ok($$ select public.set_order_status('00000000-0000-0000-0000-000000000000', 'ready') $$,
  'PT404', 'NOT_FOUND', 'an unknown order is reported');
select throws_ok($$ select public.set_order_status((select (r -> 'orders' -> 1 ->> 'id')::uuid from placed), 'cooking') $$,
  'PT409', 'INVALID_STATUS', 'a ride ticket is never "cooking"');
select is((select public.set_order_status((select (r -> 'orders' -> 1 ->> 'id')::uuid from placed), 'ready') ->> 'status'),
  'ready', 'staff can mark a ride ticket ready straight away');

-- What the guest now sees.
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select is((select count(*)::int from public.notifications), 4, 'preparing, food ready and ride ready were added');
select is((select title from public.notifications where data ->> 'status' = 'ready' and kind = 'order'),
  'Your order ' || (select r -> 'orders' -> 0 ->> 'number' from placed) || ' is ready', 'the food-ready title names the order');
select ok((select push from public.notifications where data ->> 'status' = 'ready' and kind = 'order'), 'food ready is pushed');
select ok((select not push from public.notifications where data ->> 'status' = 'cooking'), 'preparing is shown in the app only');
select is((select body from public.notifications where kind = 'ticket'), 'Please go to Stables.', 'the ride alert says where to go');

-- Reading and changing.
select lives_ok($$ update public.notifications set read_at = now() $$, 'a guest marks their notifications read');
select is((select count(*)::int from public.notifications where read_at is null), 0, 'all are now read');
select throws_ok($$ update public.notifications set title = 'Free money' $$, '42501', null, 'a guest cannot rewrite a notification');
select throws_ok($$ insert into public.notifications (user_id, kind, title, body) values (auth.uid(), 'order', 'x', 'y') $$,
  '42501', null, 'a guest cannot create notifications');

-- Switches: with ride alerts off, the next ride ticket is not pushed.
select lives_ok($$ update public.profiles set notify_rides = false where id = auth.uid() $$, 'a guest switches ride alerts off');
select public.place_order('[{"item_id":"horse","minutes":30,"quantity":1}]'::jsonb, 'key-n-order2');
select set_config('request.jwt.claims', '{"sub":"33333333-3333-3333-3333-333333333333","role":"authenticated"}', true);
select public.set_order_status((select id from public.orders where idempotency_key = 'key-n-order2'), 'ready');
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select ok((select not push from public.notifications n join public.orders o on o.id = (n.data ->> 'order_id')::uuid
  where o.idempotency_key = 'key-n-order2'), 'with ride alerts off the ticket shows in the app but is not pushed');

-- Push tokens.
select lives_ok($$ select public.register_push_token('token-aaaaaaaaaaaaaaaaaaaaaaaaa', 'web') $$, 'a guest registers this device');
select set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
select is((select count(*)::int from public.push_tokens), 0, 'another guest cannot see that device');
select is((select count(*)::int from public.notifications), 0, 'another guest cannot see those notifications');
select lives_ok($$ select public.register_push_token('token-aaaaaaaaaaaaaaaaaaaaaaaaa', 'web') $$,
  'when someone else signs in on the same device, the device moves to them');
reset role;
select private.credit_wallet('11111111-1111-1111-1111-111111111111', 'cash_top_up', 20000, 0, 'Counter', 'key-n-cash', '33333333-3333-3333-3333-333333333333');
select is((select title || ' / ' || push from public.notifications where data ->> 'kind' = 'cash_top_up'),
  'AED 200 added to your wallet / true', 'cash added at the counter is pushed, in whole dirhams');
select private.credit_wallet('11111111-1111-1111-1111-111111111111', 'bonus_credit', 0, 50, 'Promo', 'key-n-bonus', null);
select is((select title from public.notifications where data ->> 'kind' = 'bonus_credit'), 'AED 0.50 bonus added',
  'amounts under AED 1 read correctly');
select is((select user_id::text from public.push_tokens where token = 'token-aaaaaaaaaaaaaaaaaaaaaaaaa'),
  '22222222-2222-2222-2222-222222222222', 'a device belongs to one guest at a time');

select * from finish();
rollback;
