# Backend API

What the apps can read and change in Supabase, and who may do it. Money is integer fils
(AED 1 = 100 fils) and prices include 5% VAT. Every table has Row Level Security; the role
comes from `profiles.user_type`, never from anything the app sends.

Updated for feature 14 (wallet ledger). Server functions for top-ups, orders and roles are
added by features 16 to 22 and listed here as they arrive.

## Roles

| Role | Who | Set by |
|---|---|---|
| `anon` | Not signed in | Supabase |
| `guest` | Every new sign-in (default) | Automatic, on sign-up |
| `staff`, `kitchen`, `admin` | Team members | An admin (feature 22) |

## Tables

### `profiles`

One row per signed-in user, created automatically on sign-up.

| Column | Type | Notes |
|---|---|---|
| `id` | uuid | Same as the sign-in user. A guest with wallet history cannot be hard-deleted (money records are kept); account deletion anonymises the profile instead (feature 19) |
| `email` | text | Sign-in email, kept in step with Auth automatically |
| `full_name` | text, up to 100 characters | Editable by the user |
| `mobile` | text, up to 20 characters | Editable by the user, optional |
| `user_type` | `guest`, `staff`, `kitchen`, `admin` | Default `guest`; users cannot change it |
| `created_at`, `updated_at` | timestamptz | |

| Who | Read | Change |
|---|---|---|
| anon | nothing | nothing |
| signed-in user | own row | own `full_name` and `mobile` only |
| admin | every row | (role changes arrive in feature 22) |

### `menu_items`

Menu and bites. `id` is a short text id (`burger`, `luqaimat`) that the app also uses for photos.

| Column | Type | Notes |
|---|---|---|
| `id` | text, `a-z 0-9 -`, up to 40 | |
| `name` | text, 1 to 80 | |
| `price_fils` | integer, 0 or more | Includes VAT |
| `category` | `mains`, `sides`, `drinks`, `bites` | |
| `description` | text, up to 400 | |
| `art`, `photo` | text | Illustration and photo keys bundled in the app |
| `unit_label` | text | For example "Per plate" |
| `tags` | text[] | |
| `sample_price` | boolean | Placeholder price not yet confirmed |
| `sold_out` | boolean | Shown greyed; cannot be ordered |
| `active` | boolean | Hidden from guests and staff when false |
| `sort_order` | integer | |

### `activities` and `activity_options`

Rides, the stud tour and henna. Each activity has one or more options: a length in `minutes`
(empty for henna and the tour) and a `price_fils`.

`activities` columns: `id`, `name`, `kind` (`ride`, `tour`, `henna`), `station`, `description`,
`art`, `photo`, `unit_label`, `unit_name` ("rider" or "hand"), `wait_minutes`, `sold_out`,
`active`, `sort_order`. `activity_options` columns: `id`, `activity_id`, `minutes`, `price_fils`
(one option per activity and length).

### `promos`

Offers carousel slides: `tag`, `title`, `subtitle`, `cta`, `art`, `photo`, `action`
(`open_item`, `add_deal`, `open_rides`, `open_activity`, `notify`), `target_id`, `active`, `sort_order`.
`open_item` and `open_activity` must name their `target_id`.

Access for `menu_items`, `activities`, `activity_options` and `promos`:

| Who | Read | Change |
|---|---|---|
| anon and signed-in users | active rows (sold-out included) | nothing |
| admin | every row | add, edit, remove |

### `settings`

| Key | Starting value | Meaning |
|---|---|---|
| `points_per_aed` | 1 | Points earned per AED paid from the wallet |
| `vat_percent` | 5 | VAT included in every price |
| `wallet_pin_above_fils` | 20000 | Staff manual orders above AED 200 need the guest's PIN |
| `cash_top_up_manager_above_fils` | 200000 | Cash top-ups above AED 2,000 need a manager |
| `bonus_credit_expiry_days` | 30 | Bonus credit expires; paid credit never does |
| `late_order_warning_minutes` | 15 | Kitchen board marks an order late |
| `ride_skip_minutes` | 10 | Ride staff may skip a guest who is not there |
| `wallet_max_balance_fils` | 500000 | Most a wallet can hold (AED 5,000) |

