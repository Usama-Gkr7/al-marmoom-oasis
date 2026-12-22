# Graph Report - al-marmoom-oasis  (2026-12-22)

## Corpus Check
- 149 files · ~82,670 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 18 file(s) not represented in the graph (top: (none) 8, .ttf 8, .lock 1)

## Summary
- 2248 nodes · 3370 edges · 117 communities (112 shown, 5 thin omitted)
- Extraction: 98% EXTRACTED · 2% INFERRED · 0% AMBIGUOUS · INFERRED: 62 edges (avg confidence: 0.92)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `61b963cc`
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
- responsive_layout_test.dart
- notification.dart
- tokens.dart
- supabase_backend.dart
- explore_filter.dart
- CustomPainter
- static_backend.dart
- app.dart
- glass.dart
- shell.dart
- review_order_screen.dart
- providers.dart
- push_service.dart
- motion.dart
- verify_code_screen.dart
- order_detail_screen.dart
- List
- icons.dart
- package:oasis_core/oasis_core.dart
- plates.dart
- desert_scene.dart
- catalog.dart
- domain/cart.dart
- loyalty.dart
- OrderRepository
- sign_in_screen.dart
- celebration.dart
- StatelessWidget
- fly_to_cart.dart
- String?
- wallet.dart
- State
- badges.dart
- order.dart
- static const
- oasis_ui/pubspec.yaml
- oasis_app/pubspec.yaml
- home_screen.dart
- sign_up_details_screen.dart
- Tables
- VoidCallback?
- inputs.dart
- router.dart
- catalog_sheets.dart
- Widget
- spotlight_carousel.dart
- user.dart
- invite_screen.dart
- repositories.dart
- catalog_widgets.dart
- profile_screen.dart
- ../../../core/providers/providers.dart
- themeModeProvider
- CatalogRepository
- package:material_ui/material_ui.dart
- package:material_ui/material_ui.dart
- WalletRepository
- Widget
- session.dart
- horizon_line.dart
- build
- index.ts
- .mcp.json
- order_placed_screen.dart
- top_up_screen.dart
- build
- app_failure.dart
- typography.dart
- cart_retry_test.dart
- build
- package:oasis_core/oasis_core.dart
- onboarding_screen.dart
- tier_card.dart
- ConsumerState
- walletSummaryProvider
- notifications_screen.dart
- ../models/order.dart
- package:oasis_core/oasis_core.dart
- toast.dart
- StatelessWidget
- promo_carousel.dart
- selectors.dart
- main.dart
- notification_settings.dart
- AppShell
- static const
- Al Marmoom Oasis brand guide (always apply)
- bottom_nav.dart
- buttons.dart
- states.dart
- providers/cart.dart
- dates.dart
- _DesertSceneState
- push_service_test.dart
- photo-placeholders.md
- surfaces.dart
- Development standards
- catalog_fixtures.dart
- oasis_core/pubspec.yaml
- Architecture
- app_config.dart
- pubspec.yaml
- oasis_app/analysis_options.yaml
- money.dart
- oasis_ui/analysis_options.yaml
- oasis_core/analysis_options.yaml

## God Nodes (most connected - your core abstractions)
1. `sessionProvider` - 29 edges
2. `Al Marmoom Oasis App Project Brief` - 23 edges
3. `walletSummaryProvider` - 20 edges
4. `build` - 19 edges
5. `cartProvider` - 16 edges
6. `Paid services and costs` - 16 edges
7. `Open decisions with starting points` - 15 edges
8. `AmbientLoop` - 13 edges
9. `dependencies` - 13 edges
10. `Al Marmoom Oasis Staged Plan and Flows` - 12 edges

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

## Communities (117 total, 5 thin omitted)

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

### Community 9 - "responsive_layout_test.dart"
Cohesion: 0.12
Nodes (12): main, _settle, backend, container, main, _pumpSignedIn, pumpWidget, runAsync (+4 more)

### Community 10 - "notification.dart"
Cohesion: 0.13
Nodes (13): body, copyWith, createdAt, id, kind, markRead, NotificationKind, offers (+5 more)

### Community 11 - "tokens.dart"
Cohesion: 0.02
Nodes (83): background, backgroundDark, backgroundLight, badge, black, bronze, button, card (+75 more)

