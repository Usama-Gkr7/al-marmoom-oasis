# Feature: Supabase foundation

**From build-plan:** feature 13
**Build attempt:** 1
**Branch:** feature/supabase-foundation (from `stage1-backend`, merged back into `stage1-backend`)

## Goal

Stand up the backend's base: a Supabase project folder that runs the same way on the Mac (`local`, Docker) and on the hosted project (`live`, ref `yfqcponscwduapjpmilh`), with user profiles and `user_type`, the catalog (menu, bites, henna, rides, offers carousel), a settings table, Row Level Security on every table, sample data from the app's fixtures, and database tests. No money moves yet: the wallet ledger is feature 14, sign-in is 15, top-up 16, orders 17. The guest app keeps running on static data until feature 19.

## Requirements

From `docs/prototype-guide.md`:

| Topic | Brief said | Now decided | Why |
|---|---|---|---|
| User types | Separate apps per role | Same login; admin sets `user_type` (guest by default, staff, kitchen, admin) and the app shows that role's screens | One codebase, simple admin control |

- **Explore**: gold heritage carousel (most ordered, discount, events, offers, managed in admin), tabs **Menu, Bites, Henna, Rides**, category chips, search, item cards with real photos. Sold-out items are greyed.
- Bites: Luqaimat AED 25 per plate, Regag plain 20, Regag with cheese and Omani chips 25, Regag Nutella 25 per piece.
- Henna painting: AED 50 per hand.
- Rides: horse riding 15/30/45 min, pony and camel rides 10/20 min, Arabian horse stud tour.
- **Stock / sold out**: marking an item sold out hides it from guest and staff menus at once (shared SOLD set).
- **Settings**: cash limit, PIN limit, late-order warning, ride skip time, stages (Stage 2 Queues, Stage 3 Growth switches).
- Prices are always computed on the server from the catalog.
- Prices include 5% VAT.
- Wallet PIN needed above AED 200 for staff manual orders (sample).
- Cash top-up limit without a manager AED 2,000 (sample).
- 1 point per AED paid from the wallet, highlighted on every order.

From `docs/development-standards.md` (owner's standards):

- Database: changes only through migrations; every table has Row Level Security; indexes for columns used in filters; money stored as integer fils (1 AED = 100 fils).
- Business settings that change often (PIN limit, cash limits, points rate, referral amounts, feature switches) live in a database settings table editable from the admin panel, not in code.

From `blueprint/context/decisions.md`:

- | 2026-12-21 | Starting settings (samples, editable in admin) | 1 point per AED; wallet PIN above AED 200; manager needed for cash top-ups above AED 2,000; paid credit never expires, bonus credit expires after 30 days. |
- | 2026-12-21 | Late-order warning | 15 minutes. |
- | 2026-12-21 | Backend environments | Two: `local` (Supabase in Docker on the Mac, for building and testing) and `live` (the hosted Supabase project, for deployment and use from anywhere). Every change is tested on local first, then moved to live with migrations and function deploys. Replaces the earlier dev/staging/prod plan; staging can be added later. |

## In scope

- `supabase/` project created with the CLI (`supabase init`), config for local, migrations, `seed.sql`, pgTAP tests, README.
- `.mcp.json` (Supabase MCP for Claude Code on the Mac) and the Supabase agent skills, already added on this branch.
- Environments renamed in the app config: `local` and `live` (`env/local.example.json`, `env/live.example.json`; `AppEnvironment { local, live }`).
- Tables: `profiles`, `menu_items`, `activities`, `activity_options`, `promos`, `settings`.
- Helper functions in a private (not exposed) schema to read the caller's `user_type`.
- A trigger that creates a `guest` profile for every new sign-in user.
- RLS policies and explicit grants for every table.
- Seed data: the 13 menu items, 5 activities with their options and 6 promos from `catalog_fixtures.dart`, and the sample settings.
- `docs/api.md` (tables and who may read or write them), `docs/architecture.md` backend section.

## Out of scope

- Wallet and points ledgers, balances, idempotent money functions, audit log (feature 14).
- Email code sign-in, Resend, role routing in the app (15).
- Stripe, top-up packages table (16). The four packages stay in the app's fixtures until then.
- Orders, tickets, pricing function (17); Realtime and push (18).
- Swapping the app's static repositories for Supabase ones (19).
- Kitchen sold-out RPC, staff guest search, admin user_type change and menu editing screens (20 to 22). This feature only adds the `sold_out` column and admin write policies.
- Photo uploads to Storage: `photo` stays the app's bundled asset key until the admin menu screen (22).
- Referral codes and coming-soon venues (Stage 2 and 3; coming-soon stays static in the app).
- Applying anything to `live`: the user runs the push commands after local passes (see Build step 7).

## Build loop

`workflow.stepReview` is `feature`: build all steps, then one review at the end. Checkpoint commits are disabled; `/complete` makes the final commit. For each step: write the SQL or code, run the step's check, move on only when it passes.

## Build steps

1. [x] **Supabase project folder and environments.** Run `supabase init` in the repo root; keep the generated config, set the project id to `al-marmoom-oasis`. Rename `env/dev.example.json` to `env/local.example.json` (URL `http://127.0.0.1:54321`, placeholder publishable key) and `env/prod.example.json` to `env/live.example.json` (`https://yfqcponscwduapjpmilh.supabase.co`, placeholder key); delete `env/staging.example.json`. Change `AppEnvironment` to `{ local, live }` with default `local`; update `apps/oasis_app/README.md` and `docs/architecture.md` run commands to `env/local.json`.
   - Done when: `supabase/config.*` and `supabase/migrations/` exist; `flutter analyze` is clean; a Dart test shows `AppConfig.fromEnvironment()` falls back to `AppEnvironment.local`; `git check-ignore env/local.json env/live.json` lists both.
2. [x] **Profiles and roles.** Migration: enum `user_type` (`guest`, `staff`, `kitchen`, `admin`); table `public.profiles` (`id uuid` primary key references `auth.users` on delete cascade, `email text not null`, `full_name text`, `mobile text`, `user_type user_type not null default 'guest'`, `created_at`, `updated_at`); trigger on `auth.users` insert that creates the profile with `user_type = 'guest'` and the user's email (never reading `raw_user_meta_data` for the role); schema `private` with `private.current_user_type()` (security definer, `search_path = ''`, returns the caller's `user_type` or null) and `private.is_admin()`. RLS: a signed-in user selects and updates only their own row; column grants let them update only `full_name` and `mobile`; admins select all rows; `anon` gets nothing.
   - Done when: pgTAP tests pass for: new auth user gets a `guest` profile; user A cannot read user B's profile; user A updating their own `user_type` fails with a permission error; admin reads every profile; `anon` reads no profiles.