All start as samples (`sample = true`). Signed-in users read them; only admins change values,
and every value must be a number of 0 or more. `updated_by` and `updated_at` are filled in by the
database. New keys are added by migration.

## Wallet and points

Money only moves through the functions below, never by writing to a table. Every line is kept
for good: nobody can change or delete one, not even the database owner. A guest's balance is the
sum of their lines.

- **Own money** (`paid_fils`) comes from card or cash top-ups. It never expires, earns points
  when spent and is the only money an admin can refund.
- **Bonus credit** (`bonus_fils`) is free credit (referrals, Stage 2). It is spent first, earns
  no points, is never refunded and expires 30 days after it is given (the expiry job comes with
  referrals).
- A wallet holds at most `wallet_max_balance_fils` (AED 5,000) and can never go below zero.
- Every request carries an `idempotency_key` (8 to 100 characters, a fresh UUID per action).
  Sending the same request again returns the first result and changes nothing; the same key with
  a different amount fails with `IDEMPOTENCY_CONFLICT`.

### `wallet_entries`

| Column | Notes |
|---|---|
| `id` | |
| `user_id` | The guest |
| `kind` | `card_top_up`, `cash_top_up`, `bonus_credit`, `order_payment`, `refund`, `bonus_expiry` |
| `paid_fils`, `bonus_fils` | Signed: money in is positive, money out negative |
| `bonus_expires_at` | Only on `bonus_credit` |
| `reference` | Payment id, order number or refund reason |
| `idempotency_key`, `created_by`, `created_at` | |

### `points_entries`

`id`, `user_id`, `kind` (`earned`, `adjustment`), `points`, `reference`, `idempotency_key`,
`created_by`, `created_at`. Points are `points_per_aed` for every whole AED of own money paid,
written in the same step as the payment (key `pts:<payment key>`).

### `audit_log`

`id`, `actor`, `action` (`wallet.credit`, `wallet.debit` (with its points), `wallet.refund`),
`target_user`, `details`, `created_at`. One row for every money action.

### `wallet_balances` (view)

`user_id`, `paid_fils`, `bonus_fils`, `balance_fils`, `points`.

| Who | `wallet_entries`, `points_entries`, `wallet_balances` | `audit_log` |
|---|---|---|
| anon | nothing | nothing |
| signed-in user | own rows | nothing |
| admin | every row | every row |
| anyone | no inserts, updates or deletes | no inserts, updates or deletes |

### Functions the apps can call

**`refund_wallet(p_user uuid, p_amount_fils bigint, p_reason text, p_idempotency_key text)`**
(admin only). Refunds the guest's own money; bonus credit is never refunded.
Returns `{ "entry_id", "paid_fils", "balance_fils" }`.
Errors: `FORBIDDEN`, `VALIDATION_FAILED` (amount, reason of 1 to 200 characters, key),
`NOT_FOUND`, `INSUFFICIENT_BALANCE` (less own money than the refund), `IDEMPOTENCY_CONFLICT`.

**`test_top_up(p_amount_fils bigint, p_idempotency_key text)`** (signed-in guest, own wallet only).
Adds money without a card while Stripe is not connected; switched by the setting
`test_top_ups_enabled` (1 on, 0 off; turn off when card top-ups go live). Amount: whole dirhams
between `top_up_min_fils` and `top_up_max_fils` (AED 50 to 5,000), and never past the wallet cap.
The ledger line has kind `test_top_up`. Returns `{ "entry_id", "paid_fils", "bonus_fils", "balance_fils" }`.
Errors: `TEST_TOP_UPS_OFF`, `VALIDATION_FAILED`, `WALLET_LIMIT_EXCEEDED`, `IDEMPOTENCY_CONFLICT`.

**`place_order(p_lines jsonb, p_idempotency_key text)`** (signed-in guest). `p_lines` is
`[{ "item_id": "burger", "quantity": 2 }, { "item_id": "horse", "minutes": 30, "quantity": 1 }]`
(1 to 30 lines, quantity 1 to 20; `minutes` only for activities that have lengths). The app sends no
prices: the server prices each line from `menu_items` or `activity_options`, takes the total with
`debit_wallet` (bonus first, points on own money) and stores the orders, in one transaction. Food
lines become one order (number `A…`); each activity line becomes its own ticket (`R…`) with its
station and queue position. Points are shared across the orders by value. A repeated request
returns the orders it already made and takes nothing more.
Returns `{ "orders": [ { id, number, type, status, total_fils, points, station, queue_position, created_at, order_items: [...] } ], "balance_fils" }`.
Errors: `VALIDATION_FAILED`, `NOT_FOUND` (item or ride length not offered), `SOLD_OUT`
(details `{ item_id, name }`), `INSUFFICIENT_BALANCE`.