### Community 12 - "supabase_backend.dart"
Cohesion: 0.03
Nodes (58): activities, activityFromRow, appFailureFrom, auth, _authSub, catalog, _changed, _channel (+50 more)

### Community 13 - "explore_filter.dart"
Cohesion: 0.20
Nodes (8): build, category, ExploreFilter, ExploreFilterController, ExploreTab, query, search, tab

### Community 14 - "CustomPainter"
Cohesion: 0.12
Nodes (16): _BurstPainter, _PerforationPainter, _QueueRing, _CelebrationPainter, _DesertPainter, GlassPainter, _GlowBorderPainter, _GlowLiftPainter (+8 more)

### Community 15 - "static_backend.dart"
Cohesion: 0.04
Nodes (47): _accounts, activities, auth, _b, catalog, comingSoon, createProfile, _credit (+39 more)

### Community 16 - "app.dart"
Cohesion: 0.15
Nodes (9): brightness, child, createState, didUpdateWidget, dispose, _fade, _from, _ThemeFade (+1 more)

### Community 17 - "glass.dart"
Cohesion: 0.03
Nodes (74): alignment, angle, banner, _bannerDark, _bannerLight, blur, body, border (+66 more)

### Community 18 - "shell.dart"
Cohesion: 0.14
Nodes (12): _a, _c, cart, _CartBar, child, createState, didUpdateWidget, dispose (+4 more)

### Community 19 - "review_order_screen.dart"
Cohesion: 0.11
Nodes (17): big, _busy, color, createState, _error, icon, index, label (+9 more)

### Community 20 - "providers.dart"
Cohesion: 0.11
Nodes (17): SupabaseAuthRepository, SupabaseBackend, SupabaseNotificationRepository, backend, catalogRepositoryProvider, friendlyMessage, _live, newIdempotencyKey (+9 more)

### Community 21 - "push_service.dart"
Cohesion: 0.08
Nodes (15): _askedKey, available, _config, enable, forget, _init, _linkDevice, PushService (+7 more)

### Community 22 - "motion.dart"
Cohesion: 0.03
Nodes (57): _a, borderRadius, build, _c, champagne, child, color, colors (+49 more)

### Community 23 - "verify_code_screen.dart"
Cohesion: 0.08
Nodes (25): appConfigProvider, sessionProvider, build, _signOut, _send, active, build, _busy (+17 more)

### Community 24 - "order_detail_screen.dart"
Cohesion: 0.05
Nodes (39): foodPrepMinutesProvider, build, createState, dispose, flex, initState, _ItemRow, label (+31 more)

### Community 26 - "icons.dart"
Cohesion: 0.04
Nodes (49): apple, back, bag, bell, BrandIcon, _brandMap, build, cash (+41 more)

### Community 27 - "package:oasis_core/oasis_core.dart"
Cohesion: 0.14
Nodes (11): acts, c, camel, cart, createProfile, menu, placeOrder, seedDemo (+3 more)

### Community 28 - "plates.dart"
Cohesion: 0.09
Nodes (22): _back, build, busy, busyLabel, child, createState, didUpdateWidget, dispose (+14 more)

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

### Community 33 - "OrderRepository"
Cohesion: 0.50
Nodes (4): SupabaseOrderRepository, _FlakyOrders, OrderRepository, _StaticOrders

### Community 34 - "sign_in_screen.dart"
Cohesion: 0.14
Nodes (9): build, ShareOasisCard, build, _busy, createState, dispose, _email, _error (+1 more)

### Community 35 - "celebration.dart"
Cohesion: 0.07
Nodes (28): build, _c, child, coin, color, _colors, createState, delay (+20 more)

### Community 36 - "StatelessWidget"
Cohesion: 0.11
Nodes (20): GlassBox, Plate, build, children, danger, FoilEdge, GlassGroup, GoldRingAvatar (+12 more)

### Community 37 - "fly_to_cart.dart"
Cohesion: 0.10
Nodes (19): box, build, _c, CartBadgeKey, createState, dispose, _Flyer, _FlyerState (+11 more)

### Community 38 - "String?"
Cohesion: 0.11
Nodes (13): art, build, CatalogImage, fit, photo, preferArt, args, build (+5 more)

### Community 39 - "wallet.dart"
Cohesion: 0.12
Nodes (16): amountFils, at, balanceFils, detail, empty, id, kind, label (+8 more)

