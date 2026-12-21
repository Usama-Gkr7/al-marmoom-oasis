-- Credit and debit (bonus first, points on own money): balances, expiry, limits, idempotency and access.
begin;
create extension if not exists pgtap with schema extensions;
select plan(34);

insert into auth.users (id, email) values
  ('11111111-1111-1111-1111-111111111111', 'a@example.com'),
  ('22222222-2222-2222-2222-222222222222', 'b@example.com'),
  ('55555555-5555-5555-5555-555555555555', 'staff@example.com');
update public.profiles set user_type = 'staff' where id = '55555555-5555-5555-5555-555555555555';

-- Balance view and the cap setting.
select is((select value from public.settings where key = 'wallet_max_balance_fils'), '500000'::jsonb, 'wallet cap is AED 5,000');
select is((select balance_fils from public.wallet_balances where user_id = '11111111-1111-1111-1111-111111111111'), 0::bigint,
  'a new wallet is empty');

-- Credit: AED 50 own money by card, AED 20 bonus.
select is((private.credit_wallet('11111111-1111-1111-1111-111111111111', 'card_top_up', 5000, 0, 'pi_test_1', 'key-credit-1', null) ->> 'balance_fils')::bigint,
  5000::bigint, 'a card top-up of AED 50 gives a balance of AED 50');
select is((private.credit_wallet('11111111-1111-1111-1111-111111111111', 'bonus_credit', 0, 2000, 'welcome', 'key-bonus-1', null) ->> 'balance_fils')::bigint,
  7000::bigint, 'AED 20 bonus brings it to AED 70');
select ok((select bonus_expires_at::date - created_at::date from public.wallet_entries where idempotency_key = 'key-bonus-1') = 30,
  'bonus credit expires after 30 days');
select throws_ok(
  $$ select private.credit_wallet('11111111-1111-1111-1111-111111111111', 'card_top_up', 1000, 500, 'x', 'key-mixed-1', null) $$,
  'PT400', 'VALIDATION_FAILED', 'a top-up cannot add bonus credit');
select throws_ok(
  $$ select private.credit_wallet('11111111-1111-1111-1111-111111111111', null, 1000, 0, 'x', 'key-null-kind', null) $$,
  'PT400', 'VALIDATION_FAILED', 'a missing type is refused cleanly');
select throws_ok(
  $$ select private.credit_wallet('11111111-1111-1111-1111-111111111111', 'order_payment', 100, 0, 'x', 'key-bad-kind', null) $$,
  'PT400', 'VALIDATION_FAILED', 'credit refuses a payment type');
select throws_ok(
  $$ select private.credit_wallet('99999999-9999-9999-9999-999999999999', 'card_top_up', 100, 0, 'x', 'key-nobody-1', null) $$,
  'PT404', 'NOT_FOUND', 'a credit for an unknown guest is refused');

-- Repeating a credit with the same key writes nothing new.
select is((private.credit_wallet('11111111-1111-1111-1111-111111111111', 'card_top_up', 5000, 0, 'pi_test_1', 'key-credit-1', null) ->> 'balance_fils')::bigint,
  7000::bigint, 'the same top-up sent twice credits once');
select is((select count(*)::int from public.wallet_entries where user_id = '11111111-1111-1111-1111-111111111111'), 2, 'still two lines');
select throws_ok(
  $$ select private.credit_wallet('11111111-1111-1111-1111-111111111111', 'card_top_up', 9000, 0, 'pi_test_1', 'key-credit-1', null) $$,
  'PT409', 'IDEMPOTENCY_CONFLICT', 'the same key with a different amount is refused');
select throws_ok(
  $$ select private.credit_wallet('11111111-1111-1111-1111-111111111111', 'cash_top_up', 5000, 0, 'cash', 'key-credit-1', null) $$,
  'PT409', 'IDEMPOTENCY_CONFLICT', 'the same key for a different type is refused');

-- Pay AED 30: AED 20 bonus first, then AED 10 own money, and 10 points for the AED 10.
select is(private.debit_wallet('11111111-1111-1111-1111-111111111111', 3000, 'order A1', 'key-debit-1', null) - 'entry_id',
  '{"paid_fils": -1000, "bonus_fils": -2000, "balance_fils": 4000, "points": 10}'::jsonb,
  'a payment uses bonus credit first, then own money, and earns points on the own money only');
select results_eq(
  $$ select paid_fils, bonus_fils, balance_fils, points from public.wallet_balances where user_id = '11111111-1111-1111-1111-111111111111' $$,
  $$ values (4000::bigint, 0::bigint, 4000::bigint, 10::bigint) $$, 'the balance view adds up the ledgers');
select is(private.debit_wallet('11111111-1111-1111-1111-111111111111', 3000, 'order A1', 'key-debit-1', null) - 'entry_id',
  '{"paid_fils": -1000, "bonus_fils": -2000, "balance_fils": 4000, "points": 10}'::jsonb,
  'the same payment sent twice charges once and awards points once');
select is((select count(*)::int from public.points_entries where user_id = '11111111-1111-1111-1111-111111111111'), 1, 'one points line');
select throws_ok(
  $$ select private.debit_wallet('11111111-1111-1111-1111-111111111111', 2000, 'order A1', 'key-debit-1', null) $$,
  'PT409', 'IDEMPOTENCY_CONFLICT', 'the same payment key with a different amount is refused');

-- Partly used bonus, whole AED rounding: AED 15 bonus, then pay AED 25.50 -> 1500 bonus + 1050 own money, 10 points.
select private.credit_wallet('11111111-1111-1111-1111-111111111111', 'bonus_credit', 0, 1500, 'b2', 'key-bonus-2', null);
select is(private.debit_wallet('11111111-1111-1111-1111-111111111111', 2550, 'order A2', 'key-debit-2', null) - 'entry_id',
  '{"paid_fils": -1050, "bonus_fils": -1500, "balance_fils": 2950, "points": 10}'::jsonb,
  'AED 10.50 of own money earns 10 points (whole AED only)');

