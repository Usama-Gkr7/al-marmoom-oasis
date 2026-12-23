-- Staff app: shifts, cash top-ups, My QR codes and orders taken by staff, all through server functions.
begin;
create extension if not exists pgtap with schema extensions;
select plan(60);

insert into auth.users (id, email) values
  ('11111111-1111-1111-1111-111111111111', 'sara@example.com'),
  ('22222222-2222-2222-2222-222222222222', 'aisha@example.com'),
  ('33333333-3333-3333-3333-333333333333', 'other.guest@example.com');
update public.profiles set full_name = 'Sara Al Mansoori', mobile = '050 123 4567'
  where id = '11111111-1111-1111-1111-111111111111';
update public.profiles set full_name = 'Aisha Staff', user_type = 'staff' where id = '22222222-2222-2222-2222-222222222222';
select private.credit_wallet('11111111-1111-1111-1111-111111111111', 'card_top_up', 10000, 0, 'pi_s', 'key-s-credit', null);
-- An expired code, for the scan test below.
insert into public.qr_tokens (token_hash, user_id, expires_at)
values (encode(sha256(convert_to(repeat('a', 64), 'UTF8')), 'hex'), '11111111-1111-1111-1111-111111111111',
  now() - interval '1 minute');

-- A guest cannot use staff functions.
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"33333333-3333-3333-3333-333333333333","role":"authenticated"}', true);
select throws_ok($$ select public.start_shift('cafe', 50000) $$, 'PT403', 'FORBIDDEN', 'a guest cannot start a shift');
select throws_ok($$ select public.staff_find_guest('Sara') $$, 'PT403', 'FORBIDDEN', 'a guest cannot look up other guests');
select throws_ok($$ select public.staff_history(current_date) $$, 'PT403', 'FORBIDDEN', 'a guest has no staff history');
select throws_ok($$ select public.staff_scan_guest('AMO:' || repeat('a', 64)) $$, 'PT403', 'FORBIDDEN',
  'a guest cannot scan a code');

-- Sara opens My QR.
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
create temp table q on commit drop as select public.my_qr_code() ->> 'code' as code;
create temp table q2 on commit drop as select public.my_qr_code() ->> 'code' as code;
select matches((select code from q), '^AMO:[0-9A-F]{32}$', 'My QR is a short random code in capitals, not the guest id');
select isnt((select code from q), (select code from q2), 'each My QR code is new');

-- Staff.
select set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
select is(public.current_shift(), null, 'no shift before starting one');
select throws_ok($$ select public.staff_cash_top_up('11111111-1111-1111-1111-111111111111', 20000, 'key-cash-0') $$,
  'PT409', 'NO_SHIFT', 'cash cannot be taken before the shift starts');
select throws_ok($$ select public.staff_find_guest('Sara') $$, 'PT409', 'NO_SHIFT', 'no searching guests off shift');
select throws_ok($$ select public.start_shift('kitchen', 50000) $$, 'PT400', 'VALIDATION_FAILED', 'an unknown station is refused');

create temp table s1 on commit drop as select public.start_shift('cafe', 50000) as r;
select is((select r ->> 'station_label' from s1), 'Café counter', 'the shift starts at the café counter');
select is((select public.start_shift('camel', 0) ->> 'id'), (select r ->> 'id' from s1),
  'a second start returns the open shift');
select ok(not (public.current_shift() ? 'expected_fils'), 'staff count blind: no expected cash');

-- Finding guests for a cash top-up.
select is(public.staff_find_guest('sar') -> 0 ->> 'full_name', 'Sara Al Mansoori', 'the start of a name finds the guest');
select is(jsonb_array_length(public.staff_find_guest('mans')), 1, 'the start of a later name finds the guest');
select is(jsonb_array_length(public.staff_find_guest('ans')), 0, 'the middle of a name does not');
select is(public.staff_find_guest('050 123 4567') -> 0 ->> 'id', '11111111-1111-1111-1111-111111111111',
  'a mobile number finds the guest');
