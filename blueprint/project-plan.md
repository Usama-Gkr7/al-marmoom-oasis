# Project Plan

**Requirements source:** docs/prototype-guide.md

> The prototype guide is the current requirements source. The older
> `docs/project-brief.pdf` holds the original requirements; where the two
> disagree, the prototype guide wins. Open business decisions live in
> `docs/decisions.md` and must not be guessed.

## 1. Problem - What problem are we solving?

Al Marmoom Oasis (Al Qudra, Dubai) has a cafe, horse, pony and camel rides, an
Arabian horse stud tour, henna and evening venues. Today guests pay item by
item, orders go to the kitchen by word or paper, and the counter gets crowded.
We need one prepaid wallet that guests top up and spend anywhere on site, with
every order going straight to the right screen and loyalty points on every
payment.

## 2. Users - Who is this for?

- Guests and families visiting the oasis (mobile app and web), many with weak
  mobile data on site.
- Counter staff on tablets and phones: cash top-ups, manual orders, hand-over,
  ride and henna lists, shift cash count.
- Kitchen staff on a web board (desktop, tablet, phone).
- Managers and admins on a web panel.
One login (email + one-time code) for everyone; `user_type` set by admin
decides which app a user sees (guest by default, staff, kitchen, admin).

## 3. Features - What does the MVP need?

Stage 1 only (see `docs/roadmap.md`):
- Email + one-time code sign-in and short sign-up
- Wallet: card top-up via Stripe, cash top-up at the counter, balance and history
- Explore: Menu, Bites, Henna, Rides with real photos, sold-out handling
- Review and place order from the wallet (no QR scan), live order status, push alert
- Loyalty points earned on every order (earning only)
- Profile, help, delete account
- Staff app: shifts with cash count, cash top-up, manual walk-in orders, hand-over, simple ride list
- Kitchen board with sold-out switch
- Admin: users and user type, menu and prices, wallet and cash reports, offers carousel and limits

## 4. Data - What are we storing?

profiles (with user_type), wallets, wallet_ledger (append-only), topup_intents,
packages, catalog_categories, catalog_items, orders, order_items,
fulfilment_tickets, points_ledger, loyalty_rules, stations, cash_shifts,
audit_log. Later stages add parties, party_members, resource_pools, resources,
queue_entries, allocation_events, referrals.

## 5. Tech - What stack are we using?

- Flutter for the guest app and staff app (one codebase, role-based screens),
  Android, iOS and web. Kitchen board and admin panel as Flutter web or a small
  web app (decide in the first feature spec).
- Supabase: Postgres, Auth (email OTP), Row Level Security, Edge Functions, Realtime, Storage.
- Stripe for top-ups (card, Apple Pay, Google Pay) with a verified webhook.
- Resend for email codes and receipts; Firebase Cloud Messaging for push.
- Shorebird for over-the-air fixes; Sentry for crash reports.

## 6. Monetize - How will this make money?

Guests prepay into the wallet (packages from AED 100 adult, AED 50 child) and
spend on food, rides, henna and venues. Loyalty points and referrals bring guests
back. No ads.

## 7. UI/UX - How should this look and feel?

Heritage and royal: black and royal gold, no green. Plus Jakarta Sans. Light theme
first (dark theme Stage 2). Real food and ride photos. Liquid glass and
micro-animations only where Flutter can do them. Four guest tabs: Home, Explore,
Orders, Profile. The clickable prototype `prototype/index.html` is the visual
reference for every screen.

## 8. Deployment - Where and how will this ship?

- Mobile: App Store and Google Play (organization accounts), TestFlight and
  internal testing first, soft launch to a small group.
- Web: guest web app, kitchen board and admin panel on the company domain.
- Backend: Supabase Pro project; Edge Functions for Stripe webhook and payments.
- Env vars by name: SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY (app), SUPABASE_SERVICE_ROLE_KEY (Edge Functions only)
  (server only), STRIPE_SECRET_KEY, STRIPE_WEBHOOK_SECRET, RESEND_API_KEY,
  SENTRY_DSN, FCM credentials.

## 9. Usage model and constraints (optional)

- Internet-facing apps handling real money: wallet balances only change through
  server functions with idempotency keys; prices are computed on the server;
  Row Level Security so guests see only their own data; money actions are
  audit-logged.
- Single venue, one company (not multi-tenant).
- Weak mobile data on site: counters use dual-SIM or fibre plus 5G; guests
  without data use staff manual orders.
- Closed-loop wallet and VAT treatment need confirmation from a UAE lawyer and
  accountant.
