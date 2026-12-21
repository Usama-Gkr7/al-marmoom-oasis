-- Sample catalog loaded from seed.sql.
begin;
create extension if not exists pgtap with schema extensions;
select plan(5);

select is((select count(*)::int from public.menu_items), 13, '13 menu items');
select is((select count(*)::int from public.activities), 5, '5 activities');
select is((select count(*)::int from public.promos), 6, '6 promos');
select is((select price_fils from public.menu_items where name = 'Luqaimat'), 2500, 'Luqaimat is AED 25');
select results_eq(
  $$ select o.minutes, o.price_fils from public.activity_options o join public.activities a on a.id = o.activity_id
     where a.name = 'Henna painting' $$,
  $$ values (null::integer, 5000) $$,
  'Henna painting has one option of AED 50');

select * from finish();
rollback;
