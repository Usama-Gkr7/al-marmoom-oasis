-- Wallet and points ledgers and the audit log.
-- Append-only: lines are only ever added, through the wallet functions; nobody edits or deletes
-- one. Balances are worked out from the lines. Money is bigint fils, signed: credits positive,
-- debits negative. paid_fils is the guest's own money; bonus_fils is free credit (bonus is spent
-- first, earns no points, is never refunded and expires).

create type public.wallet_entry_kind as enum
  ('card_top_up', 'cash_top_up', 'bonus_credit', 'order_payment', 'refund', 'bonus_expiry');
create type public.points_entry_kind as enum ('earned', 'adjustment');

create table public.wallet_entries (
  id bigint generated always as identity primary key,
  -- restrict: money history is kept; deleting an account anonymises the profile instead.
  user_id uuid not null references public.profiles (id) on delete restrict,
  kind public.wallet_entry_kind not null,
  paid_fils bigint not null default 0,
  bonus_fils bigint not null default 0,
  bonus_expires_at timestamptz,
  reference text check (char_length(reference) <= 200),
  idempotency_key text not null check (char_length(idempotency_key) between 8 and 100),
  created_by uuid,
  created_at timestamptz not null default now(),
  unique (user_id, idempotency_key),
  check (paid_fils <> 0 or bonus_fils <> 0),
  check (
    case when kind in ('card_top_up', 'cash_top_up', 'bonus_credit')
      then paid_fils >= 0 and bonus_fils >= 0
      else paid_fils <= 0 and bonus_fils <= 0
    end
  ),
  -- Top-ups are own money only; bonus credit is bonus only and always carries its expiry;
  -- refunds return own money only; an expiry line removes bonus only.
  check (kind not in ('card_top_up', 'cash_top_up') or bonus_fils = 0),
  check (kind <> 'bonus_credit' or paid_fils = 0),
  check ((kind = 'bonus_credit') = (bonus_expires_at is not null)),
  check (kind <> 'refund' or bonus_fils = 0),
  check (kind <> 'bonus_expiry' or paid_fils = 0)
);

create index wallet_entries_user_created_idx on public.wallet_entries (user_id, created_at desc);
-- Balance sums read only the index (the table is append-only, so the visibility map stays current).
create index wallet_entries_user_amounts_idx on public.wallet_entries (user_id) include (paid_fils, bonus_fils);
-- Unexpired bonus credit per guest.
create index wallet_entries_bonus_idx on public.wallet_entries (user_id, bonus_expires_at) include (bonus_fils)
  where kind = 'bonus_credit';

create table public.points_entries (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles (id) on delete restrict,
  kind public.points_entry_kind not null,
  points integer not null check (points <> 0),
  reference text check (char_length(reference) <= 200),
  idempotency_key text not null check (char_length(idempotency_key) between 8 and 100),
  created_by uuid,
  created_at timestamptz not null default now(),
  unique (user_id, idempotency_key),
  check (kind <> 'earned' or points > 0)
);

create index points_entries_user_created_idx on public.points_entries (user_id, created_at desc);
create index points_entries_user_points_idx on public.points_entries (user_id) include (points);

create table public.audit_log (
  id bigint generated always as identity primary key,
  actor uuid,
  action text not null check (char_length(action) between 1 and 60),
  target_user uuid,
  details jsonb not null default '{}',
  created_at timestamptz not null default now()
);

create index audit_log_target_created_idx on public.audit_log (target_user, created_at desc);
create index audit_log_created_idx on public.audit_log (created_at desc);

-- Append-only, for everyone including the table owner.
create function private.reject_change()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception using errcode = 'PT409', message = 'APPEND_ONLY',
    hint = 'This record cannot be changed or deleted.';
end;
$$;

create trigger wallet_entries_append_only before update or delete on public.wallet_entries
  for each row execute function private.reject_change();
create trigger wallet_entries_no_truncate before truncate on public.wallet_entries
  for each statement execute function private.reject_change();
create trigger points_entries_append_only before update or delete on public.points_entries
  for each row execute function private.reject_change();
create trigger points_entries_no_truncate before truncate on public.points_entries
  for each statement execute function private.reject_change();
create trigger audit_log_append_only before update or delete on public.audit_log
  for each row execute function private.reject_change();
create trigger audit_log_no_truncate before truncate on public.audit_log
  for each statement execute function private.reject_change();

-- Access: guests read their own lines, admins read everything; nobody writes through the API.
alter table public.wallet_entries enable row level security;
alter table public.points_entries enable row level security;
alter table public.audit_log enable row level security;

revoke all on public.wallet_entries, public.points_entries, public.audit_log from anon, authenticated, service_role;
grant select on public.wallet_entries, public.points_entries, public.audit_log to authenticated, service_role;

create policy "Users read their own wallet lines; admins read all" on public.wallet_entries for select
  to authenticated using ((select auth.uid()) = user_id or (select private.is_admin()));
create policy "Users read their own points lines; admins read all" on public.points_entries for select
  to authenticated using ((select auth.uid()) = user_id or (select private.is_admin()));
create policy "Admins read the audit log" on public.audit_log for select
  to authenticated using ((select private.is_admin()));
