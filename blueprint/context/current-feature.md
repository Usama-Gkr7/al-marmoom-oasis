# Current Feature: 18. Realtime and push

> Build-plan line: "Realtime and push - live order status, food-ready push via Firebase Cloud Messaging"
> Approved in chat 22 Dec (Firebase project `al-marmoom-oasis`: web app, Android app `ae.almarmoom.oasis_app`, web push key). iPhone push waits for the Apple Developer account.

## What the guest gets
- Orders, wallet and notifications update at once (Supabase Realtime), with a slower refresh as a fallback.
- Bell: a notifications list with an unread badge; opening it marks them read.
- Push (Firebase Cloud Messaging) on Android and the web test app: food ready ("Your order A105 is ready"), ride or henna ticket ready ("R106 is ready, please go to Stables"), and cash added at the counter. In-app only: preparing, served, own top-ups.
- Permission is asked after the first order, never at first launch. Profile switches (order ready, ride alerts, offers) are saved on the server and respected when sending.

## Server
- `notifications` (own rows only; guests may only set `read_at`), `push_tokens` (own; registered through `register_push_token`, a token moves to the newest user), profile switches `notify_orders`, `notify_rides`, `notify_offers`.
- Triggers write notifications when an order's status changes and when money is added. A notification that should push calls the Edge Function `send-push` through pg_net (URL kept in Vault; skipped where pg_net or the URL is missing, as in local tests).
- `send-push` takes only a notification id, claims it once (`pushed_at`), checks the guest's switch, sends through FCM HTTP v1 with the service account in the secret `FIREBASE_SERVICE_ACCOUNT`, and removes tokens Firebase reports as gone. Calling it twice sends nothing twice.
- `set_order_status(order_id, status)`: staff, kitchen and admin only, forward-only (paid → cooking → ready → served), for testing now and for the kitchen board later.

## Checks
- pgTAP first: who sees and changes what, the triggers, the status function and its rules.
- Dart tests for mapping; analyze clean. Security and database reviews.
- Live: move a test order to Ready and receive the push on Android Chrome or desktop.

## Not in this step
iPhone push (APNs key), offers campaigns, notification sounds per type, Stripe (16).
