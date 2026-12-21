-- Wallet and points ledgers and the audit log: own rows only, admins see all, nobody edits or deletes.
begin;
create extension if not exists pgtap with schema extensions;
select plan(19);

insert into auth.users (id, email) values
  ('11111111-1111-1111-1111-111111111111', 'a@example.com'),
  ('22222222-2222-2222-2222-222222222222', 'b@example.com'),
  ('33333333-3333-3333-3333-333333333333', 'admin@example.com');
update public.profiles set user_type = 'admin' where id = '33333333-3333-3333-3333-333333333333';

-- Entries are written as the owner here; the functions in 07 are the real way in.
insert into public.wallet_entries (user_id, kind, paid_fils, idempotency_key) values
  ('11111111-1111-1111-1111-111111111111', 'card_top_up', 10000, 'test-key-a1'),
  ('22222222-2222-2222-2222-222222222222', 'card_top_up', 5000, 'test-key-b1');
insert into public.points_entries (user_id, kind, points, idempotency_key) values
  ('11111111-1111-1111-1111-111111111111', 'earned', 79, 'test-key-a2');
insert into public.audit_log (actor, action, target_user) values
  (null, 'test', '11111111-1111-1111-1111-111111111111');

select throws_ok(
  $$ update public.wallet_entries set paid_fils = 999999 where idempotency_key = 'test-key-a1' $$,
  'PT409', 'APPEND_ONLY', 'nobody can change a wallet entry, not even the owner');
select throws_ok(
  $$ delete from public.wallet_entries where idempotency_key = 'test-key-a1' $$,
  'PT409', 'APPEND_ONLY', 'nobody can delete a wallet entry');
select throws_ok(
  $$ delete from public.points_entries $$, 'PT409', 'APPEND_ONLY', 'nobody can delete points entries');
select throws_ok(
  $$ update public.audit_log set action = 'x' $$, 'PT409', 'APPEND_ONLY', 'nobody can change the audit log');
select throws_ok(
  $$ insert into public.wallet_entries (user_id, kind, paid_fils, idempotency_key)
     values ('11111111-1111-1111-1111-111111111111', 'order_payment', 500, 'test-key-a3') $$,
  '23514', null, 'a payment line must be negative');

select throws_ok($$ truncate public.wallet_entries cascade $$, 'PT409', 'APPEND_ONLY', 'nobody can empty the wallet ledger');
select throws_ok(
  $$ insert into public.wallet_entries (user_id, kind, paid_fils, bonus_fils, idempotency_key)
     values ('11111111-1111-1111-1111-111111111111', 'card_top_up', 1000, 500, 'test-key-c1') $$,
  '23514', null, 'a top-up cannot carry bonus credit');
select throws_ok(
  $$ insert into public.wallet_entries (user_id, kind, bonus_fils, idempotency_key)
     values ('11111111-1111-1111-1111-111111111111', 'bonus_credit', 500, 'test-key-c2') $$,
  '23514', null, 'bonus credit must carry an expiry date');
select throws_ok(
  $$ insert into public.wallet_entries (user_id, kind, paid_fils, bonus_fils, idempotency_key)
     values ('11111111-1111-1111-1111-111111111111', 'refund', -100, -100, 'test-key-c3') $$,
  '23514', null, 'a refund cannot touch bonus credit');
select throws_ok(
  $$ insert into public.wallet_entries (user_id, kind, paid_fils, idempotency_key)
     values ('11111111-1111-1111-1111-111111111111', 'bonus_expiry', -100, 'test-key-c4') $$,
  '23514', null, 'an expiry line removes bonus only');
select throws_ok(
  $$ insert into public.points_entries (user_id, kind, points, idempotency_key)
     values ('11111111-1111-1111-1111-111111111111', 'earned', -5, 'test-key-c5') $$,
  '23514', null, 'earned points are positive');

-- As guest A.
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select is((select count(*)::int from public.wallet_entries), 1, 'a guest sees only their own wallet entries');
select is((select count(*)::int from public.points_entries), 1, 'a guest sees their own points entries');
select is((select count(*)::int from public.audit_log), 0, 'a guest cannot read the audit log');
select throws_ok(
  $$ insert into public.wallet_entries (user_id, kind, paid_fils, idempotency_key)
     values ('11111111-1111-1111-1111-111111111111', 'card_top_up', 100000, 'test-key-a4') $$,
  '42501', null, 'a guest cannot write a wallet entry');
select throws_ok(
  $$ insert into public.points_entries (user_id, kind, points, idempotency_key)
     values ('11111111-1111-1111-1111-111111111111', 'earned', 5000, 'test-key-a5') $$,
  '42501', null, 'a guest cannot write points');

-- As the admin.
select set_config('request.jwt.claims', '{"sub":"33333333-3333-3333-3333-333333333333","role":"authenticated"}', true);
select is((select count(*)::int from public.wallet_entries), 2, 'an admin sees every wallet entry');
select is((select count(*)::int from public.audit_log), 1, 'an admin reads the audit log');

-- Signed out.
set local role anon;
select set_config('request.jwt.claims', '{"role":"anon"}', true);
select throws_ok('select count(*) from public.wallet_entries', '42501', null, 'anon cannot read wallet entries');

select * from finish();
rollback;
