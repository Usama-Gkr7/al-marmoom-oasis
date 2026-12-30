# Backend (Supabase)

Database, sign-in, storage and server functions for Al Marmoom Oasis. Two environments:

- **local**: the whole Supabase stack in Docker on your Mac, for building and testing.
- **live**: the hosted project `yfqcponscwduapjpmilh` (`https://yfqcponscwduapjpmilh.supabase.co`).

Every database change is a file in `migrations/`. A change goes to live only after it passes on local,
and nobody edits the live database by hand, so local and live always match.

## What is here

| Path | What it is |
|---|---|
| `config.jsonc` | Local stack settings (ports, sign-in, seed) |
| `migrations/` | Database changes, applied in order |
| `seed.sql` | Sample menu, bites, rides, henna and offers (from the app's fixtures) |
| `tests/database/` | pgTAP tests for tables, access rules and seed data |

Tables and who may read or change them: `../docs/api.md`.

## One-time setup on the Mac

1. Install and open Docker Desktop.
2. Install the Supabase CLI: `brew install supabase/tap/supabase`.
3. Check both: `docker --version` and `supabase --version`.

## Local (run from the repository root)

```
supabase start          # starts the local stack; prints the API URL and keys
supabase status         # shows them again
supabase db reset       # rebuilds the local database from migrations/ and seed.sql
supabase test db        # runs the database tests
supabase stop           # stops the stack
```

For the app, copy `env/local.example.json` to `env/local.json` and paste the publishable key
from `supabase status`. Local Studio (the dashboard) is at http://127.0.0.1:54323.

To add a database change: `supabase migration new <short_name>`, write the SQL, then
`supabase db reset` and `supabase test db` until everything passes.

## Bring live up to date

Live was first set up on 21 Dec 2026 (all migrations in this folder up to that date, plus the
sample catalog, recorded in live's migration history). From now on, only after `supabase db reset`
and `supabase test db` pass on local:

```
supabase login                                          # once; opens the browser
supabase link --project-ref yfqcponscwduapjpmilh        # once; asks for the database password
supabase db push --remote --dry-run                     # shows which migrations would run; read it
supabase db push --remote                               # applies only the migrations live does not have yet
supabase migration list --remote                        # local and live should list the same migrations
```

`db push` targets the local database unless you add `--remote`. Never add `--include-seed`:
the live catalog is edited by admins.

The database password and any secret keys stay on your Mac (password manager, `supabase secrets set`).
Never commit them or paste them into a chat.

## Live Auth settings (set in the dashboard, 21 Dec)

- Email sign-in on, sign-ups allowed, "Confirm email" on.
- Email code: 6 digits, expires after 3600 seconds.
- Templates "Magic link or OTP" and "Confirm sign up" show `{{ .Token }}` (the code), not a link.
- Email is sent through Resend (custom SMTP): host `smtp.resend.com`, port 465, username `resend`, password = a Resend API key with sending access to `alsalah.app` only (kept in Supabase, never in the repo).
- Sender: "Al Marmoom Oasis" <no-reply@alsalah.app>. Resend domain alsalah.app is verified (region Tokyo, DNS at GoDaddy).
- Email rate limit 100 per hour; at most one email per user per 60 seconds.

## Running the app against live

The publishable key is public and safe in the app; RLS protects the data.

```
flutter run -d chrome --dart-define=APP_ENV=live --dart-define=USE_STATIC_DATA=false \
  --dart-define=SUPABASE_URL=https://yfqcponscwduapjpmilh.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=<publishable key from Project Settings > API Keys>
```

## Deploying the live test web app (Vercel)

1. Build: `cd apps/oasis_app && flutter build web --release --no-web-resources-cdn --dart-define=APP_ENV=live --dart-define=USE_STATIC_DATA=false --dart-define=SUPABASE_URL=https://yfqcponscwduapjpmilh.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=<publishable key>`
2. Copy `build/web` (without `.map` and `.symbols` files) into the `vercel-web` branch, keeping its `vercel.json` and `README.md`; commit and push (with the owner's OK).
3. Deploy to production from `vercel-web` (Vercel project `al-marmoom-oasis`, team Usama Work). Pushes to other branches are skipped by the project's ignore step.

## Push notifications (feature 18)

One-time live setup, already done on 22 Dec except the service account:
1. Migration `20261222061000_notifications` enables pg_net.
2. Deploy the function with JWT checks off: `supabase functions deploy send-push --no-verify-jwt` (also set in `config.jsonc`).
3. Vault: `select vault.create_secret('https://<ref>.supabase.co/functions/v1/send-push', 'push_function_url');`
4. Secret `FIREBASE_SERVICE_ACCOUNT`: the JSON key from Firebase (Project settings > Service accounts > Generate new private key), pasted by the owner in Edge Functions > Secrets. Never commit it.
5. The app reads the public Firebase identifiers from `env/<env>.json` (`FIREBASE_*`); `apps/oasis_app/web/firebase-messaging-sw.js` carries the web ones.

Check a send: `select status_code, content from net._http_response order by id desc limit 5;`

### Live order tracking (29 Dec)

A pinned card on the guest's Android lock screen and notification panel that updates at every step.
- Migration `20261229113000_live_order_tracking`: every new order and status change calls send-push
  with `{ "order_id": ... }` (same Vault URL). send-push calls `claim_live_order_push`, which hands
  out each status of an order once (`orders.live_pushed_status`), so repeated or forged calls send
  nothing new. It respects the guest's order and ride alert switches.
- Only devices registered with `register_push_token(token, 'android', true)` (`push_tokens.live_updates`,
  the Android app from this version) get these silent data messages. They skip the ordinary
  "food ready" and "ticket ready" pushes, because the card already alerts for those.
- The Android app draws the card natively (`LiveOrderMessagingService`, `LiveOrderNotifier`), even
  when the app is closed. iPhone (Live Activities) follows with the Apple Developer account.
- After the migration, redeploy send-push: `supabase functions deploy send-push --no-verify-jwt`.
