-- Store-review sign-in, atomic attempts: two calls (count, then record) let parallel requests all
-- pass the limit before any failure was written. An attempt is now reserved in one locked step
-- before the code is compared, counted as a failure until the code matches.

drop function public.review_sign_in_failures(integer);
drop function public.review_sign_in_record(boolean);

-- Reserves one attempt. Null when five failures (pending ones included) fall in the last p_minutes.
create function public.review_sign_in_begin(p_minutes integer)
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_id bigint;
begin
  perform pg_advisory_xact_lock(hashtextextended('review_sign_in', 0));
  delete from private.review_sign_in_attempts where at < now() - interval '7 days';
  if (select count(*) from private.review_sign_in_attempts
      where not ok and at > now() - make_interval(mins => least(greatest(coalesce(p_minutes, 15), 1), 1440))) >= 5 then
    return null;
  end if;
  insert into private.review_sign_in_attempts (ok) values (false) returning id into v_id;
  return v_id;
end;
$$;

-- Marks a reserved attempt as a success, once the code matched and a session opened.
create function public.review_sign_in_succeeded(p_id bigint)
returns void
language sql
security definer
set search_path = ''
as $$
  update private.review_sign_in_attempts set ok = true where id = p_id;
$$;

revoke all on function public.review_sign_in_begin(integer) from public, anon, authenticated;
revoke all on function public.review_sign_in_succeeded(bigint) from public, anon, authenticated;
grant execute on function public.review_sign_in_begin(integer) to service_role;
grant execute on function public.review_sign_in_succeeded(bigint) to service_role;
