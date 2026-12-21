-- Business settings that change without an app release (points rate, PIN and cash limits, timers).
-- Keys are added by migration; admins change values from the admin panel. Money values are fils.

create table public.settings (
  key text primary key check (key ~ '^[a-z0-9_]{1,60}$'),
  value jsonb not null,
  description text not null default '',
  -- True while the value is a starting sample the business has not confirmed.
  sample boolean not null default true,
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users (id) on delete set null
);

create index settings_updated_by_idx on public.settings (updated_by);

create trigger settings_set_updated_at before update on public.settings
  for each row execute function private.set_updated_at();

-- Every value is a number of 0 or more (money settings are fils), and the change is signed by the
-- caller, so the admin panel cannot store a value the money functions would choke on or forge who
-- made the change.
create function private.check_setting()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if jsonb_typeof(new.value) <> 'number' or (new.value #>> '{}')::numeric < 0 then
    raise exception 'Setting % must be a number of 0 or more', new.key using errcode = '23514';
  end if;
  new.updated_by := (select auth.uid());
  return new;
end;
$$;

create trigger settings_check before insert or update on public.settings
  for each row execute function private.check_setting();

alter table public.settings enable row level security;

revoke all on public.settings from anon, authenticated;
grant select on public.settings to authenticated;
grant update (value, sample) on public.settings to authenticated;
grant all on public.settings to service_role;

create policy "Signed-in users read settings" on public.settings for select
  to authenticated using (true);
create policy "Admins change settings" on public.settings for update
  to authenticated using ((select private.is_admin())) with check ((select private.is_admin()));

-- Starting values (samples, chosen 21 Dec 2026; editable from the admin panel).
insert into public.settings (key, value, description) values
  ('points_per_aed', '1', 'Loyalty points earned per AED paid from the wallet'),
  ('vat_percent', '5', 'VAT included in every price'),
  ('wallet_pin_above_fils', '20000', 'Staff manual orders above this amount need the guest''s wallet PIN'),
  ('cash_top_up_manager_above_fils', '200000', 'Cash top-ups above this amount need a manager'),
  ('bonus_credit_expiry_days', '30', 'Bonus wallet credit expires after this many days; paid credit never expires'),
  ('late_order_warning_minutes', '15', 'Kitchen board marks an order late after this many minutes'),
  ('ride_skip_minutes', '10', 'Ride staff may skip a guest who is not there after this many minutes');
