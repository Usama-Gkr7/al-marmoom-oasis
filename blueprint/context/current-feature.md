# Feature: Admin panel

**From build-plan:** feature 22
**Build attempt:** 1
**Branch:** feature/admin-panel

## Goal

Give the Al Marmoom team a working admin panel in the same app, so that no developer is needed to change a role, a price, a photo, a limit or an offer, and so finance can see the money and sign off each shift.

## Requirements

From `blueprint/build-plan.md`:

- [ ] 22. **Admin panel** - users and user type, menu and photos, offers and limits, money reports

From `docs/roadmap.md` (Stage 1):

| Feature | App | What it does | Why | Size |
|---|---|---|---|---|
| Users and user type | Admin | Set guest, staff, kitchen or admin | Controls which app a user sees | Small |
| Menu, prices and photos | Admin | Edit items, prices, photos, availability | No developer needed | Medium |
| Wallet and cash reports | Admin | Top-ups, payments, refunds, shift counts, daily totals | Finance reconciles from day one | Medium |
| Offers carousel and limits | Admin | Carousel on/off; PIN and cash limits | Controls needed at launch | Small |

From `docs/prototype-guide.md`:

- Shown when `user_type` is admin. Sections: Overview, Users, Menu, Finance, Offers, Settings.
- **Users**: search, change `user_type`, see wallet.
- **Menu**: items, prices, photos, availability.
- **Finance**: top-ups, payments, refunds, shift cash counts.
- **Settings**: cash limit, PIN limit, late-order warning, ride skip time, stages (Stage 2 Queues, Stage 3 Growth switches).

Recorded decisions (`blueprint/context/decisions.md`):

- Admin panel place: Built in the same app as guest, staff and kitchen: an account with role admin opens a wide admin panel at the same link (switches live when the role changes), not a separate admin website.
- Admin panel first version: Users and roles, Menu and photos, Money reports and shifts, Settings and offers, all four in Stage 1.
- Cash cancel after the shift closed: An admin cancels it from the admin panel and the cash is recorded as handed back by that admin, not from a staff drawer; staff are still refused.
- Blind cash count: Staff count the drawer without seeing the expected cash; the admin sees expected, counted and the difference when signing the shift off.
- Cash at the counter: above the `cash_top_up_manager_above_fils` setting (sample AED 2,000, per top-up) they are refused and an admin adds them.
- End of shift: The server ... keeps the difference for an admin to review and sign off in the admin panel (step 22).

## In scope

1. **Admin shell.** Role admin routes to `/admin` (today it shows the "use the web" role screen). Wide layout with a side rail like the kitchen board, phone layout with tabs. Sections: Overview, Users, Menu, Finance, Offers, Settings, Account. Live role switching keeps working.
2. **Users.** Search by name, email or mobile; list shows name, full email, mobile, role, wallet balance. Detail: role picker (guest, staff, kitchen, admin) with a confirm; wallet balance (own money and bonus), last 20 wallet entries, last orders; **Refund** (own money only, uses the existing `refund_wallet`) and **Add cash** above the staff limit (admin cash top-up, no limit except the wallet maximum). An admin cannot remove their own admin role (stops the last admin locking everyone out).
3. **Menu.** List of dishes and activities by category with price, photo, sold-out and active switches. Edit a dish: name, description, category, price (AED, 2 decimals), photo upload (JPEG, PNG or WebP, up to 2 MB, into a public Supabase Storage bucket `menu-photos`), active. Add a dish. Activities: price and active only (options edited later). Changes show in guest, staff and kitchen menus at once (Realtime, already wired).
4. **Finance.** Pick a day (Dubai time). Day totals: card/test top-ups, cash top-ups, wallet sales, cash sales, refunds, cancellations, points issued. Lists: top-ups, orders (with cancel), refunds. **Shifts**: every shift of the day with station, staff, opening float, expected, counted, difference; closed shifts can be **signed off** with an optional note (signed-off shifts are read-only and show who signed and when). Admin can cancel any order not yet served, including a cash order whose shift has closed (the cash is recorded as handed back by the admin).
5. **Blind count.** The staff end-of-shift screen stops showing "Expected in drawer" and the difference, before and after sending. Staff see only what they counted and "Sent for sign-off". `shift_json` stops returning the expected cash to staff (admins still get it).
6. **Offers.** List carousel offers (promos) with title, subtitle, photo, button text, target, active switch and order (move up/down). Edit title, subtitle, button text, photo, active. Add and remove an offer.
7. **Settings.** Edit the existing settings rows with friendly labels and units: cash top-up limit (AED), wallet PIN amount (AED), food prep / late-order minutes, points per AED, test top-ups on/off, and any other existing key (shown with its description). Each change is confirmed and audit-logged by the existing settings trigger.
8. **Overview.** Today at a glance: wallet sales, top-ups, orders, average order, points issued, shifts waiting for sign-off, live orders by status. Numbers only, no chart in this version.

## Out of scope

- Stage 2 and 3 switches (Queues, Growth), ride skip time setting unless the key already exists, analytics charts, tiers and referral settings, targeted messages.
- Editing activity options, staff stations list, deleting users (account deletion is its own item).
- Stripe card refunds (Stripe not connected); refunds go back to the wallet only.
- CSV export (can follow once finance asks for a format).