### Admin panel (feature 22)

Admins read users, wallets, orders, the menu, offers and settings through the admin RLS rules on each
table, and edit dishes, ride prices, offers and settings the same way (every change leaves an
`audit_log` row with the old and new values). Money, roles and sign-offs go through these functions,
which check `is_admin()` again:

- **`admin_set_user_type(p_user uuid, p_type user_type)`**: new role; the user's app switches at once.
  An admin cannot change their own role; someone with an open shift cannot lose the staff role.
  Errors: `FORBIDDEN`, `VALIDATION_FAILED`, `NOT_FOUND`.
- **`admin_cash_top_up(p_user uuid, p_amount_fils bigint, p_idempotency_key text)`**: cash an admin took,
  above the staff limit; whole dirhams, the wallet maximum still applies, the guest is told. Belongs to
  no drawer, so it is refused while the admin has a shift of their own open. Returns what
  `credit_wallet` returns. Errors: `FORBIDDEN`, `VALIDATION_FAILED`, `NOT_FOUND`, `WALLET_LIMIT_EXCEEDED`.
- **`admin_sign_off_shift(p_shift uuid, p_note text)`**: signs off a counted shift once (note up to 200
  characters; not your own shift). Returns the shift. Errors: `FORBIDDEN`, `VALIDATION_FAILED`,
  `NOT_FOUND`, `INVALID_STATUS`.
- **`admin_day_report(p_day date)`**: one Dubai day: `totals` (card and cash top-ups, wallet and cash
  sales, order count and average, refunds, cash handed back by an admin, cancelled, points issued),
  `top_ups`, `refunds`, `orders` (newest 1,000, `orders_truncated`), `shifts` (the day's, plus any still
  waiting for sign-off), `waiting_sign_off` and `live` counts. Errors: `FORBIDDEN`, `VALIDATION_FAILED`.
- **`admin_range_report(p_from date, p_to date)`**: analytics for Dubai days `p_from` to `p_to`
  (both included, at most 400): `totals` and `previous` (the same totals for the period of the same
  length just before), `bucket` (`hour` for one day, `day` up to 62 days, `month` beyond), `series`
  (every bucket with `sales_fils`, `orders`, `top_ups_fils` and `previous_sales_fils`), `top_items`
  (8), `by_area`, `top_ups_by_method` (card, test, cash), `peak_hours` (24 order counts),
  `waiting_sign_off` and `live`. Shares its totals with `admin_day_report`. Errors: `FORBIDDEN`,
  `VALIDATION_FAILED`.
- **`cancel_order`** also lets an admin cancel a cash order after its shift closed; the cash is handed
  back by the admin and the counted shift keeps the order in its totals.

Shifts are counted blind: for anyone but an admin, shift results leave out `expected_fils` and
`difference_fils`, and while the shift is open also `cash_top_ups_fils` and `cash_orders_fils`; the
`shifts.expected_fils` column is not readable by the apps. Dish and offer photos go to the public
Storage bucket `menu-photos` (JPEG, PNG or WebP, up to 2 MB, admins only).

### `orders` and `order_items`

Read-only for the apps. Guests read their own orders; staff, kitchen and admin read all. Written
only by `place_order` (status changes come with the kitchen board, feature 21). Status:
`paid`, `cooking`, `ready`, `served`.

### Notifications and push (feature 18)

**`notifications`**: a guest reads their own; the only change they can make is `read_at`.
Written by the server: when an order moves on (food preparing and ready, tickets ready) and when
money is added or refunded. `push` marks the ones sent to devices; `pushed_at` is set when
`send-push` claims one (sent once). Profile switches `notify_orders`, `notify_rides`,
`notify_offers` decide `push` for new ones.

