-- The live project was created with "Enable RLS on new tables automatically", which adds the
-- event-trigger function public.rls_auto_enable(). Nobody needs to call it directly, so take away
-- EXECUTE from the API roles (the event trigger keeps working). Guarded: a fresh local stack may
-- not have the function.
do $$
begin
  if to_regprocedure('public.rls_auto_enable()') is not null then
    revoke execute on function public.rls_auto_enable() from public, anon, authenticated;
  end if;
end
$$;
