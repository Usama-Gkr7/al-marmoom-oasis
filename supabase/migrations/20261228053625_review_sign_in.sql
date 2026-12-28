-- Store-review sign-in: Apple and Google reviewers cannot receive our email codes, so one review
-- account signs in with a fixed code checked by the review-sign-in Edge Function (the email and
-- code live in Supabase secrets, never in the app). This log lets the function lock the account
-- for 15 minutes after five wrong codes, so the fixed code cannot be guessed.

create table private.review_sign_in_attempts (
  id bigint generated always as identity primary key,
  at timestamptz not null default now(),
  ok boolean not null
);
create index review_sign_in_attempts_at on private.review_sign_in_attempts (at);
alter table private.review_sign_in_attempts enable row level security;

-- Wrong codes in the last p_minutes (capped at a day).
create function public.review_sign_in_failures(p_minutes integer)
returns integer
language sql
security definer
set search_path = ''
as $$
  select count(*)::integer from private.review_sign_in_attempts
  where not ok and at > now() - make_interval(mins => least(greatest(coalesce(p_minutes, 15), 1), 1440));
$$;

-- Records one attempt and drops entries older than a week.
create function public.review_sign_in_record(p_ok boolean)
returns void
language sql
security definer
set search_path = ''
as $$
  delete from private.review_sign_in_attempts where at < now() - interval '7 days';
  insert into private.review_sign_in_attempts (ok) values (coalesce(p_ok, false));
$$;

revoke all on function public.review_sign_in_failures(integer) from public, anon, authenticated;
revoke all on function public.review_sign_in_record(boolean) from public, anon, authenticated;
grant execute on function public.review_sign_in_failures(integer) to service_role;
grant execute on function public.review_sign_in_record(boolean) to service_role;
