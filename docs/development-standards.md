# Development standards

These rules apply to every line of code in the Al Marmoom Oasis project, from the first feature on. They were set by the project owner before development started. When an add-on (Ponytail, Karpathy guidelines, ECC, Blueprint) seems to say something different, these standards win; the add-ons decide only how much code to write and in what order.

## 1. Clean folder structure

One repository (monorepo) with the apps, shared packages and backend side by side:

```
al-marmoom-oasis/
  apps/
    oasis_app/          Flutter app: guest + staff (role-based screens), iOS, Android, web
    kitchen_web/        Flutter web: kitchen board
    admin_web/          Flutter web: admin panel
  packages/
    oasis_core/         shared models, API client, repositories, errors, config loading
    oasis_ui/           shared design system: theme, tokens, reusable widgets
  supabase/
    migrations/         database schema changes, in order
    functions/          Edge Functions, one folder each
      _shared/          shared code for Edge Functions (auth, errors, responses)
    tests/              database tests (pgTAP)
    seed.sql            demo data for local development
  env/                  example environment files only (real ones are git-ignored)
  docs/                 project docs, architecture, API reference, decisions
  blueprint/            AI Blueprint plans and feature history
  prototype/            clickable HTML prototype (reference only, not app code)
```

Inside each Flutter app, code is organised **by feature**, each split into layers:

```
lib/
  main.dart                 entry point only: load config, start app
  app/                      app widget, router, top-level providers
  core/                     app-wide config, theme hookup, routing helpers, error display
  features/
    wallet/
      data/                 talks to Supabase or APIs: data sources, DTOs, repository implementations
      domain/               business logic: entities, rules, services (plain Dart, no Flutter imports)
      presentation/         screens, feature widgets, controllers/providers (UI state only)
    orders/
    explore/
    ...
```

- A feature folder holds everything for that feature; no cross-feature reaching into another feature's `data/` or `presentation/`. Shared things move to `packages/oasis_core` or `packages/oasis_ui`.
- A `domain/` folder is created only when the feature has real business rules. Thin features may have only `data/` and `presentation/`.
- Tests mirror `lib/` under `test/` (for example `test/features/wallet/domain/top_up_rules_test.dart`).

## 2. Business logic separated from UI

- Widgets only display state and forward user actions. No Supabase calls, price maths, points calculation, validation rules or formatting logic inside widgets.
- Business rules live in `domain/` as plain Dart (testable without Flutter). Data access lives in `data/` behind a repository interface.
- Money logic stays on the server (Postgres functions or Edge Functions). The app may show an estimate, but the server's numbers are the truth.
- Flow: Widget -> Controller/Provider -> Repository -> Data source (Supabase/API). Never skip a layer from the UI.

## 3. No duplicate or dead code

- Before writing anything, search for an existing widget, helper, model or function (Graphify first: `graphify query`, then `graphify def`/`callers`). Reuse it.
- Code that appears twice is extracted on its second use into the feature (if one feature) or a shared package (if several).
- Remove code that your change makes unused. In files you touch for a task, remove dead code too and mention it in the summary. Wider clean-ups are their own task (`/ponytail-debt` lists candidates).
- No commented-out code, unused imports, unused parameters or unused packages in `pubspec.yaml`. `flutter analyze` must be clean.

## 4. Consistent naming

| Thing | Convention | Example |
|---|---|---|
| Dart files and folders | snake_case | `wallet_repository.dart` |
| Classes, widgets, enums, typedefs | PascalCase | `WalletCard`, `OrderStatus` |
| Variables, functions, parameters | camelCase | `topUpAmount`, `placeOrder()` |
| Constants | camelCase (Dart style) | `maxCashTopUp` |
| Private members | leading underscore | `_formatPrice()` |
| Riverpod providers | `<name>Provider` | `walletBalanceProvider` |
| Controllers / notifiers | `<Feature>Controller` | `CheckoutController` |
| Repositories | `<Thing>Repository` (interface), `Supabase<Thing>Repository` (implementation) | `OrderRepository` |
| Screens / widgets | `<Name>Screen`, `<Name>Card`, `<Name>Sheet` | `ExploreScreen`, `TopUpSheet` |
| Database tables, columns | snake_case, plural tables | `wallet_ledger`, `created_at` |
| Postgres functions (RPC) | snake_case verb first | `pay_and_place_order` |
| Edge Functions | kebab-case | `stripe-webhook`, `create-top-up` |
| Error codes | UPPER_SNAKE_CASE | `INSUFFICIENT_BALANCE` |
| Environment variables | UPPER_SNAKE_CASE | `SUPABASE_URL` |
| Git branches | `feature/<short-name>`, `fix/<short-name>` | `feature/card-top-up` |

## 5. Proper error handling everywhere

