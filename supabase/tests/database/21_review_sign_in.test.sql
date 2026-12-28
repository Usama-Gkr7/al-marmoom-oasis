-- The store-review sign-in's attempts: reserved atomically, at most five failures in the window,
-- and only the server (service role) can use them.
begin;
create extension if not exists pgtap with schema extensions;
select plan(5);
set local role service_role;

select isnt((select public.review_sign_in_begin(15)), null, 'a first attempt is reserved');
select lives_ok($$ select public.review_sign_in_begin(15) from generate_series(1, 4) $$, 'four more attempts are reserved');
select is((select public.review_sign_in_begin(15)), null, 'the sixth attempt in the window is refused: pending attempts count');
select lives_ok($$ select public.review_sign_in_succeeded(1) $$, 'an attempt can be marked a success');

reset role;
set local role authenticated;
select throws_ok($$ select public.review_sign_in_begin(15) $$, '42501', null, 'signed-in users cannot reserve attempts');

select * from finish();
rollback;