### Community 40 - "State"
Cohesion: 0.12
Nodes (33): _SwipeToClose, _SwipeToCloseState, Celebration, _CelebrationState, AmbientLoop, Bob, _BobState, CoinSpin (+25 more)

### Community 41 - "badges.dart"
Cohesion: 0.13
Nodes (13): build, GoldProgressBar, height, label, LiveBadge, onDark, points, PointsBadge (+5 more)

### Community 42 - "order.dart"
Cohesion: 0.08
Nodes (25): art, copyWith, description, id, isActive, itemId, label, lines (+17 more)

### Community 43 - "static const"
Cohesion: 0.32
Nodes (5): build, _key, sharedPreferencesProvider, ThemeModeController, toggle

### Community 44 - "oasis_ui/pubspec.yaml"
Cohesion: 0.08
Nodes (24): dependencies, flutter, flutter_svg, material_ui, description, dev_dependencies, flutter_lints, flutter_test (+16 more)

### Community 45 - "oasis_app/pubspec.yaml"
Cohesion: 0.07
Nodes (28): dependencies, firebase_core, firebase_messaging, flutter, flutter_riverpod, go_router, material_ui, oasis_core (+20 more)

### Community 46 - "home_screen.dart"
Cohesion: 0.09
Nodes (13): a, b, c, _categories, filter, _HeritageHeader, icon, _JourneyCard (+5 more)

### Community 47 - "sign_up_details_screen.dart"
Cohesion: 0.11
Nodes (15): build, _busy, _Check, createState, dispose, _error, label, _mobile (+7 more)

### Community 48 - "Tables"
Cohesion: 0.11
Nodes (18): `activities` and `activity_options`, `audit_log`, Backend API, Error codes, Functions the apps can call, `menu_items`, Notifications and push (feature 18), `orders` and `order_items` (+10 more)

### Community 49 - "VoidCallback?"
Cohesion: 0.25
Nodes (6): build, onTap, PointsStrip, subtitle, title, trailing

### Community 50 - "inputs.dart"
Cohesion: 0.05
Nodes (31): body, createState, dispose, icon, _Info, initState, MyQrScreen, _MyQrScreenState (+23 more)

### Community 51 - "router.dart"
Cohesion: 0.07
Nodes (5): null, _public, redirectFor, refresh, rootNavigatorKey

### Community 52 - "catalog_sheets.dart"
Cohesion: 0.04
Nodes (48): activity, _AddButton, _AddButtonState, _added, art, _back, barrierColor, barrierDismissible (+40 more)

### Community 53 - "Widget"
Cohesion: 0.18
Nodes (8): build, child, PhotoHero, radius, _RoundedPhoto, _shuttle, tag, turns

### Community 54 - "spotlight_carousel.dart"
Cohesion: 0.07
Nodes (26): build, _Card, createState, _dayTints, dispose, entries, entry, height (+18 more)

### Community 55 - "user.dart"
Cohesion: 0.18
Nodes (9): email, firstName, fullName, id, initial, mobile, referralCode, UserProfile (+1 more)

### Community 56 - "invite_screen.dart"
Cohesion: 0.17
Nodes (10): build, color, _DashedBorder, highlight, _Kpi, label, paint, radius (+2 more)

### Community 57 - "repositories.dart"
Cohesion: 0.09
Nodes (20): activities, comingSoon, createProfile, foodPrepMinutes, forgetDevice, markAllRead, menu, packages (+12 more)

### Community 58 - "catalog_widgets.dart"
Cohesion: 0.10
Nodes (19): activity, ActivityTile, art, build, FeatureCard, heroTag, item, ItemCard (+11 more)

### Community 59 - "profile_screen.dart"
Cohesion: 0.09
Nodes (19): _allHistory, art, createState, danger, have, icon, _InfoRow, label (+11 more)

### Community 60 - "../../../core/providers/providers.dart"
Cohesion: 0.17
Nodes (8): _busy, createState, _error, WalletReadyScreen, current, points, tier, _TierRow

### Community 61 - "themeModeProvider"
Cohesion: 0.50
Nodes (5): build, OasisApp, routerProvider, themeModeProvider, _ThemeButton

### Community 62 - "CatalogRepository"
Cohesion: 0.67
Nodes (3): SupabaseCatalogRepository, CatalogRepository, _StaticCatalog

