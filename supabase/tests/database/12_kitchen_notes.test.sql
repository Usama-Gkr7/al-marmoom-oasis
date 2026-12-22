-- Kitchen notes: a dish's own choices travel with the order line; nothing else is accepted.
begin;
create extension if not exists pgtap with schema extensions;
select plan(14);

insert into auth.users (id, email) values ('11111111-1111-1111-1111-111111111111', 'guest@example.com');
select private.credit_wallet('11111111-1111-1111-1111-111111111111', 'card_top_up', 50000, 0, 'pi_1', 'key-n-credit', null);

select is((select choices from public.menu_items where id = 'burger'), '{Mild,Medium,Hot}'::text[],
  'the burger offers spice levels (sample)');
select is((select choices from public.menu_items where id = 'karak'), '{}'::text[], 'a drink offers no choices');
select is((select value::text from public.settings where key = 'food_prep_minutes'), '15',
  'the usual preparation time is a setting (sample 15 minutes)');

select throws_ok($$ update public.menu_items set choices = array['Hot', null] where id = 'karak' $$,
  '23514', null, 'a choice cannot be empty (null)');
select throws_ok($$ update public.menu_items set choices = array[''] where id = 'karak' $$,
  '23514', null, 'a choice cannot be an empty text');
select throws_ok($$ update public.menu_items set choices = array[repeat('x', 41)] where id = 'karak' $$,
  '23514', null, 'a choice is at most 40 characters, the size of a note');

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);

create temp table placed on commit drop as
  select public.place_order(
    '[{"item_id":"burger","quantity":1,"note":"Hot"},{"item_id":"burger","quantity":1,"note":"Mild"},
      {"item_id":"karak","quantity":1}]'::jsonb, 'key-note-1') as r;

select is((select count(*)::int from public.order_items where note is not null), 2,
  'each burger keeps its own spice level');
select is((select (r -> 'orders' -> 0 ->> 'total_fils')::int from placed), 17000,
  'a note never changes the price (79 + 79 + 12)');
select is((select r -> 'orders' -> 0 -> 'order_items' -> 0 ->> 'note' from placed), 'Hot',
  'the order returned to the app carries the note');

select is((select public.place_order(
    '[{"item_id":"burger","quantity":1,"note":"Hot"},{"item_id":"burger","quantity":1,"note":"Mild"},
      {"item_id":"karak","quantity":1}]'::jsonb, 'key-note-1') -> 'orders' -> 0 ->> 'id'),
  (select r -> 'orders' -> 0 ->> 'id' from placed), 'a repeated request with the same notes returns the same order');
select throws_ok($$ select public.place_order(
    '[{"item_id":"burger","quantity":1,"note":"Medium"},{"item_id":"burger","quantity":1,"note":"Mild"},
      {"item_id":"karak","quantity":1}]'::jsonb, 'key-note-1') $$,
  'PT409', 'IDEMPOTENCY_CONFLICT', 'the same key with a different note is refused');

select throws_ok($$ select public.place_order('[{"item_id":"burger","quantity":1,"note":"Extra cheese please"}]'::jsonb, 'key-note-2') $$,
  'PT400', 'VALIDATION_FAILED', 'a note that is not one of the dish''s choices is refused');
select throws_ok($$ select public.place_order('[{"item_id":"karak","quantity":1,"note":"Hot"}]'::jsonb, 'key-note-3') $$,
  'PT400', 'VALIDATION_FAILED', 'a dish without choices takes no note');
select throws_ok($$ select public.place_order('[{"item_id":"henna","quantity":1,"note":"Hot"}]'::jsonb, 'key-note-4') $$,
  'PT400', 'VALIDATION_FAILED', 'an activity takes no kitchen note');

select * from finish();
rollback;
