# Al Marmoom Oasis app: prototype guide

The clickable prototype is `prototype/index.html` (live: https://claude.ai/artifact/2nKR64jpcGHDniL44QCg3J).
It is a single HTML/CSS/JavaScript file that shows the guest app, staff app, kitchen web app and admin panel.
The real apps will be built in Flutter (guest + staff, one codebase) with a Supabase backend; kitchen and admin are web apps.
All numbers in the prototype are samples until the business decides them (see `docs/decisions.md`).

## Decisions that changed after the project brief

The project brief (`docs/project-brief.pdf`) is older than the prototype. Where they differ, the prototype wins:

| Topic | Brief said | Now decided | Why |
|---|---|---|---|
| Paying for an order | Guest scans the counter QR on the staff tablet | Guest taps **Place order**; no QR scan | Simpler for guests; fewer steps |
| Login | Email or phone OTP | **Email + one-time code only**, one screen for sign in and sign up | One login for every user type |
| Registration | Adults and children count | Removed; only name, optional mobile, accept terms | Fewer fields |
| User types | Separate apps per role | Same login; admin sets `user_type` (guest by default, staff, kitchen, admin) and the app shows that role's screens | One codebase, simple admin control |
| Manual order | Staff find the guest's account | Staff can also take a **fully manual walk-in order** (type the name, take cash) for guests with no device | Guests without phones or data |
| After sign-up + top-up | Opens Menu | Opens **Explore** | Explore holds everything to buy |
| Colours | Green accents | **Black and royal gold** (heritage, royal look); light theme default, dark theme in Stage 2 | Brand fit |

## Guest app

Bottom navigation has four tabs: **Home, Explore, Orders, Profile**.

- **Splash and welcome tour**: animated dunes and the Arabic logotype, then three onboarding screens.
- **Sign in or sign up**: email, 6-digit code (demo code 482913). Returning guests go to Home.
- **Sign-up details**: name, optional mobile, terms checkbox, optional referral code.
- **Wallet ready** then **Top up**: packages (Adult AED 100, Child AED 50, Family AED 200, Group AED 500) or own amount; pay with card, Apple Pay or Google Pay via Stripe. Cash top-up: guest shows **My QR** at the counter.
- **Home**: wallet card (balance, points ring), member tier card, invite-friends card, quick actions (Top up, Menu, Rides, My QR), site info, coming-soon venues.
- **Explore**: gold heritage carousel (most ordered, discount, events, offers, managed in admin), tabs **Menu, Bites, Henna, Rides**, category chips, search, item cards with real photos. Sold-out items are greyed.
  - Menu samples: The Visit Meal 100, Al Marmoom Lamb Burger 79, Pizza Margherita 74, Whole Ouzi Roast, Lamb Mashakik 40, Sweet Potato 26, Machboos, Karak Chai, Arabic Coffee & Dates.
  - Bites: Luqaimat AED 25 per plate, Regag plain 20, Regag with cheese and Omani chips 25, Regag Nutella 25 per piece.
  - Henna painting: AED 50 per hand.
  - Rides: horse riding 15/30/45 min, pony and camel rides 10/20 min, Arabian horse stud tour.
- **Review order**: quantities, subtotal, VAT 5% included, wallet balance and balance after payment, points to earn, **Place order** button.
- **Orders**: earned-points summary, Active and History tabs, live status (Paid, Cooking, Ready, Served), ride queue ring showing place in line and estimated wait.
- **Profile**: points card with tier progress, invite friends, rewards (redeem soon), wallet card and history, notification switches, dark theme switch, language, help and wallet rules, log out, delete account.
- **Invite friends (referral)**: personal code from first name (e.g. NOURA96), share link `almarmoom.ae/invite/CODE`, copy and WhatsApp share, how it works, My invites list. Friend gets AED 20 bonus on first top-up of AED 100+; inviter gets 200 points after the friend's first order; max 10 rewarded invites a month; bonus credit expires after 30 days and cannot be cashed out.

## Loyalty

- 1 point per AED paid from the wallet, highlighted on every order.
- Tiers (samples): Sand from 0, Dune from 1,000, Falcon from 3,000 points.
- Points are kept in a separate points ledger. Spending points is Stage 3.

## Staff app (tablet and phone)

Same login; shown when `user_type` is staff. Tabs: Home, Orders, Cash, Shift, Lock.

- **Start shift**: counter, opening float.
- **Home**: shift card with expected cash in drawer, counts (orders today, ready to hand over, cash top-ups, waiting in queues), quick actions.
- **Cash top-up**: find guest by QR, phone or name; enter amount; PIN and manager limits for large amounts.
- **Manual order**: find a guest, or **Guest has no phone or app**: type name, pick items, take cash (fully manual walk-in order).
- **Orders**: live orders, hand over ready orders, mark served.
- **Queues**: ride and henna lists; staff call the next guest, start rides, see animals busy or resting.
- **End shift**: count the drawer, difference shown, manager signs off.

## Kitchen web app (desktop, tablet, phone)

Shown when `user_type` is kitchen. Sections: Board, All-day, Stock, History.

- **Order board**: New, Cooking, Ready columns with timers; Start cooking, Mark ready, Served; app vs counter orders; notes such as "No basil"; sound for new orders; late warnings.
- **Stock / sold out**: marking an item sold out hides it from guest and staff menus at once (shared SOLD set).
- **All-day count** and **History** (Stage 2 in the roadmap).

## Admin panel (web)

Shown when `user_type` is admin. Sections: Overview, Users, Menu, Finance, Offers, Settings.

- **Overview**: KPIs (wallet sales, top-ups, orders, average order, points issued), daily wallet sales chart, live operations, sales by area, top-ups by method, alerts.
- **Users**: search, change `user_type`, see wallet.
- **Menu**: items, prices, photos, availability.
- **Finance**: top-ups, payments, refunds, shift cash counts.
- **Offers & loyalty**: carousel offers on/off, loyalty rules (points per AED, tiers), referral rewards (friend credit, minimum top-up, inviter points, monthly cap).
- **Settings**: cash limit, PIN limit, late-order warning, ride skip time, stages (Stage 2 Queues, Stage 3 Growth switches).

## Design system

- Light theme with black and royal gold; dark theme uses warm near-black surfaces and gold primary buttons.
- Font: Plus Jakarta Sans.
- Liquid glass (frosted nav bar, sheets, toasts) and micro-animations, all achievable in Flutter: BackdropFilter for glass, AnimatedPositioned for the sliding nav pill, AnimatedScale for button press, Overlay + AnimationController for fly-to-cart, flutter_animate for count-ups.
- QR codes stay dark on white in both themes so cameras can scan them.

## Business rules

- Money in: Stripe top-up in the app, or cash entered by staff. Money out: wallet only.
- Wallet is an append-only ledger; balance is derived; every money change runs in a server function with an idempotency key.
- Prices are always computed on the server from the catalog.
- Prices include 5% VAT.
- Wallet PIN needed above AED 200 for staff manual orders (sample).
- Cash top-up limit without a manager AED 2,000 (sample).
