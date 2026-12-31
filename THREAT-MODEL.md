# Threat model: Al Marmoom Oasis wallet and loyalty app
<!-- threat-model-format: 1 -->

Draft written from the code on 31 Dec 2026. Statements marked (assumed) are not shown by the repository; the
owners must confirm or correct them.

## System
A prepaid wallet and loyalty app for one venue, Al Marmoom Oasis (Al Qudra, Dubai). One Flutter app
(`apps/oasis_app`) runs as the guest, staff, kitchen and admin app on Android, iOS and the web; the screens shown
depend on `profiles.user_type`. The backend is one hosted Supabase project: Postgres with Row Level Security,
SECURITY DEFINER functions in the `private` schema behind thin `public` wrappers, Supabase Auth (email one-time
code, sent through Resend), Storage, Realtime and two Edge Functions. The web build is static files on Vercel.
Push goes through Firebase Cloud Messaging. Card top-ups through Stripe are planned and not built yet.
Single tenant, exposed to the internet (assumed: no proxy or WAF in front of Supabase or Vercel).
Not shipped: `prototype/`, `blueprint/`, `graphify-out/`, `docs/`, `apps/oasis_app/test/`, `supabase/tests/`,
`packages/oasis_core/lib/src/static/` (the offline demo backend used for tests and design reviews).

## Principals
- P1 Anonymous visitor: anyone on the internet with the app or the publishable key. Controls: requests to
  Supabase Auth, PostgREST, Storage and both Edge Functions. Trusted for: reading the active catalog only.
- P2 Guest: any person who signs in with an email code; sign-up is open. Controls: their profile name and mobile,
  order lines and idempotency keys, push device tokens, notification read marks, My QR requests. Trusted for:
  their own wallet, points, orders, notifications and devices.
- P3 Store review account: one guest account that signs in with a fixed code through `review-sign-in`.
  Trusted for: the same as P2.
- P4 Staff: `user_type = staff`, set only by an admin. Controls: shifts and opening cash, cash top-ups and cash
  orders for a guest found by QR or email, order status, ticket cancels. Trusted for: handling cash within their
  own open shift; reading all orders.
- P5 Kitchen: `user_type = kitchen`. Controls: food order status, cancel reasons, sold-out switches. Trusted for:
  moving and cancelling orders.
- P6 Admin: `user_type = admin`. Controls: users' roles, catalog and photos, settings and limits, refunds, points
  adjustments, cash top-ups, shift sign-off, reports. Trusted for: everything in the app; actions are audited.
- P7 The database itself (pg_net calls from triggers) calling `send-push`. Trusted: it decides what to send.
- P8 Stripe webhooks (planned, not built). Trusted only after signature verification.

## Assets
- A1 Wallet balances (`wallet_entries`): prepaid money a guest spends at the venue; free credit is direct loss.
- A2 Points and tiers (`points_entries`): convert to rewards; free points are loss and unfairness.
- A3 Roles (`profiles.user_type`): staff, kitchen and admin powers.
- A4 Guest personal data: email, name, mobile, order history, push tokens.
- A5 Cash handled in staff shifts: shift totals must match the wallet lines a staff member created.
- A6 Order integrity: prices, totals and status; a paid order must be served or refunded once.
- A7 Secrets: Supabase secret key, Firebase service account, Resend key, review code, future Stripe keys.

## Wanted
- W1 A guest gains wallet credit or points without paying: a price, total or balance taken from the client, a
  credit path a guest can reach, a refund that runs twice, a replayed or forged idempotency key. Where: S2, S3, S4.
- W2 A guest or staff member raises their own role or acts with a role they do not hold. Where: S1, S3, S4, S5.
- W3 A guest reads or changes another guest's wallet, orders, profile, notifications or devices. Where: S1, S2.
- W4 Staff create cash credit or orders outside an open shift of their own, or change a closed shift. Where: S4.
- W5 Unauthenticated use of an Edge Function to sign in as someone, send pushes, or read data. Where: S6, S7.
- W6 A My QR code identifies a guest after it expires, or can be guessed or replayed. Where: S4.
- W7 (assumed) A secret or the review code leaks into the app bundle, the web build or logs. Where: S8.

