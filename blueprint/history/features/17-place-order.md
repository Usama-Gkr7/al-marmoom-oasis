# 17. Place order (with test top-up)

Completed 2026-12-21 on `stage1-backend`, before step 16 (Stripe), which waits for Stripe access.

## What was built
- `test_top_up(amount, key)`: a signed-in guest adds AED 50 to 5,000 (whole dirhams) to their own wallet without a card; ledger kind `test_top_up`; switch `test_top_ups_enabled` ships off and is on for the test project only.
- `orders`, `order_items` and `place_order(lines, key)`: the server prices each line from the catalog, refuses sold-out or unknown items and unaffordable orders before taking numbers, takes the money with `debit_wallet` (bonus first, points on own money), stores one food order (A…) and one ticket per activity line (R…, station, riders ahead), shares points by value, and replays a repeated request without charging again (a different order on the same key is refused).
- Guests read their own orders; staff, kitchen and admin read all; nobody writes orders from the app. Inner functions refuse any user but the signed-in one.
- App: live top-up and ordering, orders list from the server, wallet and orders refresh right after a top-up or order, a retried cart reuses its key, clear messages for sold out, not found, switch off and conflicts.

## Checks
- pgTAP 157 passing (09_test_top_up 12, 10_orders 22). Dart: app 19, core 11. `flutter analyze` clean.
- Security and database reviews: no critical findings; the high and medium ones were fixed before going live (default-off switch, retry key, inner-function user check, balance check before numbering, plain activity index, queue lock, replay comparison, input bounds).
- Live rehearsal (rolled back): top-up 200, order A101 + R102, replay unchanged, balance 61, points 139, overspend refused, other user refused.

## Left for later
- Order status stays "paid" until the kitchen board (21) and staff app (20) move it; Realtime in 18.
- shortcut: test money counts as own money (earns points, refundable by an admin); switch it off and start live wallets clean before launch.
- Function comments on live are shorter than in the repo files (same code).
