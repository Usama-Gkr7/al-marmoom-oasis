# Current Feature: 16. Card top-up

> Build-plan line: "Card top-up - Stripe packages and own amount, wallet credited only by the verified webhook"
> Roadmap: "Packages or own amount via Stripe (card, Apple Pay, Google Pay); balance updates only after verified payment"
> Status: approved, parked 21 Dec until the CEO adds Usama to Stripe as a Developer. Step 17 was built first, with a switchable test top-up. Stripe in **test mode** only.

## What the guest sees
1. Top up: Adult AED 100, Child AED 50, Family AED 200, Group AED 500, or own amount (AED 50 to 5,000, whole dirhams). No bonus.
2. Tap Pay: Stripe's payment sheet opens in the app (card; Apple Pay and Google Pay on phones once those are set up; card form on the web test build).
3. After paying: "Payment received, adding to your wallet" until the server credits it (a few seconds), then the usual success screen. Balance and history show a "Card top-up" line.
4. Errors handled on screen: amount out of range, would pass the AED 5,000 cap (shows how much can still be added), payment declined or cancelled (nothing charged, nothing credited), no connection.

## Server (money stays on the server)
- **Migration `card_top_ups`**: one row per payment attempt (user, amount in fils, Stripe PaymentIntent id, status pending / succeeded / failed / refunded, idempotency key unique per user, timestamps). RLS: guests read their own rows; nobody writes from the app.
- **Settings**: `top_up_min_fils` 5000, `top_up_max_fils` 500000 (editable, bounded like the others).
- **Edge Function `create-top-up`** (signed-in guests only): checks the amount against the settings and the wallet cap, creates the Stripe PaymentIntent in AED with the same idempotency key, saves the pending row, returns only the client secret. The price comes from the request amount checked on the server; the app never says "credit me".
- **Edge Function `stripe-webhook`**: verifies Stripe's signature; on `payment_intent.succeeded` calls one service-role-only database function that checks the amount matches the pending row, marks it succeeded and credits the wallet through `credit_wallet` (key `stripe:<payment intent id>`, so a repeated webhook credits once). `payment_intent.payment_failed` marks the row failed. If the credit is refused (for example the cap was reached meanwhile), the payment is refunded through Stripe and marked refunded.
- Secrets only in Supabase secrets: `STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET`. The app gets only the publishable test key.
- Standard error shape and codes (`VALIDATION_FAILED`, `WALLET_LIMIT_EXCEEDED`, `PAYMENT_FAILED`).

## App
- Add `flutter_stripe` (payment sheet; web uses its card element). `SupabaseWalletRepository.topUp` calls `create-top-up`, presents the sheet, then waits for the credit. Static demo mode keeps its instant fake top-up.
- `STRIPE_PUBLISHABLE_KEY` added to `AppConfig` and the env example files.

## Steps and checks
1. Migration + credit function, written test-first (pgTAP): amount mismatch refused, repeated webhook credits once, cap refusal, guest cannot call it, RLS on `card_top_ups`. Check: `dbtest.sh` green.
2. Edge Functions with Deno tests for amount checks and signature rejection. Check: tests green; security-reviewer and database-reviewer pass.
3. App: repository, payment screen states, config. Check: analyze clean, Dart tests for amount rules and error mapping.
4. Live: apply migration, deploy functions, add webhook endpoint in Stripe, pay with test card 4242 4242 4242 4242. Check: wallet shows AED 100 card top-up once; declined card 4000 0000 0000 0002 credits nothing; a replayed webhook changes nothing.

## Done when
- A guest can top up with a Stripe test card in the live test app and see the balance rise only after the webhook.
- All tests pass, reviewers find no critical or high issues, docs (`docs/api.md`, `supabase/README.md`) updated.

## Not in this step
Cash top-up (staff app, step 20), refunds of unused balance, receipts by email, Apple Pay merchant setup (needs the Apple developer account, done with the iOS build), live (real money) mode.
