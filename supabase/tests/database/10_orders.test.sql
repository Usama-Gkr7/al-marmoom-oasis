-- Placing orders: the server prices every line, takes the money and records the orders in one step.
begin;
create extension if not exists pgtap with schema extensions;
select plan(22);

insert into auth.users (id, email) values
  ('11111111-1111-1111-1111-111111111111', 'guest@example.com'),
  ('22222222-2222-2222-2222-222222222222', 'other@example.com'),
  ('33333333-3333-3333-3333-333333333333', 'kitchen@example.com');
update public.profiles set user_type = 'kitchen' where id = '33333333-3333-3333-3333-333333333333';
select private.credit_wallet('11111111-1111-1111-1111-111111111111', 'card_top_up', 50000, 0, 'pi_1', 'key-o-credit', null);
select private.credit_wallet('22222222-2222-2222-2222-222222222222', 'card_top_up', 1000, 0, 'pi_2', 'key-o-credit2', null);
update public.menu_items set sold_out = true where id = 'pizza';

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);

-- 2 burgers (79) + karak (12) as one food order, a 30-minute horse ride (110) and henna (50) as tickets.
create temp table placed on commit drop as
  select public.place_order(
    '[{"item_id":"burger","quantity":2},{"item_id":"karak","quantity":1},
      {"item_id":"horse","minutes":30,"quantity":1},{"item_id":"henna","quantity":1}]'::jsonb,
    'key-order-1') as r;

select is(jsonb_array_length((select r -> 'orders' from placed)), 3, 'food becomes one order, each activity its own ticket');
select is((select (r ->> 'balance_fils')::bigint from placed), 50000::bigint - 33000, 'the wallet pays AED 330 in total');
select is((select (r -> 'orders' -> 0 ->> 'total_fils')::int from placed), 17000, 'the food order is priced from the menu (2 x 79 + 12)');
select ok((select r -> 'orders' -> 0 ->> 'number' like 'A%' from placed), 'food order numbers start with A');
select ok((select r -> 'orders' -> 1 ->> 'number' like 'R%' from placed), 'activity ticket numbers start with R');
select is((select r -> 'orders' -> 1 ->> 'station' from placed), 'Stables', 'a ride ticket says where to go');
select is((select sum((o ->> 'points')::int) from placed, jsonb_array_elements(r -> 'orders') o)::int, 330,
  'points across the orders add up to 1 per AED paid');
select is((select count(*)::int from public.order_items), 4, 'every line is stored with its server price');

-- Sending the same request again changes nothing and returns the same orders.
select is((select public.place_order(
    '[{"item_id":"burger","quantity":2},{"item_id":"karak","quantity":1},
      {"item_id":"horse","minutes":30,"quantity":1},{"item_id":"henna","quantity":1}]'::jsonb,
    'key-order-1') -> 'orders' -> 0 ->> 'id'),
  (select r -> 'orders' -> 0 ->> 'id' from placed), 'a repeated request returns the orders it already made');
select is((select count(*)::int from public.orders), 3, 'a repeated request places nothing new');
select is((select balance_fils from public.wallet_balances), 17000::bigint, 'a repeated request takes no more money');

select throws_ok($$ select public.place_order('[{"item_id":"burger","quantity":1}]'::jsonb, 'key-order-1') $$,
  'PT409', 'IDEMPOTENCY_CONFLICT', 'the same key with different lines is refused');
select throws_ok($$ select public.place_order('[{"item_id":"pizza","quantity":1}]'::jsonb, 'key-order-2') $$,
  'PT409', 'SOLD_OUT', 'a sold-out item cannot be ordered');
select throws_ok($$ select public.place_order('[{"item_id":"caviar","quantity":1}]'::jsonb, 'key-order-3') $$,
  'PT404', 'NOT_FOUND', 'an item that is not on the menu cannot be ordered');
select throws_ok($$ select public.place_order('[{"item_id":"horse","minutes":20,"quantity":1}]'::jsonb, 'key-order-4') $$,
  'PT404', 'NOT_FOUND', 'a ride length that does not exist cannot be ordered');
select throws_ok($$ select public.place_order('[{"item_id":"burger","quantity":0}]'::jsonb, 'key-order-5') $$,
  'PT400', 'VALIDATION_FAILED', 'a quantity of 0 is refused');
select throws_ok($$ select public.place_order('[]'::jsonb, 'key-order-6') $$,
  'PT400', 'VALIDATION_FAILED', 'an empty order is refused');
select throws_ok($$ select public.place_order('[{"item_id":"horse","minutes":45,"quantity":2}]'::jsonb, 'key-order-7') $$,
  'PT409', 'INSUFFICIENT_BALANCE', 'an order the wallet cannot cover is refused and nothing is placed');
select throws_ok($$ select private.place_order('22222222-2222-2222-2222-222222222222', '[{"item_id":"karak","quantity":1}]'::jsonb, 'key-order-8') $$,
  'PT403', 'FORBIDDEN', 'the inner function cannot be called with another guest''s id');

-- Another guest sees none of these orders; the kitchen sees all of them.
select set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
select is((select count(*)::int from public.orders), 0, 'a guest cannot see another guest''s orders');
select set_config('request.jwt.claims', '{"sub":"33333333-3333-3333-3333-333333333333","role":"authenticated"}', true);
select is((select count(*)::int from public.orders), 3, 'the kitchen sees every order');
select throws_ok($$ insert into public.orders (user_id, number, type, total_fils) values (auth.uid(), 'A1', 'food', 0) $$,
  '42501', null, 'nobody writes orders directly from the app');

select * from finish();
rollback;