3. [x] **Catalog tables.** Migration: enums `menu_category` (`mains`, `sides`, `drinks`, `bites`), `activity_kind` (`ride`, `tour`, `henna`), `promo_action` (`open_item`, `add_deal`, `open_rides`, `open_activity`, `notify`). Tables `menu_items` (`id text` slug primary key, `name`, `price_fils integer not null check (price_fils >= 0)`, `category`, `description`, `art`, `photo`, `unit_label`, `tags text[]`, `sample_price boolean`, `sold_out boolean default false`, `active boolean default true`, `sort_order`, timestamps); `activities` (`id text`, `name`, `kind`, `station`, `description`, `art`, `photo`, `unit_label`, `unit_name default 'rider'`, `wait_minutes default 5`, `sold_out`, `active`, `sort_order`); `activity_options` (`id` identity, `activity_id` references `activities` on delete cascade, `minutes integer null`, `price_fils integer not null check >= 0`, unique (`activity_id`, `minutes`)); `promos` (`id` identity, `tag`, `title`, `subtitle`, `cta`, `art`, `photo`, `action`, `target_id`, `active`, `sort_order`). Indexes on the filter columns (`category`, `active`, `activity_id`). RLS: `anon` and `authenticated` select only `active` rows (sold-out rows stay readable so the app can grey them); only admins insert, update and delete.
   - Done when: pgTAP tests pass for: a guest reads active items including a sold-out one; a guest cannot read an inactive item; a guest's insert or update is denied; an admin can update a price; a negative price is rejected.
4. [x] **Settings table.** Migration: `settings` (`key text` primary key, `value jsonb not null`, `description text`, `sample boolean not null default true`, `updated_at`, `updated_by uuid`). RLS: authenticated users select; only admins update; nobody inserts or deletes through the API (new keys come by migration). The starting values are inserted by this migration (not `seed.sql`), so live always has them.
   - Done when: pgTAP tests pass for: a guest reads settings; a guest's update is denied; an admin's update succeeds.
5. [x] **Seed data.** `supabase/seed.sql` with the 13 menu items, 5 activities and their options, 6 promos copied from `catalog_fixtures.dart` (same ids, prices in fils, same photo and art keys), and the settings rows (inserted by the settings migration so live always has them), each with `sample = true`: `points_per_aed` 1, `wallet_pin_above_fils` 20000, `cash_top_up_manager_above_fils` 200000, `vat_percent` 5, `late_order_warning_minutes` 15, `ride_skip_minutes` 10 (from the rides flow: "Not here after 10 min"), `bonus_credit_expiry_days` 30.
   - Done when: a pgTAP test counts 13 menu items, 5 activities, 6 promos; `Luqaimat` is 2500 fils and Henna painting has one option of 5000 fils; `points_per_aed` is 1, `wallet_pin_above_fils` is 20000, `cash_top_up_manager_above_fils` is 200000, `late_order_warning_minutes` is 15 and `bonus_credit_expiry_days` is 30.
