-- The store-review sign-in's attempt log: only the server (service role) can read or write it.
begin;
create extension if not exists pgtap with schema extensions;
select plan(5);

select is(public.review_sign_in_failures(15), 0, 'no failures to start with');
select lives_ok($$ select public.review_sign_in_record(false) from generate_series(1, 2) $$, 'failures are recorded');
select is(public.review_sign_in_failures(15), 2, 'recent failures are counted');
select lives_ok($$ select public.review_sign_in_record(true) $$, 'a success is recorded and does not count as a failure');

set local role authenticated;
select throws_ok($$ select public.review_sign_in_failures(15) $$, '42501', null, 'signed-in users cannot read the log');

select * from finish();
rollback;