### Community 63 - "package:material_ui/material_ui.dart"
Cohesion: 0.11
Nodes (15): bottomPadding, children, maxWidth, OasisPage, onBack, showBack, StepProgress, title (+7 more)

### Community 64 - "package:material_ui/material_ui.dart"
Cohesion: 0.14
Nodes (11): build, entry, LedgerRow, build, _c, createState, dispose, initState (+3 more)

### Community 65 - "WalletRepository"
Cohesion: 0.67
Nodes (3): SupabaseWalletRepository, WalletRepository, _StaticWallet

### Community 66 - "Widget"
Cohesion: 0.18
Nodes (10): build, child, createState, _down, onTap, Pressable, _PressableState, scale (+2 more)

### Community 67 - "session.dart"
Cohesion: 0.11
Nodes (17): authRepositoryProvider, _auth, build, copyWith, createProfile, email, finishOnboarding, _linkPush (+9 more)

### Community 68 - "horizon_line.dart"
Cohesion: 0.14
Nodes (12): animate, build, colors, height, HorizonLine, _HorizonPainter, paint, _path (+4 more)

### Community 69 - "build"
Cohesion: 0.22
Nodes (7): notificationSettingsProvider, unreadNotificationCountProvider, build, ProfileScreen, _ProfileScreenState, _setAlerts, _continue

### Community 70 - "index.ts"
Cohesion: 0.18
Nodes (10): accessToken(), base64url(), buildMessage(), isGoneToken(), PushNote, ServiceAccount, signingKey(), db (+2 more)

### Community 72 - "order_placed_screen.dart"
Cohesion: 0.09
Nodes (22): signOut, pushServiceProvider, _AlertOffer, _AlertOfferState, args, _ask, _burst, _busy (+14 more)

### Community 73 - "top_up_screen.dart"
Cohesion: 0.22
Nodes (7): _amountFils, createState, _custom, dispose, _method, PaymentArgs, PaymentMethod

### Community 74 - "build"
Cohesion: 0.40
Nodes (3): build, build, build

### Community 75 - "app_failure.dart"
Cohesion: 0.17
Nodes (16): main, AppFailure, AuthFailure, code, InsufficientBalanceFailure, message, NetworkFailure, NotAvailableYetFailure (+8 more)

### Community 76 - "typography.dart"
Cohesion: 0.05
Nodes (33): _DetailRoute, build, _build, child, createState, dark, _dx, _EdgeSwipeBack (+25 more)

### Community 77 - "cart_retry_test.dart"
Cohesion: 0.22
Nodes (7): _burger, fail, foodPrepMinutes, keys, main, placeOrder, watch

### Community 78 - "build"
Cohesion: 0.15
Nodes (26): cartProvider, exploreFilterProvider, activitiesProvider, comingSoonProvider, menuProvider, ordersProvider, promosProvider, soldOutProvider (+18 more)

### Community 79 - "package:oasis_core/oasis_core.dart"
Cohesion: 0.33
Nodes (3): _as, main, ServerFailure

### Community 80 - "onboarding_screen.dart"
Cohesion: 0.10
Nodes (20): art, body, build, child, createState, _DashedRing, dispose, _index (+12 more)

### Community 81 - "tier_card.dart"
Cohesion: 0.05
Nodes (34): build, card, _Chip, createState, diamond, _Face, finish, _flipDelay (+26 more)

### Community 82 - "ConsumerState"
Cohesion: 0.16
Nodes (15): _ActivitySheet, _ActivitySheetState, _ItemSheet, RoleScreen, _RoleScreenState, SignInScreen, _SignInScreenState, SignUpDetailsScreen (+7 more)

### Community 83 - "walletSummaryProvider"
Cohesion: 0.15
Nodes (11): walletRepositoryProvider, walletSummaryProvider, build, build, _place, build, build, _pay (+3 more)

### Community 84 - "notifications_screen.dart"
Cohesion: 0.16
Nodes (11): notificationsProvider, _ago, build, createState, _icon, initState, note, _NotificationRow (+3 more)

### Community 85 - "../models/order.dart"
Cohesion: 0.40
Nodes (3): minutesLeft, OrderTiming, progress

### Community 86 - "package:oasis_core/oasis_core.dart"
Cohesion: 0.18
Nodes (7): balanceFils, build, finishFor, MemberTierCard, name, points, main

### Community 87 - "toast.dart"
Cohesion: 0.11
Nodes (15): build, _c, createState, dispose, entry, _hide, icon, initState (+7 more)

