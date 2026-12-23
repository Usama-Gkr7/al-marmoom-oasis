# 22. Admin panel

**Build attempt:** 1. Completed 2026-12-23 on `feature/admin-panel`, live on the Vercel test link and tested by the owner as admin.

## What was built
- Role admin opens a wide panel in the same app (side rail; five tabs on a phone): Overview, Users, Menu, Money, Settings.
- Overview: analytics for Today (default), Yesterday, Last 7 days, Last 30 days, Last 12 months or Custom dates (up to 400 days), each compared with the period of the same length before (a range that runs to now is compared "so far"). Sales trend by hour, day or month with the period before dashed, hover or touch readout and a table view; KPIs with the change; best sellers; sales by area; top-ups by method; busiest hours; live orders; shifts waiting for sign-off. Charts drawn in the app (`oasis_ui` `TrendChart`, `RankedBars`, `ColumnBars`), animated, reduced motion respected.
- Users: search, role change with confirm (not your own; not away from staff while a shift is open), wallet (own money, bonus, points), admin cash above the staff limit (whole dirhams, belongs to no drawer), refund of own money with a reason, recent wallet lines and orders.
- Menu: dishes (edit, add, photo upload to the `menu-photos` bucket, price, category, on the menu, sold out), rides and henna (prices, bookable), offers (edit, add, hide, reorder, remove); guest and staff menus update at once.
- Money: one Dubai day of totals, shifts (expected, counted, difference, sign-off once with a note, not your own; older waiting shifts too), top-ups, orders (cancel, including cash after the shift closed, handed back by the admin) and refunds.
- Settings: limits and timers with labels and units; sign out.
- Blind count: staff never see the expected cash; while a shift is open they see counts, not cash totals.
- Every admin change to menu, rides, offers and settings is audited with old and new values.

## Checks
- pgTAP 338 passing (`17_admin_panel` 31, `18_admin_analytics` 14). Dart: app 44 (`admin_flow_test` 10, including 320 and 760 px layouts), core 28. `flutter analyze` clean.
- Security, database and Flutter reviews. Fixed: refund total sign, admin cash counted into the admin's own drawer, expected cash derivable by staff, role change leaving a shift stuck, two admins demoting each other, self sign-off, retry-safe idempotency keys, audit duplicates, date indexes, missing older waiting shifts, cash handed back missing from totals, shift notes moving between cards, overflow on tablets and narrow phones, spinner and error shown together, `ref` used after a screen closed, fades on every live refresh, silent 0-row admin writes, partial-day comparison, unreadable hour columns.

## Left for later
- Staff history still lists each top-up and order amount (owner's earlier decision), so a fully blind count is the owner's call.
- Offer reorder makes two writes (each checked); a single server function would make it atomic.
- Guest Home overflows at 320 px wide (`home_screen.dart`, `premium.dart`): part of step 12.
- Analytics month buckets for custom ranges match the period before by calendar month, so the dashed line is approximate for ranges over 62 days.