- One error model in `packages/oasis_core`: a sealed `AppFailure` class (for example `NetworkFailure`, `AuthFailure`, `ValidationFailure`, `InsufficientBalance`, `ServerFailure`, `UnknownFailure`) with a stable `code` and a user-friendly message.
- Repositories catch every exception from Supabase, HTTP, Stripe or parsing and turn it into an `AppFailure`; nothing raw reaches the UI. Return results as `Result<T>` (success or failure) or throw only `AppFailure`, consistently across the codebase.
- Every screen handles loading, empty, error and success states. Errors show a short, friendly message with a retry where it makes sense; never a stack trace or raw server text.
- No empty `catch` blocks and no swallowed errors. Unexpected errors go to Sentry with context (feature, user id, never card data or tokens).
- Server side: every Edge Function and Postgres function validates its input, returns the standard error shape (section 10), and never leaves a half-finished money change (one transaction per money action).
- A failed payment, top-up or order always leaves the balance unchanged and says so clearly.

## 6. Environment config separated from code

- No URLs, keys, IDs or limits hard-coded in Dart or TypeScript.
- Two environments: `local` (Supabase running in Docker on the developer's Mac via `supabase start`, Stripe test mode) for building and testing, and `live` (the hosted Supabase project) for deployment. Changes reach `live` only after they pass on `local`, through migrations (`supabase db push`) and `supabase functions deploy`, never by editing the live database by hand. A separate `staging` project can be added later if needed.
- Flutter reads config with `--dart-define-from-file=env/<env>.json` into one typed `AppConfig` class in `oasis_core`; the rest of the code asks `AppConfig`, never the environment directly.
- Only `env/*.example.json` files are committed, with placeholder values. Real `env/local.json`, `env/live.json` and any `.env` files are git-ignored.
- Edge Function secrets (Stripe secret key, webhook secret, service role key, Resend key) are set with `supabase secrets set` and read from the environment at runtime. They never appear in the app or in git.
- Business settings that change often (PIN limit, cash limits, points rate, referral amounts, feature switches) live in a database settings table editable from the admin panel, not in code.

## 7. Reusable, modular components

- `packages/oasis_ui` is the design system: theme and tokens (black, royal gold, neutrals, Plus Jakarta Sans, spacing, radius, motion) plus reusable widgets such as `OasisButton`, `PriceTag`, `PointsBadge`, `WalletCard`, `ItemCard`, `StatusChip`, `EmptyState`, `ErrorView`, `LoadingView`, `OasisBottomNav`.
- Feature screens are built from these widgets. A widget used by two or more features moves to `oasis_ui`.
- Widgets take data and callbacks as parameters and hold no business logic, so they can be shown in isolation and tested.
- Colours, font sizes and spacing always come from the theme tokens, never raw values in widgets.

## 8. Proper state management

- **Riverpod** is the one state-management approach for all three Flutter apps (recommended default; confirm in the first feature spec and record it in `blueprint/context/decisions.md`).
- Providers live in each feature's `presentation/` (UI state) or in `oasis_core` (shared state such as the signed-in user, user_type and wallet balance).
- Async data uses `AsyncValue` so loading, error and data states are always handled.
- Live data (order status, kitchen board, balances, queues) comes from Supabase Realtime streams exposed through providers, not ad-hoc listeners in widgets.
- No global mutable variables and no `setState` for anything beyond purely local widget state (for example an animation or a text field).

## 9. Documented codebase

- `README.md` in the root, in each app and in each package: what it is, how to run it, how to test it.
- `docs/architecture.md`: the layers, folder structure and data flow (kept current when they change).
- `docs/api.md`: every Postgres function and Edge Function with input, output and error codes.
- `docs/decisions/`: one short decision record for each important technical choice (state management, routing, payments flow).
- Public classes and functions get a one-line `///` doc comment saying what they are for; comments inside code explain why, not what.
- After adding or changing docs or code, update the Graphify map (`graphify update .` for code, `/graphify . --update` for docs).

## 10. Scalable API structure

- **Reads**: the apps read through Supabase with Row Level Security, via repositories.
- **Writes that move money or change shared state** go through server functions only: Postgres functions (RPC) for single-transaction database logic (`pay_and_place_order`, `credit_cash_top_up`) and Edge Functions for anything involving outside services (`stripe-webhook`, `create-top-up`, `send-receipt`).
- Every Edge Function uses the same structure from `supabase/functions/_shared/`: authenticate the caller, check `user_type`, validate input, run, and respond with one shape:
  - success: `{ "data": { ... } }`
  - failure: `{ "error": { "code": "INSUFFICIENT_BALANCE", "message": "Not enough balance", "details": { ... } } }`
  with a matching HTTP status (400 validation, 401/403 auth, 404, 409 conflict or duplicate, 500 server).
- Every money write takes an `idempotency_key` so retries never charge or credit twice.
- Function and endpoint names describe the action (`create-top-up`, not `topup2`). Breaking changes get a new version (`create-top-up-v2`) while old app versions are still in use.
- The Dart API client in `oasis_core` is the only place that knows URLs, headers and the response shape; it turns error codes into `AppFailure` types.
- Database: changes only through migrations; every table has Row Level Security; indexes for columns used in filters; money stored as integer fils (1 AED = 100 fils).