### Community 88 - "StatelessWidget"
Cohesion: 0.09
Nodes (18): build, GoldText, markSize, maxLines, OasisArabicName, OasisLockup, OasisLogoMark, onDark (+10 more)

### Community 90 - "promo_carousel.dart"
Cohesion: 0.09
Nodes (23): active, _ArrowButton, build, child, createState, dispose, _Dot, _dwell (+15 more)

### Community 91 - "selectors.dart"
Cohesion: 0.12
Nodes (15): build, compact, index, label, labels, max, min, OasisChip (+7 more)

### Community 92 - "main.dart"
Cohesion: 0.25
Nodes (4): config, container, main, prefs

### Community 93 - "notification_settings.dart"
Cohesion: 0.28
Nodes (6): build, change, NotificationSettingsController, notificationRepositoryProvider, _markRead, NotificationSettings

### Community 94 - "AppShell"
Cohesion: 0.50
Nodes (3): AppShell, build, activeOrderCountProvider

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

### Community 100 - "providers/cart.dart"
Cohesion: 0.20
Nodes (10): addActivity, addItem, build, CartController, changeQuantity, _key, _keyFor, placeOrder (+2 more)

### Community 101 - "dates.dart"
Cohesion: 0.50
Nodes (3): clockTime, dayAndTime, _months

### Community 102 - "_DesertSceneState"
Cohesion: 0.67
Nodes (3): DesertScene, _DesertSceneState, _SceneClock

### Community 104 - "push_service_test.dart"
Cohesion: 0.25
Nodes (5): c, _container, _live, main, prefs

### Community 110 - "surfaces.dart"
Cohesion: 0.12
Nodes (12): GlassStyle, borderColor, build, child, FrostedGlass, GlassCard, GoldTintCard, onTap (+4 more)

### Community 132 - "Development standards"
Cohesion: 0.17
Nodes (11): 10. Scalable API structure, 1. Clean folder structure, 2. Business logic separated from UI, 3. No duplicate or dead code, 4. Consistent naming, 5. Proper error handling everywhere, 6. Environment config separated from code, 7. Reusable, modular components (+3 more)

### Community 133 - "catalog_fixtures.dart"
Cohesion: 0.17
Nodes (7): activities, CatalogFixtures, comingSoon, demoCode, menu, packages, promos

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
Cohesion: 0.33
Nodes (5): aed, format, group, Money, vatIncluded

### Community 269 - "oasis_ui/analysis_options.yaml"
Cohesion: 0.33
Nodes (5): analyzer, exclude, formatter, page_width, include

### Community 306 - "oasis_core/analysis_options.yaml"
Cohesion: 0.50
Nodes (3): formatter, page_width, include

## Knowledge Gaps
- **1265 isolated node(s):** `_public`, `null`, `rootNavigatorKey`, `refresh`, `redirectFor` (+1260 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 1531 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **5 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `sessionProvider` connect `verify_code_screen.dart` to `package:material_ui/material_ui.dart`, `session.dart`, `build`, `build`, `build`, `onboarding_screen.dart`, `ConsumerState`, `walletSummaryProvider`, `inputs.dart`, `invite_screen.dart`, `../../../core/providers/providers.dart`, `notification_settings.dart`?**
  _High betweenness centrality (0.007) - this node is a cross-community bridge._
- **What connects `_public`, `null`, `rootNavigatorKey` to the rest of the system?**
  _1265 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Paid Services and Tools` be split into smaller, more focused modules?**
  _Cohesion score 0.11904761904761904 - nodes in this community are weakly interconnected._
- **Why does `OrderRepository` connect `OrderRepository` to `repositories.dart`, `supabase_backend.dart`, `providers.dart`, `static_backend.dart`?**
  _High betweenness centrality (0.005) - this node is a cross-community bridge._
- **Should `Open Business Decisions` be split into smaller, more focused modules?**
  _Cohesion score 0.11578947368421053 - nodes in this community are weakly interconnected._
- **Why does `build` connect `build` to `build`, `build`, `home_screen.dart`, `walletSummaryProvider`, `verify_code_screen.dart`, `themeModeProvider`?**
  _High betweenness centrality (0.004) - this node is a cross-community bridge._
- **Should `responsive_layout_test.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.11904761904761904 - nodes in this community are weakly interconnected._