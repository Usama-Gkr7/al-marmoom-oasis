# Graph Report - al-marmoom-oasis  (2026-12-30)

## Corpus Check
- 251 files · ~155,581 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 24 file(s) not represented in the graph (top: .ttf 14, (none) 8, .lock 1)

## Summary
- 3768 nodes · 5766 edges · 160 communities (149 shown, 11 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 62 edges (avg confidence: 0.92)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `dabc3415`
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
- item_grid.dart
- icons.dart
- admin_edit_screens.dart
- plates.dart
- desert_scene.dart
- catalog.dart
- domain/cart.dart
- loyalty.dart
- package:oasis_core/oasis_core.dart
- selectors.dart
- celebration.dart
- StatelessWidget
- fly_to_cart.dart
- dialogs.dart
- settings_screen.dart
- shell.dart
- ../../../core/providers/providers.dart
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
- orbit_parts.dart
- repositories.dart
- catalog_widgets.dart
- cash_top_up_screen.dart
- VoidCallback
- admin_menu_screen.dart
- StatelessWidget
- states.dart
- qr_scan_panel.dart
- notification_settings.dart
- Route /explore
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
- notifications_screen.dart
- onboarding_screen.dart
- tier_card.dart
- ConsumerWidget
- build
- String?
- photo_shrink.dart
- package:material_ui/material_ui.dart
- toast.dart
- StatelessWidget
- promo_carousel.dart
- foodPrepMinutesProvider
- home_picks.dart
- static const
- VoidCallback
- ConsumerState
- Al Marmoom Oasis brand guide (always apply)
- providers/admin.dart
- buttons.dart
- ../../../core/providers/providers.dart
- pushServiceProvider
- dates.dart
- bottom_nav.dart
- steps
- orbit_explore_screen.dart
- photo-placeholders.md
- orders_screen.dart
- main.dart
- with
- search_screen.dart
- ordersProvider
- qr_scan_panel.dart
- invite_screen.dart
- manual_order_screen.dart
- package:oasis_core/oasis_core.dart
- sessionProvider
- kitchen_history_screen.dart
- kitchen_board_screen.dart
- badges.dart
- chime_web.dart
- dart:async
- package:flutter/services.dart
- notification_banners.dart
- orbit_orders_screen.dart
- page.dart
- staff_rules.dart
- adminRepositoryProvider
- app_version_stub.dart
- Development standards
- catalog_fixtures.dart
- static const
- staff_home_screen.dart
- walletSummaryProvider
- explore_filter.dart
- _DesertSceneState
- ../models/order.dart
- package:flutter_riverpod/flutter_riverpod.dart
- _BarState
- unlock_bar.dart
- cart_retry_test.dart
- AdminRepository
- NotificationRepository
- _TicketPiece
- StaffRepository
- member_tier_card.dart
- ValueChanged
- oasis_core/pubspec.yaml
- role_routing_test.dart
- device_tilt.dart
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
6. `walletSummaryProvider` - 16 edges
7. `Paid services and costs` - 16 edges
8. `cartProvider` - 15 edges
9. `Open decisions with starting points` - 15 edges
10. `AppFailure` - 14 edges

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

## Communities (160 total, 11 thin omitted)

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
Cohesion: 0.13
Nodes (14): body, copyWith, createdAt, freshArrivals, id, kind, markRead, NotificationKind (+6 more)

### Community 11 - "tokens.dart"
Cohesion: 0.02
Nodes (105): accent, at, background, backgroundDark, backgroundLight, badge, black, brandGold (+97 more)

### Community 12 - "supabase_backend.dart"
Cohesion: 0.02
Nodes (124): activities, activityFromRow, adjustPoints, admin, adminUserFromRow, appFailureFrom, auth, _authSub (+116 more)

### Community 13 - "hold_to_confirm.dart"
Cohesion: 0.12
Nodes (16): build, _confirm, createState, destructive, dispose, _fill, _fired, hint (+8 more)

### Community 14 - "CustomPainter"
Cohesion: 0.09
Nodes (21): _GoldLattice, _Tear, _TickPainter, _RingPainter, _CelebrationPainter, _Stroke, _TrendPainter, _DesertPainter (+13 more)

### Community 15 - "static_backend.dart"
Cohesion: 0.02
Nodes (126): adjustPoints, _adminCash, adminPhotoMaxBytes, adminPhotoTypes, checkActivity, checkAdminPhoto, dayReport, deleteActivity (+118 more)

### Community 16 - "app.dart"
Cohesion: 0.14
Nodes (13): brightness, build, child, createState, didUpdateWidget, dispose, _fade, _from (+5 more)

### Community 17 - "glass.dart"
Cohesion: 0.02
Nodes (102): alignment, angle, banner, _bannerDark, _bannerLight, blur, body, border (+94 more)

### Community 18 - "rides_screen.dart"
Cohesion: 0.07
Nodes (31): staffRepositoryProvider, staffOrdersProvider, CashScreen, _CashScreenState, _search, EndShiftScreen, _EndShiftScreenState, _submit (+23 more)

### Community 19 - "review_order_screen.dart"
Cohesion: 0.10
Nodes (18): big, _busy, color, createState, _error, icon, index, label (+10 more)

### Community 20 - "providers.dart"
Cohesion: 0.06
Nodes (30): SupabaseAuthRepository, SupabaseBackend, SupabaseCatalogRepository, SupabaseKitchenRepository, SupabaseOrderRepository, SupabaseWalletRepository, backend, catalogRepositoryProvider (+22 more)

### Community 21 - "push_service.dart"
Cohesion: 0.10
Nodes (14): _askedKey, available, _config, enable, forget, _init, _linkDevice, PushService (+6 more)

### Community 22 - "motion.dart"
Cohesion: 0.03
Nodes (75): _a, borderRadius, build, _c, _check, child, _clock, color (+67 more)

### Community 23 - "verify_code_screen.dart"
Cohesion: 0.06
Nodes (31): build, buildId, _check, child, createState, dispose, initState, _newer (+23 more)

### Community 24 - "order_detail_screen.dart"
Cohesion: 0.09
Nodes (21): createState, dispose, flex, _FoodOrderDetail, initState, _ItemRow, label, line (+13 more)

### Community 25 - "item_grid.dart"
Cohesion: 0.11
Nodes (10): build, ItemGrid, items, soldOut, build, lines, _max, PhotoStack (+2 more)

### Community 26 - "icons.dart"
Cohesion: 0.04
Nodes (49): apple, back, bag, bell, BrandIcon, _brandMap, build, cash (+41 more)

### Community 27 - "admin_edit_screens.dart"
Cohesion: 0.04
Nodes (51): _active, activity, _ActivityForm, _ActivityFormState, activityId, _admin, all, art (+43 more)

### Community 28 - "plates.dart"
Cohesion: 0.09
Nodes (23): _back, build, busy, busyLabel, child, createState, didUpdateWidget, dispose (+15 more)

### Community 29 - "desert_scene.dart"
Cohesion: 0.06
Nodes (32): _base, build, _camel, caravan, cast, clock, createState, DesertSceneCast (+24 more)

### Community 30 - "catalog.dart"
Cohesion: 0.06
Nodes (31): action, ActivityKind, ActivityOption, art, category, choices, ComingSoon, cta (+23 more)

### Community 31 - "domain/cart.dart"
Cohesion: 0.13
Nodes (10): add, changeQuantity, isEmpty, itemCount, lines, points, _replace, _same (+2 more)

### Community 32 - "loyalty.dart"
Cohesion: 0.17
Nodes (10): label, LoyaltyRules, LoyaltyTier, minPoints, next, pointsFor, pointsToNextReward, rewardStep (+2 more)

### Community 33 - "package:oasis_core/oasis_core.dart"
Cohesion: 0.13
Nodes (12): main, open, main, _settle, _settle, main, _order, main (+4 more)

### Community 34 - "selectors.dart"
Cohesion: 0.11
Nodes (17): _bar, build, compact, _gap, index, label, labels, max (+9 more)

### Community 35 - "celebration.dart"
Cohesion: 0.07
Nodes (30): build, _c, Celebration, _CelebrationState, child, coin, color, _colors (+22 more)

### Community 36 - "StatelessWidget"
Cohesion: 0.13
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

### Community 40 - "shell.dart"
Cohesion: 0.05
Nodes (37): acts, c, camel, cart, createProfile, menu, placeOrder, seedDemo (+29 more)

### Community 41 - "../../../core/providers/providers.dart"
Cohesion: 0.07
Nodes (25): walletProvider, _busy, createState, _day, dispose, _lines, _note, onSignedOff (+17 more)

### Community 42 - "order.dart"
Cohesion: 0.06
Nodes (35): art, atCounter, cancelNote, cancelReason, cancelReasons, cancelReasonsFor, copyWith, description (+27 more)

### Community 43 - "session.dart"
Cohesion: 0.10
Nodes (16): _auth, build, copyWith, createProfile, email, finishOnboarding, _followProfile, _linkPush (+8 more)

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

### Community 56 - "orbit_parts.dart"
Cohesion: 0.24
Nodes (8): build, cycle, _key, night, sharedPreferencesProvider, ThemeModeController, add, clear

### Community 57 - "repositories.dart"
Cohesion: 0.04
Nodes (52): activities, adjustPoints, cancel, cashOrder, cashTopUp, changes, comingSoon, createProfile (+44 more)

### Community 58 - "catalog_widgets.dart"
Cohesion: 0.12
Nodes (14): activity, ActivityTile, build, heroTag, item, ItemCard, onAdd, onOpen (+6 more)

### Community 59 - "cash_top_up_screen.dart"
Cohesion: 0.12
Nodes (16): _Added, _amount, balance, build, _busy, _confirm, createState, fils (+8 more)

### Community 60 - "VoidCallback"
Cohesion: 0.12
Nodes (16): ActionTile, build, dark, eyebrow, failureMessage, guest, GuestCard, highlight (+8 more)

### Community 61 - "admin_menu_screen.dart"
Cohesion: 0.05
Nodes (46): adminActivitiesProvider, adminDishesProvider, adminPromosProvider, adminRepositoryProvider, AdminActivityScreen, AdminDishScreen, AdminOfferScreen, build (+38 more)

### Community 62 - "StatelessWidget"
Cohesion: 0.05
Nodes (44): AnalyticsRange, _Areas, _axis, before, _capital, _Card, _Change, child (+36 more)

### Community 63 - "states.dart"
Cohesion: 0.06
Nodes (32): action, actionLabel, build, _c, child, columns, count, createState (+24 more)

### Community 64 - "qr_scan_panel.dart"
Cohesion: 0.12
Nodes (15): amountFils, at, balanceFils, detail, empty, id, kind, label (+7 more)

### Community 65 - "notification_settings.dart"
Cohesion: 0.19
Nodes (8): build, change, NotificationSettingsController, notificationRepositoryProvider, ScannedGuest, watch, _markRead, NotificationSettings

### Community 66 - "Route /explore"
Cohesion: 0.25
Nodes (7): notificationsProvider, _back, build, build, build, NotificationsScreen, _NotificationsScreenState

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
Cohesion: 0.12
Nodes (21): cors, db, handle(), secretKey(), wrongCode(), cleanCode(), cleanEmail(), decide() (+13 more)

### Community 72 - "order_placed_screen.dart"
Cohesion: 0.10
Nodes (19): _AlertOffer, _AlertOfferState, args, _burst, _BurstPainter, _busy, createState, dispose (+11 more)

### Community 73 - "my_qr_screen.dart"
Cohesion: 0.06
Nodes (35): walletRepositoryProvider, body, _brightness, _c, changeFils, child, _close, _code (+27 more)

### Community 74 - "staff_history_screen.dart"
Cohesion: 0.09
Nodes (24): amount, build, createState, _day, detail, email, history, label (+16 more)

### Community 75 - "app_failure.dart"
Cohesion: 0.15
Nodes (17): main, AppFailure, AuthFailure, code, InsufficientBalanceFailure, maxFils, message, NetworkFailure (+9 more)

### Community 76 - "typography.dart"
Cohesion: 0.05
Nodes (33): _DetailRoute, build, _build, child, createState, dark, _dx, _EdgeSwipeBack (+25 more)

### Community 77 - "charts.dart"
Cohesion: 0.05
Nodes (36): bars, bottom, build, color, createState, dashed, didChangeDependencies, didUpdateWidget (+28 more)

### Community 78 - "State"
Cohesion: 0.09
Nodes (44): UpdateBanner, _UpdateBannerState, _CancelSheet, _CancelSheetState, _SwipeToClose, _SwipeToCloseState, ColumnBars, _ColumnBarsState (+36 more)

### Community 79 - "notifications_screen.dart"
Cohesion: 0.20
Nodes (7): _ago, createState, _icon, initState, note, _NotificationRow, AppNotification

### Community 80 - "onboarding_screen.dart"
Cohesion: 0.11
Nodes (18): art, body, build, child, createState, _DashedRing, dispose, _index (+10 more)

### Community 81 - "tier_card.dart"
Cohesion: 0.04
Nodes (45): build, carbon, card, ceramic, _ceramicName, _CeramicTrim, _Chip, createState (+37 more)

### Community 82 - "ConsumerWidget"
Cohesion: 0.20
Nodes (22): cartProvider, exploreFilterProvider, activitiesProvider, menuProvider, promosProvider, soldOutProvider, build, _ItemSheetState (+14 more)

### Community 83 - "build"
Cohesion: 0.09
Nodes (13): build, _busy, createState, dispose, _query, _results, _addCash, _again (+5 more)

### Community 84 - "String?"
Cohesion: 0.22
Nodes (6): art, build, CatalogImage, fit, photo, preferArt

### Community 85 - "photo_shrink.dart"
Cohesion: 0.17
Nodes (8): decoded, longest, photo, photoMaxSide, photoPickMaxBytes, shrinkPhoto, main, ValidationFailure

### Community 86 - "package:material_ui/material_ui.dart"
Cohesion: 0.07
Nodes (24): answer, build, cancelOrderWithReason, createState, dispose, _note, order, _reason (+16 more)

### Community 87 - "toast.dart"
Cohesion: 0.09
Nodes (19): build, _c, _close, _closing, createState, dispose, duration, entry (+11 more)

### Community 88 - "StatelessWidget"
Cohesion: 0.09
Nodes (18): build, GoldText, markSize, maxLines, OasisArabicName, OasisLockup, OasisLogoMark, onDark (+10 more)

### Community 90 - "promo_carousel.dart"
Cohesion: 0.06
Nodes (30): active, acts, build, child, createState, dispose, _Dot, _dwell (+22 more)

### Community 91 - "foodPrepMinutesProvider"
Cohesion: 0.22
Nodes (6): foodPrepMinutesProvider, build, build, build, _FoodOrderCard, main

### Community 92 - "home_picks.dart"
Cohesion: 0.09
Nodes (21): at, best, bestCount, category, counts, DayMoment, greeting, inStock (+13 more)

### Community 93 - "static const"
Cohesion: 0.33
Nodes (4): AdminShell, build, items, shell

### Community 94 - "VoidCallback"
Cohesion: 0.08
Nodes (21): build, JourneyCard, onTap, points, tier, build, onTap, PointsStrip (+13 more)

### Community 95 - "ConsumerState"
Cohesion: 0.06
Nodes (38): appConfigProvider, kitchenRepositoryProvider, walletSummaryProvider, _ActivitySheet, _ActivitySheetState, _ItemSheet, NotificationBanners, _NotificationBannersState (+30 more)

### Community 96 - "Al Marmoom Oasis brand guide (always apply)"
Cohesion: 0.12
Nodes (15): 10. Flutter tokens (starting point for `packages/oasis_ui`), 1. Personality, 2. Logo, 3. Colour, 4. Typography, 5. Shape and spacing, 6. Surfaces and liquid glass, 7. Motion (+7 more)

### Community 97 - "providers/admin.dart"
Cohesion: 0.12
Nodes (16): adminDayReportProvider, adminLiveOrdersProvider, adminRangeReportProvider, adminUserProvider, adminUsersProvider, watch, AdminMoneyScreen, _AdminMoneyScreenState (+8 more)

### Community 98 - "buttons.dart"
Cohesion: 0.08
Nodes (24): AddButton, AddStepper, badge, build, done, expand, icon, label (+16 more)

### Community 99 - "../../../core/providers/providers.dart"
Cohesion: 0.08
Nodes (21): kitchenOrdersProvider, build, KitchenShell, shell, shell, args, build, _busy (+13 more)

### Community 100 - "pushServiceProvider"
Cohesion: 0.29
Nodes (7): authRepositoryProvider, SessionController, SessionState, signOut, pushServiceProvider, _ask, _enableDevice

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
Cohesion: 0.13
Nodes (12): GlassStyle, borderColor, build, child, FrostedGlass, GlassCard, GoldTintCard, onTap (+4 more)

### Community 106 - "orders_screen.dart"
Cohesion: 0.07
Nodes (27): createState, didChangeDependencies, dispose, done, getClip, gold, _goldText, _HistoryRow (+19 more)

### Community 107 - "main.dart"
Cohesion: 0.17
Nodes (6): config, container, init, main, prefs, run

### Community 108 - "with"
Cohesion: 0.08
Nodes (25): runs-on, steps, timeout-minutes, LIVE_ENV_JSON, jobs, apk, name, on (+17 more)

### Community 109 - "search_screen.dart"
Cohesion: 0.11
Nodes (16): art, createState, dispose, initState, _key, _max, meta, onTap (+8 more)

### Community 110 - "ordersProvider"
Cohesion: 0.40
Nodes (5): ordersProvider, OrderDetailScreen, build, OrdersScreen, _OrdersScreenState

### Community 111 - "qr_scan_panel.dart"
Cohesion: 0.12
Nodes (15): active, build, createState, _detected, didUpdateWidget, dispose, hint, idle (+7 more)

### Community 112 - "invite_screen.dart"
Cohesion: 0.10
Nodes (16): build, _c, createState, dispose, initState, _seg, build, color (+8 more)

### Community 113 - "manual_order_screen.dart"
Cohesion: 0.06
Nodes (30): currentShiftProvider, build, _busy, _count, _Counted, _counts, createState, _done (+22 more)

### Community 114 - "package:oasis_core/oasis_core.dart"
Cohesion: 0.14
Nodes (9): _line, main, _order, main, at, main, _n, main (+1 more)

### Community 115 - "sessionProvider"
Cohesion: 0.14
Nodes (10): main, _settle, backend, container, main, _pumpSignedIn, pumpWidget, runAsync (+2 more)

### Community 116 - "kitchen_history_screen.dart"
Cohesion: 0.18
Nodes (11): build, createState, _day, dispose, _filter, kitchenHistoryProvider, KitchenHistoryScreen, _KitchenHistoryScreenState (+3 more)

### Community 117 - "kitchen_board_screen.dart"
Cohesion: 0.08
Nodes (22): _busy, _cancel, _Column, createState, dispose, empty, initState, late (+14 more)

### Community 118 - "badges.dart"
Cohesion: 0.07
Nodes (23): build, GoldProgressBar, height, label, LiveBadge, onDark, points, PointsBadge (+15 more)

### Community 119 - "chime_web.dart"
Cohesion: 0.20
Nodes (6): _context, ctx, playChime, start, publishedBuild, reloadApp

### Community 120 - "dart:async"
Cohesion: 0.12
Nodes (11): createState, dispose, icon, _LinkRow, _pay, route, _tear, _TearToPay (+3 more)

### Community 121 - "package:flutter/services.dart"
Cohesion: 0.15
Nodes (7): c, _container, _live, main, prefs, main, _settle

### Community 122 - "notification_banners.dart"
Cohesion: 0.18
Nodes (8): playChime, build, child, createState, initState, _onList, _seen, _show

### Community 123 - "orbit_orders_screen.dart"
Cohesion: 0.18
Nodes (8): backend, c, _error, _path, pumpWidget, runAsync, _settle, t

### Community 124 - "page.dart"
Cohesion: 0.11
Nodes (18): barTitle, bottomPadding, build, children, _collapsed, _CollapsedBar, createState, dispose (+10 more)

### Community 126 - "staff_rules.dart"
Cohesion: 0.18
Nodes (10): drawerTotal, food, handOverBoard, isLate, keypadPress, kitchenBoard, matchingOrders, q (+2 more)

### Community 129 - "adminRepositoryProvider"
Cohesion: 0.20
Nodes (3): _place, main, main

### Community 132 - "Development standards"
Cohesion: 0.17
Nodes (11): 10. Scalable API structure, 1. Clean folder structure, 2. Business logic separated from UI, 3. No duplicate or dead code, 4. Consistent naming, 5. Proper error handling everywhere, 6. Environment config separated from code, 7. Reusable, modular components (+3 more)

### Community 133 - "catalog_fixtures.dart"
Cohesion: 0.17
Nodes (7): activities, CatalogFixtures, comingSoon, demoCode, menu, packages, promos

### Community 134 - "static const"
Cohesion: 0.29
Nodes (5): alignment, build, dusk, OasisPhoto, path

### Community 135 - "staff_home_screen.dart"
Cohesion: 0.12
Nodes (15): _busy, _cash, children, createState, dispose, _Grid, _month, _months (+7 more)

### Community 136 - "walletSummaryProvider"
Cohesion: 0.15
Nodes (17): adminSettingsProvider, unreadNotificationCountProvider, sessionProvider, themeModeProvider, AdminSettingsScreen, build, AdminUserScreen, _send (+9 more)

### Community 137 - "explore_filter.dart"
Cohesion: 0.17
Nodes (9): ExploreFilter, ExploreFilterController, RecentSearches, AdaptiveColumns, build, children, gap, maxColumns (+1 more)

### Community 138 - "_DesertSceneState"
Cohesion: 0.67
Nodes (3): DesertScene, _DesertSceneState, _SceneClock

### Community 139 - "../models/order.dart"
Cohesion: 0.33
Nodes (4): isLate, minutesLeft, OrderTiming, progress

### Community 140 - "package:flutter_riverpod/flutter_riverpod.dart"
Cohesion: 0.08
Nodes (19): build, category, ExploreTab, tab, build, _busy, createState, dispose (+11 more)

### Community 142 - "unlock_bar.dart"
Cohesion: 0.18
Nodes (10): build, colors, createState, didChangeDependencies, dispose, _glow, height, UnlockBar (+2 more)

### Community 144 - "cart_retry_test.dart"
Cohesion: 0.22
Nodes (7): _burger, fail, foodPrepMinutes, keys, main, placeOrder, watch

### Community 145 - "AdminRepository"
Cohesion: 0.67
Nodes (3): SupabaseAdminRepository, _StaticAdmin, AdminRepository

### Community 146 - "NotificationRepository"
Cohesion: 0.67
Nodes (3): SupabaseNotificationRepository, NotificationRepository, _StaticNotifications

### Community 148 - "StaffRepository"
Cohesion: 0.67
Nodes (3): SupabaseStaffRepository, StaffRepository, _StaticStaff

### Community 149 - "member_tier_card.dart"
Cohesion: 0.20
Nodes (9): balanceFils, build, finishFor, heroTag, memberCardFlight, MemberTierCard, name, points (+1 more)

### Community 150 - "ValueChanged"
Cohesion: 0.22
Nodes (6): build, day, dayLabel, DayStepper, _months, onChanged

### Community 151 - "oasis_core/pubspec.yaml"
Cohesion: 0.18
Nodes (10): description, dev_dependencies, lints, test, environment, sdk, name, publish_to (+2 more)

### Community 152 - "role_routing_test.dart"
Cohesion: 0.40
Nodes (3): _as, main, ServerFailure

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
- **2228 isolated node(s):** `_email`, `_error`, `_busy`, `createState`, `dispose` (+2223 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 2628 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **11 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `ThemeModeController` connect `orbit_parts.dart` to `explore_filter.dart`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **What connects `_email`, `_error`, `_busy` to the rest of the system?**
  _2228 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Paid Services and Tools` be split into smaller, more focused modules?**
  _Cohesion score 0.11904761904761904 - nodes in this community are weakly interconnected._
- **Why does `Shift` connect `manual_order_screen.dart` to `models/staff.dart`, `staff_home_screen.dart`, `../../../core/providers/providers.dart`, `staff_history_screen.dart`, `static_backend.dart`?**
  _High betweenness centrality (0.005) - this node is a cross-community bridge._
- **Should `Open Business Decisions` be split into smaller, more focused modules?**
  _Cohesion score 0.11578947368421053 - nodes in this community are weakly interconnected._
- **Why does `build` connect `walletSummaryProvider` to `dart:async`, `Route /explore`, `ConsumerState`?**
  _High betweenness centrality (0.005) - this node is a cross-community bridge._
- **Should `models/admin.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.02197802197802198 - nodes in this community are weakly interconnected._