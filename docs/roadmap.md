# Al Marmoom Oasis app: Stage 1, 2 and 3 roadmap

Rule: each stage must work well on its own before we start the next. Keep Stage 1 simple and beautiful.
Live sheet: https://claude.ai/artifact/PgEgAiJwK4DxuVBccpTnxc

| Stage | Goal | Suggested timing |
|---|---|---|
| Stage 1 – Launch | Take payments and serve orders smoothly, with a simple and beautiful app | Before launch, about 3–4 months |
| Stage 2 – Queues and polish | Remove crowding; add dark theme, Arabic, reports and simple referrals | About 2–3 months after launch |
| Stage 3 – Growth | Spend points, tiers, offers, groups, Al Badya, Al Khayma and bookings | After Stage 2 is stable |

Kept out of Stage 1 on purpose: dark theme, Arabic, automatic queues, referrals, spending points, tiers and bookings. Each one adds screens to test or rules to decide.

## Stage 1 – Launch
| Feature | App | What it does | Why in this stage | Effort |
|---|---|---|---|---|
| Welcome screens and light theme | Design | Splash, 3-screen welcome tour, one light royal-gold look | First impression; one theme keeps design and testing simple | Small |
| Email + code sign-in | All apps | One screen for sign in and sign up; 6-digit email code, no passwords | One login for guests, staff, kitchen and admin; admin sets user_type | Medium |
| Short sign-up details | Guest app | Name, optional mobile, accept terms | Only what staff need to find a guest | Small |
| Card top-up | Guest app | Packages or own amount via Stripe (card, Apple Pay, Google Pay); balance updates only after verified payment | Nothing works without money in the wallet | Large |
| Cash top-up with My QR | Guest app + Staff app | Guest shows QR; staff take cash and add it | Many guests pay cash on site | Medium |
| Wallet balance and history | Guest app | Balance and every top-up and payment | Trust in a prepaid wallet | Small |
| Home screen | Guest app | Wallet card, points, quick actions, offers carousel | One clear place to start | Medium |
| Explore: Menu, Bites, Henna, Rides | Guest app | Real photos, prices, details; sold-out greyed | What guests come to buy | Medium |
| Review and place order from wallet | Guest app | Cart, VAT shown, one tap to pay; no scanning | Simplest way to order | Medium |
| Live order status + food-ready alert | Guest app | Paid, Cooking, Ready, Served with push notification | Stops crowding at the counter | Medium |
| Order history | Guest app | Past orders and receipts | Questions and refunds | Small |
| Earn loyalty points | Guest app | 1 point per AED, shown on every order; earning only | Points build from day one; spending in Stage 3 | Small |
| Profile, help and delete account | Guest app | Details, notifications, wallet rules, log out, delete account | Apple and Google require account deletion | Small |
| Simple micro-animations | Design | Button press, add-to-cart, nav pill, count-up | Cheap in Flutter, feels premium | Small |
| Start and end shift with cash count | Staff app | Opening float, drawer count, difference | Keeps cash safe | Medium |
| Staff cash top-up | Staff app | Find guest by QR/phone/name, add cash; limit and PIN | Cash guests need a wallet | Medium |
| Manual order for walk-in guests | Staff app | Type guest name, pick items, take cash | Guests with no phone or data | Medium |
| Live orders and hand-over | Staff app | See ready orders, mark served | Closes loop with kitchen | Small |
| Simple ride and henna list | Staff app | Paid guests listed; staff call names | Automatic queue comes in Stage 2 | Small |
| Kitchen order board | Kitchen (web) | New/Cooking/Ready columns, sound; desktop, tablet, phone | Replaces paper | Medium |
| Mark items sold out | Kitchen (web) | Sold-out items vanish from guest and staff menus | Stops impossible orders | Small |
| Users and user type | Admin | Set guest, staff, kitchen or admin | Controls which app a user sees | Small |
| Menu, prices and photos | Admin | Edit items, prices, photos, availability | No developer needed | Medium |
| Wallet and cash reports | Admin | Top-ups, payments, refunds, shift counts, daily totals | Finance reconciles from day one | Medium |
| Offers carousel and limits | Admin | Carousel on/off; PIN and cash limits | Controls needed at launch | Small |
| Wallet ledger and safe pricing | Backend | Append-only ledger, server pricing, access rules per user type | Money must be correct first | Large |
| Push notifications | Backend | Firebase Cloud Messaging | Needed for food-ready alert | Small |
| Over-the-air fixes and crash reports | Backend | Shorebird and Sentry in the first release | Fix bugs without store review | Small |
| On-site Wi-Fi test, store submission, soft launch | All apps | Test at the oasis, submit, small group first | Catch problems early | Medium |

## Stage 2 – Queues and polish
| Feature | App | What it does | Why in this stage | Effort |
|---|---|---|---|---|
| 35-table floor map and waiting list | Staff app + Admin | Seat guests, 90-minute stays, waiting list | Removes crowding | Large |
| Kitchen holds food until table is ready | Kitchen (web) | Ticket waits as Held until table assigned | Food served hot | Medium |
| Automatic ride line and ride-ready alert | Guest app + Staff app | Auto animal assignment, place in line, alert | Guests relax instead of queueing | Large |
| Dark theme | Design | Light/dark switch on Home and Profile | Every screen tested twice, so after launch | Medium |
| Arabic language (right to left) | All apps | Full Arabic, RTL layout | Needs translation and layout check | Large |
| Analytics dashboard | Admin | Sales, top items, peak hours, top-ups by method | Needs real Stage 1 data | Medium |
| Kitchen all-day count and prep times | Kitchen (web) | Items today, order times | Plan stock and staff | Medium |
| Simple referral (code + share link) | Guest app + Admin | Invite screen, code at sign-up, bonus credit and points | Grow downloads; no paid tools | Medium |
| Liquid glass effects | Design | Frosted nav, sheets, pop-ups | Polish; test older phones | Small |
| Order rating and feedback | Guest app | 1–5 stars after served | Shows what to improve | Small |

## Stage 3 – Growth
| Feature | App | What it does | Why in this stage | Effort |
|---|---|---|---|---|
| Spend points on rewards | Guest + Staff + Admin | Free karak, pony ride, confirmed by staff | Points collected since launch get a use | Medium |
| Member tiers with perks | Guest + Admin | Sand, Dune, Falcon levels | Rewards loyal guests | Medium |
| Offers and promo codes | Guest + Admin | Deals, codes, double-points weekends | Fills quiet days | Medium |
| Groups and shared tables | Guest + Staff | One person pays for group; family wallet | Complex rules | Large |
| Al Badya Village evening | Guest + Admin | Buffet and heritage show tickets | New revenue | Large |
| Al Khayma menu and venue | Guest + Kitchen + Admin | Separate menu and orders | Second venue on same system | Medium |
| Time-slot bookings | Guest + Staff | Falcon experience, stud tour, rides at a set time | Needs capacity and slot rules | Large |
| Targeted messages and birthday rewards | Admin | Offers to chosen guests; birthday gift | Brings guests back | Medium |
| Automatic invite links (Branch or AppsFlyer) | Guest app | Code fills in after install | Only if simple referral works; paid | Medium |
