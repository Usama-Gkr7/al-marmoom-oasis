# Feature: Wallet ledger

**From build-plan:** feature 14
**Build attempt:** 1
**Branch:** feature/wallet-ledger (from `stage1-backend`, merged back into `stage1-backend`)

## Goal

The money record every later feature writes into: an append-only wallet ledger and points ledger, balances worked out from them, the database functions that are the only way to add or take money or points (each with an idempotency key, so a retry never charges or credits twice), an audit log row for every money action, and one error format the app can rely on. Guests read only their own history; nobody can edit or delete a line. No screen changes: the app stays on static data until feature 19.

## Requirements

From `docs/prototype-guide.md`:

- Money in: Stripe top-up in the app, or cash entered by staff. Money out: wallet only.
- Wallet is an append-only ledger; balance is derived; every money change runs in a server function with an idempotency key.
- 1 point per AED paid from the wallet, highlighted on every order.
- Points are kept in a separate points ledger. Spending points is Stage 3.
- bonus credit expires after 30 days and cannot be cashed out.

From `docs/development-standards.md`:

- **Writes that move money or change shared state** go through server functions only: Postgres functions (RPC) for single-transaction database logic (`pay_and_place_order`, `credit_cash_top_up`) and Edge Functions for anything involving outside services (`stripe-webhook`, `create-top-up`, `send-receipt`).
- failure: `{ "error": { "code": "INSUFFICIENT_BALANCE", "message": "Not enough balance", "details": { ... } } }`
- Every money write takes an `idempotency_key` so retries never charge or credit twice.
- Database: changes only through migrations; every table has Row Level Security; indexes for columns used in filters; money stored as integer fils (1 AED = 100 fils).

From `blueprint/context/coding-standards.md`:

- Every money action writes an audit log row

From `blueprint/context/decisions.md`:

- | 2026-12-21 | Starting settings (samples, editable in admin) | 1 point per AED; wallet PIN above AED 200; manager needed for cash top-ups above AED 2,000; paid credit never expires, bonus credit expires after 30 days. |
- | 2026-12-21 | Wallet spend order | Bonus credit is used first when a guest pays, then paid money. |
- | 2026-12-21 | Points on bonus credit | Points are earned only on the part paid with the guest's own (paid) money; bonus credit earns no points. |
- | 2026-12-21 | Wallet refunds | Staff/admin can refund paid money; done only by an admin and recorded; bonus credit is never refunded. Exact policy text later with finance. |
- | 2026-12-21 | Maximum wallet balance | AED 5,000 cap, stored as an editable setting. |
- | 2026-12-21 | Who changes Supabase | The owner hands Supabase to the AI: it makes all backend and database changes, including applying them to the live project, through migrations kept in the repo. Changes are tested before they reach live; the owner is told what changed. |

## In scope

- Tables `wallet_entries`, `points_entries`, `audit_log`; view `wallet_balances` (per user: paid, bonus, total, points).
- Internal functions in `private` that later features call: `private.credit_wallet`, `private.debit_wallet`, `private.award_points`.
- One public function now: `public.refund_wallet` (admin only).
- Setting `wallet_max_balance_fils` = 500000.
- Error convention for database functions and its codes in `docs/api.md`.
- Tests first (pgTAP), then the SQL; apply to live after local tests and review pass.

## Out of scope

- Who calls credit and debit: card top-up and the Stripe webhook (16), placing orders (17), staff cash top-up with PIN and manager limit (20), admin money reports (22).
- Bonus credit sources (referrals are Stage 2) and the job that expires unused bonus credit after 30 days. The ledger stores each bonus credit's expiry date now so that job can be added then.
- Spending points (Stage 3), tiers logic on the server.
- The Dart side: mapping these errors to `AppFailure` and reading balances in the app (19).
- Edge Function response helper `supabase/functions/_shared/` (16, the first Edge Function).

## Build loop

`workflow.stepReview` is `feature`: build all steps, one review at the end. Checkpoint commits are disabled; `/complete` makes the final commit. Money code: write the failing pgTAP test first, then the SQL (tdd-workflow), then an independent database and security review before live.

## Build steps