6. [x] **Security check.** Run Supabase's security and performance advisors locally; every table in `public` has RLS on; no `security definer` function in `public`; functions set `search_path`.
   - Done when: advisors report no errors, and a pgTAP test asserts RLS is enabled on every `public` table.
7. [x] **Docs and the push to live.** `supabase/README.md`: start local (`supabase start`), reset with seed (`supabase db reset`), run tests (`supabase test db`), and the three steps to bring `live` up to date (`supabase link --project-ref yfqcponscwduapjpmilh`, `supabase db push --dry-run`, then `supabase db push --include-seed` the first time only). `docs/api.md` lists each table, its columns and who may read or write it. `docs/architecture.md` gets a short backend section. Update `AGENTS.md` commands.
   - Done when: the README commands match the CLI's `--help` output; `graphify update .` runs; the user (not the AI) runs the live push after reviewing the dry run.

## Files / areas

- `supabase/config.*`, `supabase/migrations/*.sql` (created with `supabase migration new`), `supabase/seed.sql`, `supabase/tests/database/*.test.sql`, `supabase/README.md`
- `env/local.example.json`, `env/live.example.json` (renamed), `env/staging.example.json` (removed)
- `packages/oasis_core/lib/src/config/app_config.dart`, `packages/oasis_core/test/core_test.dart`
- `apps/oasis_app/README.md`, `docs/architecture.md`, `docs/api.md` (new), `AGENTS.md`
- `.mcp.json`, `.claude/skills/supabase*`, `skills-lock.json` (already on the branch)

## Data / contracts

- Money: integer fils everywhere (`price_fils`, settings ending `_fils`). AED 25 = 2500.
- Ids: catalog ids are the fixtures' text slugs so the app's photo and art keys and later order lines match; options and promos use identity ids.
- Trusted role source: `public.profiles.user_type`, read through `private.current_user_type()`. Never `user_metadata` or anything the client sends.
- `user_type` changes only by an admin, through a function added in feature 22; this feature blocks it for everyone else by column grants.
- The app reads catalog and settings with the publishable key under RLS; no client writes to the catalog except admins.
- Timestamps `timestamptz default now()`; `updated_at` maintained by one shared trigger function.

## Testing

- pgTAP tests in `supabase/tests/database/`, run by `supabase test db` on the Mac.
- In the AI's workspace, Supabase's Docker images cannot be downloaded, so the AI runs the same migrations, seed and tests on a plain Postgres 16 with pgTAP and minimal stand-ins for `auth.users`, `auth.uid()` and the `anon`, `authenticated` and `service_role` roles. This proves the SQL and RLS rules, not the full Supabase stack; the user confirms with `supabase db reset` and `supabase test db` on the Mac before pushing to live.
- Dart: `flutter test` in `packages/oasis_core` and `apps/oasis_app` stay green after the environment rename.

## Notes for the AI

- Use the Supabase skills (`supabase`, `supabase-postgres-best-practices`) and check current docs before relying on CLI or config details; CLI 3.x writes `config.jsonc`.
- Do not connect to or change the `live` project. Only the user runs `supabase link` and `supabase db push`.
- Policies: `to authenticated` plus an ownership or role predicate; wrap `auth.uid()` as `(select auth.uid())`; updates get both `using` and `with check`.
- Explicit `grant` statements per table, because the project was created with automatic API grants off.

## Completion notes

- Applied to live (`yfqcponscwduapjpmilh`, Postgres 17.12) on 21 Dec 2026 through the dashboard SQL editor in one transaction, with each migration recorded in `supabase_migrations.schema_migrations`, at the owner's request (the AI owns Supabase changes; see decisions). Not run through `supabase db push`.
- Checked on live: 6 public tables with RLS, 24 policies, 13 menu items, 5 activities, 9 options, 6 promos, 7 settings, both auth triggers; a rolled-back test with two real auth users confirmed guest profile creation, own-row visibility, blocked role change and blocked catalog/settings writes.
- Security advisor: 0 errors, 0 warnings after migration `20261221071704_harden_rls_auto_enable` (revokes EXECUTE on Supabase's `rls_auto_enable()` event-trigger function). Performance advisor: 0 warnings, 5 info (indexes unused while the database is empty).
- Local Supabase stack (`supabase start`, `supabase test db`) not yet run on the Mac; the pgTAP suite (58 tests) ran on Postgres 16 with stand-ins.

