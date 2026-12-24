# Graph Report - al-marmoom-oasis  (2026-12-24)

## Corpus Check
- 221 files · ~136,250 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 18 file(s) not represented in the graph (top: (none) 8, .ttf 8, .lock 1)

## Summary
- 3309 nodes · 5093 edges · 159 communities (151 shown, 8 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 62 edges (avg confidence: 0.92)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `f305aed7`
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
- notification.dart
- tokens.dart
- supabase_backend.dart
- explore_filter.dart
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
- cartProvider
- icons.dart
- admin_edit_screens.dart
- plates.dart
- desert_scene.dart
- catalog.dart
- domain/cart.dart
- loyalty.dart
- member_tier_card.dart
- selectors.dart
- celebration.dart
- StatelessWidget
- fly_to_cart.dart
- states.dart
- wallet.dart
- State
- admin_money_screen.dart
- order.dart
- surfaces.dart
- oasis_ui/pubspec.yaml
- oasis_app/pubspec.yaml
- home_screen.dart
- sign_up_details_screen.dart
- Tables
- admin_widgets.dart
- inputs.dart
- router.dart
- catalog_sheets.dart
- Widget
- spotlight_carousel.dart
- ../../../core/widgets/page.dart
- package:material_ui/material_ui.dart
- repositories.dart
- catalog_widgets.dart
- profile_screen.dart
- build
- admin_menu_screen.dart
- StatelessWidget
- String?
- qr_scan_panel.dart
- admin_settings_screen.dart
- cancel_order_sheet.dart
- user.dart
- horizon_line.dart
- models/staff.dart
- index.ts
- .mcp.json
- session.dart
- my_qr_screen.dart
- staff_history_screen.dart
- app_failure.dart
- typography.dart
- charts.dart
- update_banner.dart
- package:oasis_core/oasis_core.dart
- onboarding_screen.dart
- tier_card.dart
- ConsumerWidget
- shell.dart
- badges.dart
- staff_rules.dart
- end_shift_screen.dart
- toast.dart
- StatelessWidget
- promo_carousel.dart
- build
- order_placed_screen.dart
- notifications_screen.dart
- bottom_nav.dart
- demo_seed.dart
- Al Marmoom Oasis brand guide (always apply)
- build
- buttons.dart
- ConsumerStatefulWidget
- splash_screen.dart
- dates.dart
- Widget
- staff_home_screen.dart
- ../../../core/widgets/page.dart
- photo-placeholders.md
- pushServiceProvider
- cash_top_up_screen.dart
- sign_in_screen.dart
- Widget?
- admin_flow_test.dart
- main.dart
- StatefulWidget
- walletSummaryProvider
- _DesertSceneState
- notification_settings.dart
- AdminRepository
- kitchen_board_screen.dart
- AuthRepository
- chime_web.dart
- KitchenRepository
- static const
- build
- kitchen_history_screen.dart
- orders_screen.dart
- invite_screen.dart
- ConsumerWidget
- app_version_stub.dart
- Development standards
- catalog_fixtures.dart
- ../theme/tokens.dart
- _KitchenBoardScreenState
- package:oasis_ui/oasis_ui.dart
- cart_retry_test.dart
- theme_mode.dart
- String?
- admin_users_screen.dart
- responsive_layout_test.dart
- push_service_test.dart
- static const
- role_routing_test.dart
- ledger_row.dart
- OrderRepository
- CatalogRepository
- NotificationRepository
- StaffRepository
- WalletRepository
- oasis_core/pubspec.yaml
- Architecture
- app_config.dart
- pubspec.yaml
- oasis_app/analysis_options.yaml
- money.dart
- oasis_ui/analysis_options.yaml
- oasis_core/analysis_options.yaml

## God Nodes (most connected - your core abstractions)
1. `sessionProvider` - 40 edges
2. `Al Marmoom Oasis App Project Brief` - 23 edges
3. `walletSummaryProvider` - 20 edges
4. `build` - 19 edges
5. `staffRepositoryProvider` - 17 edges
6. `dependencies` - 16 edges
7. `cartProvider` - 16 edges
8. `Paid services and costs` - 16 edges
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

## Communities (159 total, 8 thin omitted)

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
Nodes (78): active, AdminActivityOption, AdminUser, AdminUserDetail, amountFils, at, averageOrderFils, balanceFils (+70 more)

### Community 10 - "notification.dart"
Cohesion: 0.13
Nodes (14): body, copyWith, createdAt, freshArrivals, id, kind, markRead, NotificationKind (+6 more)

### Community 11 - "tokens.dart"
Cohesion: 0.02
Nodes (90): accent, background, backgroundDark, backgroundLight, badge, black, brandGold, bronze (+82 more)

### Community 12 - "supabase_backend.dart"
Cohesion: 0.02
Nodes (117): activities, activityFromRow, admin, adminUserFromRow, appFailureFrom, auth, _authSub, _call (+109 more)

### Community 13 - "explore_filter.dart"
Cohesion: 0.25
Nodes (8): build, category, ExploreFilter, ExploreFilterController, ExploreTab, query, search, tab

### Community 14 - "CustomPainter"
Cohesion: 0.12
Nodes (16): _BurstPainter, _PerforationPainter, _QueueRing, _CelebrationPainter, _Stroke, _TrendPainter, _DesertPainter, GlassPainter (+8 more)

### Community 15 - "static_backend.dart"
Cohesion: 0.02
Nodes (122): _adminCash, adminPhotoMaxBytes, adminPhotoTypes, checkAdminPhoto, dayReport, deletePromo, findUsers, _me (+114 more)

### Community 16 - "app.dart"
Cohesion: 0.14
Nodes (9): brightness, child, createState, didUpdateWidget, dispose, _fade, _from, _ThemeFade (+1 more)

### Community 17 - "glass.dart"
Cohesion: 0.02
Nodes (102): alignment, angle, banner, _bannerDark, _bannerLight, blur, body, border (+94 more)

### Community 18 - "rides_screen.dart"
Cohesion: 0.05
Nodes (41): staffRepositoryProvider, staffOrdersProvider, _search, _submit, _place, _activity, build, _busy (+33 more)

### Community 19 - "review_order_screen.dart"
Cohesion: 0.11
Nodes (18): big, _busy, color, createState, _error, icon, index, label (+10 more)

### Community 20 - "providers.dart"
Cohesion: 0.10
Nodes (18): AppShell, build, SupabaseBackend, activeOrderCountProvider, backend, catalogRepositoryProvider, catalogVersionProvider, comingSoonProvider (+10 more)

### Community 21 - "push_service.dart"
Cohesion: 0.10
Nodes (14): _askedKey, available, _config, enable, forget, _init, _linkDevice, PushService (+6 more)

### Community 22 - "motion.dart"
Cohesion: 0.04
Nodes (53): _a, borderRadius, build, _c, child, color, _colors, createState (+45 more)

### Community 23 - "verify_code_screen.dart"
Cohesion: 0.09
Nodes (24): appConfigProvider, sessionProvider, active, build, _busy, _code, createState, _demo (+16 more)

### Community 24 - "order_detail_screen.dart"
Cohesion: 0.10
Nodes (21): createState, dispose, flex, initState, _ItemRow, label, line, order (+13 more)

### Community 25 - "cartProvider"
Cohesion: 0.20
Nodes (4): build, ItemGrid, items, soldOut

### Community 26 - "icons.dart"
Cohesion: 0.04
Nodes (49): apple, back, bag, bell, BrandIcon, _brandMap, build, cash (+41 more)

### Community 27 - "admin_edit_screens.dart"
Cohesion: 0.05
Nodes (42): _active, _admin, all, art, b, base, _busy, _category (+34 more)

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

### Community 33 - "member_tier_card.dart"
Cohesion: 0.29
Nodes (6): balanceFils, build, finishFor, MemberTierCard, name, points

### Community 34 - "selectors.dart"
Cohesion: 0.08
Nodes (21): build, day, dayLabel, DayStepper, _months, onChanged, build, compact (+13 more)

### Community 35 - "celebration.dart"
Cohesion: 0.07
Nodes (30): build, _c, Celebration, _CelebrationState, child, coin, color, _colors (+22 more)

### Community 36 - "StatelessWidget"
Cohesion: 0.10
Nodes (19): build, children, danger, FoilEdge, _FoilEdgePainter, GlassGroup, _group, icon (+11 more)

### Community 37 - "fly_to_cart.dart"
Cohesion: 0.10
Nodes (19): box, build, _c, CartBadgeKey, createState, dispose, _Flyer, _FlyerState (+11 more)

### Community 38 - "states.dart"
Cohesion: 0.06
Nodes (25): build, cancelLabel, _ConfirmDialog, confirmLabel, destructive, false, icon, message (+17 more)

### Community 39 - "wallet.dart"
Cohesion: 0.12
Nodes (15): amountFils, at, balanceFils, detail, empty, id, kind, label (+7 more)

### Community 40 - "State"
Cohesion: 0.25
Nodes (18): _SwipeToCloseState, _ColumnBarsState, _DrawIn, _RankedBarsState, _TrendChartState, AmbientLoop, _BobState, _CoinSpinState (+10 more)

### Community 41 - "admin_money_screen.dart"
Cohesion: 0.12
Nodes (18): adminDayReportProvider, AdminMoneyScreen, _AdminMoneyScreenState, build, _busy, createState, _day, dispose (+10 more)

### Community 42 - "order.dart"
Cohesion: 0.06
Nodes (32): art, atCounter, cancelNote, cancelReason, cancelReasons, copyWith, description, guestName (+24 more)

### Community 43 - "surfaces.dart"
Cohesion: 0.13
Nodes (12): GlassStyle, borderColor, build, child, FrostedGlass, GlassCard, GoldTintCard, onTap (+4 more)

### Community 44 - "oasis_ui/pubspec.yaml"
Cohesion: 0.08
Nodes (24): dependencies, flutter, flutter_svg, material_ui, description, dev_dependencies, flutter_lints, flutter_test (+16 more)

### Community 45 - "oasis_app/pubspec.yaml"
Cohesion: 0.06
Nodes (31): dependencies, file_picker, firebase_core, firebase_messaging, flutter, flutter_riverpod, go_router, material_ui (+23 more)

### Community 46 - "home_screen.dart"
Cohesion: 0.10
Nodes (13): a, b, c, _categories, filter, _HeritageHeader, icon, _JourneyCard (+5 more)

### Community 47 - "sign_up_details_screen.dart"
Cohesion: 0.11
Nodes (17): build, _busy, _Check, createState, dispose, _error, label, _mobile (+9 more)

### Community 48 - "Tables"
Cohesion: 0.10
Nodes (19): `activities` and `activity_options`, Admin panel (feature 22), `audit_log`, Backend API, Error codes, Functions the apps can call, `menu_items`, Notifications and push (feature 18) (+11 more)

### Community 49 - "admin_widgets.dart"
Cohesion: 0.06
Nodes (28): admin, adminKey, adminKeyDone, _amount, _amountError, _AmountSheet, _AmountSheetState, askReason (+20 more)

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

### Community 54 - "spotlight_carousel.dart"
Cohesion: 0.07
Nodes (26): build, _Card, createState, _dayTints, dispose, entries, entry, height (+18 more)

### Community 55 - "../../../core/widgets/page.dart"
Cohesion: 0.40
Nodes (3): minutesLeft, OrderTiming, progress

### Community 56 - "package:material_ui/material_ui.dart"
Cohesion: 0.13
Nodes (11): main, _settle, _settle, main, _settle, main, _settle, main (+3 more)

### Community 57 - "repositories.dart"
Cohesion: 0.04
Nodes (50): activities, cancel, cashOrder, cashTopUp, changes, comingSoon, createProfile, currentShift (+42 more)

### Community 58 - "catalog_widgets.dart"
Cohesion: 0.10
Nodes (19): activity, ActivityTile, art, build, FeatureCard, heroTag, item, ItemCard (+11 more)

### Community 59 - "profile_screen.dart"
Cohesion: 0.09
Nodes (21): _allHistory, art, _confirmDelete, createState, danger, have, icon, _InfoRow (+13 more)

### Community 60 - "build"
Cohesion: 0.25
Nodes (3): build, _addCash, build

### Community 61 - "admin_menu_screen.dart"
Cohesion: 0.08
Nodes (27): _active, activity, _ActivityCard, _ActivityCardState, AdminMenuScreen, _AdminMenuScreenState, _busy, createState (+19 more)

### Community 62 - "StatelessWidget"
Cohesion: 0.05
Nodes (48): adminRangeReportProvider, AdminOverviewScreen, _AdminOverviewScreenState, AnalyticsRange, _Areas, _axis, before, build (+40 more)

### Community 63 - "String?"
Cohesion: 0.11
Nodes (15): bottomPadding, children, maxWidth, OasisPage, onBack, showBack, StepProgress, title (+7 more)

### Community 64 - "qr_scan_panel.dart"
Cohesion: 0.12
Nodes (15): active, build, createState, _detected, didUpdateWidget, dispose, hint, idle (+7 more)

### Community 65 - "admin_settings_screen.dart"
Cohesion: 0.12
Nodes (17): adminSettingsProvider, adminRepositoryProvider, _ShiftCardState, _signOff, AdminSettingsScreen, build, _edit, endsWith (+9 more)

### Community 66 - "cancel_order_sheet.dart"
Cohesion: 0.18
Nodes (11): answer, build, cancelOrderWithReason, _CancelSheet, _CancelSheetState, createState, dispose, _note (+3 more)

### Community 67 - "user.dart"
Cohesion: 0.17
Nodes (10): copyWith, email, firstName, fullName, id, initial, mobile, referralCode (+2 more)

### Community 68 - "horizon_line.dart"
Cohesion: 0.14
Nodes (12): animate, build, colors, height, HorizonLine, _HorizonPainter, paint, _path (+4 more)

### Community 69 - "models/staff.dart"
Cohesion: 0.05
Nodes (41): amountFils, at, balanceFils, cashOrderCount, cashOrdersFils, cashTopUpCount, CashTopUpRecord, cashTopUpsFils (+33 more)

### Community 70 - "index.ts"
Cohesion: 0.18
Nodes (10): accessToken(), base64url(), buildMessage(), isGoneToken(), PushNote, ServiceAccount, signingKey(), db (+2 more)

### Community 72 - "session.dart"
Cohesion: 0.10
Nodes (16): _auth, build, copyWith, createProfile, email, finishOnboarding, _followProfile, _linkPush (+8 more)

### Community 73 - "my_qr_screen.dart"
Cohesion: 0.10
Nodes (20): walletRepositoryProvider, body, _code, createState, dispose, _error, icon, _Info (+12 more)

### Community 74 - "staff_history_screen.dart"
Cohesion: 0.09
Nodes (24): amount, build, createState, _day, detail, email, history, label (+16 more)

### Community 75 - "app_failure.dart"
Cohesion: 0.14
Nodes (20): _settle, main, AppFailure, AuthFailure, CashLimitFailure, code, InsufficientBalanceFailure, maxFils (+12 more)

### Community 76 - "typography.dart"
Cohesion: 0.05
Nodes (33): _DetailRoute, build, _build, child, createState, dark, _dx, _EdgeSwipeBack (+25 more)

### Community 77 - "charts.dart"
Cohesion: 0.05
Nodes (36): bars, bottom, build, color, createState, dashed, didChangeDependencies, didUpdateWidget (+28 more)

### Community 78 - "update_banner.dart"
Cohesion: 0.15
Nodes (11): build, buildId, _check, child, createState, dispose, initState, _newer (+3 more)

### Community 79 - "package:oasis_core/oasis_core.dart"
Cohesion: 0.08
Nodes (21): adminLiveOrdersProvider, watch, addActivity, addItem, build, CartController, changeQuantity, _key (+13 more)

### Community 80 - "onboarding_screen.dart"
Cohesion: 0.10
Nodes (20): art, body, build, child, createState, _DashedRing, dispose, _index (+12 more)

### Community 81 - "tier_card.dart"
Cohesion: 0.05
Nodes (35): build, card, _Chip, createState, diamond, _Face, finish, _flipDelay (+27 more)

### Community 82 - "ConsumerWidget"
Cohesion: 0.22
Nodes (20): cartProvider, exploreFilterProvider, activitiesProvider, menuProvider, promosProvider, soldOutProvider, _ActivitySheetState, build (+12 more)

### Community 83 - "shell.dart"
Cohesion: 0.15
Nodes (12): _a, _c, cart, _CartBar, child, createState, didUpdateWidget, dispose (+4 more)

### Community 84 - "badges.dart"
Cohesion: 0.13
Nodes (13): build, GoldProgressBar, height, label, LiveBadge, onDark, points, PointsBadge (+5 more)

### Community 85 - "staff_rules.dart"
Cohesion: 0.18
Nodes (10): drawerTotal, food, handOverBoard, isLate, keypadPress, kitchenBoard, matchingOrders, q (+2 more)

### Community 86 - "end_shift_screen.dart"
Cohesion: 0.11
Nodes (17): currentShiftProvider, build, _busy, _Counted, _counts, createState, _done, EndShiftScreen (+9 more)

### Community 87 - "toast.dart"
Cohesion: 0.08
Nodes (19): build, _c, _close, _closing, createState, dispose, duration, entry (+11 more)

### Community 88 - "StatelessWidget"
Cohesion: 0.13
Nodes (12): build, GoldText, markSize, maxLines, OasisArabicName, OasisLockup, OasisLogoMark, onDark (+4 more)

### Community 90 - "promo_carousel.dart"
Cohesion: 0.08
Nodes (24): active, _ArrowButton, build, child, createState, dispose, _Dot, _dwell (+16 more)

### Community 91 - "build"
Cohesion: 0.13
Nodes (12): notificationSettingsProvider, ordersProvider, unreadNotificationCountProvider, build, build, HomeScreen, OrderDetailScreen, build (+4 more)

### Community 92 - "order_placed_screen.dart"
Cohesion: 0.11
Nodes (17): _AlertOffer, _AlertOfferState, args, _burst, _busy, createState, dispose, initState (+9 more)

### Community 93 - "notifications_screen.dart"
Cohesion: 0.16
Nodes (11): notificationsProvider, _ago, build, createState, _icon, initState, note, _NotificationRow (+3 more)

### Community 94 - "bottom_nav.dart"
Cohesion: 0.07
Nodes (24): playChime, badge, build, _DockButton, _height, icon, index, item (+16 more)

### Community 95 - "demo_seed.dart"
Cohesion: 0.14
Nodes (11): acts, c, camel, cart, createProfile, menu, placeOrder, seedDemo (+3 more)

### Community 96 - "Al Marmoom Oasis brand guide (always apply)"
Cohesion: 0.12
Nodes (15): 10. Flutter tokens (starting point for `packages/oasis_ui`), 1. Personality, 2. Logo, 3. Colour, 4. Typography, 5. Shape and spacing, 6. Surfaces and liquid glass, 7. Motion (+7 more)

### Community 97 - "build"
Cohesion: 0.20
Nodes (9): adminActivitiesProvider, adminDishesProvider, adminPromosProvider, AdminDishScreen, AdminOfferScreen, build, _Activities, build (+1 more)

### Community 98 - "buttons.dart"
Cohesion: 0.12
Nodes (16): AddButton, badge, build, expand, icon, label, loading, OasisButton (+8 more)

### Community 99 - "ConsumerStatefulWidget"
Cohesion: 0.07
Nodes (26): _ActivitySheet, _ItemSheet, ReviewOrderScreen, KitchenStockScreen, OrdersScreen, ProfileScreen, ManualOrderScreen, args (+18 more)

### Community 100 - "splash_screen.dart"
Cohesion: 0.25
Nodes (8): build, _c, createState, dispose, initState, _seg, SplashScreen, _SplashScreenState

### Community 101 - "dates.dart"
Cohesion: 0.50
Nodes (3): clockTime, dayAndTime, _months

### Community 102 - "Widget"
Cohesion: 0.11
Nodes (16): build, onTap, PointsStrip, subtitle, title, trailing, build, child (+8 more)

### Community 103 - "staff_home_screen.dart"
Cohesion: 0.12
Nodes (17): _busy, _cash, children, createState, dispose, _Grid, _month, _months (+9 more)

### Community 104 - "../../../core/widgets/page.dart"
Cohesion: 0.09
Nodes (21): _busy, createState, _set, _busy, CashScreen, _CashScreenState, createState, dispose (+13 more)

### Community 106 - "pushServiceProvider"
Cohesion: 0.29
Nodes (7): authRepositoryProvider, SessionController, SessionState, signOut, pushServiceProvider, _ask, _enableDevice

### Community 107 - "cash_top_up_screen.dart"
Cohesion: 0.12
Nodes (17): _Added, _amount, balance, build, _busy, CashTopUpScreen, _CashTopUpScreenState, _confirm (+9 more)

### Community 108 - "sign_in_screen.dart"
Cohesion: 0.17
Nodes (10): build, _busy, createState, dispose, _email, _error, _send, SignInScreen (+2 more)

### Community 109 - "Widget?"
Cohesion: 0.18
Nodes (9): build, child, createState, initState, NotificationBanners, _NotificationBannersState, _onList, _seen (+1 more)

### Community 110 - "admin_flow_test.dart"
Cohesion: 0.11
Nodes (10): backend, c, _error, main, _path, pumpWidget, runAsync, _settle (+2 more)

### Community 111 - "main.dart"
Cohesion: 0.22
Nodes (4): config, container, main, prefs

### Community 112 - "StatefulWidget"
Cohesion: 0.12
Nodes (16): _SwipeToClose, ColumnBars, RankedBars, TrendChart, Bob, CoinSpin, EntryRise, GlintOnChange (+8 more)

### Community 113 - "walletSummaryProvider"
Cohesion: 0.15
Nodes (10): walletSummaryProvider, WalletReadyScreen, _place, build, current, points, RewardsScreen, tier (+2 more)

### Community 114 - "_DesertSceneState"
Cohesion: 0.67
Nodes (3): DesertScene, _DesertSceneState, _SceneClock

### Community 115 - "notification_settings.dart"
Cohesion: 0.29
Nodes (6): build, change, NotificationSettingsController, notificationRepositoryProvider, _markRead, NotificationSettings

### Community 116 - "AdminRepository"
Cohesion: 0.67
Nodes (3): SupabaseAdminRepository, _StaticAdmin, AdminRepository

### Community 117 - "kitchen_board_screen.dart"
Cohesion: 0.08
Nodes (22): _busy, _cancel, _Column, createState, dispose, empty, initState, late (+14 more)

### Community 118 - "AuthRepository"
Cohesion: 0.67
Nodes (3): SupabaseAuthRepository, AuthRepository, _StaticAuth

### Community 119 - "chime_web.dart"
Cohesion: 0.20
Nodes (6): _context, ctx, playChime, start, publishedBuild, reloadApp

### Community 120 - "KitchenRepository"
Cohesion: 0.67
Nodes (3): SupabaseKitchenRepository, KitchenRepository, _StaticKitchen

### Community 121 - "static const"
Cohesion: 0.29
Nodes (5): alignment, build, dusk, OasisPhoto, path

### Community 122 - "build"
Cohesion: 0.29
Nodes (3): build, build, main

### Community 123 - "kitchen_history_screen.dart"
Cohesion: 0.18
Nodes (11): build, createState, _day, dispose, _filter, kitchenHistoryProvider, KitchenHistoryScreen, _KitchenHistoryScreenState (+3 more)

### Community 124 - "orders_screen.dart"
Cohesion: 0.11
Nodes (17): complete, createState, done, _FoodOrderCard, label, lines, _max, now (+9 more)

### Community 126 - "invite_screen.dart"
Cohesion: 0.15
Nodes (11): build, color, _DashedBorder, highlight, InviteScreen, _Kpi, label, paint (+3 more)

### Community 129 - "ConsumerWidget"
Cohesion: 0.08
Nodes (27): build, OasisApp, routerProvider, themeModeProvider, _LineRow, _RidesRail, _ThemeButton, _FoodOrderDetail (+19 more)

### Community 132 - "Development standards"
Cohesion: 0.17
Nodes (11): 10. Scalable API structure, 1. Clean folder structure, 2. Business logic separated from UI, 3. No duplicate or dead code, 4. Consistent naming, 5. Proper error handling everywhere, 6. Environment config separated from code, 7. Reusable, modular components (+3 more)

### Community 133 - "catalog_fixtures.dart"
Cohesion: 0.17
Nodes (7): activities, CatalogFixtures, comingSoon, demoCode, menu, packages, promos

### Community 134 - "../theme/tokens.dart"
Cohesion: 0.20
Nodes (8): build, CountUpText, _CountUpTextState, createState, didUpdateWidget, _from, style, value

### Community 135 - "_KitchenBoardScreenState"
Cohesion: 0.22
Nodes (10): foodPrepMinutesProvider, kitchenRepositoryProvider, build, KitchenBoardScreen, _KitchenBoardScreenState, kitchenOrdersProvider, _move, build (+2 more)

### Community 136 - "package:oasis_ui/oasis_ui.dart"
Cohesion: 0.18
Nodes (5): build, ShareOasisCard, shell, main, open

### Community 137 - "cart_retry_test.dart"
Cohesion: 0.20
Nodes (8): _burger, fail, foodPrepMinutes, keys, main, placeOrder, watch, NetworkFailure

### Community 138 - "theme_mode.dart"
Cohesion: 0.28
Nodes (5): build, _key, sharedPreferencesProvider, ThemeModeController, toggle

### Community 139 - "String?"
Cohesion: 0.22
Nodes (6): art, build, CatalogImage, fit, photo, preferArt

### Community 140 - "admin_users_screen.dart"
Cohesion: 0.13
Nodes (14): adminUserProvider, adminUsersProvider, AdminUserScreen, build, userId, AdminUsersScreen, _AdminUsersScreenState, build (+6 more)

### Community 141 - "responsive_layout_test.dart"
Cohesion: 0.22
Nodes (8): backend, container, main, _pumpSignedIn, pumpWidget, runAsync, _settle, t

### Community 142 - "push_service_test.dart"
Cohesion: 0.25
Nodes (5): c, _container, _live, main, prefs

### Community 143 - "static const"
Cohesion: 0.33
Nodes (4): AdminShell, build, items, shell

### Community 144 - "role_routing_test.dart"
Cohesion: 0.33
Nodes (3): _as, main, ServerFailure

### Community 145 - "ledger_row.dart"
Cohesion: 0.40
Nodes (4): build, entry, LedgerRow, LedgerEntry

### Community 146 - "OrderRepository"
Cohesion: 0.50
Nodes (4): SupabaseOrderRepository, _FlakyOrders, OrderRepository, _StaticOrders

### Community 147 - "CatalogRepository"
Cohesion: 0.67
Nodes (3): SupabaseCatalogRepository, CatalogRepository, _StaticCatalog

### Community 148 - "NotificationRepository"
Cohesion: 0.67
Nodes (3): SupabaseNotificationRepository, NotificationRepository, _StaticNotifications

### Community 149 - "StaffRepository"
Cohesion: 0.67
Nodes (3): SupabaseStaffRepository, StaffRepository, _StaticStaff

### Community 150 - "WalletRepository"
Cohesion: 0.67
Nodes (3): SupabaseWalletRepository, WalletRepository, _StaticWallet

### Community 151 - "oasis_core/pubspec.yaml"
Cohesion: 0.18
Nodes (10): description, dev_dependencies, lints, test, environment, sdk, name, publish_to (+2 more)

### Community 212 - "Architecture"
Cohesion: 0.22
Nodes (8): Architecture, Backend (Supabase), Layers and data flow, Repository layout, Routes, Running, State (Riverpod), Static data (Part A)

### Community 213 - "app_config.dart"
Cohesion: 0.11
Nodes (18): android, androidApiKey, androidAppId, AppConfig, AppEnvironment, environment, firebase, FirebaseConfig (+10 more)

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
- **1960 isolated node(s):** `OasisColors`, `OasisGradients`, `OasisRadius`, `OasisSpace`, `OasisLayout` (+1955 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 2290 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **8 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Shift` connect `end_shift_screen.dart` to `models/staff.dart`, `staff_home_screen.dart`, `admin_money_screen.dart`, `staff_history_screen.dart`, `static_backend.dart`?**
  _High betweenness centrality (0.006) - this node is a cross-community bridge._
- **What connects `OasisColors`, `OasisGradients`, `OasisRadius` to the rest of the system?**
  _1960 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Paid Services and Tools` be split into smaller, more focused modules?**
  _Cohesion score 0.11904761904761904 - nodes in this community are weakly interconnected._
- **Why does `OrderRepository` connect `OrderRepository` to `repositories.dart`, `supabase_backend.dart`, `providers.dart`, `static_backend.dart`?**
  _High betweenness centrality (0.005) - this node is a cross-community bridge._
- **Should `Open Business Decisions` be split into smaller, more focused modules?**
  _Cohesion score 0.11578947368421053 - nodes in this community are weakly interconnected._
- **Why does `AdminRepository` connect `AdminRepository` to `repositories.dart`, `supabase_backend.dart`, `providers.dart`, `static_backend.dart`?**
  _High betweenness centrality (0.003) - this node is a cross-community bridge._
- **Should `models/admin.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.024096385542168676 - nodes in this community are weakly interconnected._