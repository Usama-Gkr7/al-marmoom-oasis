# 20. Staff app

Completed 2026-12-23 on `feature/staff-app`, tested live by the owner on a phone (staff) and Mac Chrome (guest).

## What was built
- Same sign-up for everyone; an admin's role change switches the app live (Realtime on the profile).
- Shifts: start at a station with an opening float, end by counting notes and coins; the server adds up and keeps the expected cash and the difference for the admin. Several shifts a day, told apart in the history.
- Guests: scan My QR (server code, 2 minutes, single use, high error correction) or search by name, email or mobile (needs an open shift, logged, 30 a minute) with full email and last 4 mobile digits.
- Cash top-ups in whole dirhams up to the `cash_top_up_manager_above_fils` setting, with a confirmation screen; counter orders paid from the scanned wallet; walk-in cash orders with a name.
- Orders: hand-over of ready food, ride and henna list with call and served, cancel while New (reasons, refund), My history (top-ups and counter orders by day and shift).

## Checks
- pgTAP `13_staff_app` (60), `14_staff_cash_first`; widget tests `staff_flow_test`, `role_routing_test`.
- Security and database reviews before going live; findings fixed (shift lock, server-counted drawer, single-use QR codes, masked and rate-limited search, audit rows).

## Learned during the live test
- The QR logo covered a low-error-correction code; codes are now shorter, uppercase and level H.
- The camera froze after navigating back; each scan starts a fresh scanner session.
