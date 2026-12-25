-- Points changes reach the guest's app at once (an admin adjustment has no wallet line to wake it).
-- Realtime respects the read policy: a guest is sent only their own points lines.
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime')
     and not exists (select 1 from pg_publication_tables
                     where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'points_entries') then
    alter publication supabase_realtime add table public.points_entries;
  end if;
end $$;