1. [x] **Ledgers and audit log.** Migration with enums `wallet_entry_kind` (`card_top_up`, `cash_top_up`, `bonus_credit`, `order_payment`, `refund`, `bonus_expiry`) and `points_entry_kind` (`earned`, `adjustment`). Tables:
   - `wallet_entries`: `id bigint identity`, `user_id uuid` → `profiles` (on delete restrict), `kind`, `paid_fils bigint`, `bonus_fils bigint` (signed: credits positive, debits negative; at least one non-zero), `bonus_expires_at timestamptz` (only on `bonus_credit`), `reference text` (order id, Stripe payment id, note), `idempotency_key text not null`, `created_by uuid`, `created_at`. Unique (`user_id`, `idempotency_key`). Index (`user_id`, `created_at desc`).
   - `points_entries`: same shape with `points integer` and its own unique (`user_id`, `idempotency_key`).
   - `audit_log`: `id`, `actor uuid`, `action text`, `target_user uuid`, `details jsonb`, `created_at`.
   - Append-only: a trigger rejects every UPDATE and DELETE on all three tables; no insert grant to `anon` or `authenticated`.
   - RLS: a guest selects only their own wallet and points entries; admins select all and the audit log; nobody else reads the audit log.
   - Done when: pgTAP passes for: a guest reads only their own entries; a guest cannot insert an entry (42501); an UPDATE or DELETE on an entry fails even for the table owner; an admin reads every entry and the audit log; a guest cannot read the audit log.
2. [x] **Balances.** View `wallet_balances` (`security_invoker = true`): per user `paid_fils`, `bonus_fils`, `balance_fils`, `points`, summed from the ledgers (bonus past its expiry still counts until the expiry job writes a `bonus_expiry` line, Stage 2). Setting `wallet_max_balance_fils` 500000 (sample).
   - Done when: pgTAP shows the view equals the sum of a user's entries, a guest sees only their own row, and the setting reads 500000.
3. [x] **Credit, debit and points functions** in `private` (security definer, `search_path = ''`, EXECUTE only for `service_role` and other server functions):
   - `credit_wallet(user_id, kind, paid_fils, bonus_fils, reference, idempotency_key, actor)`: amounts ≥ 0, at least one > 0; refuses if the new balance would exceed `wallet_max_balance_fils` (`WALLET_LIMIT_EXCEEDED`).
   - `debit_wallet(user_id, amount_fils, reference, idempotency_key, actor)`: takes bonus first, then paid; refuses if the balance is short (`INSUFFICIENT_BALANCE`) and writes nothing; returns the split (`paid_fils`, `bonus_fils`).
   - `award_points(user_id, paid_fils, reference, idempotency_key)`: points = floor(paid_fils / 100) × `points_per_aed`; nothing for bonus money.
   - All three: lock the user's wallet for the transaction (advisory lock on the user id), and on a repeated idempotency key return the first result without writing again; the same key with different amounts fails with `IDEMPOTENCY_CONFLICT`. Each writes an `audit_log` row.
   - Done when: pgTAP passes for: credit then debit leaves the right balance; a debit of AED 30 with AED 20 bonus and AED 50 paid uses 2000 bonus and 1000 paid; a debit larger than the balance fails with `INSUFFICIENT_BALANCE` and changes nothing; the same idempotency key twice writes one line and returns the same result; the same key with a different amount fails with `IDEMPOTENCY_CONFLICT`; a credit over AED 5,000 total fails with `WALLET_LIMIT_EXCEEDED`; `award_points` for 7950 paid fils gives 79 points and for bonus-only payment gives 0; guests and anon cannot execute any of them.
4. [x] **Refund (admin).** `public.refund_wallet(user_id, amount_fils, reason, idempotency_key)`: security definer with the admin check inside (`FORBIDDEN` for anyone else), refunds only paid money (`INSUFFICIENT_BALANCE` if paid balance is short; bonus never refunded), reason required (1 to 200 characters), writes a `refund` line with the reason and an audit row.
   - Done when: pgTAP passes for: an admin refunds AED 10 of paid money; a guest or staff member calling it gets `FORBIDDEN`; a refund larger than the paid balance fails even when bonus would cover it; a missing reason fails with `VALIDATION_FAILED`; a repeat key does not refund twice.
