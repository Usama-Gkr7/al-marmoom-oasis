-- "Right now": the kitchen wait and queue lengths, counts only, for signed-in users.
begin;
create extension if not exists pgtap with schema extensions;
select plan(5);

insert into auth.users (id, email) values ('11111111-1111-1111-1111-111111111111', 'sara@example.com');
select private.credit_wallet('11111111-1111-1111-1111-111111111111', 'card_top_up', 50000, 0, 'pi_rn', 'key-rn-credit', null);

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select public.place_order('[{"item_id":"camel","minutes":10,"quantity":2},{"item_id":"karak","quantity":1}]'::jsonb,
  'key-right-now-1');

create temp table rn on commit drop as select public.right_now() as r;
select is((select (r ->> 'kitchen_minutes')::int from rn), 15, 'the usual kitchen wait comes from settings');
select is((select (r ->> 'kitchen_open')::int from rn), 1, 'open food orders are counted');
select is((select (q ->> 'waiting')::int from rn, jsonb_array_elements(r -> 'queues') q where q ->> 'activity_id' = 'camel'),
  2, 'two riders are in line for the camel ride');
select is((select (q ->> 'waiting')::int from rn, jsonb_array_elements(r -> 'queues') q where q ->> 'activity_id' = 'henna'),
  0, 'nobody is waiting for henna');

reset role;
set local role anon;
select throws_ok($$ select public.right_now() $$, '42501', null, 'signed-out visitors cannot read it');

select * from finish();
rollback;
