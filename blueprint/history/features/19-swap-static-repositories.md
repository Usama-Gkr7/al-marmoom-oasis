# 19. Swap static repositories for Supabase ones

Completed 2026-12-23, feature by feature alongside steps 15 to 22 (no separate branch).

## What was built
- Every repository the screens use has a Supabase version next to the static demo one: catalog, auth, wallet, orders, notifications, staff, kitchen and admin (`apps/oasis_app/lib/core/data/supabase_backend.dart`). `USE_STATIC_DATA` picks one; screens see the same interfaces.
- One error map (`appFailureFrom`) turns every server code (`VALIDATION_FAILED`, `FORBIDDEN`, `NOT_FOUND`, `INVALID_STATUS`, `INSUFFICIENT_BALANCE`, `WALLET_LIMIT_EXCEEDED`, `NO_SHIFT`, `CASH_LIMIT_EXCEEDED`, `QR_EXPIRED`, `RATE_LIMITED`, `SHIFT_CLOSED`, ...) and network failure into an `AppFailure` with a plain message; every call has a 20-second timeout.
- Live reads follow Realtime (profile, orders, wallet, notifications, menu, rides, offers) with a 60-second refresh as a fallback.

## Checks
- Mapping tests in `test/supabase_mapping_test.dart` (orders, ledger, cancelled orders, unknown roles refused).

## Left for later
- Card top-up stays on the switchable test top-up until Stripe (step 16).
