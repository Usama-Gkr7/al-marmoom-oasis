# 21. Kitchen board

Completed 2026-12-23 on `feature/staff-app`, tested live by the owner.

## What was built
- Role kitchen opens the board in the same app: New, Cooking, Ready columns (tabs on a phone), oldest first, waiting minutes and a late warning after `food_prep_minutes`, App or Counter tag, the guest's spice choice, a chime for new orders once sound is on.
- Stock: switch a dish off and it vanishes from guest and staff menus at once (`set_sold_out`, Realtime).
- Cancelling: "Can't make it" with a reason (Dish ran out, Guest changed their mind, Kitchen problem, Wrong order taken) and a note; wallet orders refunded at once (own money, bonus with a fresh expiry, points back), cash orders handed back while the shift is open; counter staff only while New.
- History of every food order of any day with search and All, Served and Cancelled filters; a search box on the board.
- Web builds carry a build id and show "A new version is ready" so open tabs never keep an old version.

## Checks
- pgTAP `15_kitchen_board` (8), `16_order_cancel` (26); widget test `kitchen_flow_test`.
- Security and database reviews of the cancel path; findings fixed (cash cancel race, client keys, bonus rounding, expired bonus spent again).

## Learned during the live test
- Cancelled orders looked live in an old open tab: the old build did not know the status. Fixed by the update prompt; tabs from before it needed one refresh.