**`push_tokens`**: a guest's devices (`web`, `android`, `ios`), at most 10 each. Registered with
**`register_push_token(p_token text, p_platform text)`**; a token moves to the last guest who
signed in on it. Guests can delete their own (sign-out).

**`set_order_status(p_order uuid, p_status order_status)`** (staff, kitchen, admin): forward only
(`paid` → `cooking` → `ready` → `served`; tickets skip `cooking`). Errors: `FORBIDDEN`,
`NOT_FOUND`, `INVALID_STATUS`. Returns the order in the `place_order` shape.

**Edge Function `send-push`** (`POST { "id": <notification id> }`, no login, called by the
database through pg_net with the URL in Vault `push_function_url`): claims an unsent push
notification from the last 15 minutes, sends it through Firebase Cloud Messaging (HTTP v1, service
account in the secret `FIREBASE_SERVICE_ACCOUNT`), removes tokens Firebase reports as gone.
Returns `{ "data": { "sent", "removed", "failed" } }` or `{ "error": { code, message } }`
(`VALIDATION_FAILED`, `NOT_CONFIGURED`, `SERVER_ERROR`).

Realtime: `orders`, `wallet_entries` and `notifications` are published; the app follows the
signed-in guest's rows (read policies apply).

### Server-only functions

Not reachable from the apps; later server functions call them inside their own transaction.

| Function | Used by | Does |
|---|---|---|
| `private.credit_wallet(user, kind, paid_fils, bonus_fils, reference, key, actor)` | Stripe webhook (16), cash top-up (20), test top-up | Adds own money (`card_top_up`, `cash_top_up`, `test_top_up`) or bonus (`bonus_credit`); refuses over the cap |
| `private.debit_wallet(user, amount_fils, reference, key, actor)` | `place_order` | Takes unexpired bonus first, then own money, and in the same step adds points for the own money taken; returns `{ entry_id, paid_fils, bonus_fils, balance_fils, points }` |

Each locks the guest's wallet for the transaction, so two payments at the same moment cannot
both spend the same money (callers stay in Supabase's default READ COMMITTED mode). A repeated
request returns the balance as it is now, not as it was the first time.

Not yet: staff reading a guest's balance (feature 20, through a function), and the cash
manager limit (enforced by the cash top-up function in feature 20). Bonus credit that has
expired stops counting at once; a Stage 2 job records it as a `bonus_expiry` line.

## Error codes

Database functions raise errors in one shape: the message is the code below, the hint is a plain
sentence for the user, and the detail is JSON with the numbers (for example
`{"balance_fils": 4000, "amount_fils": 4500, "missing_fils": 500}`). The SQLSTATE is `PT` plus the
HTTP status, so the Data API answers with that status and the body
`{ "code": "PT409", "message": "INSUFFICIENT_BALANCE", "hint": "Not enough balance.", "details": "<JSON text>" }`;
the app reads the code from `message` and decodes `details`. Edge Functions pass the same errors on as
`{ "error": { "code", "message", "details" } }` with the HTTP status shown.

| Code | HTTP | Meaning |
|---|---|---|
| `VALIDATION_FAILED` | 400 | An amount, reason or key is not valid |
| `FORBIDDEN` | 403 | The caller's role may not do this |
| `NOT_FOUND` | 404 | The guest, item or ride length does not exist |
| `SOLD_OUT` | 409 | An item in the order is sold out (details name it) |
| `TEST_TOP_UPS_OFF` | 409 | Adding money without a card is switched off |
| `INVALID_STATUS` | 409 | An order can only move forward |
| `INSUFFICIENT_BALANCE` | 409 | Not enough money (details say how much is missing) |
| `WALLET_LIMIT_EXCEEDED` | 409 | The wallet would go over its limit |
| `IDEMPOTENCY_CONFLICT` | 409 | The key was already used for a different request |
| `APPEND_ONLY` | 409 | A ledger or audit line cannot be changed or deleted |

Plain database errors the apps can meet. The Supabase repositories (feature 19) turn them into `AppFailure` types:

| Postgres code | Meaning |
|---|---|
| `42501` | Not allowed (missing permission, for example changing `user_type`) |
| `23514` | A value broke a rule (for example a negative price or a name that is too long) |
