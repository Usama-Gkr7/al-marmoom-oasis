# Graph Report - al-marmoom-oasis  (2026-12-30)

## Corpus Check
- 259 files · ~159,926 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 24 file(s) not represented in the graph (top: .ttf 14, (none) 8, .lock 1)

## Summary
- 3816 nodes · 5873 edges · 166 communities (156 shown, 10 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 62 edges (avg confidence: 0.92)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `a3120a53`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Paid Services and Tools
- Open Business Decisions
- Staged Flows and Build Order
- Wallet, Payments and Backend
- Guest App and Admin Screens
- Login, Roles and Design Choices
- Roadmap Stages 1 and 2
- Stage 3 Growth Venues
- Tables, Rides and Queues
- models/admin.dart
- notifications_screen.dart
- tokens.dart
- supabase_backend.dart
- hold_to_confirm.dart
- CustomPainter
- static_backend.dart
- app.dart
- glass.dart
- rides_screen.dart
- review_order_screen.dart
- providers.dart
- push_service.dart
- motion.dart
- verify_code_screen.dart
- order_detail_screen.dart
- package:material_ui/material_ui.dart
- icons.dart
- admin_edit_screens.dart
- plates.dart
- desert_scene.dart
- catalog.dart
- domain/cart.dart
- loyalty.dart
- package:material_ui/material_ui.dart
- selectors.dart
- celebration.dart
- StatelessWidget
- fly_to_cart.dart
- dialogs.dart
- settings_screen.dart
- demo_seed.dart
- admin_money_screen.dart
- order.dart
- session.dart
- oasis_ui/pubspec.yaml
- oasis_app/pubspec.yaml
- explore_screen.dart
- sign_up_details_screen.dart
- Tables
- admin_widgets.dart
- inputs.dart
- router.dart
- catalog_sheets.dart
- Widget
- oasis_pass.dart
- spotlight_carousel.dart
- admin_settings_screen.dart
- repositories.dart
- catalog_widgets.dart
- cash_top_up_screen.dart
- VoidCallback
- admin_menu_screen.dart
- StatelessWidget
- states.dart
- qr_scan_panel.dart
- providers/admin.dart
- shell.dart
- user.dart
- horizon_line.dart
- models/staff.dart
- index.ts
- .mcp.json
- order_placed_screen.dart
- my_qr_screen.dart
- staff_history_screen.dart
- app_failure.dart
- typography.dart
- charts.dart
- State
- end_shift_screen.dart
- onboarding_screen.dart
- tier_card.dart
- ConsumerWidget
- cash_screen.dart
- String?
- photo_shrink.dart
- cancel_order_sheet.dart
- toast.dart
- StatelessWidget
- promo_carousel.dart
- walletSummaryProvider
- home_picks.dart
- package:go_router/go_router.dart
- package:flutter/services.dart
- ConsumerStatefulWidget
- Al Marmoom Oasis brand guide (always apply)
- admin_users_screen.dart
- buttons.dart
- top_up_screen.dart
- update_banner.dart
- dates.dart
- bottom_nav.dart
- steps
- orbit_explore_screen.dart
- photo-placeholders.md
- orders_screen.dart
- splash_screen.dart
- with
- search_screen.dart
- foodPrepMinutesProvider
- qr_scan_panel.dart
- invite_screen.dart
- manual_order_screen.dart
- package:oasis_core/oasis_core.dart
- StatefulWidget
- kitchen_history_screen.dart
- kitchen_board_screen.dart
- badges.dart
- chime_web.dart
- dart:async
- theme_mode.dart
- manual_order_screen.dart
- _MyQrScreenState
- page.dart
- staff_rules.dart
- admin_flow_test.dart
- app_version_stub.dart
- Development standards
- catalog_fixtures.dart
- static const
- staff_home_screen.dart
- sessionProvider
- sign_in_screen.dart
- _DesertSceneState
- ../models/order.dart
- ../../../core/providers/providers.dart
- OasisApp
- unlock_bar.dart
- rides_screen.dart
- cart_retry_test.dart
- AdminRepository
- NotificationRepository
- _TicketPiece
- payment_screen.dart
- member_tier_card.dart
- side_nav.dart
- oasis_core/pubspec.yaml
- admin_user_screen.dart
- order_links.dart
- build
- kitchen_stock_screen.dart
- pushServiceProvider
- ../core/providers/session.dart
- WalletRepository
- Architecture
- app_config.dart
- pubspec.yaml
- oasis_app/analysis_options.yaml
- money.dart
- oasis_ui/analysis_options.yaml
- oasis_core/analysis_options.yaml

## God Nodes (most connected - your core abstractions)
1. `sessionProvider` - 38 edges
2. `Al Marmoom Oasis App Project Brief` - 23 edges
3. `dependencies` - 20 edges
4. `adminRepositoryProvider` - 18 edges
5. `staffRepositoryProvider` - 17 edges
6. `cartProvider` - 17 edges
7. `menuProvider` - 16 edges
8. `soldOutProvider` - 16 edges
9. `walletSummaryProvider` - 16 edges
10. `Paid services and costs` - 16 edges

## Surprising Connections (you probably didn't know these)
- `Counter staff flow diagram` --semantically_similar_to--> `Counter staff flow`  [INFERRED] [semantically similar]
  docs/staged-flows.md → docs/staged-plan-and-flows.pdf
- `Stage 1 Launch roadmap` --semantically_similar_to--> `Stage 1 Launch`  [INFERRED] [semantically similar]
  docs/roadmap.md → docs/staged-plan-and-flows.pdf
- `Stage 2 Queues and polish roadmap` --semantically_similar_to--> `Stage 2 Queues`  [INFERRED] [semantically similar]
  docs/roadmap.md → docs/staged-plan-and-flows.pdf
- `Stage 3 Growth roadmap` --semantically_similar_to--> `Stage 3 Growth`  [INFERRED] [semantically similar]
  docs/roadmap.md → docs/staged-plan-and-flows.pdf
- `Kitchen web app` --semantically_similar_to--> `Kitchen display and runner screen`  [INFERRED] [semantically similar]
  docs/prototype-guide.md → docs/project-brief.pdf

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Guest purchase path** — docs_prototype_guide_top_up_screen, docs_prototype_guide_explore_tab, docs_prototype_guide_review_order_screen, docs_prototype_guide_orders_tab, docs_prototype_guide_1_point_per_aed [EXTRACTED 1.00]
- **Every way money moves** — docs_project_brief_stripe_top_up_with_verified_webhook, docs_project_brief_cash_top_up_at_counter, docs_project_brief_pay_and_place_order_function, docs_project_brief_manual_order_for_guests_without_data, docs_project_brief_append_only_wallet_ledger [EXTRACTED 1.00]
- **Must-have services for launch** — docs_paid_services_apple_developer_program, docs_paid_services_google_play_console, docs_paid_services_stripe, docs_paid_services_supabase, docs_paid_services_resend, docs_paid_services_google_workspace, docs_paid_services_domain_name [EXTRACTED 1.00]
- **Four role apps, one login** — docs_prototype_guide_guest_app, docs_prototype_guide_staff_app, docs_prototype_guide_kitchen_web_app, docs_prototype_guide_admin_panel, docs_prototype_guide_user_type_role_switch [EXTRACTED 1.00]
- **Three build stages** — docs_staged_plan_and_flows_stage_1_launch, docs_staged_plan_and_flows_stage_2_queues, docs_staged_plan_and_flows_stage_3_growth [EXTRACTED 1.00]

## Communities (166 total, 10 thin omitted)

### Community 0 - "Paid Services and Tools"
Cohesion: 0.12
Nodes (20): Apple Developer Program, AppsFlyer, Branch, Codemagic, Domain name, Figma, Firebase Cloud Messaging, Firebase Remote Config (+12 more)

### Community 1 - "Open Business Decisions"
Cohesion: 0.12
Nodes (19): Cash top-up limit without manager, Offline staff tablet behaviour, Open decisions with starting points, Points earn rate, Referral amounts, Refunds of unused balance, Tier levels, Wallet credit expiry (+11 more)

### Community 2 - "Staged Flows and Build Order"
Cohesion: 0.15
Nodes (19): Groups and parties, Suggested build order, Combined flow diagram, Counter staff flow diagram, Guest flow diagram, How everything flows (staged flows), Kitchen flow diagram, Rides flow diagram (+11 more)

### Community 3 - "Wallet, Payments and Backend"
Cohesion: 0.20
Nodes (14): Stripe, Al Marmoom Oasis App Project Brief, Audit log, Cash top-up at counter, Database tables, Kitchen display and runner screen, Loyalty points ledger, Manual order for guests without data (+6 more)

### Community 4 - "Guest App and Admin Screens"
Cohesion: 0.17
Nodes (16): Admin web dashboard, Admin analytics overview, Admin panel, Bites, Clickable HTML prototype, Explore tab, Guest app, Henna painting (+8 more)

### Community 5 - "Login, Roles and Design Choices"
Cohesion: 0.17
Nodes (7): Resend, Counter QR signed token, Email or phone OTP login, Row Level Security, Design system, Fully manual walk-in order, user_type role switch

### Community 6 - "Roadmap Stages 1 and 2"
Cohesion: 0.24
Nodes (7): Arabic text owner, Dark theme, Arabic language right to left, Stage 1 2 3 roadmap, Stage 1 Launch roadmap, Stage 2 Queues and polish roadmap, Wallet ledger and safe pricing

### Community 7 - "Stage 3 Growth Venues"
Cohesion: 0.25
Nodes (8): Activity time slots, Reward values and points expiry, Al Marmoom Oasis venue, Al Badya Village evening, Al Khayma menu and venue, Spend points on rewards, Stage 3 Growth roadmap, Time-slot bookings

### Community 8 - "Tables, Rides and Queues"
Cohesion: 0.33
Nodes (7): Ride capacity per animal, Table count and stay, 35 tables with 90-minute stay, Activity lines (rides), Allocation engine, Tables and waiting list flow, Rides and tours

### Community 9 - "models/admin.dart"
Cohesion: 0.02
Nodes (86): active, AdminActivityOption, AdminUser, AdminUserDetail, amountFils, art, artFor, at (+78 more)

### Community 10 - "notifications_screen.dart"
Cohesion: 0.06
Nodes (31): build, change, NotificationSettingsController, notificationRepositoryProvider, notificationsProvider, _ago, build, createState (+23 more)

### Community 11 - "tokens.dart"
Cohesion: 0.02
Nodes (105): accent, at, background, backgroundDark, backgroundLight, badge, black, brandGold (+97 more)

### Community 12 - "supabase_backend.dart"
Cohesion: 0.02
Nodes (125): activities, activityFromRow, adjustPoints, admin, adminUserFromRow, appFailureFrom, auth, _authSub (+117 more)

### Community 13 - "hold_to_confirm.dart"
Cohesion: 0.12
Nodes (16): build, _confirm, createState, destructive, dispose, _fill, _fired, hint (+8 more)

### Community 14 - "CustomPainter"
Cohesion: 0.09
Nodes (21): _GoldLattice, _Tear, _TickPainter, _RingPainter, _CelebrationPainter, _Stroke, _TrendPainter, _DesertPainter (+13 more)

### Community 15 - "static_backend.dart"
Cohesion: 0.02
Nodes (127): adjustPoints, _adminCash, adminPhotoMaxBytes, adminPhotoTypes, checkActivity, checkAdminPhoto, dayReport, deleteActivity (+119 more)

### Community 16 - "app.dart"
Cohesion: 0.09
Nodes (15): brightness, child, createState, didUpdateWidget, dispose, _fade, _from, _ThemeFade (+7 more)

### Community 17 - "glass.dart"
Cohesion: 0.02
Nodes (102): alignment, angle, banner, _bannerDark, _bannerLight, blur, body, border (+94 more)

### Community 18 - "rides_screen.dart"
Cohesion: 0.11
Nodes (20): staffRepositoryProvider, staffOrdersProvider, _submit, build, _move, _ShiftHome, _start, build (+12 more)

### Community 19 - "review_order_screen.dart"
Cohesion: 0.11
Nodes (17): big, _busy, color, createState, _error, icon, index, label (+9 more)

### Community 20 - "providers.dart"
Cohesion: 0.06
Nodes (31): SupabaseAuthRepository, SupabaseBackend, SupabaseCatalogRepository, SupabaseKitchenRepository, SupabaseOrderRepository, SupabaseStaffRepository, backend, catalogRepositoryProvider (+23 more)

### Community 21 - "push_service.dart"
Cohesion: 0.10
Nodes (14): _askedKey, available, _config, enable, forget, _init, _linkDevice, PushService (+6 more)

### Community 22 - "motion.dart"
Cohesion: 0.03
Nodes (73): _a, borderRadius, build, _c, _check, child, _clock, color (+65 more)

### Community 23 - "verify_code_screen.dart"
Cohesion: 0.12
Nodes (16): appConfigProvider, active, _busy, _code, createState, _demo, digit, _DigitBox (+8 more)

### Community 24 - "order_detail_screen.dart"
Cohesion: 0.09
Nodes (22): createState, dispose, flex, initState, _ItemRow, label, line, order (+14 more)

### Community 25 - "package:material_ui/material_ui.dart"
Cohesion: 0.07
Nodes (21): build, ItemGrid, items, soldOut, build, child, createState, initState (+13 more)

### Community 26 - "icons.dart"
Cohesion: 0.04
Nodes (49): apple, back, bag, bell, BrandIcon, _brandMap, build, cash (+41 more)

### Community 27 - "admin_edit_screens.dart"
Cohesion: 0.04
Nodes (47): _active, activity, activityId, _admin, all, art, b, base (+39 more)

### Community 28 - "plates.dart"
Cohesion: 0.09
Nodes (23): _back, build, busy, busyLabel, child, createState, didUpdateWidget, dispose (+15 more)

### Community 29 - "desert_scene.dart"
Cohesion: 0.06
Nodes (32): _base, build, _camel, caravan, cast, clock, createState, DesertSceneCast (+24 more)

### Community 30 - "catalog.dart"
Cohesion: 0.06
Nodes (34): action, ActivityKind, ActivityOption, art, category, choices, ComingSoon, cta (+26 more)

### Community 31 - "domain/cart.dart"
Cohesion: 0.13
Nodes (10): add, changeQuantity, isEmpty, itemCount, lines, points, _replace, _same (+2 more)

### Community 32 - "loyalty.dart"
Cohesion: 0.17
Nodes (10): label, LoyaltyRules, LoyaltyTier, minPoints, next, pointsFor, pointsToNextReward, rewardStep (+2 more)

### Community 33 - "package:material_ui/material_ui.dart"
Cohesion: 0.06
Nodes (28): deviceTilt, main, open, main, _settle, _settle, main, _order (+20 more)

### Community 34 - "selectors.dart"
Cohesion: 0.11
Nodes (17): _bar, build, compact, _gap, index, label, labels, max (+9 more)

### Community 35 - "celebration.dart"
Cohesion: 0.07
Nodes (30): build, _c, Celebration, _CelebrationState, child, coin, color, _colors (+22 more)

### Community 36 - "StatelessWidget"
Cohesion: 0.12
Nodes (14): build, children, danger, FoilEdge, _FoilEdgePainter, GlassGroup, icon, initial (+6 more)

### Community 37 - "fly_to_cart.dart"
Cohesion: 0.10
Nodes (19): box, build, _c, CartBadgeKey, createState, dispose, _Flyer, _FlyerState (+11 more)

### Community 38 - "dialogs.dart"
Cohesion: 0.12
Nodes (11): build, cancelLabel, _ConfirmDialog, confirmLabel, destructive, false, icon, message (+3 more)

### Community 39 - "settings_screen.dart"
Cohesion: 0.12
Nodes (17): notificationSettingsProvider, build, _confirmDelete, _confirmLogOut, createState, danger, icon, _InfoRow (+9 more)

### Community 40 - "demo_seed.dart"
Cohesion: 0.15
Nodes (11): acts, c, camel, cart, createProfile, menu, placeOrder, seedDemo (+3 more)

### Community 41 - "admin_money_screen.dart"
Cohesion: 0.12
Nodes (17): adminDayReportProvider, AdminMoneyScreen, _AdminMoneyScreenState, build, _busy, createState, _day, dispose (+9 more)

### Community 42 - "order.dart"
Cohesion: 0.06
Nodes (35): art, atCounter, cancelNote, cancelReason, cancelReasons, cancelReasonsFor, copyWith, description (+27 more)

### Community 43 - "session.dart"
Cohesion: 0.10
Nodes (19): authRepositoryProvider, _auth, build, copyWith, createProfile, email, finishOnboarding, _followProfile (+11 more)

### Community 44 - "oasis_ui/pubspec.yaml"
Cohesion: 0.08
Nodes (24): dependencies, flutter, flutter_svg, material_ui, description, dev_dependencies, flutter_lints, flutter_test (+16 more)

### Community 45 - "oasis_app/pubspec.yaml"
Cohesion: 0.06
Nodes (35): dependencies, file_picker, firebase_core, firebase_messaging, flutter, flutter_riverpod, go_router, image (+27 more)

### Community 46 - "explore_screen.dart"
Cohesion: 0.05
Nodes (30): a, b, _big, c, _categories, child, createState, dark (+22 more)

### Community 47 - "sign_up_details_screen.dart"
Cohesion: 0.11
Nodes (17): build, _busy, _Check, createState, dispose, _error, label, _mobile (+9 more)

### Community 48 - "Tables"
Cohesion: 0.10
Nodes (19): `activities` and `activity_options`, Admin panel (feature 22), `audit_log`, Backend API, Error codes, Functions the apps can call, `menu_items`, Notifications and push (feature 18) (+11 more)

### Community 49 - "admin_widgets.dart"
Cohesion: 0.06
Nodes (31): admin, adminKey, adminKeyDone, _amount, _amountError, _AmountSheet, _AmountSheetState, askReason (+23 more)

### Community 50 - "inputs.dart"
Cohesion: 0.09
Nodes (17): autofillHints, autofocus, build, controller, errorText, hint, icon, inputFormatters (+9 more)

### Community 51 - "router.dart"
Cohesion: 0.04
Nodes (5): _public, redirectFor, refresh, rootNavigatorKey, under

### Community 52 - "catalog_sheets.dart"
Cohesion: 0.04
Nodes (48): activity, _AddButton, _AddButtonState, _added, art, _back, barrierColor, barrierDismissible (+40 more)

### Community 53 - "Widget"
Cohesion: 0.18
Nodes (8): build, child, PhotoHero, radius, _RoundedPhoto, _shuttle, tag, turns

### Community 54 - "oasis_pass.dart"
Cohesion: 0.05
Nodes (38): build, child, _Figure, finish, foil, getClip, gradient, _group (+30 more)

### Community 55 - "spotlight_carousel.dart"
Cohesion: 0.07
Nodes (26): build, _Card, createState, _dayTints, dispose, entries, entry, height (+18 more)

### Community 56 - "admin_settings_screen.dart"
Cohesion: 0.18
Nodes (11): adminSettingsProvider, AdminSettingsScreen, build, _edit, endsWith, label, _labels, _order (+3 more)

### Community 57 - "repositories.dart"
Cohesion: 0.03
Nodes (53): activities, adjustPoints, cancel, cashOrder, cashTopUp, changes, comingSoon, createProfile (+45 more)

### Community 58 - "catalog_widgets.dart"
Cohesion: 0.12
Nodes (14): activity, ActivityTile, build, heroTag, item, ItemCard, onAdd, onOpen (+6 more)

### Community 59 - "cash_top_up_screen.dart"
Cohesion: 0.11
Nodes (18): _Added, _amount, balance, build, _busy, CashTopUpScreen, _CashTopUpScreenState, _confirm (+10 more)

### Community 60 - "VoidCallback"
Cohesion: 0.12
Nodes (15): ActionTile, dark, eyebrow, failureMessage, guest, GuestCard, highlight, icon (+7 more)

### Community 61 - "admin_menu_screen.dart"
Cohesion: 0.08
Nodes (27): _active, activity, _ActivityCard, _ActivityCardState, AdminMenuScreen, _AdminMenuScreenState, _busy, createState (+19 more)

### Community 62 - "StatelessWidget"
Cohesion: 0.05
Nodes (48): adminRangeReportProvider, AdminOverviewScreen, _AdminOverviewScreenState, AnalyticsRange, _Areas, _axis, before, build (+40 more)

### Community 63 - "states.dart"
Cohesion: 0.06
Nodes (32): action, actionLabel, build, _c, child, columns, count, createState (+24 more)

### Community 64 - "qr_scan_panel.dart"
Cohesion: 0.12
Nodes (15): amountFils, at, balanceFils, detail, empty, id, kind, label (+7 more)

### Community 65 - "providers/admin.dart"
Cohesion: 0.13
Nodes (16): adminActivitiesProvider, adminDishesProvider, adminLiveOrdersProvider, adminPromosProvider, watch, AdminActivityScreen, AdminDishScreen, AdminOfferScreen (+8 more)

### Community 66 - "shell.dart"
Cohesion: 0.08
Nodes (26): _a, AppShell, build, _c, cart, _CartBar, child, createState (+18 more)

### Community 67 - "user.dart"
Cohesion: 0.17
Nodes (10): copyWith, email, firstName, fullName, id, initial, mobile, referralCode (+2 more)

### Community 68 - "horizon_line.dart"
Cohesion: 0.14
Nodes (12): animate, build, colors, height, HorizonLine, _HorizonPainter, paint, _path (+4 more)

### Community 69 - "models/staff.dart"
Cohesion: 0.05
Nodes (42): amountFils, at, balanceFils, cashOrderCount, cashOrdersFils, cashTopUpCount, CashTopUpRecord, cashTopUpsFils (+34 more)

### Community 70 - "index.ts"
Cohesion: 0.11
Nodes (26): cors, db, handle(), secretKey(), wrongCode(), cleanCode(), cleanEmail(), decide() (+18 more)

### Community 72 - "order_placed_screen.dart"
Cohesion: 0.10
Nodes (19): _AlertOffer, _AlertOfferState, args, _burst, _BurstPainter, _busy, createState, dispose (+11 more)

### Community 73 - "my_qr_screen.dart"
Cohesion: 0.07
Nodes (30): body, _brightness, _c, changeFils, child, _close, _code, color (+22 more)

### Community 74 - "staff_history_screen.dart"
Cohesion: 0.09
Nodes (24): amount, build, createState, _day, detail, email, history, label (+16 more)

### Community 75 - "app_failure.dart"
Cohesion: 0.10
Nodes (23): _as, main, _settle, main, AppFailure, AuthFailure, CashLimitFailure, code (+15 more)

### Community 76 - "typography.dart"
Cohesion: 0.05
Nodes (33): _DetailRoute, build, _build, child, createState, dark, _dx, _EdgeSwipeBack (+25 more)

### Community 77 - "charts.dart"
Cohesion: 0.05
Nodes (36): bars, bottom, build, color, createState, dashed, didChangeDependencies, didUpdateWidget (+28 more)

### Community 78 - "State"
Cohesion: 0.23
Nodes (20): _SwipeToCloseState, _ColumnBarsState, _DrawIn, _RankedBarsState, _TrendChartState, AmbientLoop, _BobState, _CoinSpinState (+12 more)

### Community 79 - "end_shift_screen.dart"
Cohesion: 0.15
Nodes (12): _busy, _count, _Counted, _counts, createState, _done, EndShiftScreen, _EndShiftScreenState (+4 more)

### Community 80 - "onboarding_screen.dart"
Cohesion: 0.10
Nodes (20): art, body, build, child, createState, _DashedRing, dispose, _index (+12 more)

### Community 81 - "tier_card.dart"
Cohesion: 0.04
Nodes (45): build, carbon, card, ceramic, _ceramicName, _CeramicTrim, _Chip, createState (+37 more)

### Community 82 - "ConsumerWidget"
Cohesion: 0.16
Nodes (28): cartProvider, exploreFilterProvider, activitiesProvider, menuProvider, promosProvider, rightNowProvider, soldOutProvider, _ActivitySheetState (+20 more)

### Community 83 - "cash_screen.dart"
Cohesion: 0.25
Nodes (8): _busy, CashScreen, _CashScreenState, createState, dispose, _query, _results, _search

### Community 84 - "String?"
Cohesion: 0.22
Nodes (6): art, build, CatalogImage, fit, photo, preferArt

### Community 85 - "photo_shrink.dart"
Cohesion: 0.18
Nodes (7): decoded, longest, photo, photoMaxSide, photoPickMaxBytes, shrinkPhoto, main

### Community 86 - "cancel_order_sheet.dart"
Cohesion: 0.18
Nodes (11): answer, build, cancelOrderWithReason, _CancelSheet, _CancelSheetState, createState, dispose, _note (+3 more)

### Community 87 - "toast.dart"
Cohesion: 0.09
Nodes (19): build, _c, _close, _closing, createState, dispose, duration, entry (+11 more)

### Community 88 - "StatelessWidget"
Cohesion: 0.08
Nodes (18): build, GoldText, markSize, maxLines, OasisArabicName, OasisLockup, OasisLogoMark, onDark (+10 more)

### Community 90 - "promo_carousel.dart"
Cohesion: 0.06
Nodes (30): active, acts, build, child, createState, dispose, _Dot, _dwell (+22 more)

### Community 91 - "walletSummaryProvider"
Cohesion: 0.10
Nodes (17): ordersProvider, walletSummaryProvider, _back, build, build, build, _place, build (+9 more)

### Community 92 - "home_picks.dart"
Cohesion: 0.09
Nodes (21): at, best, bestCount, category, counts, DayMoment, greeting, inStock (+13 more)

### Community 93 - "package:go_router/go_router.dart"
Cohesion: 0.25
Nodes (4): build, items, shell, shell

### Community 94 - "package:flutter/services.dart"
Cohesion: 0.15
Nodes (11): playChime, build, child, createState, _down, onTap, Pressable, _PressableState (+3 more)

### Community 95 - "ConsumerStatefulWidget"
Cohesion: 0.12
Nodes (15): adminRepositoryProvider, _ActivitySheet, _ItemSheet, _ActivityForm, _ActivityFormState, _OfferForm, _OfferFormState, _remove (+7 more)

### Community 96 - "Al Marmoom Oasis brand guide (always apply)"
Cohesion: 0.12
Nodes (15): 10. Flutter tokens (starting point for `packages/oasis_ui`), 1. Personality, 2. Logo, 3. Colour, 4. Typography, 5. Shape and spacing, 6. Surfaces and liquid glass, 7. Motion (+7 more)

### Community 97 - "admin_users_screen.dart"
Cohesion: 0.18
Nodes (10): adminUsersProvider, AdminUsersScreen, _AdminUsersScreenState, build, _changed, createState, dispose, _query (+2 more)

### Community 98 - "buttons.dart"
Cohesion: 0.08
Nodes (24): AddButton, AddStepper, badge, build, done, expand, icon, label (+16 more)

### Community 99 - "top_up_screen.dart"
Cohesion: 0.22
Nodes (9): _amountFils, createState, _custom, dispose, _method, PaymentArgs, TopUpScreen, _TopUpScreenState (+1 more)

### Community 100 - "update_banner.dart"
Cohesion: 0.17
Nodes (11): build, buildId, _check, child, createState, dispose, initState, _newer (+3 more)

### Community 101 - "dates.dart"
Cohesion: 0.50
Nodes (3): clockTime, dayAndTime, _months

### Community 102 - "bottom_nav.dart"
Cohesion: 0.07
Nodes (28): badge, build, color, createState, didChangeDependencies, didUpdateWidget, dispose, _DockButton (+20 more)

### Community 103 - "steps"
Cohesion: 0.07
Nodes (29): name, runs-on, steps, timeout-minutes, concurrency, cancel-in-progress, group, name (+21 more)

### Community 104 - "orbit_explore_screen.dart"
Cohesion: 0.07
Nodes (23): build, JourneyCard, onTap, points, tier, build, onTap, PointsStrip (+15 more)

### Community 106 - "orders_screen.dart"
Cohesion: 0.06
Nodes (31): _Bar, _BarState, createState, didChangeDependencies, dispose, done, getClip, gold (+23 more)

### Community 107 - "splash_screen.dart"
Cohesion: 0.25
Nodes (8): build, _c, createState, dispose, initState, _seg, SplashScreen, _SplashScreenState

### Community 108 - "with"
Cohesion: 0.08
Nodes (25): runs-on, steps, timeout-minutes, LIVE_ENV_JSON, jobs, apk, name, on (+17 more)

### Community 109 - "search_screen.dart"
Cohesion: 0.06
Nodes (29): build, sharedPreferencesProvider, ThemeModeController, add, art, clear, createState, dispose (+21 more)

### Community 110 - "foodPrepMinutesProvider"
Cohesion: 0.18
Nodes (11): foodPrepMinutesProvider, kitchenRepositoryProvider, build, KitchenBoardScreen, _KitchenBoardScreenState, kitchenOrdersProvider, _move, build (+3 more)

### Community 111 - "qr_scan_panel.dart"
Cohesion: 0.12
Nodes (15): active, build, createState, _detected, didUpdateWidget, dispose, hint, idle (+7 more)

### Community 112 - "invite_screen.dart"
Cohesion: 0.15
Nodes (11): build, color, _DashedBorder, highlight, InviteScreen, _Kpi, label, paint (+3 more)

### Community 113 - "manual_order_screen.dart"
Cohesion: 0.10
Nodes (16): currentShiftProvider, ScannedGuest, watch, build, _again, build, _busy, createState (+8 more)

### Community 114 - "package:oasis_core/oasis_core.dart"
Cohesion: 0.11
Nodes (14): build, entry, LedgerRow, LedgerEntry, _line, main, _order, main (+6 more)

### Community 115 - "StatefulWidget"
Cohesion: 0.09
Nodes (22): _SwipeToClose, ColumnBars, RankedBars, TrendChart, Bob, CoinSpin, EntryRise, FlipIn (+14 more)

### Community 116 - "kitchen_history_screen.dart"
Cohesion: 0.18
Nodes (11): build, createState, _day, dispose, _filter, kitchenHistoryProvider, KitchenHistoryScreen, _KitchenHistoryScreenState (+3 more)

### Community 117 - "kitchen_board_screen.dart"
Cohesion: 0.08
Nodes (22): _busy, _cancel, _Column, createState, dispose, empty, initState, late (+14 more)

### Community 118 - "badges.dart"
Cohesion: 0.13
Nodes (13): build, GoldProgressBar, height, label, LiveBadge, onDark, points, PointsBadge (+5 more)

### Community 119 - "chime_web.dart"
Cohesion: 0.20
Nodes (6): _context, ctx, playChime, start, publishedBuild, reloadApp

### Community 120 - "dart:async"
Cohesion: 0.11
Nodes (16): unreadNotificationCountProvider, themeModeProvider, build, createState, dispose, icon, _LinkRow, _pay (+8 more)

### Community 121 - "theme_mode.dart"
Cohesion: 0.12
Nodes (10): cycle, _key, night, c, _container, _live, main, prefs (+2 more)

### Community 122 - "manual_order_screen.dart"
Cohesion: 0.12
Nodes (14): _busy, _category, createState, dispose, _done, _key, ManualOrderScreen, _name (+6 more)

### Community 123 - "_MyQrScreenState"
Cohesion: 0.40
Nodes (5): walletRepositoryProvider, _load, MyQrScreen, _MyQrScreenState, build

### Community 124 - "page.dart"
Cohesion: 0.11
Nodes (18): barTitle, bottomPadding, build, children, _collapsed, _CollapsedBar, createState, dispose (+10 more)

### Community 126 - "staff_rules.dart"
Cohesion: 0.18
Nodes (10): drawerTotal, food, handOverBoard, isLate, keypadPress, kitchenBoard, matchingOrders, q (+2 more)

### Community 129 - "admin_flow_test.dart"
Cohesion: 0.11
Nodes (10): backend, c, _error, main, _path, pumpWidget, runAsync, _settle (+2 more)

### Community 132 - "Development standards"
Cohesion: 0.17
Nodes (11): 10. Scalable API structure, 1. Clean folder structure, 2. Business logic separated from UI, 3. No duplicate or dead code, 4. Consistent naming, 5. Proper error handling everywhere, 6. Environment config separated from code, 7. Reusable, modular components (+3 more)

### Community 133 - "catalog_fixtures.dart"
Cohesion: 0.17
Nodes (7): activities, CatalogFixtures, comingSoon, demoCode, menu, packages, promos

### Community 134 - "static const"
Cohesion: 0.25
Nodes (5): alignment, build, dusk, OasisPhoto, path

### Community 135 - "staff_home_screen.dart"
Cohesion: 0.12
Nodes (17): _busy, _cash, children, createState, dispose, _Grid, _month, _months (+9 more)

### Community 136 - "sessionProvider"
Cohesion: 0.22
Nodes (9): sessionProvider, build, _resend, _verify, _finish, _signOut, build, SignOutButton (+1 more)

### Community 137 - "sign_in_screen.dart"
Cohesion: 0.18
Nodes (10): build, _busy, createState, dispose, _email, _error, _PhotoCluster, _send (+2 more)

### Community 138 - "_DesertSceneState"
Cohesion: 0.67
Nodes (3): DesertScene, _DesertSceneState, _SceneClock

### Community 139 - "../models/order.dart"
Cohesion: 0.33
Nodes (4): isLate, minutesLeft, OrderTiming, progress

### Community 140 - "../../../core/providers/providers.dart"
Cohesion: 0.20
Nodes (7): walletProvider, current, points, tier, _TierRow, build, WalletHistoryScreen

### Community 141 - "OasisApp"
Cohesion: 0.67
Nodes (4): build, OasisApp, routerProvider, oasisNightProvider

### Community 142 - "unlock_bar.dart"
Cohesion: 0.18
Nodes (10): build, colors, createState, didChangeDependencies, dispose, _glow, height, UnlockBar (+2 more)

### Community 143 - "rides_screen.dart"
Cohesion: 0.18
Nodes (11): _activity, _busy, createState, onAction, onCancel, order, place, RidesScreen (+3 more)

### Community 144 - "cart_retry_test.dart"
Cohesion: 0.12
Nodes (14): build, category, ExploreFilter, ExploreFilterController, ExploreTab, tab, _burger, fail (+6 more)

### Community 145 - "AdminRepository"
Cohesion: 0.67
Nodes (3): SupabaseAdminRepository, _StaticAdmin, AdminRepository

### Community 146 - "NotificationRepository"
Cohesion: 0.67
Nodes (3): SupabaseNotificationRepository, NotificationRepository, _StaticNotifications

### Community 148 - "payment_screen.dart"
Cohesion: 0.20
Nodes (8): args, build, _busy, createState, _done, _error, _key, _line

### Community 149 - "member_tier_card.dart"
Cohesion: 0.20
Nodes (9): balanceFils, build, finishFor, heroTag, memberCardFlight, MemberTierCard, name, points (+1 more)

### Community 150 - "side_nav.dart"
Cohesion: 0.09
Nodes (16): build, day, dayLabel, DayStepper, _months, onChanged, OasisNavItem, build (+8 more)

### Community 151 - "oasis_core/pubspec.yaml"
Cohesion: 0.18
Nodes (10): description, dev_dependencies, lints, test, environment, sdk, name, publish_to (+2 more)

### Community 152 - "admin_user_screen.dart"
Cohesion: 0.25
Nodes (5): adminUserProvider, AdminUserScreen, _body, build, userId

### Community 153 - "order_links.dart"
Cohesion: 0.10
Nodes (18): build, _channel, child, createState, dispose, initState, links, open (+10 more)

### Community 154 - "build"
Cohesion: 0.25
Nodes (3): build, _addCash, build

### Community 155 - "kitchen_stock_screen.dart"
Cohesion: 0.33
Nodes (4): _busy, createState, KitchenStockScreen, _set

### Community 156 - "pushServiceProvider"
Cohesion: 0.50
Nodes (4): signOut, pushServiceProvider, _ask, _enableDevice

### Community 158 - "WalletRepository"
Cohesion: 0.67
Nodes (3): SupabaseWalletRepository, WalletRepository, _StaticWallet

### Community 212 - "Architecture"
Cohesion: 0.22
Nodes (8): Architecture, Backend (Supabase), Layers and data flow, Repository layout, Routes, Running, State (Riverpod), Static data (Part A)

### Community 213 - "app_config.dart"
Cohesion: 0.10
Nodes (19): android, androidApiKey, androidAppId, AppConfig, AppEnvironment, environment, firebase, FirebaseConfig (+11 more)

### Community 214 - "pubspec.yaml"
Cohesion: 0.25
Nodes (7): dev_dependencies, lints, environment, sdk, name, publish_to, workspace

### Community 243 - "oasis_app/analysis_options.yaml"
Cohesion: 0.33
Nodes (5): analyzer, exclude, formatter, page_width, include

### Community 268 - "money.dart"
Cohesion: 0.25
Nodes (7): aed, format, group, Money, parse, plain, vatIncluded

### Community 269 - "oasis_ui/analysis_options.yaml"
Cohesion: 0.33
Nodes (5): analyzer, exclude, formatter, page_width, include

### Community 306 - "oasis_core/analysis_options.yaml"
Cohesion: 0.50
Nodes (3): formatter, page_width, include

## Knowledge Gaps
- **2254 isolated node(s):** `_public`, `rootNavigatorKey`, `refresh`, `redirectFor`, `under` (+2249 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 2658 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **10 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `main` connect `walletSummaryProvider` to `package:material_ui/material_ui.dart`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **What connects `_public`, `rootNavigatorKey`, `refresh` to the rest of the system?**
  _2254 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Paid Services and Tools` be split into smaller, more focused modules?**
  _Cohesion score 0.11904761904761904 - nodes in this community are weakly interconnected._
- **Why does `Shift` connect `end_shift_screen.dart` to `models/staff.dart`, `staff_home_screen.dart`, `admin_money_screen.dart`, `staff_history_screen.dart`, `static_backend.dart`?**
  _High betweenness centrality (0.004) - this node is a cross-community bridge._
- **Should `Open Business Decisions` be split into smaller, more focused modules?**
  _Cohesion score 0.11578947368421053 - nodes in this community are weakly interconnected._
- **Why does `OrderRepository` connect `providers.dart` to `repositories.dart`, `supabase_backend.dart`, `static_backend.dart`?**
  _High betweenness centrality (0.003) - this node is a cross-community bridge._
- **Should `models/admin.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.02197802197802198 - nodes in this community are weakly interconnected._