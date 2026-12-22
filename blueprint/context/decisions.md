# Product decisions recorded during the build

| Date | Question | Answer |
|---|---|---|
| 2026-12-17 | Theme | Light and dark themes now (brought forward from Stage 2). The app follows the phone until the guest taps the sun/moon button on Home; the choice is saved on the device. |
| 2026-12-17 | Loyalty tier names and ranges | Gold 0–999, Platinum 1,000–2,999, Diamond 3,000+ points. Shown as black carbon-fibre cards; the tier shows only in a metal trim (gold, platinum, a blue-violet prism) on the edge, chip, bar and name. Chosen over metal, desert-sky and glass cards. |
| 2026-12-17 | Dark theme shade | Lighter deep olive to match the website (background `#272B16`, cards `#2D3119` to `#373C21`), instead of warm black. The owner chose this knowingly over the brand guide's no-green rule; the rule now allows it for the dark background only. |
| 2026-12-21 | Backend environments | Two: `local` (Supabase in Docker on the Mac, for building and testing) and `live` (the hosted Supabase project, for deployment and use from anywhere). Every change is tested on local first, then moved to live with migrations and function deploys. Replaces the earlier dev/staging/prod plan; staging can be added later. |
| 2026-12-21 | Starting settings (samples, editable in admin) | 1 point per AED; wallet PIN above AED 200; manager needed for cash top-ups above AED 2,000; paid credit never expires, bonus credit expires after 30 days. |
| 2026-12-21 | Late-order warning | 15 minutes. |
| 2026-12-21 | Who changes Supabase | The owner hands Supabase to the AI: it makes all backend and database changes, including applying them to the live project, through migrations kept in the repo. Changes are tested before they reach live; the owner is told what changed. |
| 2026-12-21 | Wallet spend order | Bonus credit is used first when a guest pays, then paid money. |
| 2026-12-21 | Points on bonus credit | Points are earned only on the part paid with the guest's own (paid) money; bonus credit earns no points. |
| 2026-12-21 | Wallet refunds | Staff/admin can refund paid money; done only by an admin and recorded; bonus credit is never refunded. Exact policy text later with finance. |
| 2026-12-21 | Maximum wallet balance | AED 5,000 cap, stored as an editable setting. |
| 2026-12-21 | First live test build | Connect what is ready now: real email-code sign-in, real menu, rides and offers, real wallet balance, points and history. Top-up and ordering stay off in live mode with a clear "not connected yet" message until steps 16 and 17. The app refreshes every 20 seconds until Realtime arrives in step 18. |
| 2026-12-21 | Sign-in code | Live Supabase sends a 6-digit code that lasts 1 hour, one new code a minute. Both the "Magic link or OTP" and "Confirm sign up" emails show the code. Built-in Supabase email is for testing only; real email comes with step 15. |
| 2026-12-21 | Default theme | Light is the default; dark only when the guest picks it (the choice is remembered). |
| 2026-12-21 | Email sender | Sign-in emails come from "Al Marmoom Oasis" <no-reply@alsalah.app> via Resend (alsalah.app is the parent company domain). An Al Marmoom domain can replace it before launch; only the sender setting changes. |
| 2026-12-21 | Email rate limit | 100 emails per hour while testing (Resend free plan allows 100 a day); revisit before launch. |
| 2026-12-21 | Card top-up screen | Stripe's in-app payment sheet (card, Apple Pay, Google Pay); the web test build shows Stripe's card form. |
| 2026-12-21 | Own top-up amount | AED 50 to AED 5,000 per payment, whole dirhams, and never past the AED 5,000 wallet cap. Stored as settings. |
| 2026-12-21 | Package bonus | No bonus on any package for now; bonus tiers come later as an admin setting. |
| 2026-12-21 | Shareable live test link | The live web build is hosted on GitHub Pages from the `gh-pages` branch: https://usama-gkr7.github.io/al-marmoom-oasis/ (built with `--base-href /al-marmoom-oasis/`, live defines). Share privately only: anyone with the link can sign up. Updated after each step. |
| 2026-12-21 | Test top-up before Stripe | Until Stripe is connected, a signed-in guest can add AED 50 to 5,000 to their own wallet without a card (server function `test_top_up`, ledger kind `test_top_up`, setting `test_top_ups_enabled`). Turn it off (0) when card top-ups go live; anyone with the test link can add money while it is on. |
| 2026-12-21 | Build order | Step 17 (ordering) is built before step 16 (Stripe), which waits for Stripe access. |
| 2026-12-21 | Test link on Vercel | The live test web app is hosted on Vercel: https://al-marmoom-oasis.vercel.app (team Usama Work, project al-marmoom-oasis). Vercel serves the prebuilt files on the deploy-only branch `vercel-web` (Flutter is built locally with `--base-href /`); its ignore step skips every other branch. Replaces the GitHub Pages link. Share privately: anyone with the link can sign up and add test money. |
| 2026-12-22 | Notifications service | Push with Firebase Cloud Messaging (project `al-marmoom-oasis`), in-app with a Supabase `notifications` table and Realtime. Pushed: food ready, ticket ready, cash added at the counter, refunds. In-app only: preparing, own top-ups, bonus. Permission is asked from a button after an order, never at first launch. iPhone push waits for the Apple Developer account. |
| 2026-12-22 | UI polish direction | "Desert night jewel": quiet off-white chrome, one showpiece per screen (the metal member card on Home), a gold horizon line (two dunes) as the signature progress mark, headings at 600-700 weight, sentence case on the card, near-solid black cart bar. Rolled out Home first on branch `feature/ui-polish`; `ui-before-polish` keeps the old look. |
