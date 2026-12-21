# Build Plan

Order agreed with the project owner: first the **guest mobile app with static
data** (real screens, brand, animations, fake data behind repositories), then
the **backend and database**, then connect the app to it, then the staff,
kitchen and admin apps. Stage 2 and 3 items come after Stage 1 is live
(`docs/roadmap.md`).

Static data rule: screens never read hard-coded lists directly. Each feature
reads through a repository interface with a `Static<Thing>Repository`
implementation (data in `packages/oasis_core/lib/src/fixtures/`). Connecting
the backend later only swaps the implementation for a `Supabase<Thing>Repository`.

Run `/overview` to number these and generate the project overview, then
`/feature` to spec the next unchecked item.

## Your features

### Part A: guest mobile app with static data
- [x] 1. **Project setup** - monorepo (`apps/oasis_app`, `packages/oasis_core`, `packages/oasis_ui`), flavors and `AppConfig`, Riverpod, router, lint rules, app icon and splash from `assets/brand/`
- [x] 2. **Design system** - `oasis_ui` theme and tokens from `docs/brand-guide.md`, bundled fonts, logo widget, glass card, buttons, chips, inputs, price tag, points badge, status chip, empty/loading/error views, liquid bottom nav
- [x] 3. **Static data layer** - models, repository interfaces and static fixtures for menu, bites, henna, rides, offers, wallet, orders, points and profile, with the real photos
- [x] 4. **Splash and onboarding** - animated splash, three-screen welcome tour
- [x] 5. **Sign in and sign up screens** - email, 6-digit code, short sign-up details, optional referral code (fake auth)
- [x] 6. **Home** - wallet card with count-up, points ring, tier card, invite card, quick actions, offers carousel
- [x] 7. **Explore** - heritage carousel, Menu, Bites, Henna, Rides tabs, chips, search, item cards, item detail sheet, sold-out state
- [x] 8. **Cart and review order** - cart bar, quantities, VAT line, balance after payment, points to earn, place order with points burst (fake)
- [x] 9. **Orders** - Active and History tabs, live status steps, ride queue ring (simulated updates)
- [x] 10. **Wallet and top-up screens** - packages, own amount, payment method choice, My QR, wallet history (fake payment)
- [x] 11. **Profile** - loyalty card and tiers, rewards preview, invite friends, settings, help, delete account flow
- [ ] 12. **Guest app polish** - micro-animations, haptics, accessibility pass (contrast, touch sizes, screen reader labels), Apple guidelines review (started: animations, haptics, labels and 44 pt touch targets done; full review and device testing to do)

### Part B: backend and database
- [x] 13. **Supabase foundation** - local (Docker) and live (hosted) environments, profiles with user_type, Row Level Security, catalog tables, seed data from the fixtures
- [x] 14. **Wallet ledger** - append-only wallet and points ledgers, derived balance, idempotent server functions, audit log, standard API error shape
- [x] 15. **Email code sign-in** - Supabase Auth email OTP via Resend, role routing by user_type
- [ ] 16. **Card top-up** - Stripe packages and own amount, wallet credited only by the verified webhook
- [x] 17. **Place order** - `pay_and_place_order`: server pricing, debit, paid order, points and tickets in one transaction
- [ ] 18. **Realtime and push** - live order status, food-ready push via Firebase Cloud Messaging

### Part C: connect the guest app
- [ ] 19. **Swap static repositories for Supabase ones** - feature by feature, keeping the screens unchanged, with error handling for every failure

### Part D: staff, kitchen and admin (Stage 1)
- [ ] 20. **Staff app** - shifts and cash count, cash top-up, manual and walk-in orders, hand-over, ride and henna list
- [ ] 21. **Kitchen board** - New, Cooking, Ready columns, sound for new orders, sold-out switch
- [ ] 22. **Admin panel** - users and user type, menu and photos, offers and limits, money reports
- [ ] 23. **Launch readiness** - Sentry, Shorebird, on-site network test, store submissions, soft launch
