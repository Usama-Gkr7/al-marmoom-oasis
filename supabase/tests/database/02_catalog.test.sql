-- Catalog: everyone reads what is active (sold-out included), only admins write.
begin;
create extension if not exists pgtap with schema extensions;
select plan(16);

insert into auth.users (id, email) values
  ('11111111-1111-1111-1111-111111111111', 'guest@example.com'),
  ('33333333-3333-3333-3333-333333333333', 'admin@example.com');
update public.profiles set user_type = 'admin' where id = '33333333-3333-3333-3333-333333333333';
insert into public.menu_items (id, name, price_fils, category, sold_out) values ('test-soldout', 'Sold out dish', 1000, 'mains', true);
insert into public.menu_items (id, name, price_fils, category, active) values ('test-hidden', 'Hidden dish', 1000, 'mains', false);
insert into public.activities (id, name, kind, active) values ('test-closed', 'Closed ride', 'ride', false);
insert into public.activity_options (activity_id, minutes, price_fils) values ('test-closed', 10, 3000);
insert into public.promos (title, action, active) values ('Hidden promo', 'notify', false);

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select is((select count(*)::int from public.menu_items where id = 'test-soldout'), 1, 'a guest reads a sold-out item');
select is((select count(*)::int from public.menu_items where id = 'test-hidden'), 0, 'a guest cannot read an inactive item');
select throws_ok(
  $$ insert into public.menu_items (id, name, price_fils, category) values ('test-new', 'New', 100, 'mains') $$,
  '42501', null, 'a guest cannot add a menu item');
select is((select count(*)::int from public.activities where id = 'test-closed'), 0, 'a guest cannot read an inactive activity');
select is((select count(*)::int from public.activity_options where activity_id = 'test-closed'), 0,
  'a guest cannot read the options of an inactive activity');
select is((select count(*)::int from public.promos where title = 'Hidden promo'), 0, 'a guest cannot read an inactive promo');
update public.menu_items set price_fils = 1 where id = 'test-soldout';
delete from public.menu_items where id = 'test-soldout';
reset role;
select is((select price_fils from public.menu_items where id = 'test-soldout'), 1000, 'a guest''s price change and delete do nothing');

set local role anon;
select set_config('request.jwt.claims', '{"role":"anon"}', true);
select is((select count(*)::int from public.menu_items where id = 'test-hidden'), 0, 'anon cannot read an inactive item');
select ok((select count(*) from public.menu_items) > 0, 'anon reads active menu items');
select throws_ok($$ insert into public.promos (title, action) values ('x', 'notify') $$, '42501', null, 'anon cannot add a promo');
select throws_ok($$ update public.activities set name = 'x' $$, '42501', null, 'anon cannot edit activities');
select throws_ok($$ delete from public.activity_options $$, '42501', null, 'anon cannot remove activity options');

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"33333333-3333-3333-3333-333333333333","role":"authenticated"}', true);
update public.menu_items set price_fils = 1200 where id = 'test-soldout';
select is((select price_fils from public.menu_items where id = 'test-soldout'), 1200, 'an admin changes a price');
select is((select count(*)::int from public.menu_items where id = 'test-hidden'), 1, 'an admin reads inactive items');
select throws_ok(
  $$ update public.menu_items set price_fils = -5 where id = 'test-soldout' $$,
  '23514', null, 'a negative price is rejected');
select throws_ok(
  $$ insert into public.promos (title, action) values ('Broken', 'open_item') $$,
  '23514', null, 'a promo that opens an item must name the item');

select * from finish();
rollback;
