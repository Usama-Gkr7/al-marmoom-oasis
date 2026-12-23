-- Cancelling an order before it is ready: refund, points back, guest told, drawer total.
begin;
create extension if not exists pgtap with schema extensions;
select plan(26);

insert into auth.users (id, email) values
  ('11111111-1111-1111-1111-111111111111', 'sara@example.com'),
  ('22222222-2222-2222-2222-222222222222', 'aisha@example.com'),
  ('44444444-4444-4444-4444-444444444444', 'chef@example.com'),
  ('55555555-5555-5555-5555-555555555555', 'omar@example.com');
update public.profiles set full_name = 'Sara' where id = '11111111-1111-1111-1111-111111111111';
update public.profiles set user_type = 'staff' where id = '22222222-2222-2222-2222-222222222222';
update public.profiles set user_type = 'kitchen' where id = '44444444-4444-4444-4444-444444444444';
select private.credit_wallet('11111111-1111-1111-1111-111111111111', 'card_top_up', 10000, 0, 'pi_c', 'key-c-credit', null);
-- Omar has own money and bonus, so a refund has to split them back.
select private.credit_wallet('55555555-5555-5555-5555-555555555555', 'card_top_up', 5000, 0, 'pi_o', 'key-o-credit', null);
select private.credit_wallet('55555555-5555-5555-5555-555555555555', 'bonus_credit', 0, 3000, 'Welcome', 'key-o-bonus', null);

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
create temp table o on commit drop as
  select public.place_order('[{"item_id":"burger","quantity":1}]'::jsonb, 'key-cancel-1') as r;
create temp table o2 on commit drop as
  select public.place_order('[{"item_id":"karak","quantity":1}]'::jsonb, 'key-cancel-2') as r;
select throws_ok($$ select public.cancel_order((select (r -> 'orders' -> 0 ->> 'id')::uuid from o), 'Dish ran out', null) $$,
  'PT403', 'FORBIDDEN', 'a guest cannot cancel');

select set_config('request.jwt.claims', '{"sub":"55555555-5555-5555-5555-555555555555","role":"authenticated"}', true);
create temp table o3 on commit drop as
  select public.place_order('[{"item_id":"burger","quantity":1}]'::jsonb, 'key-cancel-3') as r;

select set_config('request.jwt.claims', '{"sub":"44444444-4444-4444-4444-444444444444","role":"authenticated"}', true);
select throws_ok($$ select public.cancel_order((select (r -> 'orders' -> 0 ->> 'id')::uuid from o), 'Bored', null) $$,
  'PT400', 'VALIDATION_FAILED', 'a reason from the list is needed');
select is((public.cancel_order((select (r -> 'orders' -> 0 ->> 'id')::uuid from o), 'Dish ran out', 'Lamb finished')
  ->> 'status'), 'cancelled', 'the kitchen cancels an order that is not ready');
select is((public.cancel_order((select (r -> 'orders' -> 0 ->> 'id')::uuid from o), 'Dish ran out', null)
  ->> 'cancel_note'), 'Lamb finished', 'a second tap changes nothing');
select throws_ok($$ select public.set_order_status((select (r -> 'orders' -> 0 ->> 'id')::uuid from o), 'cooking') $$,
  'PT409', 'INVALID_STATUS', 'a cancelled order does not move on');
select throws_ok($$ select public.set_order_status((select (r -> 'orders' -> 0 ->> 'id')::uuid from o2), 'cancelled') $$,
  'PT409', 'INVALID_STATUS', 'cancelling only goes through cancel_order');
select is((public.set_order_status((select (r -> 'orders' -> 0 ->> 'id')::uuid from o2), 'ready') ->> 'status'), 'ready',
  'another order moves to ready');
select throws_ok($$ select public.cancel_order((select (r -> 'orders' -> 0 ->> 'id')::uuid from o2), 'Kitchen problem', null) $$,
  'PT409', 'INVALID_STATUS', 'a ready order cannot be cancelled');
select is((public.cancel_order((select (r -> 'orders' -> 0 ->> 'id')::uuid from o3), 'Kitchen problem', null) ->> 'status'),
  'cancelled', 'Omar''s order is cancelled too');

-- Counter staff cancel a walk-in cash order; it leaves the drawer total.
select set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
select public.start_shift('cafe', 10000);
create temp table c on commit drop as
  select public.staff_cash_order('Walk-in', '[{"item_id":"karak","quantity":2}]'::jsonb, 'key-cancel-cash') as r;
