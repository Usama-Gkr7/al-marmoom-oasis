# 15. Email code sign-in

Completed 2026-12-21 on `stage1-backend`.

## What was built
- The guest app talks to live Supabase when `USE_STATIC_DATA=false`: email code sign-in, sign-up details, saved sign-in on restart, menu, rides, offers, wallet balance, points and history (polled every 20 s until Realtime in step 18). Top-up and ordering show "not connected yet" in live mode.
- Live Auth: 6-digit email code, valid 1 hour, both email templates show the code. Email goes through Resend (custom SMTP, sender "Al Marmoom Oasis" <no-reply@alsalah.app>, domain verified), 100 emails per hour, one per user per minute.
- Role routing: `redirectFor` in `app/router.dart`. Guests use the guest app; staff, kitchen and admin land on `RoleScreen` (staff: coming in step 20; kitchen and admin: use the web apps, steps 21 and 22). An unknown `user_type` is refused with a clear message.
- Verify screen: "Resend code" really sends a new code and waits 60 s; the demo code shows only in the static demo.

## Checks
- `flutter analyze` clean; app tests 14 passing (mapping, error mapping, role routing, theme default).
- Live: owner signed in and got a profile; a code sent through Resend was delivered.

## Left for later
- Real staff, kitchen and admin screens (steps 20 to 22). Until the admin panel exists, `user_type` is changed with SQL by the AI.
- Resend free plan: 100 emails a day. Upgrade, and switch to an Al Marmoom sending domain, before launch.
