-- Every table the Data API can reach has Row Level Security on, and no privileged function is exposed.
begin;
create extension if not exists pgtap with schema extensions;
select plan(4);

select is(
  (select array_agg(c.relname order by c.relname) from pg_class c join pg_namespace n on n.oid = c.relnamespace
   where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity),
  null, 'every table in public has RLS enabled');
select is(
  (select array_agg(p.proname order by p.proname) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'public' and p.prosecdef),
  null, 'no security definer function in public');

select ok(not has_table_privilege('anon', 'public.profiles', 'select') and not has_table_privilege('anon', 'public.settings', 'select'),
  'anon has no access to profiles or settings');
select is(
  (select array_agg(t order by t) from unnest(array['menu_items', 'activities', 'activity_options', 'promos']) t
   where has_table_privilege('anon', 'public.' || t, 'insert')
      or has_table_privilege('anon', 'public.' || t, 'update')
      or has_table_privilege('anon', 'public.' || t, 'delete')),
  null, 'anon cannot write any catalog table');

select * from finish();
rollback;
