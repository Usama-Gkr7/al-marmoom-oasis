-- Admin refunds of paid money only.
begin;
create extension if not exists pgtap with schema extensions;
select plan(12);

insert into auth.users (id, email) values
  ('11111111-1111-1111-1111-111111111111', 'guest@example.com'),
  ('22222222-2222-2222-2222-222222222222', 'staff@example.com'),
  ('33333333-3333-3333-3333-333333333333', 'admin@example.com'),
  ('44444444-4444-4444-4444-444444444444', 'bonusonly@example.com');
update public.profiles set user_type = 'staff' where id = '22222222-2222-2222-2222-222222222222';
update public.profiles set user_type = 'admin' where id = '33333333-3333-3333-3333-333333333333';
select private.credit_wallet('11111111-1111-1111-1111-111111111111', 'card_top_up', 3000, 0, 'pi_1', 'key-r-credit', null);
select private.credit_wallet('11111111-1111-1111-1111-111111111111', 'bonus_credit', 0, 2000, 'bonus', 'key-r-bonus', null);
select private.credit_wallet('44444444-4444-4444-4444-444444444444', 'bonus_credit', 0, 2000, 'bonus', 'key-r-bonus2', null);

set local role authenticated;

-- A guest and a staff member cannot refund.
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select throws_ok(
  $$ select public.refund_wallet('11111111-1111-1111-1111-111111111111', 1000, 'please', 'key-r-guest') $$,
  'PT403', 'FORBIDDEN', 'a guest cannot refund');
select set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
select throws_ok(
  $$ select public.refund_wallet('11111111-1111-1111-1111-111111111111', 1000, 'please', 'key-r-staff') $$,
  'PT403', 'FORBIDDEN', 'a staff member cannot refund');

-- The admin.
select set_config('request.jwt.claims', '{"sub":"33333333-3333-3333-3333-333333333333","role":"authenticated"}', true);
select is((public.refund_wallet('11111111-1111-1111-1111-111111111111', 1000, 'Left early', 'key-refund-1') ->> 'balance_fils')::bigint,
  4000::bigint, 'an admin refunds AED 10 of paid money');
select is((public.refund_wallet('11111111-1111-1111-1111-111111111111', 1000, 'Left early', 'key-refund-1') ->> 'balance_fils')::bigint,
  4000::bigint, 'the same refund sent twice refunds once');
select throws_ok(
  $$ select public.refund_wallet('11111111-1111-1111-1111-111111111111', 2500, 'Too much', 'key-refund-2') $$,
  'PT409', 'INSUFFICIENT_BALANCE', 'a refund larger than the paid money is refused, even if bonus would cover it');
select throws_ok(
  $$ select public.refund_wallet('11111111-1111-1111-1111-111111111111', 2000, 'Changed amount', 'key-refund-1') $$,
  'PT409', 'IDEMPOTENCY_CONFLICT', 'the same refund key with a different amount is refused');
select throws_ok(
  $$ select public.refund_wallet('44444444-4444-4444-4444-444444444444', 100, 'Bonus only', 'key-refund-5') $$,
  'PT409', 'INSUFFICIENT_BALANCE', 'a wallet with only bonus credit has nothing to refund');
select throws_ok(
  $$ select public.refund_wallet('11111111-1111-1111-1111-111111111111', 500, '   ', 'key-refund-3') $$,
  'PT400', 'VALIDATION_FAILED', 'a refund needs a reason');
select throws_ok(
  $$ select public.refund_wallet('11111111-1111-1111-1111-111111111111', 500, 'Short key', 'k1') $$,
  'PT400', 'VALIDATION_FAILED', 'a too-short idempotency key is refused cleanly');
select throws_ok(
  $$ select public.refund_wallet('99999999-9999-9999-9999-999999999999', 500, 'Nobody', 'key-refund-4') $$,
  'PT404', 'NOT_FOUND', 'a refund for an unknown guest is refused');

reset role;
select results_eq(
  $$ select kind::text, paid_fils, bonus_fils, reference, created_by from public.wallet_entries where idempotency_key = 'key-refund-1' $$,
  $$ values ('refund', -1000::bigint, 0::bigint, 'Left early', '33333333-3333-3333-3333-333333333333'::uuid) $$,
  'the refund line records the reason and the admin');
select ok(exists (select 1 from public.audit_log where action = 'wallet.refund'
  and actor = '33333333-3333-3333-3333-333333333333' and target_user = '11111111-1111-1111-1111-111111111111'),
  'the refund is in the audit log');

select * from finish();
rollback;