## Build loop

`workflow.stepReview` is `feature`: build all steps, then review the whole feature in `/check` and `/audit current`. Checkpoint commits are disabled; a per-step commit only if you ask during `/implement`. `/complete` makes the final commit. Money, role and shift changes go through tdd-workflow (failing pgTAP test first), then security-reviewer and database-reviewer.

## Build steps

- [x] **1. Server: roles, admin cash, admin cancel, sign-off, blind count.** New migration with `admin_set_user_type(p_user, p_type)` (admin only, cannot demote self, audit row), `admin_cash_top_up(p_user, p_amount_fils, p_key)` (admin only, whole dirhams, wallet maximum, ledger kind cash_top_up with no shift, guest notification), `admin_sign_off_shift(p_shift, p_note)` (closed shifts only, once), `cancel_order` allows admin for a cash order whose shift is closed (recorded as handed back by the admin, outside any drawer), `shift_json` hides expected and difference from non-admins, `admin_day_report(p_day)` returning totals, top-ups, orders, refunds and shifts for a Dubai day, and Storage bucket `menu-photos` (public read, admin write, 2 MB, jpeg/png/webp). Done when: pgTAP tests prove a staff member gets FORBIDDEN on each admin function, an admin cannot demote themselves, AED 2,500 cash from an admin lands in the wallet, a closed shift signs off once only, staff `current_shift` shows no expected cash, and the day report totals match the rows; `bash /home/claude/tools/dbtest.sh` passes.
- [x] **2. Admin shell and Users.** Router sends admin to `/admin`; rail/tabs; Users search, detail, role change, refund, admin cash top-up, each with loading, empty, error and success states. Done when: widget tests show an admin lands on the panel, changes a guest to staff (and that user's app switches), and is refused when demoting themselves; `flutter test` passes.
- [x] **3. Menu and photos.** Dish list, edit, add, photo upload, sold-out and active switches; activities price and active. Done when: a widget test edits a price and switches a dish off and the static guest menu reflects it; a photo over 2 MB or of another type is refused with a clear message.
- [x] **4. Finance and shifts.** Day picker, totals, lists, shift sign-off, admin cancel including closed-shift cash. Staff end-of-shift screen goes blind. Done when: a widget test signs off a closed shift and sees it read-only; the staff end-of-shift test no longer finds "Expected in drawer".
- [x] **5. Offers, Settings and Overview.** Promo list and edit, settings with friendly labels and units, overview numbers. Done when: a widget test changes the cash limit to AED 3,000 and a staff cash top-up of AED 2,500 then succeeds in the static backend; turning an offer off removes it from the guest Home carousel.
- [ ] **6. Live and checks.** Apply the migration live and verify md5; `flutter analyze`, all app and core tests, pgTAP; security-reviewer and database-reviewer on the migration; `graphify update .`. Push and deploy only after you approve.

## Files / areas

- `supabase/migrations/20261223160000_admin_panel.sql` (new), `supabase/tests/database/17_admin_panel.test.sql` (new)
- `packages/oasis_core`: `models/admin.dart` (UserSummary, DayReport, Setting), `AdminRepository` in `repositories.dart`, static version in `static_backend.dart`, errors mapping
- `apps/oasis_app/lib/core/data/supabase_backend.dart` (SupabaseAdminRepository, Storage upload)
- `apps/oasis_app/lib/app/router.dart` (admin branches), `features/admin/presentation/` (shell, overview, users, user detail, menu, dish edit, finance, offers, settings, account)
- `features/staff/presentation/end_shift_screen.dart` (blind count)
- `oasis_ui`: reuse existing cards, dialogs, toasts, EmptyState; only add a shared table row widget if two screens need it

## Data / contracts

- All money in fils (bigint); AED shown with `Money.format`; admin cash in whole dirhams.
- Admin writes: catalog, promos and settings through existing admin RLS policies; roles, cash, cancel, sign-off through security-definer functions in `private` with a thin `public` entry, `FORBIDDEN` / `VALIDATION_FAILED` / `SHIFT_CLOSED` app errors, idempotency key 8 to 100 characters on cash.
- Shift sign-off adds `signed_off_at timestamptz`, `signed_off_by uuid`, `sign_off_note text (<= 200)` to `shifts`.
- Photos: bucket `menu-photos`, path `<item id>/<random>.<ext>`, public URL stored in `menu_items.photo` / `promos.photo`.
- Every admin action writes an `audit_log` row.

## Testing

- pgTAP `17_admin_panel` (permissions, self-demote, cash, sign-off once, blind shift_json, day report sums, closed-shift cash cancel).
- Widget tests: admin routing and role change, menu edit, shift sign-off, settings limit, blind staff count.
- No browser tests (no Browser tests command).

## Notes for the AI

- Reuse `StationQueue`/kitchen shell layout patterns and `showOasisConfirm`; one new dependency, `file_picker`, for photo upload (approved by the owner 2026-12-23).
- Guest-entered text (names, notes) renders as plain `Text`, never HTML.
- Keep gold off readable text; numbers use tabular figures.

