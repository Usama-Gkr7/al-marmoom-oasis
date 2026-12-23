-- Kitchen board: stock switch, status moves and the counter flag.
begin;
create extension if not exists pgtap with schema extensions;
select plan(8);

insert into auth.users (id, email) values
  ('11111111-1111-1111-1111-111111111111', 'sara@example.com'),
  ('44444444-4444-4444-4444-444444444444', 'chef@example.com');
update public.profiles set user_type = 'kitchen' where id = '44444444-4444-4444-4444-444444444444';
select private.credit_wallet('11111111-1111-1111-1111-111111111111', 'card_top_up', 10000, 0, 'pi_k', 'key-k-credit', null);

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select throws_ok($$ select public.set_sold_out('burger', true) $$, 'PT403', 'FORBIDDEN', 'a guest cannot change stock');
create temp table o on commit drop as
  select public.place_order('[{"item_id":"burger","quantity":1}]'::jsonb, 'key-kitchen-1') as r;
select is((select r -> 'orders' -> 0 ->> 'at_counter' from o), 'false', 'an order from the guest app is not a counter order');

select set_config('request.jwt.claims', '{"sub":"44444444-4444-4444-4444-444444444444","role":"authenticated"}', true);
select is(public.set_sold_out('burger', true) ->> 'sold_out', 'true', 'the kitchen marks a dish sold out');
select is((select sold_out from public.menu_items where id = 'burger'), true, 'the menu shows it sold out');
select throws_ok($$ select public.set_sold_out('no-such-dish', true) $$, 'PT404', 'NOT_FOUND', 'an unknown dish is refused');
select is(public.set_sold_out('burger', false) ->> 'sold_out', 'false', 'and back on');
select is((public.set_order_status((select (r -> 'orders' -> 0 ->> 'id')::uuid from o), 'cooking') ->> 'status'), 'cooking',
  'the kitchen starts cooking');
select is((public.set_order_status((select (r -> 'orders' -> 0 ->> 'id')::uuid from o), 'ready') ->> 'status'), 'ready',
  'and marks it ready');

select * from finish();
rollback;