5. [x] **Error convention and docs.** Every function raises `raise exception using errcode = 'P0001', message = '<CODE>', detail = '<json details>', hint = '<plain message>'`, with codes `INSUFFICIENT_BALANCE`, `WALLET_LIMIT_EXCEEDED`, `IDEMPOTENCY_CONFLICT`, `FORBIDDEN`, `VALIDATION_FAILED`, `NOT_FOUND`. `docs/api.md` documents the tables, the view, `refund_wallet`, the internal functions and the codes with the matching HTTP status for Edge Functions (400, 403, 404, 409). Security and performance advisors clean.
   - Done when: a pgTAP test checks the error code and message shape for `INSUFFICIENT_BALANCE`; advisors show no new errors or warnings.
6. [x] **Live.** After local tests and an independent database and security review, apply the migrations to live with their migration-history rows, rerun a rolled-back money test on live (credit, debit bonus-first, idempotent repeat, refund) and the advisors.
   - Done when: live has the new tables, view and functions, the rolled-back test reports the expected numbers, and the security advisor shows 0 errors and 0 warnings.

## Files / areas

- `supabase/migrations/<ts>_wallet_ledger.sql`, `<ts>_wallet_functions.sql`, `<ts>_refund_wallet.sql`
- `supabase/tests/database/06_wallet_ledger.test.sql`, `07_wallet_functions.test.sql`, `08_refund.test.sql`
- `docs/api.md`, `supabase/README.md` (if commands change)

## Data / contracts

- Money: bigint fils, signed on ledger lines. Balance = sum of `paid_fils` + sum of `bonus_fils` for the user; neither part can go below 0, and the total cannot exceed `wallet_max_balance_fils`.
- Idempotency: the caller supplies a key (the app generates a UUID per action); unique per user per ledger.
- Trusted actor: `auth.uid()` for `refund_wallet`; internal functions receive `actor` from the server function that calls them, never from the app.
- Function results are JSON objects, for example `{"entry_id": 12, "paid_fils": -1000, "bonus_fils": -2000, "balance_fils": 4000}`.

## Testing

- pgTAP in `supabase/tests/database/`, written before the SQL; run on the AI's Postgres 16 stand-in and on live inside rolled-back transactions.
- No Dart changes.

## Notes for the AI

- Load the supabase and supabase-postgres-best-practices skills; tdd-workflow for money; database-reviewer and security-reviewer before live.
- Private functions are not reachable through the API; revoke EXECUTE from public, anon and authenticated.
- Use `(select auth.uid())` in policies; set `search_path = ''` on every function.
- Live changes through the dashboard SQL editor, recorded in `supabase_migrations.schema_migrations`, as in feature 13.

## Changes during build (after independent security and database review)

- Points are awarded inside `private.debit_wallet` from the own money it just took (key `pts:<payment key>`), so they cannot be forged or lost; the separate `award_points` function was dropped.
- Expired bonus never counts: spendable bonus = least(bonus balance, unexpired bonus credits), in `wallet_total` and the view. The Stage 2 job only records it.
- New constraints: top-ups carry no bonus; bonus credit always has an expiry; refunds and expiry lines touch one kind of money only; earned points are positive.
- Errors use SQLSTATE `PT400`, `PT403`, `PT404`, `PT409` (the Data API's status), message = code, hint = plain text, detail = JSON.
- The balances view reads one guest's lines at a time (LATERAL) with covering indexes.
- Settings get upper bounds so an admin typo cannot break the money functions; amounts are capped before any arithmetic.
- `refund_wallet` is not granted to `service_role` (no signed-in admin there).
- Account deletion: ledger lines restrict hard-deleting a guest with money history; the delete-account feature must anonymise (keep the sign-in row banned, blank the profile) and settle the balance first.

## Completion notes

- Applied to live on 21 Dec 2026 through the dashboard SQL editor in one transaction (migrations 20261221073612, 20261221073613, 20261221073657, recorded in `supabase_migrations.schema_migrations`).
- Rolled-back test on live: top-up 50 then +20 bonus = 70; pay 30 took 20 bonus + 10 own money, 10 points, balance 40; repeat changed nothing (3 lines); overspend gave INSUFFICIENT_BALANCE / PT409; guest saw only their own balance (40 / 10 points); guest refund FORBIDDEN; guest direct credit and ledger update 42501; admin refund of 10 left 30; 4 audit rows. No test users left.
- Advisors on live: security 0 errors, 0 warnings, 0 info; performance 0 errors, 0 warnings, 8 info (unused indexes on an empty database).
- Local: 123 pgTAP tests pass on Postgres 16 with stand-ins; deliberate breaks of bonus-first and expiry were caught; a two-session race left the wallet at 20 with the second payment refused.

