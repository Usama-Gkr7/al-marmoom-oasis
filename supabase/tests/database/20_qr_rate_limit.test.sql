-- My QR codes are limited: the app asks for one every two minutes, so ten a minute means a script.
begin;
create extension if not exists pgtap with schema extensions;
select plan(3);

insert into auth.users (id, email) values ('d4444444-4444-4444-4444-444444444444', 'qr@example.com');

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"d4444444-4444-4444-4444-444444444444","role":"authenticated"}', true);

select lives_ok($$ select public.my_qr_code() from generate_series(1, 10) $$, 'ten codes in a minute are fine');
select throws_ok($$ select public.my_qr_code() $$, 'PT409', 'RATE_LIMITED', 'the eleventh in a minute is refused');

reset role;
-- A minute later the guest can open My QR again.
update public.qr_tokens set expires_at = expires_at - interval '61 seconds'
where user_id = 'd4444444-4444-4444-4444-444444444444';
set local role authenticated;
select lives_ok($$ select public.my_qr_code() $$, 'a minute later codes work again');

select * from finish();
rollback;