-- A payment covered entirely by bonus earns no points.
select private.credit_wallet('11111111-1111-1111-1111-111111111111', 'bonus_credit', 0, 1000, 'b3', 'key-bonus-3', null);
select is((private.debit_wallet('11111111-1111-1111-1111-111111111111', 800, 'order A3', 'key-debit-3', null) ->> 'points')::int, 0,
  'a payment made only with bonus credit earns 0 points');

-- Expired bonus cannot be spent: move every bonus credit 31 days back (only possible as superuser
-- with the append-only trigger off, which the API roles can never do).
alter table public.wallet_entries disable trigger wallet_entries_append_only;
update public.wallet_entries set created_at = created_at - interval '31 days', bonus_expires_at = bonus_expires_at - interval '31 days'
  where user_id = '11111111-1111-1111-1111-111111111111' and kind = 'bonus_credit';
alter table public.wallet_entries enable trigger wallet_entries_append_only;
select results_eq(
  $$ select paid_fils, bonus_fils, balance_fils from public.wallet_balances where user_id = '11111111-1111-1111-1111-111111111111' $$,
  $$ values (2950::bigint, 0::bigint, 2950::bigint) $$, 'expired bonus (AED 2 unspent) no longer counts');
select throws_ok(
  $$ select private.debit_wallet('11111111-1111-1111-1111-111111111111', 3000, 'order A4', 'key-debit-4', null) $$,
  'PT409', 'INSUFFICIENT_BALANCE', 'expired bonus cannot be spent');

-- Not enough money: nothing is written; the error says how much is missing.
select throws_ok(
  $$ select private.debit_wallet('11111111-1111-1111-1111-111111111111', 2951, 'order A5', 'key-debit-5', null) $$,
  'PT409', 'INSUFFICIENT_BALANCE', 'a payment larger than the balance is refused');
select is((select count(*)::int from public.wallet_entries where idempotency_key = 'key-debit-5'), 0, 'and writes nothing');
create temp table err (code text, hint text, details jsonb) on commit drop;
do $$
declare v_msg text; v_hint text; v_detail text;
begin
  perform private.debit_wallet('11111111-1111-1111-1111-111111111111', 3450, 'order A6', 'key-debit-6', null);
exception when sqlstate 'PT409' then
  get stacked diagnostics v_msg = message_text, v_hint = pg_exception_hint, v_detail = pg_exception_detail;
  insert into err values (v_msg, v_hint, v_detail::jsonb);
end $$;
select results_eq($$ select code, hint from err $$, $$ values ('INSUFFICIENT_BALANCE', 'Not enough balance.') $$,
  'the error has the code and a plain message');
select is((select details from err), '{"amount_fils": 3450, "balance_fils": 2950, "missing_fils": 500}'::jsonb,
  'the error details say how much is missing');
select is((private.debit_wallet('11111111-1111-1111-1111-111111111111', 2950, 'order A7', 'key-debit-7', null) ->> 'balance_fils')::bigint,
  0::bigint, 'paying exactly the balance leaves zero');

-- The cap: exactly AED 5,000 is fine, a fil more is not, and a repeat of an accepted top-up still works.
select is((private.credit_wallet('22222222-2222-2222-2222-222222222222', 'cash_top_up', 500000, 0, 'cash', 'key-cap-1', null) ->> 'balance_fils')::bigint,
  500000::bigint, 'a wallet can hold exactly AED 5,000');
select throws_ok(
  $$ select private.credit_wallet('22222222-2222-2222-2222-222222222222', 'cash_top_up', 1, 0, 'cash', 'key-cap-2', null) $$,
  'PT409', 'WALLET_LIMIT_EXCEEDED', 'one fil over AED 5,000 is refused');
select is((private.credit_wallet('22222222-2222-2222-2222-222222222222', 'cash_top_up', 500000, 0, 'cash', 'key-cap-1', null) ->> 'balance_fils')::bigint,
  500000::bigint, 'repeating the accepted top-up still answers');

-- Settings cannot be set to values that would break these functions.
select throws_ok($$ update public.settings set value = '1e30' where key = 'wallet_max_balance_fils' $$, '23514', null,
  'an absurd wallet cap is refused');

-- Every money action leaves an audit row.
select ok((select count(*) from public.audit_log where target_user = '11111111-1111-1111-1111-111111111111') >= 8,
  'credits and payments are in the audit log');

-- Nobody outside the server can call them.
select ok(
  not has_function_privilege('authenticated', 'private.credit_wallet(uuid, public.wallet_entry_kind, bigint, bigint, text, text, uuid)', 'execute')
  and not has_function_privilege('authenticated', 'private.debit_wallet(uuid, bigint, text, text, uuid)', 'execute')
  and not has_function_privilege('anon', 'private.credit_wallet(uuid, public.wallet_entry_kind, bigint, bigint, text, text, uuid)', 'execute')
  and not has_function_privilege('authenticated', 'private.app_error(text, text, jsonb)', 'execute'),
  'guests, staff and anon have no right to run credit or debit');
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"55555555-5555-5555-5555-555555555555","role":"authenticated"}', true);
select throws_ok(
  $$ select private.credit_wallet('55555555-5555-5555-5555-555555555555', 'cash_top_up', 1000, 0, 'x', 'key-staff-1', null) $$,
  '42501', null, 'a staff member calling credit directly is refused');

select * from finish();
rollback;
