-- Public bucket for dish and offer photos: anyone can view, only admins upload, replace or remove.
-- JPEG, PNG or WebP up to 2 MB. Skipped where Supabase Storage is not installed (local test database).
do $$
begin
  if to_regclass('storage.buckets') is null then
    return;
  end if;
  insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
  values ('menu-photos', 'menu-photos', true, 2097152, array['image/jpeg', 'image/png', 'image/webp'])
  on conflict (id) do update set public = true, file_size_limit = 2097152,
    allowed_mime_types = array['image/jpeg', 'image/png', 'image/webp'];

  execute $p$create policy "Admins upload menu photos" on storage.objects for insert to authenticated
    with check (bucket_id = 'menu-photos' and (select private.is_admin()))$p$;
  execute $p$create policy "Admins replace menu photos" on storage.objects for update to authenticated
    using (bucket_id = 'menu-photos' and (select private.is_admin()))
    with check (bucket_id = 'menu-photos' and (select private.is_admin()))$p$;
  -- Replacing or removing a file reads it first.
  execute $p$create policy "Admins read menu photo files" on storage.objects for select to authenticated
    using (bucket_id = 'menu-photos' and (select private.is_admin()))$p$;
  execute $p$create policy "Admins remove menu photos" on storage.objects for delete to authenticated
    using (bucket_id = 'menu-photos' and (select private.is_admin()))$p$;
end;
$$;
