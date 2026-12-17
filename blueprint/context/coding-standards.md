# Coding Standards

> Al Marmoom Oasis stack: Flutter (Dart) apps, Supabase (Postgres, Auth, RLS,
> Edge Functions, Realtime), Stripe. Detailed Dart rules live in
> `.claude/rules/ecc/dart/` and the `ecc-dart-flutter-patterns` skill; project rules
> live in `CLAUDE.md`. This file is the short version the Blueprint skills read.

## Dart and Flutter

- Follow `analysis_options.yaml` (flutter_lints); `flutter analyze` must be clean
- Null safety everywhere; no `!` on values that can really be null
- Prefer `const` widgets; keep widgets small and split by screen section
- One state approach across the app (decide in the first feature spec and record it in `blueprint/context/decisions.md`)

## Money and security

- Wallet and points balances change only in server functions (Postgres functions or Edge Functions) with an idempotency key
- The app never sends prices, totals or balances that the server trusts; the server prices from the catalog
- Every table has Row Level Security; guests read only their own rows; staff, kitchen and admin access follows `user_type`
- Secrets never ship in the app; the service role key is server-only
- Every money action writes an audit log row

## File Organization

- Full structure and all ten owner standards: `docs/development-standards.md` (they win over anything here)
- Monorepo: `apps/oasis_app` (guest + staff), `apps/kitchen_web`, `apps/admin_web`, `packages/oasis_core`, `packages/oasis_ui`, `supabase/`
- Inside apps: `lib/features/<feature>/data|domain|presentation`, `lib/core/`, `lib/app/`
- Business logic in `domain/` (plain Dart), data access behind repositories in `data/`, widgets in `presentation/` only display state
- State management: Riverpod; config: typed `AppConfig` from `env/<env>.json`; errors: `AppFailure`
- `supabase/migrations/` for schema, `supabase/functions/<kebab-name>/` for Edge Functions with `_shared/` helpers

## Naming

- Files and folders: snake_case; classes and widgets: PascalCase; variables and functions: camelCase
- Database tables and columns: snake_case, plural table names

## Styling

- Follow `docs/brand-guide.md` exactly: colours, fonts (bundled Plus Jakarta Sans, Reem Kufi), logo, radius, glass surfaces, motion
- All values come from `packages/oasis_ui` tokens; no raw colours, sizes or font names in widgets
- Light theme first; dark theme comes in Stage 2 through the same tokens
- Match the screens in `prototype/index.html`

## Database

- Schema changes only through migrations; never edit a migration that has run
- Money columns use integer fils (1 AED = 100 fils) or numeric, never floating point

## Data Fetching

- Read through the Supabase client with RLS; live screens use Realtime subscriptions
- Writes that move money call a server function, never a direct table insert

## Error Handling

- Show a short, friendly message; never show raw errors to guests
- A failed payment or top-up leaves the balance unchanged and says so
- Log unexpected errors to Sentry

## Testing

The blueprint installs no test runner; testing is opt-in at the project level,
because the overlay can't know your stack. Adding unit testing is an explicit
setup task the AI can do through the normal workflow, either as a build-plan item
or with `/tests`. The setup should choose the stack-native runner, wire the
scripts or commands, add a small example test, and update the Commands section
of `AGENTS.md`.

When `AGENTS.md` declares a `Verify` command, treat it as the umbrella automated
gate. It combines only the checks this project actually has, in this order when
available: typecheck, tests, then build. The command does not enable an absent
test runner or replace focused evidence. It gives local work and optional CI one
exact command to run. `/ci` owns Verify and CI setup. `/tests` adds the real test
command to Verify when it already exists, but never creates CI only because
testing was configured.

**The opt-in switch is one signal: a `test` command in the Commands section of
`AGENTS.md`.** Declare one and **tests become a gate for logic-bearing steps**,
not an optional extra; leave it out and the loop verifies logic with the evidence
it already uses (run it, a screenshot, the build). Adding the runner is itself a
deliberate step, never a silent mid-step install. This is the single definition
of the switch; the skills and `ai-interaction.md` only point back here.

- **What to test (the scope rule):** pure logic where a wrong answer is possible -
  parsers, formatters, validators, id/slug builders, server actions. These have
  assertable inputs and outputs and real edge cases (empty, missing, malformed).
- **What not to test:** UI components and integration-level surfaces (render or
  export routes, anything driving a real browser or external service). Verify those
  with a screenshot and the build, not brittle unit tests.
- **The gate (when a runner is configured):** a build step that adds in-scope logic
  must ship a passing test in the same reviewable diff. The project's test command
  must be green before the step is approved, before any checkpoint commit, and
  before `/complete` merges. UI and integration-only steps are exempt and ride on
  screenshot plus build evidence.
- **When it's named:** the `/feature` spec's Testing section predicts the coverage,
  `/implement` writes the test with the step, and if a step surfaces logic the spec
  didn't foresee, add a focused test then.
- An empty suite should fail, not pass, so "no tests ran" never looks like "passed".
- Dart tests live under `test/` mirroring `lib/` (for example `test/wallet/ledger_test.dart`); database tests for Postgres functions live under `supabase/tests/`.
- Run them via the project's test command (see Commands in `AGENTS.md`), not a
  hardcoded tool name.

Stack binding: Flutter and Dart use `flutter test` (package:test and flutter_test), with fakes for Supabase and Stripe clients; Postgres functions use pgTAP via `supabase test db`; Edge Functions use `deno test`. Money logic (ledger, pricing, points, referrals, Row Level Security) always ships with a test, even before a runner is declared.

## Browser Verification

For UI and integration behavior, prefer real browser evidence over reading the
code and assuming it works.

- Browser automation is separately opt-in through `/tests browser`. That setup
  reuses a compatible runner or prefers Playwright for supported projects, then
  documents the exact command as `Browser tests` in `AGENTS.md`.
- When `Browser tests` is declared, add focused coverage for stable behavioral
  done-whens when it is proportionate, and run the documented command during
  `/check`. Do not assume it proves visual fidelity, real authenticated-profile
  behavior, browser chrome, or another claim the test does not observe.
- If no Browser tests command is declared, do not add a runner silently in the
  middle of an unrelated feature. Use the available dev server, browser
  screenshots, build output, API output, or manual evidence instead.
- Browser tests are not part of the default Verify command or CI unless the user
  separately chooses that slower gate.
- Browser evidence is especially important for flows that click, type, submit,
  navigate, download files, render complex layouts, or depend on client-side
  state.

## Code Quality

- No commented-out code unless specified
- No unused imports or variables
- Keep functions under 50 lines when possible

## Comments

Write code that explains itself; comment only what the code cannot say.
Over-commenting is a common AI tell, so resist it.

- Comment the **why**, not the **what**. Delete any comment that restates the code.
- No banner/header blocks, section dividers, or step-by-step narration of obvious
  code. A file does not need a comment announcing each region.
- A comment earns its place only when it captures something the code can't: a
  non-obvious decision, a gotcha or workaround, why a value is what it is, or a
  link to a spec or issue.
- Prefer self-documenting names and small functions over explanatory comments.
- Keep doc comments minimal: a one-line purpose on an exported type or function is
  plenty; don't write JSDoc that just repeats the signature.
- When in doubt, leave the comment out.

## Writing

- No em dashes (U+2014) in generated content: docs, comments, commit messages,
  READMEs, specs. They read as AI-generated.
- Use a hyphen for `term - description` separators; rephrase prose with commas,
  parentheses, or a colon. Avoid en dashes and the ellipsis character too.
