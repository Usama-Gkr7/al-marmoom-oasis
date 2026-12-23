# Graph Report - al-marmoom-oasis  (2026-12-23)

## Corpus Check
- 219 files · ~133,242 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 18 file(s) not represented in the graph (top: (none) 8, .ttf 8, .lock 1)

## Summary
- 3270 nodes · 5047 edges · 153 communities (145 shown, 8 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 62 edges (avg confidence: 0.92)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `a9b076ee`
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
- explore_filter.dart
- CustomPainter
- static_backend.dart
- app.dart
- glass.dart
- demo_seed.dart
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
- qr_scan_panel.dart
- rides_screen.dart
- celebration.dart
- StatelessWidget
- fly_to_cart.dart
- dialogs.dart
- wallet.dart
- State
- admin_money_screen.dart
- order.dart
- scan_guest_screen.dart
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
- ../models/order.dart
- package:oasis_core/oasis_core.dart
- repositories.dart
- catalog_widgets.dart
- profile_screen.dart
- build
- admin_menu_screen.dart
- StatelessWidget
- page.dart
- package:material_ui/material_ui.dart
- build
- String?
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
- cartProvider
- main.dart
- onboarding_screen.dart
- tier_card.dart
- providers/admin.dart
- payment_screen.dart
- static_admin.dart
- staff_rules.dart
- badges.dart
- toast.dart
- StatelessWidget
- promo_carousel.dart
- selectors.dart
- order_placed_screen.dart
- sessionProvider
- kitchen_history_screen.dart
- static const
- Al Marmoom Oasis brand guide (always apply)
- bottom_nav.dart
- buttons.dart
- states.dart
- shell.dart
- dates.dart
- package:go_router/go_router.dart
- staff_home_screen.dart
- manual_order_screen.dart
- photo-placeholders.md
- staff_widgets.dart
- top_up_screen.dart
- end_shift_screen.dart
- Widget?
- surfaces.dart
- providers/cart.dart
- admin_settings_screen.dart
- cash_top_up_screen.dart
- admin_users_screen.dart
- cancel_order_sheet.dart
- member_tier_card.dart
- kitchen_board_screen.dart
- home_screen.dart
- chime_web.dart
- cart_retry_test.dart
- static const
- ValueChanged
- ConsumerState
- orders_screen.dart
- WalletRepository
- invite_screen.dart
- app_version_stub.dart
- Development standards
- catalog_fixtures.dart
- List
- OrderRepository
- _DesertSceneState
- AdminRepository
- String?
- kitchen_stock_screen.dart
- AuthRepository
- CatalogRepository
- KitchenRepository
- NotificationRepository
- StaffRepository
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

## Communities (153 total, 8 thin omitted)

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
Nodes (77): active, AdminActivityOption, AdminUser, AdminUserDetail, amountFils, at, averageOrderFils, balanceFils (+69 more)

### Community 10 - "notifications_screen.dart"
Cohesion: 0.09
Nodes (20): build, change, NotificationSettingsController, notificationRepositoryProvider, _markRead, body, copyWith, createdAt (+12 more)

### Community 11 - "tokens.dart"
Cohesion: 0.02
Nodes (83): background, backgroundDark, backgroundLight, badge, black, bronze, button, card (+75 more)

### Community 12 - "supabase_backend.dart"
Cohesion: 0.02
Nodes (116): activities, activityFromRow, admin, adminUserFromRow, appFailureFrom, auth, _authSub, _call (+108 more)

### Community 13 - "explore_filter.dart"
Cohesion: 0.25
Nodes (8): build, category, ExploreFilter, ExploreFilterController, ExploreTab, query, search, tab

### Community 14 - "CustomPainter"
Cohesion: 0.12
Nodes (16): _BurstPainter, _PerforationPainter, _CelebrationPainter, _Stroke, _TrendPainter, _DesertPainter, GlassPainter, _GlowBorderPainter (+8 more)

### Community 15 - "static_backend.dart"
Cohesion: 0.02
Nodes (91): _accounts, admin, auth, _blind, cashOrder, catalog, _catalogChanged, changeRole (+83 more)

### Community 16 - "app.dart"
Cohesion: 0.12
Nodes (10): brightness, child, createState, didUpdateWidget, dispose, _fade, _from, _ThemeFade (+2 more)

### Community 17 - "glass.dart"
Cohesion: 0.03
Nodes (75): alignment, angle, banner, _bannerDark, _bannerLight, blur, body, border (+67 more)

### Community 18 - "demo_seed.dart"
Cohesion: 0.14
Nodes (11): acts, c, camel, cart, createProfile, menu, placeOrder, seedDemo (+3 more)

### Community 19 - "review_order_screen.dart"
Cohesion: 0.10
Nodes (19): big, _busy, color, createState, _error, icon, index, label (+11 more)

### Community 20 - "providers.dart"
Cohesion: 0.11
Nodes (17): SupabaseBackend, backend, catalogRepositoryProvider, catalogVersionProvider, comingSoonProvider, friendlyMessage, _live, newIdempotencyKey (+9 more)

### Community 21 - "push_service.dart"
Cohesion: 0.10
Nodes (14): _askedKey, available, _config, enable, forget, _init, _linkDevice, PushService (+6 more)

### Community 22 - "motion.dart"
Cohesion: 0.03
Nodes (57): _a, borderRadius, build, _c, champagne, child, color, colors (+49 more)

### Community 23 - "verify_code_screen.dart"
Cohesion: 0.11
Nodes (19): appConfigProvider, active, build, _busy, _code, createState, _demo, digit (+11 more)

### Community 24 - "order_detail_screen.dart"
Cohesion: 0.08
Nodes (26): foodPrepMinutesProvider, build, build, createState, dispose, flex, _FoodOrderDetail, initState (+18 more)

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
Nodes (30): action, ActivityKind, ActivityOption, art, category, choices, ComingSoon, cta (+22 more)

### Community 31 - "domain/cart.dart"
Cohesion: 0.13
Nodes (10): add, changeQuantity, isEmpty, itemCount, lines, points, _replace, _same (+2 more)

### Community 32 - "loyalty.dart"
Cohesion: 0.17
Nodes (10): label, LoyaltyRules, LoyaltyTier, minPoints, next, pointsFor, pointsToNextReward, rewardStep (+2 more)

### Community 33 - "qr_scan_panel.dart"
Cohesion: 0.12
Nodes (15): active, build, createState, _detected, didUpdateWidget, dispose, hint, idle (+7 more)

### Community 34 - "rides_screen.dart"
Cohesion: 0.07
Nodes (34): staffRepositoryProvider, staffOrdersProvider, _search, _submit, _activity, build, _busy, createState (+26 more)

### Community 35 - "celebration.dart"
Cohesion: 0.07
Nodes (30): build, _c, Celebration, _CelebrationState, child, coin, color, _colors (+22 more)

### Community 36 - "StatelessWidget"
Cohesion: 0.10
Nodes (19): build, children, danger, FoilEdge, _FoilEdgePainter, GlassGroup, GoldRingAvatar, _group (+11 more)

### Community 37 - "fly_to_cart.dart"
Cohesion: 0.10
Nodes (19): box, build, _c, CartBadgeKey, createState, dispose, _Flyer, _FlyerState (+11 more)

### Community 38 - "dialogs.dart"
Cohesion: 0.12
Nodes (11): build, cancelLabel, _ConfirmDialog, confirmLabel, destructive, false, icon, message (+3 more)

### Community 39 - "wallet.dart"
Cohesion: 0.12
Nodes (15): amountFils, at, balanceFils, detail, empty, id, kind, label (+7 more)

### Community 40 - "State"
Cohesion: 0.11
Nodes (38): _SwipeToClose, _SwipeToCloseState, ColumnBars, _ColumnBarsState, _DrawIn, RankedBars, _RankedBarsState, TrendChart (+30 more)

### Community 41 - "admin_money_screen.dart"
Cohesion: 0.12
Nodes (18): adminDayReportProvider, AdminMoneyScreen, _AdminMoneyScreenState, build, _busy, createState, _day, dispose (+10 more)

### Community 42 - "order.dart"
Cohesion: 0.06
Nodes (32): art, atCounter, cancelNote, cancelReason, cancelReasons, copyWith, description, guestName (+24 more)

### Community 43 - "scan_guest_screen.dart"
Cohesion: 0.08
Nodes (16): currentShiftProvider, ScannedGuest, watch, build, build, _addCash, _again, build (+8 more)

### Community 44 - "oasis_ui/pubspec.yaml"
Cohesion: 0.08
Nodes (24): dependencies, flutter, flutter_svg, material_ui, description, dev_dependencies, flutter_lints, flutter_test (+16 more)

### Community 45 - "oasis_app/pubspec.yaml"
Cohesion: 0.06
Nodes (31): dependencies, file_picker, firebase_core, firebase_messaging, flutter, flutter_riverpod, go_router, material_ui (+23 more)

### Community 46 - "home_screen.dart"
Cohesion: 0.17
Nodes (6): a, b, c, _categories, filter, _HeritageHeader

### Community 47 - "sign_up_details_screen.dart"
Cohesion: 0.11
Nodes (17): build, _busy, _Check, createState, dispose, _error, label, _mobile (+9 more)

### Community 48 - "Tables"
Cohesion: 0.10
Nodes (19): `activities` and `activity_options`, Admin panel (feature 22), `audit_log`, Backend API, Error codes, Functions the apps can call, `menu_items`, Notifications and push (feature 18) (+11 more)

### Community 49 - "admin_widgets.dart"
Cohesion: 0.06
Nodes (28): adminKey, adminKeyDone, _amount, _amountError, _AmountSheet, _AmountSheetState, askReason, build (+20 more)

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

### Community 55 - "../models/order.dart"
Cohesion: 0.40
Nodes (3): minutesLeft, OrderTiming, progress

### Community 56 - "package:oasis_core/oasis_core.dart"
Cohesion: 0.05
Nodes (35): build, entry, LedgerRow, backend, c, _error, _path, pumpWidget (+27 more)

### Community 57 - "repositories.dart"
Cohesion: 0.04
Nodes (50): activities, cancel, cashOrder, cashTopUp, changes, comingSoon, createProfile, currentShift (+42 more)

### Community 58 - "catalog_widgets.dart"
Cohesion: 0.10
Nodes (19): activity, ActivityTile, art, build, FeatureCard, heroTag, item, ItemCard (+11 more)

### Community 59 - "profile_screen.dart"
Cohesion: 0.08
Nodes (23): notificationSettingsProvider, _allHistory, art, _confirmDelete, _confirmLogOut, createState, danger, have (+15 more)

### Community 60 - "build"
Cohesion: 0.29
Nodes (3): build, build, main

### Community 61 - "admin_menu_screen.dart"
Cohesion: 0.08
Nodes (27): _active, activity, _ActivityCard, _ActivityCardState, AdminMenuScreen, _AdminMenuScreenState, _busy, createState (+19 more)

### Community 62 - "StatelessWidget"
Cohesion: 0.05
Nodes (46): adminRangeReportProvider, AdminOverviewScreen, _AdminOverviewScreenState, AnalyticsRange, _Areas, _axis, before, build (+38 more)

### Community 63 - "page.dart"
Cohesion: 0.18
Nodes (9): bottomPadding, children, maxWidth, OasisPage, onBack, showBack, StepProgress, title (+1 more)

### Community 64 - "package:material_ui/material_ui.dart"
Cohesion: 0.06
Nodes (33): build, ShareOasisCard, AdminShell, build, items, shell, build, _busy (+25 more)

### Community 65 - "build"
Cohesion: 0.19
Nodes (9): ordersProvider, unreadNotificationCountProvider, build, build, build, HomeScreen, build, build (+1 more)

### Community 66 - "String?"
Cohesion: 0.11
Nodes (16): build, onTap, PointsStrip, subtitle, title, trailing, build, child (+8 more)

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
Cohesion: 0.09
Nodes (19): authRepositoryProvider, _auth, build, copyWith, createProfile, email, finishOnboarding, _followProfile (+11 more)

### Community 73 - "my_qr_screen.dart"
Cohesion: 0.11
Nodes (16): body, build, _code, createState, dispose, _error, icon, _Info (+8 more)

### Community 74 - "staff_history_screen.dart"
Cohesion: 0.09
Nodes (24): amount, build, createState, _day, detail, email, history, label (+16 more)

### Community 75 - "app_failure.dart"
Cohesion: 0.07
Nodes (30): _as, main, main, AppFailure, AuthFailure, CashLimitFailure, code, InsufficientBalanceFailure (+22 more)

### Community 76 - "typography.dart"
Cohesion: 0.05
Nodes (33): _DetailRoute, build, _build, child, createState, dark, _dx, _EdgeSwipeBack (+25 more)

### Community 77 - "charts.dart"
Cohesion: 0.05
Nodes (36): bars, bottom, build, color, createState, dashed, didChangeDependencies, didUpdateWidget (+28 more)

### Community 78 - "cartProvider"
Cohesion: 0.29
Nodes (16): cartProvider, exploreFilterProvider, activitiesProvider, menuProvider, promosProvider, soldOutProvider, build, _ItemSheetState (+8 more)

### Community 79 - "main.dart"
Cohesion: 0.22
Nodes (4): config, container, main, prefs

### Community 80 - "onboarding_screen.dart"
Cohesion: 0.10
Nodes (20): art, body, build, child, createState, _DashedRing, dispose, _index (+12 more)

### Community 81 - "tier_card.dart"
Cohesion: 0.05
Nodes (34): build, card, _Chip, createState, diamond, _Face, finish, _flipDelay (+26 more)

### Community 82 - "providers/admin.dart"
Cohesion: 0.13
Nodes (14): adminActivitiesProvider, adminDishesProvider, adminLiveOrdersProvider, adminPromosProvider, adminUserProvider, timer, watch, AdminDishScreen (+6 more)

### Community 83 - "payment_screen.dart"
Cohesion: 0.18
Nodes (10): args, build, _busy, createState, _error, _key, _line, _pay (+2 more)

### Community 84 - "static_admin.dart"
Cohesion: 0.06
Nodes (31): _adminCash, adminPhotoMaxBytes, adminPhotoTypes, checkAdminPhoto, dayReport, deletePromo, findUsers, _me (+23 more)

### Community 85 - "staff_rules.dart"
Cohesion: 0.18
Nodes (10): drawerTotal, food, handOverBoard, isLate, keypadPress, kitchenBoard, matchingOrders, q (+2 more)

### Community 86 - "badges.dart"
Cohesion: 0.13
Nodes (13): build, GoldProgressBar, height, label, LiveBadge, onDark, points, PointsBadge (+5 more)

### Community 87 - "toast.dart"
Cohesion: 0.05
Nodes (30): build, buildId, _check, child, createState, dispose, initState, _newer (+22 more)

### Community 88 - "StatelessWidget"
Cohesion: 0.09
Nodes (18): build, GoldText, markSize, maxLines, OasisArabicName, OasisLockup, OasisLogoMark, onDark (+10 more)

### Community 90 - "promo_carousel.dart"
Cohesion: 0.09
Nodes (23): active, _ArrowButton, build, child, createState, dispose, _Dot, _dwell (+15 more)

### Community 91 - "selectors.dart"
Cohesion: 0.12
Nodes (15): build, compact, index, label, labels, max, min, OasisChip (+7 more)

### Community 92 - "order_placed_screen.dart"
Cohesion: 0.09
Nodes (20): signOut, pushServiceProvider, _AlertOffer, _AlertOfferState, args, _ask, _burst, _busy (+12 more)

### Community 93 - "sessionProvider"
Cohesion: 0.13
Nodes (20): build, OasisApp, routerProvider, adminSettingsProvider, sessionProvider, themeModeProvider, AdminSettingsScreen, build (+12 more)

### Community 94 - "kitchen_history_screen.dart"
Cohesion: 0.12
Nodes (15): kitchenOrdersProvider, build, createState, _day, dispose, _filter, kitchenHistoryProvider, KitchenHistoryScreen (+7 more)

### Community 95 - "static const"
Cohesion: 0.29
Nodes (5): alignment, build, dusk, OasisPhoto, path

### Community 96 - "Al Marmoom Oasis brand guide (always apply)"
Cohesion: 0.13
Nodes (14): 10. Flutter tokens (starting point for `packages/oasis_ui`), 1. Personality, 2. Logo, 3. Colour, 4. Typography, 5. Shape and spacing, 6. Surfaces and liquid glass, 7. Motion (+6 more)

### Community 97 - "bottom_nav.dart"
Cohesion: 0.07
Nodes (23): badge, build, _DockButton, _height, icon, index, item, items (+15 more)

### Community 98 - "buttons.dart"
Cohesion: 0.12
Nodes (16): AddButton, badge, build, expand, icon, label, loading, OasisButton (+8 more)

### Community 99 - "states.dart"
Cohesion: 0.12
Nodes (14): action, actionLabel, build, EmptyState, ErrorView, icon, LoadingView, message (+6 more)

### Community 100 - "shell.dart"
Cohesion: 0.12
Nodes (15): _a, AppShell, build, _c, cart, _CartBar, child, createState (+7 more)

### Community 101 - "dates.dart"
Cohesion: 0.50
Nodes (3): clockTime, dayAndTime, _months

### Community 102 - "package:go_router/go_router.dart"
Cohesion: 0.25
Nodes (7): _busy, CashScreen, _CashScreenState, createState, dispose, _query, _results

### Community 103 - "staff_home_screen.dart"
Cohesion: 0.12
Nodes (17): _busy, _cash, children, createState, dispose, _Grid, _month, _months (+9 more)

### Community 104 - "manual_order_screen.dart"
Cohesion: 0.09
Nodes (15): _busy, _category, createState, dispose, _key, ManualOrderScreen, _name, _place (+7 more)

### Community 106 - "staff_widgets.dart"
Cohesion: 0.12
Nodes (16): ActionTile, build, dark, eyebrow, failureMessage, guest, GuestCard, highlight (+8 more)

### Community 107 - "top_up_screen.dart"
Cohesion: 0.22
Nodes (8): _amountFils, createState, _custom, dispose, _method, PaymentArgs, TopUpScreen, PaymentMethod

### Community 108 - "end_shift_screen.dart"
Cohesion: 0.15
Nodes (12): _busy, _count, _Counted, _counts, createState, _done, EndShiftScreen, _EndShiftScreenState (+4 more)

### Community 109 - "Widget?"
Cohesion: 0.18
Nodes (9): build, child, createState, initState, NotificationBanners, _NotificationBannersState, _onList, _seen (+1 more)

### Community 110 - "surfaces.dart"
Cohesion: 0.12
Nodes (12): GlassStyle, borderColor, build, child, FrostedGlass, GlassCard, GoldTintCard, onTap (+4 more)

### Community 111 - "providers/cart.dart"
Cohesion: 0.22
Nodes (10): addActivity, addItem, build, CartController, changeQuantity, _key, _keyFor, placeOrder (+2 more)

### Community 112 - "admin_settings_screen.dart"
Cohesion: 0.13
Nodes (14): adminRepositoryProvider, _ShiftCardState, _signOff, _edit, endsWith, label, _labels, _order (+6 more)

### Community 113 - "cash_top_up_screen.dart"
Cohesion: 0.12
Nodes (15): _Added, _amount, balance, build, _busy, _confirm, createState, fils (+7 more)

### Community 114 - "admin_users_screen.dart"
Cohesion: 0.15
Nodes (11): adminUsersProvider, userId, AdminUsersScreen, _AdminUsersScreenState, build, _changed, createState, dispose (+3 more)

### Community 115 - "cancel_order_sheet.dart"
Cohesion: 0.18
Nodes (11): answer, build, cancelOrderWithReason, _CancelSheet, _CancelSheetState, createState, dispose, _note (+3 more)

### Community 116 - "member_tier_card.dart"
Cohesion: 0.29
Nodes (6): balanceFils, build, finishFor, MemberTierCard, name, points

### Community 117 - "kitchen_board_screen.dart"
Cohesion: 0.08
Nodes (26): kitchenRepositoryProvider, _busy, _cancel, _Column, createState, dispose, empty, initState (+18 more)

### Community 118 - "home_screen.dart"
Cohesion: 0.18
Nodes (8): icon, _JourneyCard, label, onTap, points, _QuickAction, _RidesRail, tier

### Community 119 - "chime_web.dart"
Cohesion: 0.20
Nodes (6): _context, ctx, playChime, start, publishedBuild, reloadApp

### Community 120 - "cart_retry_test.dart"
Cohesion: 0.22
Nodes (7): _burger, fail, foodPrepMinutes, keys, main, placeOrder, watch

### Community 121 - "static const"
Cohesion: 0.28
Nodes (5): build, _key, sharedPreferencesProvider, ThemeModeController, toggle

### Community 122 - "ValueChanged"
Cohesion: 0.22
Nodes (6): build, day, dayLabel, DayStepper, _months, onChanged

### Community 123 - "ConsumerState"
Cohesion: 0.12
Nodes (24): walletRepositoryProvider, walletSummaryProvider, _ActivitySheet, _ActivitySheetState, _ItemSheet, SignInScreen, _SignInScreenState, OrderPlacedScreen (+16 more)

### Community 124 - "orders_screen.dart"
Cohesion: 0.12
Nodes (16): complete, createState, done, _FoodOrderCard, label, now, order, OrdersScreen (+8 more)

### Community 126 - "WalletRepository"
Cohesion: 0.67
Nodes (3): SupabaseWalletRepository, WalletRepository, _StaticWallet

### Community 129 - "invite_screen.dart"
Cohesion: 0.17
Nodes (10): build, color, _DashedBorder, highlight, _Kpi, label, paint, radius (+2 more)

### Community 132 - "Development standards"
Cohesion: 0.17
Nodes (11): 10. Scalable API structure, 1. Clean folder structure, 2. Business logic separated from UI, 3. No duplicate or dead code, 4. Consistent naming, 5. Proper error handling everywhere, 6. Environment config separated from code, 7. Reusable, modular components (+3 more)

### Community 133 - "catalog_fixtures.dart"
Cohesion: 0.17
Nodes (7): activities, CatalogFixtures, comingSoon, demoCode, menu, packages, promos

### Community 134 - "List"
Cohesion: 0.25
Nodes (6): AdaptiveColumns, build, children, gap, maxColumns, minItemWidth

### Community 135 - "OrderRepository"
Cohesion: 0.50
Nodes (4): SupabaseOrderRepository, _FlakyOrders, OrderRepository, _StaticOrders

### Community 136 - "_DesertSceneState"
Cohesion: 0.67
Nodes (3): DesertScene, _DesertSceneState, _SceneClock

### Community 137 - "AdminRepository"
Cohesion: 0.67
Nodes (3): SupabaseAdminRepository, _StaticAdmin, AdminRepository

### Community 138 - "String?"
Cohesion: 0.22
Nodes (6): art, build, CatalogImage, fit, photo, preferArt

### Community 139 - "kitchen_stock_screen.dart"
Cohesion: 0.33
Nodes (5): _busy, createState, KitchenStockScreen, _KitchenStockScreenState, _set

### Community 140 - "AuthRepository"
Cohesion: 0.67
Nodes (3): SupabaseAuthRepository, AuthRepository, _StaticAuth

### Community 141 - "CatalogRepository"
Cohesion: 0.67
Nodes (3): SupabaseCatalogRepository, CatalogRepository, _StaticCatalog

### Community 142 - "KitchenRepository"
Cohesion: 0.67
Nodes (3): SupabaseKitchenRepository, KitchenRepository, _StaticKitchen

### Community 143 - "NotificationRepository"
Cohesion: 0.67
Nodes (3): SupabaseNotificationRepository, NotificationRepository, _StaticNotifications

### Community 144 - "StaffRepository"
Cohesion: 0.67
Nodes (3): SupabaseStaffRepository, StaffRepository, _StaticStaff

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
- **1919 isolated node(s):** `_db`, `_changed`, `_profileChanged`, `_catalogChanged`, `catalog` (+1914 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 2252 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **8 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `sessionProvider` connect `sessionProvider` to `package:material_ui/material_ui.dart`, `build`, `invite_screen.dart`, `staff_home_screen.dart`, `session.dart`, `profile_screen.dart`, `notifications_screen.dart`, `scan_guest_screen.dart`, `end_shift_screen.dart`, `staff_widgets.dart`, `my_qr_screen.dart`, `admin_settings_screen.dart`, `onboarding_screen.dart`, `verify_code_screen.dart`, `ConsumerState`?**
  _High betweenness centrality (0.007) - this node is a cross-community bridge._
- **What connects `_db`, `_changed`, `_profileChanged` to the rest of the system?**
  _1919 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Paid Services and Tools` be split into smaller, more focused modules?**
  _Cohesion score 0.11904761904761904 - nodes in this community are weakly interconnected._
- **Why does `Shift` connect `end_shift_screen.dart` to `models/staff.dart`, `staff_home_screen.dart`, `admin_money_screen.dart`, `staff_history_screen.dart`, `static_backend.dart`?**
  _High betweenness centrality (0.006) - this node is a cross-community bridge._
- **Should `Open Business Decisions` be split into smaller, more focused modules?**
  _Cohesion score 0.11578947368421053 - nodes in this community are weakly interconnected._
- **Why does `OrderRepository` connect `OrderRepository` to `repositories.dart`, `supabase_backend.dart`, `providers.dart`, `static_backend.dart`?**
  _High betweenness centrality (0.006) - this node is a cross-community bridge._
- **Should `models/admin.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.024390243902439025 - nodes in this community are weakly interconnected._