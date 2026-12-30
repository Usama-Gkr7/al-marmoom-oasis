-- Live order tracking: devices that draw the card, and each order status handed out once.
begin;
create extension if not exists pgtap with schema extensions;
select plan(17);

insert into auth.users (id, email) values
  ('11111111-1111-1111-1111-111111111111', 'guest@example.com'),
  ('33333333-3333-3333-3333-333333333333', 'kitchen@example.com');
update public.profiles set user_type = 'kitchen' where id = '33333333-3333-3333-3333-333333333333';
select private.credit_wallet('11111111-1111-1111-1111-111111111111', 'card_top_up', 50000, 0, 'pi_live', 'key-live-credit', null);

-- Devices: only an Android app that asks for it gets live updates; the two-argument call still works.
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select lives_ok($$ select public.register_push_token('token-android-aaaaaaaaaaaaaaaa', 'android', true) $$,
  'the new Android app registers for live updates');
select lives_ok($$ select public.register_push_token('token-web-bbbbbbbbbbbbbbbbbbbb', 'web', true) $$,
  'a web browser can ask too');
select lives_ok($$ select public.register_push_token('token-old-cccccccccccccccccccc', 'android') $$,
  'an older app still registers with two arguments');
select is((select array_agg(token order by token) from public.push_tokens where live_updates),
  array['token-android-aaaaaaaaaaaaaaaa'], 'only the new Android app gets live updates');

-- The guest orders a burger and a horse ride.
create temp table placed on commit drop as
  select public.place_order('[{"item_id":"burger","quantity":2},{"item_id":"horse","minutes":30,"quantity":1}]'::jsonb,
    'key-live-order') as r;
grant select on placed to authenticated, service_role;

select throws_ok($$ select public.claim_live_order_push((select (r -> 'orders' -> 0 ->> 'id')::uuid from placed)) $$,
  '42501', null, 'a guest cannot claim live updates');

-- send-push claims each status once.
reset role;
set local role service_role;
select is((select public.claim_live_order_push((select (r -> 'orders' -> 0 ->> 'id')::uuid from placed)) ->> 'status'),
  'paid', 'the new food order is handed out as paid');
select is((select public.claim_live_order_push((select (r -> 'orders' -> 0 ->> 'id')::uuid from placed))),
  null, 'the same status is not handed out twice');
select is((select public.claim_live_order_push((select (r -> 'orders' -> 1 ->> 'id')::uuid from placed)) ->> 'ahead'),
  '0', 'the ride ticket says how many are ahead in line');

reset role;
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"33333333-3333-3333-3333-333333333333","role":"authenticated"}', true);
select public.set_order_status((select (r -> 'orders' -> 0 ->> 'id')::uuid from placed), 'cooking');

reset role;
set local role service_role;
create temp table cooking on commit drop as
  select public.claim_live_order_push((select (r -> 'orders' -> 0 ->> 'id')::uuid from placed)) as j;
select is((select j ->> 'status' from cooking), 'cooking', 'a new status is handed out again');
select is((select j ->> 'items' from cooking), 'Al Marmoom Lamb Burger ×2', 'it names what was ordered');
select is((select j ->> 'number' from cooking), (select r -> 'orders' -> 0 ->> 'number' from placed), 'and its number');
select is((select (j ->> 'prep_minutes')::int from cooking), 15, 'and the usual preparation time');
select is((select j ->> 'photo' from cooking), 'burger', 'and the photo of the first dish, for the card');
select is((select j ->> 'user_id' from cooking), '11111111-1111-1111-1111-111111111111', 'and whose phones to send it to');
select is((select public.claim_live_order_push('00000000-0000-0000-0000-000000000000')), null, 'an unknown order sends nothing');

-- With order alerts off, nothing is handed out (and the step is still marked as done).
reset role;
update public.profiles set notify_orders = false where id = '11111111-1111-1111-1111-111111111111';
update public.orders set status = 'ready' where id = (select (r -> 'orders' -> 0 ->> 'id')::uuid from placed);
set local role service_role;
select is((select public.claim_live_order_push((select (r -> 'orders' -> 0 ->> 'id')::uuid from placed))),
  null, 'with order alerts off no live update is sent');
reset role;
select is((select live_pushed_status::text from public.orders where id = (select (r -> 'orders' -> 0 ->> 'id')::uuid from placed)),
  'ready', 'the step is marked as handled, so switching alerts on later does not resend it');

select * from finish();
rollback;