select is(public.staff_find_guest('sara@example.com') -> 0 ->> 'mobile', '••• 4567', 'an email finds the guest, mobile masked');
select is(public.staff_find_guest('sara') -> 0 ->> 'email', 'sara@example.com', 'the full email shows');
select ok(not (public.staff_find_guest('sara') -> 0 ? 'balance_fils'), 'a search shows no balance');
select throws_ok($$ select public.staff_find_guest('sa') $$, 'PT400', 'VALIDATION_FAILED', 'two letters are not enough');
select is(jsonb_array_length(public.staff_find_guest('Aisha')), 0, 'staff accounts are not offered as guests');
select is(jsonb_array_length(public.staff_find_guest('%%%')), 0, 'a wildcard does not list every guest');

-- Scanning My QR.
select is((public.staff_scan_guest((select code from q)) ->> 'balance_fils')::bigint, 10000::bigint,
  'a scan shows the guest and their wallet');
select is((public.staff_scan_guest(lower((select code from q))) ->> 'full_name'), 'Sara Al Mansoori',
  'a code in small letters is read too');
select throws_ok($$ select public.staff_scan_guest('AMO:11111111-1111-1111-1111-111111111111:3') $$, 'PT400',
  'VALIDATION_FAILED', 'the old QR with the guest id is refused');
select throws_ok($$ select public.staff_scan_guest('AMO:' || repeat('a', 64)) $$, 'PT409', 'QR_EXPIRED',
  'an expired code is refused');
select throws_ok($$ select public.staff_scan_guest('AMO:' || repeat('b', 64)) $$, 'PT409', 'QR_EXPIRED',
  'an unknown code is refused');

-- Cash top-ups.
create temp table t1 on commit drop as
  select public.staff_cash_top_up('11111111-1111-1111-1111-111111111111', 20000, 'key-cash-1') as r;
select is((select (r ->> 'balance_fils')::bigint from t1), 30000::bigint, 'AED 200 cash is added to the guest''s wallet');
select is((select public.staff_cash_top_up('11111111-1111-1111-1111-111111111111', 20000, 'key-cash-1') ->> 'entry_id'),
  (select r ->> 'entry_id' from t1), 'a repeated top-up adds nothing more');
select throws_ok($$ select public.staff_cash_top_up('11111111-1111-1111-1111-111111111111', 200100, 'key-cash-2') $$,
  'PT409', 'CASH_LIMIT_EXCEEDED', 'cash over the limit (sample AED 2,000) is refused for an admin to add');
select throws_ok($$ select public.staff_cash_top_up('11111111-1111-1111-1111-111111111111', 12345, 'key-cash-3') $$,
  'PT400', 'VALIDATION_FAILED', 'cash is in whole dirhams');

-- Orders paid from the wallet of the guest whose code was scanned.
create temp table g on commit drop as
  select public.staff_order_for_guest((select code from q),
    '[{"item_id":"burger","quantity":1,"note":"Hot"}]'::jsonb, 'key-staff-order-1') as r;
select is((select (r ->> 'balance_fils')::bigint from g), 30000::bigint - 7900, 'the guest''s wallet pays for the order');
select is((select r -> 'orders' -> 0 ->> 'guest_name' from g), 'Sara Al Mansoori', 'the order carries the guest''s name');
select is((select public.staff_order_for_guest((select code from q),
    '[{"item_id":"burger","quantity":1,"note":"Hot"}]'::jsonb, 'key-staff-order-1') -> 'orders' -> 0 ->> 'id'),
  (select r -> 'orders' -> 0 ->> 'id' from g), 'a retry of the same order goes through once');
select throws_ok($$ select public.staff_order_for_guest((select code from q), '[{"item_id":"karak","quantity":1}]'::jsonb,
  'key-staff-order-2') $$, 'PT409', 'QR_EXPIRED', 'a used code cannot pay for a second order');

-- Walk-in cash orders.
create temp table c on commit drop as
  select public.staff_cash_order('Mohammed (table 12)', '[{"item_id":"visit","quantity":1},{"item_id":"karak","quantity":2}]'::jsonb,
    'key-cash-order-1') as r;
