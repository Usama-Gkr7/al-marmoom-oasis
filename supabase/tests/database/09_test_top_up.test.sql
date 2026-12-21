-- Test top-ups: money added without a card while Stripe is not connected, behind a switch.
begin;
create extension if not exists pgtap with schema extensions;
select plan(12);

insert into auth.users (id, email) values
  ('11111111-1111-1111-1111-111111111111', 'guest@example.com'),
  ('22222222-2222-2222-2222-222222222222', 'other@example.com');
update public.settings set value = '1' where key = 'test_top_ups_enabled';

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);

select is((public.test_top_up(10000, 'key-test-100') ->> 'balance_fils')::bigint, 10000::bigint,
  'a guest adds AED 100 without a card');
select is((public.test_top_up(10000, 'key-test-100') ->> 'balance_fils')::bigint, 10000::bigint,
  'the same request sent twice adds the money once');
select is((select kind::text || ':' || paid_fils from public.wallet_entries where idempotency_key = 'key-test-100'),
  'test_top_up:10000', 'the line is marked as a test top-up, not a card top-up');
select throws_ok($$ select public.test_top_up(4900, 'key-test-49') $$,
  'PT400', 'VALIDATION_FAILED', 'less than AED 50 is refused');
select throws_ok($$ select public.test_top_up(5050, 'key-test-5050') $$,
  'PT400', 'VALIDATION_FAILED', 'part dirhams are refused');
select throws_ok($$ select public.test_top_up(500100, 'key-test-big') $$,
  'PT400', 'VALIDATION_FAILED', 'more than AED 5,000 in one go is refused');
select throws_ok($$ select public.test_top_up(495000, 'key-test-cap') $$,
  'PT409', 'WALLET_LIMIT_EXCEEDED', 'a top-up past the AED 5,000 wallet cap is refused');
select throws_ok($$ select private.credit_wallet('11111111-1111-1111-1111-111111111111', 'card_top_up', 5000, 0, 'x', 'key-test-direct', null) $$,
  '42501', null, 'a guest still cannot credit a wallet directly');
select throws_ok($$ select private.test_top_up('22222222-2222-2222-2222-222222222222', 10000, 'key-test-other') $$,
  'PT403', 'FORBIDDEN', 'the inner function cannot top up another guest''s wallet');
select is((select count(*)::int from public.wallet_entries where user_id = '22222222-2222-2222-2222-222222222222'), 0,
  'the top-up only ever reaches the signed-in guest''s own wallet');

reset role;
update public.settings set value = '0' where key = 'test_top_ups_enabled';
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select throws_ok($$ select public.test_top_up(10000, 'key-test-off') $$,
  'PT409', 'TEST_TOP_UPS_OFF', 'when the switch is off, test top-ups are refused');

reset role;
select throws_ok($$ update public.settings set value = '2' where key = 'test_top_ups_enabled' $$,
  '23514', null, 'the switch only takes 0 or 1');

select * from finish();
rollback;
