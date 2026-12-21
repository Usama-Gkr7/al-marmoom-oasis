# Backend API

What the apps can read and change in Supabase, and who may do it. Money is integer fils
(AED 1 = 100 fils) and prices include 5% VAT. Every table has Row Level Security; the role
comes from `profiles.user_type`, never from anything the app sends.

Updated for feature 13 (Supabase foundation). Server functions for money, orders and roles are
added by features 14 to 22 and listed here as they arrive.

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
| `id` | uuid | Same as the sign-in user; deleted with the account |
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

All start as samples (`sample = true`). Signed-in users read them; only admins change values,
and every value must be a number of 0 or more. `updated_by` and `updated_at` are filled in by the
database. New keys are added by migration.

## Error codes

Database errors the apps can meet so far. The Supabase repositories (feature 19) turn them into `AppFailure` types:

| Postgres code | Meaning |
|---|---|
| `42501` | Not allowed (missing permission, for example changing `user_type`) |
| `23514` | A value broke a rule (for example a negative price or a name that is too long) |