select is((select r -> 'orders' -> 0 ->> 'payment' from c), 'cash', 'a walk-in order is paid in cash');
select is((select (r -> 'orders' -> 0 ->> 'points')::int from c), 0, 'cash orders earn no points');
select is((select public.staff_cash_order('Mohammed (table 12)', '[{"item_id":"visit","quantity":1},{"item_id":"karak","quantity":2}]'::jsonb,
    'key-cash-order-1') -> 'orders' -> 0 ->> 'id'), (select r -> 'orders' -> 0 ->> 'id' from c), 'a repeated cash order is not taken twice');
select throws_ok($$ select public.staff_cash_order('Khalid', '[{"item_id":"visit","quantity":1},{"item_id":"karak","quantity":2}]'::jsonb,
    'key-cash-order-1') $$, 'PT409', 'IDEMPOTENCY_CONFLICT', 'the same request for another guest is refused');
select lives_ok($$ select public.set_order_status((select (r -> 'orders' -> 0 ->> 'id')::uuid from c), 'ready') $$,
  'a walk-in order moves on without a guest to notify');

create temp table h on commit drop as select public.staff_history((now() at time zone 'Asia/Dubai')::date) as r;
select is((select jsonb_array_length(r -> 'top_ups') from h), 1, 'history lists today''s cash top-up once');
select is((select r -> 'top_ups' -> 0 ->> 'guest_email' from h), 'sara@example.com', 'with the guest''s email');
select is((select jsonb_array_length(r -> 'orders') from h), 2, 'history lists the wallet order and the cash order');
select is((select jsonb_array_length(public.staff_history((now() at time zone 'Asia/Dubai')::date - 1) -> 'orders')), 0,
  'yesterday is empty');
select is((select jsonb_array_length(r -> 'shifts') from h), 1, 'history lists the day''s shift');
select is((select r -> 'shifts' -> 0 ->> 'order_count' from h), '2', 'the shift counts its counter orders');
select is((select r -> 'orders' -> 0 ->> 'shift_id' from h), (select r ->> 'id' from s1), 'each order names its shift');
select is((select r -> 'top_ups' -> 0 ->> 'shift_id' from h), (select r ->> 'id' from s1), 'each top-up names its shift');
select throws_ok($$ select public.staff_history(null) $$, 'PT400', 'VALIDATION_FAILED', 'a day is needed');

select throws_ok($$ select count(*) from generate_series(1, 40) n, lateral public.staff_find_guest('sar' || left(n::text, 0)) $$,
  'PT409', 'RATE_LIMITED', 'searches are limited per minute');

-- End of shift: opening 500 + cash top-up 200 + cash order 124 = 824 expected.
select is((select (j ->> 'cash_top_up_count') || '/' || (j ->> 'cash_order_count') || '/' || (j ? 'cash_orders_fils')::text
  from (select public.current_shift() as j) x), '1/1/false', 'staff see counts, not the cash totals, while counting blind');
select throws_ok($$ select public.end_shift('{"300":1}'::jsonb) $$, 'PT400', 'VALIDATION_FAILED',
  'only real notes and coins are counted');
select is((select (public.end_shift('{"50000":1,"10000":3}'::jsonb) ->> 'counted_fils')::bigint), 80000::bigint,
  'the server adds up the count');

reset role;
select is((select count(*)::int from public.wallet_entries where kind = 'cash_top_up'), 1, 'one cash line in the ledger');
select is((select created_by from public.wallet_entries where idempotency_key = 'key-cash-1'),
  '22222222-2222-2222-2222-222222222222'::uuid, 'the ledger records which staff member took the cash');
select is((select placed_by from public.orders where idempotency_key = 'key-staff-order-1'),
  '22222222-2222-2222-2222-222222222222'::uuid, 'the order records the staff member who took it');
select is((select points from public.orders where idempotency_key = 'key-staff-order-1'), 79, 'the guest earns points');
select is((select title from public.notifications where user_id = '11111111-1111-1111-1111-111111111111'
  and title like '%counter'), 'AED 79 paid at the counter', 'the guest is told about a charge at the counter');
select is((select count(*)::int from public.audit_log where action = 'order.staff'), 2, 'staff orders are in the audit log');

select * from finish();
rollback;
