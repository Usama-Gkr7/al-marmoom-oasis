# Architecture

Follows `docs/development-standards.md` and `docs/brand-guide.md`.

## Repository layout

```
pubspec.yaml            Dart workspace (one `flutter pub get` for everything)
apps/oasis_app/         Flutter app: guest (and later staff) - iOS, Android, web
packages/oasis_core/    Pure Dart: models, business rules, repositories, static fixtures, errors, config
packages/oasis_ui/      Design system: tokens, theme, bundled fonts, logo, reusable widgets
env/                    Example environment files: local and live (real ones are git-ignored)
supabase/               Backend: config, migrations, seed data, database tests, Edge Functions
```

## Layers and data flow

```
Widget (features/<f>/presentation)  -> shows state, forwards taps
  -> Riverpod provider / Notifier   (core/providers)  -> UI and session state
    -> Repository interface         (oasis_core)      -> CatalogRepository, AuthRepository, WalletRepository, OrderRepository
      -> Implementation             StaticBackend today; Supabase repositories in Part C
```

- Business rules live in `oasis_core/src/domain` (money in fils, VAT, points, tiers, cart) and are unit tested.
- Widgets never call a backend, never compute prices or points themselves, and never use raw colours or font sizes.
- Every repository throws only `AppFailure` subtypes; screens show `friendlyMessage(error)` and offer a retry.
- Money actions take an idempotency key (`newIdempotencyKey()`), so a retry never charges or credits twice.

## State (Riverpod)

| Provider | What it holds |
|---|---|
| `sessionProvider` | onboarding done, email waiting for a code, signed-in profile |
| `walletProvider` / `walletSummaryProvider` | balance, points and ledger (stream) |
| `ordersProvider` / `activeOrderCountProvider` | live orders (stream) and the nav badge |
| `cartProvider` | cart lines and the place-order action |
| `menuProvider`, `activitiesProvider`, `promosProvider`, `comingSoonProvider`, `soldOutProvider` | catalog |
| `exploreFilterProvider` | Explore tab, category and search, so Home and offers can switch it |
| `routerProvider` | go_router with sign-in guard |

## Routes

`/splash` -> `/onboarding` -> `/sign-in` -> `/verify` -> `/details` -> `/ready` -> `/top-up` -> `/pay` -> `/explore`.
Shell tabs: `/home`, `/explore`, `/orders`, `/profile`. Full-screen: `/review`, `/order-placed`, `/top-up`, `/pay`, `/my-qr`, `/invite`.
Signed-out guests are redirected to `/sign-in`.

## Static data (Part A)

`StaticBackend` (oasis_core) keeps wallet, orders and accounts in memory and moves orders through Paid, Cooking, Ready and Served on timers, like the kitchen will. Demo sign-in code: `482913`. Part C replaces `staticBackendProvider` with Supabase repositories; screens do not change.

## Running

```
flutter pub get                                   # from the repository root
cd apps/oasis_app
flutter run --dart-define-from-file=../../env/local.json
flutter run -d chrome --dart-define=DEMO_SEED=true   # signed-in demo with balance and live orders
flutter test                                      # app flow test
cd ../../packages/oasis_core && dart test         # business rule tests
```

## Backend (Supabase)

Two environments (decided 21 Dec 2026): **local** runs the whole Supabase stack in Docker on the Mac
(`supabase start`) for building and testing; **live** is the hosted project `yfqcponscwduapjpmilh`.
The database changes only through files in `supabase/migrations/`; a change reaches live with
`supabase db push --remote` after it passes on local. Nobody edits the live database by hand.

- **Who may do what** comes from `profiles.user_type` (`guest`, `staff`, `kitchen`, `admin`), read
  through `private.current_user_type()` in every access rule. The app never sends its own role.
- **Reads** go straight to tables, limited by Row Level Security. **Money and shared changes** go
  through database functions and Edge Functions only (features 14 to 17).
- **Prices** live in the catalog tables in fils and are the only prices the server trusts.
- **Settings** (points rate, PIN and cash limits, timers) live in the `settings` table.

Tables, columns and access rules: `docs/api.md`. Commands: `supabase/README.md`.