## Not wanted
(empty in this first version; the owners add entries for reports they close as not actionable)

## Validation
- V1 A finding names the principal (P1 to P6), the request they send (table or RPC and arguments), the policy
  or function path it takes, and the asset it changes or reads.
- V2 Money and role findings are shown as a pgTAP test that fails: `supabase test db` (tests in
  `supabase/tests/database/`), run against a local stack (`supabase start`, `supabase db reset`).
- V3 Edge Function findings are shown as a Deno test or a request against a local stack: `deno test` in
  `supabase/functions/<name>/`.
- V4 A denial of service counts only if one guest (P2) or anonymous request causes it.
- V5 Never test against the live project (`yfqcponscwduapjpmilh`) or real guest data.

## Surfaces
### S1 Direct table access (PostgREST, Realtime)
- paths: `supabase/migrations/*.sql`
- reached by: P1, P2, P4, P5, P6
- input: table reads and writes with the user's JWT; Realtime subscriptions
- invariants:
  - I1 RLS is enabled on every table in `public`; new tables get it automatically. Enforced:
    `supabase/migrations/20261221071704_harden_rls_auto_enable.sql`.
  - I2 A user may update only `full_name` and `mobile` on their own profile; `user_type` is never
    client-writable. Enforced: `supabase/migrations/20261221064959_profiles_and_roles.sql` column grant and policy
    "Users update their own profile".
  - I3 `wallet_entries`, `points_entries` and `audit_log` grant no insert, update or delete to any client role;
    clients read only their own lines (admins all). Enforced: `20261221073612_wallet_ledger.sql`.
  - I4 Guests read only their own orders, order items, notifications and push devices. Enforced: policies
    "Guests read own orders; staff read all", "Users read their own notifications", "Users see their own devices".
  - I5 Catalog, settings and menu photo writes are admin only. Enforced: `private.is_admin()` in the catalog,
    settings and `20261223160100_menu_photos_bucket.sql` policies.
- sinks: profile role column, ledger tables, catalog prices, settings (limits and switches)

### S2 Guest money functions
- paths: `supabase/migrations/*wallet*.sql`, `supabase/migrations/*orders*.sql`,
  `supabase/migrations/*staff_app*.sql`, `supabase/migrations/*test_top_up*.sql`
- reached by: P2, P3
- input: order lines (item or option ids and quantities, notes), idempotency keys, test top-up amounts
- invariants:
  - I6 Prices and totals come from `menu_items` and `activity_options`, never from the client; the debit and
    the paid order are one transaction. Enforced: `private.place_order_core`.
  - I7 `place_order` acts only for the caller (`p_user = auth.uid()`). Enforced: `private.place_order`.
  - I8 The same idempotency key returns the first result and never debits twice; keys are 8 to 100 characters.
    Enforced: `private.place_order_core`, `private.debit_wallet`.
  - I9 A balance never exceeds `wallet_max_balance_fils` and never goes below zero. Enforced:
    `private.credit_wallet`, `private.debit_wallet`, `private.lock_wallet`.
  - I10 `test_top_up` credits only while the `test_top_ups_enabled` setting is 1. Enforced: `private.test_top_up`.
- sinks: `private.credit_wallet`, `private.debit_wallet`, points lines

### S3 Order status, cancel and refund
- paths: `supabase/migrations/*order_cancel*.sql`, `supabase/migrations/*ticket_cancel*.sql`,
  `supabase/migrations/*refund_wallet*.sql`, `supabase/migrations/*kitchen*.sql`
- reached by: P4, P5, P6 (guests are refused)
- input: order id, new status, cancel reason and note, refund amount
- invariants:
  - I11 Only staff, kitchen or admin change an order's status, and status only moves forward. Enforced:
    `private.set_order_status`.
  - I12 A cancel refunds what was paid exactly once, with server-made keys, and only before the order is ready;
    a cash order inside a closed shift needs an admin. Enforced: `private.cancel_order`.
  - I13 Direct refunds are admin only and audited. Enforced: `private.refund_wallet`, `private.audit_admin_change`.
