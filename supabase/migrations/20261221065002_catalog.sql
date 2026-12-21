-- Catalog: menu and bites, rides/tours/henna with their lengths and prices, and the offers carousel.
-- Prices are integer fils (AED 25 = 2500) and include 5% VAT. The server prices every order from
-- these tables; the app's prices are only for display.

create type public.menu_category as enum ('mains', 'sides', 'drinks', 'bites');
create type public.activity_kind as enum ('ride', 'tour', 'henna');
create type public.promo_action as enum ('open_item', 'add_deal', 'open_rides', 'open_activity', 'notify');

create table public.menu_items (
  id text primary key check (id ~ '^[a-z0-9-]{1,40}$'),
  name text not null check (char_length(name) between 1 and 80),
  price_fils integer not null check (price_fils >= 0),
  category public.menu_category not null,
  description text not null default '' check (char_length(description) <= 400),
  art text not null default '',
  photo text,
  unit_label text,
  tags text[] not null default '{}',
  -- True while the price is a placeholder the business has not confirmed.
  sample_price boolean not null default false,
  -- Kitchen switch: shown greyed, cannot be ordered.
  sold_out boolean not null default false,
  -- Admin switch: hidden from guests and staff.
  active boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index menu_items_category_sort_idx on public.menu_items (category, sort_order) where active;

create table public.activities (
  id text primary key check (id ~ '^[a-z0-9-]{1,40}$'),
  name text not null check (char_length(name) between 1 and 80),
  kind public.activity_kind not null,
  station text not null default '',
  description text not null default '' check (char_length(description) <= 400),
  art text not null default '',
  photo text,
  unit_label text,
  -- What one unit is: "rider" or "hand".
  unit_name text not null default 'rider',
  wait_minutes integer not null default 5 check (wait_minutes >= 0),
  sold_out boolean not null default false,
  active boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index activities_kind_sort_idx on public.activities (kind, sort_order) where active;

-- One length and price of an activity; minutes is null when the activity has no length (henna, tour).
create table public.activity_options (
  id bigint generated always as identity primary key,
  activity_id text not null references public.activities (id) on update cascade on delete cascade,
  minutes integer check (minutes > 0),
  price_fils integer not null check (price_fils >= 0),
  unique nulls not distinct (activity_id, minutes)
);

create table public.promos (
  id bigint generated always as identity primary key,
  tag text not null default '',
  title text not null check (char_length(title) between 1 and 80),
  subtitle text not null default '',
  cta text not null default '',
  art text not null default '',
  photo text,
  action public.promo_action not null,
  -- Item or activity id the button opens, when the action needs one.
  target_id text,
  active boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  -- A button that opens an item or activity must say which one.
  check (action not in ('open_item', 'open_activity') or target_id is not null)
);

create index promos_sort_idx on public.promos (sort_order) where active;

create trigger menu_items_set_updated_at before update on public.menu_items
  for each row execute function private.set_updated_at();
create trigger activities_set_updated_at before update on public.activities
  for each row execute function private.set_updated_at();
create trigger promos_set_updated_at before update on public.promos
  for each row execute function private.set_updated_at();

-- Access: everyone reads what is active (sold-out rows included, so the app can grey them);
-- admins read everything and are the only ones who write.
alter table public.menu_items enable row level security;
alter table public.activities enable row level security;
alter table public.activity_options enable row level security;
alter table public.promos enable row level security;

revoke all on public.menu_items, public.activities, public.activity_options, public.promos from anon, authenticated;
grant select on public.menu_items, public.activities, public.activity_options, public.promos to anon, authenticated;
grant insert, update, delete on public.menu_items, public.activities, public.activity_options, public.promos to authenticated;
grant all on public.menu_items, public.activities, public.activity_options, public.promos to service_role;

-- menu_items
create policy "Anyone reads active menu items" on public.menu_items for select
  to anon using (active);
create policy "Signed-in users read active menu items; admins read all" on public.menu_items for select
  to authenticated using (active or (select private.is_admin()));
create policy "Admins add menu items" on public.menu_items for insert
  to authenticated with check ((select private.is_admin()));
create policy "Admins edit menu items" on public.menu_items for update
  to authenticated using ((select private.is_admin())) with check ((select private.is_admin()));
create policy "Admins remove menu items" on public.menu_items for delete
  to authenticated using ((select private.is_admin()));

-- activities
create policy "Anyone reads active activities" on public.activities for select
  to anon using (active);
create policy "Signed-in users read active activities; admins read all" on public.activities for select
  to authenticated using (active or (select private.is_admin()));
create policy "Admins add activities" on public.activities for insert
  to authenticated with check ((select private.is_admin()));
create policy "Admins edit activities" on public.activities for update
  to authenticated using ((select private.is_admin())) with check ((select private.is_admin()));
create policy "Admins remove activities" on public.activities for delete
  to authenticated using ((select private.is_admin()));

-- activity_options: readable when their activity is.
create policy "Anyone reads options of active activities" on public.activity_options for select
  to anon using (exists (select 1 from public.activities a where a.id = activity_id and a.active));
create policy "Signed-in users read options of active activities; admins read all" on public.activity_options for select
  to authenticated using (
    exists (select 1 from public.activities a where a.id = activity_id and a.active)
    or (select private.is_admin())
  );
create policy "Admins add activity options" on public.activity_options for insert
  to authenticated with check ((select private.is_admin()));
create policy "Admins edit activity options" on public.activity_options for update
  to authenticated using ((select private.is_admin())) with check ((select private.is_admin()));
create policy "Admins remove activity options" on public.activity_options for delete
  to authenticated using ((select private.is_admin()));

-- promos
create policy "Anyone reads active promos" on public.promos for select
  to anon using (active);
create policy "Signed-in users read active promos; admins read all" on public.promos for select
  to authenticated using (active or (select private.is_admin()));
create policy "Admins add promos" on public.promos for insert
  to authenticated with check ((select private.is_admin()));
create policy "Admins edit promos" on public.promos for update
  to authenticated using ((select private.is_admin())) with check ((select private.is_admin()));
create policy "Admins remove promos" on public.promos for delete
  to authenticated using ((select private.is_admin()));