select ok((public.current_shift() ->> 'expected_fils')::bigint > 10000, 'a cash order adds to the drawer');
select is((public.cancel_order((select (r -> 'orders' -> 0 ->> 'id')::uuid from c), 'Guest changed their mind', null)
  ->> 'status'), 'cancelled', 'counter staff cancel a walk-in order');
select is((public.current_shift() ->> 'expected_fils')::bigint, 10000::bigint, 'and the drawer total drops back');
select is((public.current_shift() ->> 'order_count')::int, 0, 'a cancelled order is not counted for the shift');

-- Cancelling from Cooking works too.
create temp table o4 on commit drop as select 1;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
create temp table o5 on commit drop as
  select public.place_order('[{"item_id":"karak","quantity":1}]'::jsonb, 'key-cancel-5') as r;
select set_config('request.jwt.claims', '{"sub":"44444444-4444-4444-4444-444444444444","role":"authenticated"}', true);
select public.set_order_status((select (r -> 'orders' -> 0 ->> 'id')::uuid from o5), 'cooking');
select set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
select throws_ok($$ select public.cancel_order((select (r -> 'orders' -> 0 ->> 'id')::uuid from o5), 'Kitchen problem', null) $$,
  'PT409', 'INVALID_STATUS', 'counter staff cannot cancel once the kitchen is cooking');
select set_config('request.jwt.claims', '{"sub":"44444444-4444-4444-4444-444444444444","role":"authenticated"}', true);
select is((public.cancel_order((select (r -> 'orders' -> 0 ->> 'id')::uuid from o5), 'Kitchen problem', null)
  ->> 'status'), 'cancelled', 'an order being cooked can be cancelled');

-- After the shift ends, its cash orders can no longer be cancelled from the drawer.
select set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
create temp table c2 on commit drop as
  select public.staff_cash_order('Walk-in 2', '[{"item_id":"karak","quantity":1}]'::jsonb, 'key-cancel-cash-2') as r;
select public.end_shift('{"10000":1}'::jsonb);
select throws_ok($$ select public.cancel_order((select (r -> 'orders' -> 0 ->> 'id')::uuid from c2), 'Kitchen problem', null) $$,
  'PT409', 'SHIFT_CLOSED', 'a cash order from a closed shift is cancelled by an admin');

reset role;
select is((select paid + bonus from private.wallet_total('11111111-1111-1111-1111-111111111111')),
  10000::bigint - (select (r -> 'orders' -> 0 ->> 'total_fils')::bigint from o2), 'Sara''s cancelled order is refunded');
select is((select points from public.wallet_balances where user_id = '11111111-1111-1111-1111-111111111111'),
  (select (r -> 'orders' -> 0 ->> 'points')::bigint from o2), 'its points are taken back');
select is((select count(*)::int from public.wallet_entries where kind = 'order_refund'
  and user_id = '11111111-1111-1111-1111-111111111111'), 2, 'one refund line per cancelled order, even after two taps');
select is((select paid + bonus from private.wallet_total('55555555-5555-5555-5555-555555555555')), 8000::bigint,
  'Omar gets everything back');
select is((select bonus from private.wallet_total('55555555-5555-5555-5555-555555555555')), 3000::bigint,
  'his bonus comes back as bonus');
select ok(exists (select 1 from public.notifications where user_id = '11111111-1111-1111-1111-111111111111'
  and title like 'Order % cancelled' and body like 'AED 79 is back in your wallet.%'), 'the guest is told');
select is((select count(*)::int from public.audit_log where action = 'order.cancel'), 4, 'every cancel is logged');

-- Expired bonus never comes back with a new credit (Lina's 3000 bonus expired unspent).
insert into auth.users (id, email) values ('66666666-6666-6666-6666-666666666666', 'lina@example.com');
insert into public.wallet_entries (user_id, kind, bonus_fils, bonus_expires_at, reference, idempotency_key)
values ('66666666-6666-6666-6666-666666666666', 'bonus_credit', 3000, now() - interval '1 day', 'Old promo', 'key-l-old');
select is((select bonus from private.wallet_total('66666666-6666-6666-6666-666666666666')), 0::bigint,
  'expired bonus cannot be spent');
select private.credit_wallet('66666666-6666-6666-6666-666666666666', 'bonus_credit', 0, 500, 'Promo', 'key-l-new', null);
select is((select bonus from private.wallet_total('66666666-6666-6666-6666-666666666666')), 500::bigint,
  'only the new bonus can be spent');
select is((select -sum(bonus_fils) from public.wallet_entries where kind = 'bonus_expiry'
  and user_id = '66666666-6666-6666-6666-666666666666'), 3000::numeric, 'the expired bonus is written off in the ledger');

select * from finish();
rollback;
