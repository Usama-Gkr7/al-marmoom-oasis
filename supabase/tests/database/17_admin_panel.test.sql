-- Admin panel: roles, admin cash, shift sign-off, blind count, closed-shift cash cancel, day report, audit.
begin;
create extension if not exists pgtap with schema extensions;
select plan(31);

insert into auth.users (id, email) values
  ('a1111111-1111-1111-1111-111111111111', 'boss@example.com'),
  ('b2222222-2222-2222-2222-222222222222', 'counter@example.com'),
  ('c3333333-3333-3333-3333-333333333333', 'guest@example.com');
update public.profiles set user_type = 'admin', full_name = 'Boss' where id = 'a1111111-1111-1111-1111-111111111111';
update public.profiles set user_type = 'staff', full_name = 'Counter' where id = 'b2222222-2222-2222-2222-222222222222';
update public.profiles set full_name = 'Guest' where id = 'c3333333-3333-3333-3333-333333333333';

set local role authenticated;

-- Staff are refused every admin action.
select set_config('request.jwt.claims', '{"sub":"b2222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
select throws_ok($$ select public.admin_set_user_type('c3333333-3333-3333-3333-333333333333', 'admin') $$,
  'PT403', 'FORBIDDEN', 'staff cannot change a role');
select throws_ok($$ select public.admin_cash_top_up('c3333333-3333-3333-3333-333333333333', 250000, 'key-admin-cash') $$,
  'PT403', 'FORBIDDEN', 'staff cannot add admin cash');
select throws_ok($$ select public.admin_day_report(current_date) $$, 'PT403', 'FORBIDDEN', 'staff cannot see the money report');
select throws_ok($$ select public.admin_sign_off_shift(gen_random_uuid(), null) $$, 'PT403', 'FORBIDDEN',
  'staff cannot sign off a shift');

-- A shift with one walk-in cash order, counted blind.
select public.start_shift('cafe', 10000);
create temp table c on commit drop as
  select public.staff_cash_order('Walk-in', '[{"item_id":"karak","quantity":2}]'::jsonb, 'key-admin-walkin') as r;
grant select on c to authenticated;
select ok(not (public.current_shift() ? 'expected_fils'), 'staff see no expected cash');
select throws_ok($$ select expected_fils from public.shifts $$, '42501', null, 'nor can staff read it from the table');
create temp table e on commit drop as select public.end_shift('{"10000":1}'::jsonb) as r;
grant select on e to authenticated;
select ok(not ((select r from e) ? 'difference_fils'), 'and no difference after counting');
select throws_ok($$ select public.cancel_order((select (r -> 'orders' -> 0 ->> 'id')::uuid from c), 'Dish ran out', null) $$,
  'PT409', 'SHIFT_CLOSED', 'staff cannot cancel a cash order once the shift is closed');

-- Admin.
select set_config('request.jwt.claims', '{"sub":"a1111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select throws_ok($$ select public.admin_set_user_type('a1111111-1111-1111-1111-111111111111', 'guest') $$,
  'PT400', 'VALIDATION_FAILED', 'an admin cannot change their own role');
select is(public.admin_set_user_type('c3333333-3333-3333-3333-333333333333', 'staff') ->> 'user_type', 'staff',
  'an admin makes a guest staff');
select is((select user_type::text from public.profiles where id = 'c3333333-3333-3333-3333-333333333333'), 'staff',
  'the role is saved');
select public.admin_set_user_type('c3333333-3333-3333-3333-333333333333', 'guest');
select is((select count(*)::int from public.audit_log where action = 'user.role'), 2, 'each role change is audited');

select throws_ok($$ select public.admin_cash_top_up('c3333333-3333-3333-3333-333333333333', 250050, 'key-admin-cash') $$,
  'PT400', 'VALIDATION_FAILED', 'admin cash is whole dirhams');
select public.admin_cash_top_up('c3333333-3333-3333-3333-333333333333', 250000, 'key-admin-cash');
select public.admin_cash_top_up('c3333333-3333-3333-3333-333333333333', 250000, 'key-admin-cash');
select is((select paid_fils from public.wallet_balances where user_id = 'c3333333-3333-3333-3333-333333333333'),
  250000::bigint, 'AED 2,500 from an admin lands once, above the staff limit');

select is((public.admin_day_report((now() at time zone 'Asia/Dubai')::date) -> 'shifts' -> 0 ->> 'difference_fils')::bigint,
  -((select (r -> 'orders' -> 0 ->> 'total_fils')::bigint from c)), 'the admin sees the drawer difference');
select is((public.cancel_order((select (r -> 'orders' -> 0 ->> 'id')::uuid from c), 'Dish ran out', null) ->> 'status'),
  'cancelled', 'an admin cancels a cash order after its shift closed');
select is((select details ->> 'cash_handed_back_by_admin' from public.audit_log where action = 'order.cancel'), 'true',
  'the cash is recorded as handed back by the admin');
select is((public.admin_day_report((now() at time zone 'Asia/Dubai')::date) -> 'shifts' -> 0 ->> 'cash_orders_fils')::bigint,
  (select (r -> 'orders' -> 0 ->> 'total_fils')::bigint from c), 'the counted shift keeps the order in its totals');

select throws_ok($$ select public.admin_sign_off_shift(gen_random_uuid(), null) $$, 'PT404', 'NOT_FOUND',
  'an unknown shift');
select is(public.admin_sign_off_shift((select (r ->> 'id')::uuid from e), 'Short by the walk-in') ->> 'status',
  'approved', 'an admin signs off a counted shift');
select throws_ok($$ select public.admin_sign_off_shift((select (r ->> 'id')::uuid from e), null) $$,
  'PT409', 'INVALID_STATUS', 'a shift signs off once');

create temp table d on commit drop as select public.admin_day_report((now() at time zone 'Asia/Dubai')::date) as r;
select is((select (r -> 'totals' ->> 'cash_top_ups_fils')::bigint from d),
  (select sum((t ->> 'amount_fils')::bigint) from d, jsonb_array_elements(r -> 'top_ups') t where t ->> 'kind' = 'cash_top_up')::bigint,
  'day totals match the top-up rows');
select is((select (r -> 'totals' ->> 'cancelled_count')::int from d), 1, 'the day counts the cancelled order');

update public.menu_items set price_fils = price_fils + 100 where id = 'karak';
select is((select count(*)::int from public.audit_log where action = 'menu_items.update'), 1,
  'a menu change by an admin is audited');
select ok((select details -> 'changes' -> 'price_fils' ? 'from' from public.audit_log where action = 'menu_items.update'),
  'with the old value');
update public.menu_items set sold_out = true where id = 'karak';
select is((select count(*)::int from public.audit_log where action = 'menu_items.update'), 1,
  'the sold-out switch alone is left to set_sold_out''s own audit row');

-- Refunds count as money out, whichever way they happened.
select public.refund_wallet('c3333333-3333-3333-3333-333333333333', 5000, 'Leaving early', 'key-admin-refund');
select is((public.admin_day_report((now() at time zone 'Asia/Dubai')::date) -> 'totals' ->> 'refunds_fils')::bigint,
  5000::bigint, 'an admin refund is a positive refund total');
select ok((select bool_and((x ->> 'amount_fils')::bigint > 0)
  from jsonb_array_elements(public.admin_day_report((now() at time zone 'Asia/Dubai')::date) -> 'refunds') x),
  'and every refund line is positive');

-- An admin with a shift of their own cannot add cash that belongs to no drawer, nor sign it off.
select public.start_shift('stables', 0);
select throws_ok($$ select public.admin_cash_top_up('c3333333-3333-3333-3333-333333333333', 10000, 'key-admin-cash-2') $$,
  'PT400', 'VALIDATION_FAILED', 'no admin cash while the admin''s own shift is open');
create temp table own on commit drop as select public.end_shift('{}'::jsonb) as r;
select throws_ok($$ select public.admin_sign_off_shift((select (r ->> 'id')::uuid from own), null) $$,
  'PT400', 'VALIDATION_FAILED', 'another admin signs off your own shift');

-- Staff with a shift open keep a role that can end it.
select set_config('request.jwt.claims', '{"sub":"b2222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
select public.start_shift('cafe', 0);
select set_config('request.jwt.claims', '{"sub":"a1111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select throws_ok($$ select public.admin_set_user_type('b2222222-2222-2222-2222-222222222222', 'guest') $$,
  'PT400', 'VALIDATION_FAILED', 'no demotion while a shift is open');

select * from finish();
rollback;
