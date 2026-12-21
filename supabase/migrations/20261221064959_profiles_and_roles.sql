-- Profiles and roles.
-- Every signed-in user has one profile. `user_type` decides which app screens they see and what
-- the database lets them do; only an admin can change it (feature 22 adds that function).

-- Helpers live in `private`, which the Data API does not expose.
create schema if not exists private;
grant usage on schema private to authenticated, service_role;

create type public.user_type as enum ('guest', 'staff', 'kitchen', 'admin');

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text not null default '',
  full_name text check (char_length(full_name) <= 100),
  mobile text check (char_length(mobile) <= 20),
  user_type public.user_type not null default 'guest',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on table public.profiles is 'One row per signed-in user; user_type is the trusted role.';

-- Keeps updated_at current on every table that has it.
create function private.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function private.set_updated_at();

-- Every new auth user gets a guest profile. The role is never taken from what the client sent.
create function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, email, user_type)
  values (new.id, coalesce(new.email, ''), 'guest');
  return new;
end;
$$;

revoke execute on function private.handle_new_user() from public, anon, authenticated;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function private.handle_new_user();

-- Keeps the profile's email in step when the user changes it in Auth.
create function private.sync_profile_email()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.profiles set email = coalesce(new.email, '') where id = new.id;
  return new;
end;
$$;

revoke execute on function private.sync_profile_email() from public, anon, authenticated;

create trigger on_auth_user_email_changed
  after update of email on auth.users
  for each row when (old.email is distinct from new.email)
  execute function private.sync_profile_email();

-- The caller's role, read from profiles. Security definer so policies on profiles itself can use
-- it without recursing; it only ever looks up the caller's own row. This relies on profiles not
-- using FORCE ROW LEVEL SECURITY: never add it, or this lookup would recurse through the policy.
create function private.current_user_type()
returns public.user_type
language sql
stable
security definer
set search_path = ''
as $$
  select user_type from public.profiles where id = (select auth.uid());
$$;

create function private.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((select private.current_user_type()) = 'admin', false);
$$;

revoke execute on function private.current_user_type(), private.is_admin() from public, anon;
grant execute on function private.current_user_type(), private.is_admin() to authenticated, service_role;

-- Access: nothing for anon; a user reads and edits only their own name and mobile; admins read all.
alter table public.profiles enable row level security;

revoke all on public.profiles from anon, authenticated;
grant select on public.profiles to authenticated;
grant update (full_name, mobile) on public.profiles to authenticated;
grant all on public.profiles to service_role;

create policy "Users read their own profile; admins read all"
  on public.profiles for select
  to authenticated
  using ((select auth.uid()) = id or (select private.is_admin()));

create policy "Users update their own profile"
  on public.profiles for update
  to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);