- sinks: refund credit lines, order status

### S4 Staff cash, shifts and My QR
- paths: `supabase/migrations/*staff*.sql`, `supabase/migrations/*shift*.sql`, `supabase/migrations/*qr*.sql`,
  `supabase/migrations/*guest_email_hint*.sql`
- reached by: P2 (My QR), P4, P6
- input: QR codes, guest email searches, cash amounts, opening and closing cash
- invariants:
  - I14 Every staff cash function checks the caller is staff or admin and works inside the caller's open shift.
    Enforced: `private.require_staff`, `private.current_shift`.
  - I15 A My QR code is random, stored only as a SHA-256 hash, expires after 2 minutes, and a guest can make at
    most ten a minute. Enforced: `private.my_qr_code`, `private.qr_guest`.
  - I16 Staff guest search returns a masked email only. Enforced: `private.staff_find_guest`,
    `private.masked_email`.
- sinks: cash top-up credits, cash orders, shift totals

### S5 Admin functions
- paths: `supabase/migrations/*admin*.sql`
- reached by: P6 (others are refused)
- input: user ids and roles, points adjustments, cash top-ups, report ranges, shift sign-off
- invariants:
  - I17 Each admin function checks `private.is_admin()` first and writes an audit line. Enforced:
    `private.admin_set_user_type`, `private.admin_adjust_points`, `private.admin_cash_top_up`,
    `private.audit_admin_change`.
  - I18 An admin cannot change their own role, so the last admin can never lock everyone out. Enforced:
    `private.admin_set_user_type`.
- sinks: roles, points and wallet credits

### S6 Edge Function review-sign-in
- paths: `supabase/functions/review-sign-in/**`, `supabase/migrations/*review_sign_in*.sql`
- reached by: P1
- input: email and code (JWT not verified, `supabase/config.jsonc`)
- invariants:
  - I19 Refuses everything unless both REVIEW_EMAIL and REVIEW_CODE secrets are set; compares the code in
    constant time; five wrong codes lock it for 15 minutes; signs in only that one guest account. Enforced:
    `supabase/functions/review-sign-in/review.ts` `decide`, `sameCode`; `public.review_sign_in_begin`.
- sinks: a session for the review account

### S7 Edge Function send-push
- paths: `supabase/functions/send-push/**`, `supabase/migrations/*notifications*.sql`,
  `supabase/migrations/*live_order*.sql`
- reached by: P1, P7 (JWT not verified)
- input: `{ "id": number }` or `{ "order_id": uuid }`
- invariants:
  - I20 Sends only a recent, unsent push notification, claimed once through `pushed_at`, or an order's new status
    claimed once by `claim_live_order_push`; forged or repeated calls send nothing new. Enforced:
    `supabase/functions/send-push/index.ts`, `public.claim_live_order_push` (granted to the service role only).
- sinks: FCM messages to a guest's devices, deletion of push tokens FCM reports as gone

### S8 Client build and configuration
- paths: `apps/oasis_app/lib/**`, `apps/oasis_app/android/**`, `env/*.example.json`, `.github/workflows/**`
- reached by: P1 (anyone can download the app or web build)
- input: deep links and notification taps (order ids), build-time config
- invariants:
  - I21 The app holds only the Supabase URL and publishable key; real env files are git-ignored. Enforced:
    `AppConfig`, `.gitignore`.
  - I22 Notification taps open only `/order/<uuid>`; other values are ignored. Enforced:
    `apps/oasis_app/lib/core/push/order_links.dart` `OrderLinks.open`, `MainActivity.kt`.
- sinks: navigation, secrets in the bundle

## Global invariants
- G1 Money and shared writes happen only in Postgres functions; clients never write ledgers, prices or roles.
  Enforced: S1 grants plus `private.*` functions.
- G2 Every `private` SECURITY DEFINER function sets `search_path = ''` and has execute revoked from `public` and
  `anon`; its `public` wrapper is SECURITY INVOKER. Enforced: each migration's revoke and grant lines.
- G3 Every function error uses one shape (`private.app_error` codes). Enforced: `private.app_error`.
