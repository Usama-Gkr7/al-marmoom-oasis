# 18. Realtime and push

Completed 2026-12-22 on `stage1-backend`, verified live with the owner on desktop Chrome (macOS).

## What was built
- Live updates: the app follows the signed-in guest's `orders`, `wallet_entries` and `notifications` with Supabase Realtime; a 60-second refresh covers dropped connections.
- In-app notifications: `notifications` table (own rows, guests may only mark read), bell list with unread badge, written by triggers when an order moves on (food preparing and ready, tickets ready) and when money is added or refunded.
- Push: Firebase Cloud Messaging (project `al-marmoom-oasis`). The database calls the Edge Function `send-push` through pg_net (URL in Vault); it claims each push notification once, sends via FCM HTTP v1 with the service account secret, and removes dead tokens. Devices register through `register_push_token` (10 per guest, a token belongs to the last guest on it); sign-out removes and rotates the device token.
- Permission is asked from a tap: "Get an alert when it's ready" after an order, or Profile > Notifications > "Alerts on this device". Profile switches (order ready, ride alerts, offers) are saved on the server and decide whether a notification is pushed.
- `set_order_status` (staff, kitchen, admin; forward only; tickets skip cooking) for the kitchen board and counter.

## Checks
- pgTAP 184 passing (11_notifications 27). Dart: app 23, core 12. Deno: send-push 4 (message shape, gone tokens, Google token signing). `flutter analyze` clean.
- Security and database reviews: no critical findings; all findings fixed before going live (JWT off only for send-push, pg_net enabled in the migration, token cap and rotation, no internal errors returned, per-device error handling, amounts under AED 1, tickets never "cooking", idempotent publication).
- Live: orders A106, A108, A109 moved to Ready from the database; in-app notifications arrived instantly; push sent (FCM sent 1, failed 0) and shown on macOS when the app window was closed.

## Learned during the live test
- The "turn on" offer was hidden by an inverted check; fixed with a test.
- Chrome can refuse the first push subscription while the push service worker is still starting; the worker now starts on page load and token requests retry.
- With the app window open, the message goes to the in-app banner instead of a system notification (Firebase behaviour); with it closed, macOS shows it. macOS must allow Chrome notifications (System Settings > Notifications > Google Chrome).

## Left for later
- iPhone push: needs the APNs key from the Apple Developer account, added with the iOS build.
- Android build not yet tested on a device (config and channel are in place).
- shortcut: classic FCM token API (`getToken`), deprecated in firebase_messaging 17; move to installation-ID registration once confirmed for web.
