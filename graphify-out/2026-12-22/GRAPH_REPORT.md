# Graph Report - al-marmoom-oasis  (2026-12-22)

## Corpus Check
- 138 files · ~75,630 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 17 file(s) not represented in the graph (top: (none) 8, .ttf 7, .lock 1)

## Summary
- 2137 nodes · 3181 edges · 117 communities (111 shown, 6 thin omitted)
- Extraction: 98% EXTRACTED · 2% INFERRED · 0% AMBIGUOUS · INFERRED: 62 edges (avg confidence: 0.92)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `577ee0e0`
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
- package:material_ui/material_ui.dart
- cartProvider
- tokens.dart
- supabase_backend.dart
- ExploreScreen
- CustomPainter
- static_backend.dart
- app.dart
- glass.dart
- package:flutter_riverpod/flutter_riverpod.dart
- review_order_screen.dart
- providers.dart
- side_nav.dart
- motion.dart
- verify_code_screen.dart
- orders_screen.dart
- List
- icons.dart
- package:oasis_core/oasis_core.dart
- plates.dart
- desert_scene.dart
- catalog.dart
- domain/cart.dart
- walletSummaryProvider
- OrderRepository
- sessionProvider
- celebration.dart
- StatelessWidget
- fly_to_cart.dart
- StatefulWidget
- wallet.dart
- State
- badges.dart
- order.dart
- push_service.dart
- oasis_ui/pubspec.yaml
- oasis_app/pubspec.yaml
- home_screen.dart
- sign_up_details_screen.dart
- Tables
- user.dart
- inputs.dart
- router.dart
- catalog_sheets.dart
- Widget
- spotlight_carousel.dart
- AuthRepository
- invite_screen.dart
- repositories.dart
- catalog_widgets.dart
- profile_screen.dart
- List
- pressable.dart
- CatalogRepository
- String?
- providers/cart.dart
- WalletRepository
- String?
- session.dart
- VoidCallback
- build
- index.ts
- .mcp.json
- order_placed_screen.dart
- main.dart
- package:material_ui/material_ui.dart
- app_failure.dart
- typography.dart
- cart_retry_test.dart
- package:oasis_core/oasis_core.dart
- role_routing_test.dart
- onboarding_screen.dart
- tier_card.dart
- my_qr_screen.dart
- notification.dart
- notifications_screen.dart
- package:go_router/go_router.dart
- loyalty.dart
- toast.dart
- StatelessWidget
- promo_carousel.dart
- selectors.dart
- explore_filter.dart
- notification_settings.dart
- static const
- pushServiceProvider
- Al Marmoom Oasis brand guide (always apply)
- bottom_nav.dart
- buttons.dart
- states.dart
- _DesertSceneState
- NotificationRepository
- _AddButton
- _EntryRiseState
- surfaces.dart
- theme_mode_test.dart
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
1. `sessionProvider` - 27 edges
2. `Al Marmoom Oasis App Project Brief` - 23 edges
3. `build` - 19 edges
4. `walletSummaryProvider` - 18 edges
5. `cartProvider` - 16 edges
6. `Paid services and costs` - 16 edges
7. `Open decisions with starting points` - 15 edges
8. `dependencies` - 13 edges
9. `AmbientLoop` - 13 edges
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

## Communities (117 total, 6 thin omitted)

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

### Community 9 - "package:material_ui/material_ui.dart"
Cohesion: 0.22
Nodes (8): backend, container, main, _pumpSignedIn, pumpWidget, runAsync, _settle, t

### Community 10 - "cartProvider"
Cohesion: 0.18
Nodes (11): AppShell, build, cartProvider, activeOrderCountProvider, build, build, ItemGrid, WalletReadyScreen (+3 more)

### Community 11 - "tokens.dart"
Cohesion: 0.02
Nodes (85): background, backgroundDark, backgroundLight, black, bronze, button, card, champagneDeep (+77 more)

### Community 12 - "supabase_backend.dart"
Cohesion: 0.03
Nodes (57): activities, activityFromRow, appFailureFrom, auth, _authSub, catalog, _changed, _channel (+49 more)

### Community 13 - "ExploreScreen"
Cohesion: 0.33
Nodes (11): exploreFilterProvider, activitiesProvider, menuProvider, promosProvider, soldOutProvider, build, ExploreScreen, _onPromo (+3 more)

### Community 14 - "CustomPainter"
Cohesion: 0.12
Nodes (16): _BurstPainter, _DashedRing, _QueueRing, _DashedBorder, _CelebrationPainter, _DesertPainter, GlassPainter, _GlowBorderPainter (+8 more)

### Community 15 - "static_backend.dart"
Cohesion: 0.04
Nodes (46): _accounts, activities, auth, _b, catalog, comingSoon, createProfile, _credit (+38 more)

### Community 16 - "app.dart"
Cohesion: 0.15
Nodes (9): brightness, child, createState, didUpdateWidget, dispose, _fade, _from, _ThemeFade (+1 more)

### Community 17 - "glass.dart"
Cohesion: 0.03
Nodes (74): alignment, angle, banner, _bannerDark, _bannerLight, blur, body, border (+66 more)

### Community 18 - "package:flutter_riverpod/flutter_riverpod.dart"
Cohesion: 0.12
Nodes (12): build, _busy, createState, dispose, _email, _error, build, _c (+4 more)

### Community 19 - "review_order_screen.dart"
Cohesion: 0.11
Nodes (17): big, _busy, color, createState, _error, icon, index, label (+9 more)

### Community 20 - "providers.dart"
Cohesion: 0.12
Nodes (13): SupabaseBackend, backend, catalogRepositoryProvider, comingSoonProvider, friendlyMessage, _live, newIdempotencyKey, staticBackendProvider (+5 more)

### Community 21 - "side_nav.dart"
Cohesion: 0.14
Nodes (10): OasisNavItem, build, _gap, index, _item, items, OasisSideNav, onTap (+2 more)

### Community 22 - "motion.dart"
Cohesion: 0.04
Nodes (50): _a, borderRadius, build, _c, champagne, child, color, colors (+42 more)

### Community 23 - "verify_code_screen.dart"
Cohesion: 0.14
Nodes (13): active, _busy, _code, createState, _demo, digit, _DigitBox, dispose (+5 more)

### Community 24 - "orders_screen.dart"
Cohesion: 0.11
Nodes (17): complete, createState, done, _FoodOrderCard, label, now, order, OrdersScreen (+9 more)

### Community 26 - "icons.dart"
Cohesion: 0.04
Nodes (47): apple, back, bag, bell, _brandMap, build, cash, check (+39 more)

### Community 27 - "package:oasis_core/oasis_core.dart"
Cohesion: 0.14
Nodes (11): acts, c, camel, cart, createProfile, menu, placeOrder, seedDemo (+3 more)

### Community 28 - "plates.dart"
Cohesion: 0.09
Nodes (23): _back, build, busy, busyLabel, child, createState, didUpdateWidget, dispose (+15 more)

### Community 29 - "desert_scene.dart"
Cohesion: 0.06
Nodes (32): _base, build, _camel, caravan, cast, clock, createState, DesertSceneCast (+24 more)

### Community 30 - "catalog.dart"
Cohesion: 0.06
Nodes (30): action, ActivityKind, ActivityOption, art, category, ComingSoon, cta, description (+22 more)

### Community 31 - "domain/cart.dart"
Cohesion: 0.12
Nodes (10): add, changeQuantity, isEmpty, itemCount, lines, points, _replace, _same (+2 more)

### Community 32 - "walletSummaryProvider"
Cohesion: 0.10
Nodes (25): notificationSettingsProvider, appConfigProvider, _ActivitySheet, _ActivitySheetState, _ItemSheet, _ItemSheetState, RoleScreen, _RoleScreenState (+17 more)

### Community 33 - "OrderRepository"
Cohesion: 0.50
Nodes (4): SupabaseOrderRepository, _FlakyOrders, OrderRepository, _StaticOrders

### Community 34 - "sessionProvider"
Cohesion: 0.24
Nodes (8): sessionProvider, _signOut, _send, build, _resend, _verify, _finish, _confirmDelete

### Community 35 - "celebration.dart"
Cohesion: 0.06
Nodes (31): build, _c, child, coin, color, _colors, createState, delay (+23 more)

### Community 36 - "StatelessWidget"
Cohesion: 0.09
Nodes (24): _OptionTile, _PointsRow, _SheetFrame, GlassBox, BrandIcon, OasisIcon, build, children (+16 more)

### Community 37 - "fly_to_cart.dart"
Cohesion: 0.10
Nodes (19): box, build, _c, CartBadgeKey, createState, dispose, _Flyer, _FlyerState (+11 more)

### Community 38 - "StatefulWidget"
Cohesion: 0.12
Nodes (16): _SwipeToClose, Celebration, Bob, CoinSpin, GlowBorder, KenBurns, OasisBackdrop, PulseDot (+8 more)

### Community 39 - "wallet.dart"
Cohesion: 0.07
Nodes (28): walletRepositoryProvider, _amountFils, build, _continue, createState, _custom, dispose, _method (+20 more)

### Community 40 - "State"
Cohesion: 0.29
Nodes (15): _SwipeToCloseState, _CelebrationState, AmbientLoop, _BobState, _CoinSpinState, _GlowBorderState, _KenBurnsState, _OasisBackdropState (+7 more)

### Community 41 - "badges.dart"
Cohesion: 0.13
Nodes (13): build, GoldProgressBar, height, label, LiveBadge, onDark, points, PointsBadge (+5 more)

### Community 42 - "order.dart"
Cohesion: 0.08
Nodes (24): art, copyWith, description, id, isActive, itemId, label, lines (+16 more)

### Community 43 - "push_service.dart"
Cohesion: 0.08
Nodes (15): _askedKey, askOnce, canAsk, _config, forget, _init, _linkDevice, PushService (+7 more)

### Community 44 - "oasis_ui/pubspec.yaml"
Cohesion: 0.08
Nodes (24): dependencies, flutter, flutter_svg, material_ui, description, dev_dependencies, flutter_lints, flutter_test (+16 more)

### Community 45 - "oasis_app/pubspec.yaml"
Cohesion: 0.07
Nodes (28): dependencies, firebase_core, firebase_messaging, flutter, flutter_riverpod, go_router, material_ui, oasis_core (+20 more)

### Community 46 - "home_screen.dart"
Cohesion: 0.09
Nodes (14): a, b, c, _categories, filter, _HeritageHeader, _greeting, icon (+6 more)

### Community 47 - "sign_up_details_screen.dart"
Cohesion: 0.11
Nodes (15): build, _busy, _Check, createState, dispose, _error, label, _mobile (+7 more)

### Community 48 - "Tables"
Cohesion: 0.11
Nodes (18): `activities` and `activity_options`, `audit_log`, Backend API, Error codes, Functions the apps can call, `menu_items`, Notifications and push (feature 18), `orders` and `order_items` (+10 more)

### Community 49 - "user.dart"
Cohesion: 0.18
Nodes (9): email, firstName, fullName, id, initial, mobile, referralCode, UserProfile (+1 more)

### Community 50 - "inputs.dart"
Cohesion: 0.09
Nodes (17): autofillHints, autofocus, build, controller, errorText, hint, icon, inputFormatters (+9 more)

### Community 51 - "router.dart"
Cohesion: 0.06
Nodes (10): build, OasisApp, null, _public, redirectFor, refresh, rootNavigatorKey, routerProvider (+2 more)

### Community 52 - "catalog_sheets.dart"
Cohesion: 0.05
Nodes (40): activity, _added, art, _back, barrierColor, barrierDismissible, barrierLabel, buildPage (+32 more)

### Community 53 - "Widget"
Cohesion: 0.17
Nodes (8): build, child, PhotoHero, radius, _RoundedPhoto, _shuttle, tag, turns

### Community 54 - "spotlight_carousel.dart"
Cohesion: 0.07
Nodes (26): build, _Card, createState, _dayTints, dispose, entries, entry, height (+18 more)

### Community 55 - "AuthRepository"
Cohesion: 0.67
Nodes (3): SupabaseAuthRepository, AuthRepository, _StaticAuth

### Community 56 - "invite_screen.dart"
Cohesion: 0.15
Nodes (9): build, color, highlight, _Kpi, label, paint, radius, shouldRepaint (+1 more)

### Community 57 - "repositories.dart"
Cohesion: 0.09
Nodes (19): activities, comingSoon, createProfile, forgetDevice, markAllRead, menu, packages, placeOrder (+11 more)

### Community 58 - "catalog_widgets.dart"
Cohesion: 0.10
Nodes (19): activity, ActivityTile, art, build, FeatureCard, heroTag, item, ItemCard (+11 more)

### Community 59 - "profile_screen.dart"
Cohesion: 0.10
Nodes (19): _allHistory, art, createState, danger, have, icon, _InfoRow, label (+11 more)

### Community 60 - "List"
Cohesion: 0.25
Nodes (6): AdaptiveColumns, build, children, gap, maxColumns, minItemWidth

### Community 61 - "pressable.dart"
Cohesion: 0.18
Nodes (10): build, child, createState, _down, onTap, Pressable, _PressableState, scale (+2 more)

### Community 62 - "CatalogRepository"
Cohesion: 0.67
Nodes (3): SupabaseCatalogRepository, CatalogRepository, _StaticCatalog

### Community 63 - "String?"
Cohesion: 0.18
Nodes (9): bottomPadding, children, maxWidth, OasisPage, onBack, showBack, StepProgress, title (+1 more)

### Community 64 - "providers/cart.dart"
Cohesion: 0.20
Nodes (10): addActivity, addItem, build, CartController, changeQuantity, _key, _keyFor, placeOrder (+2 more)

### Community 65 - "WalletRepository"
Cohesion: 0.67
Nodes (3): SupabaseWalletRepository, WalletRepository, _StaticWallet

### Community 66 - "String?"
Cohesion: 0.22
Nodes (6): art, build, CatalogImage, fit, photo, preferArt

### Community 67 - "session.dart"
Cohesion: 0.12
Nodes (14): _auth, build, copyWith, createProfile, email, finishOnboarding, _linkPush, onboarded (+6 more)

### Community 68 - "VoidCallback"
Cohesion: 0.25
Nodes (6): build, onTap, PointsStrip, subtitle, title, trailing

### Community 69 - "build"
Cohesion: 0.16
Nodes (13): ordersProvider, unreadNotificationCountProvider, walletSummaryProvider, build, build, build, build, build (+5 more)

### Community 70 - "index.ts"
Cohesion: 0.18
Nodes (10): accessToken(), base64url(), buildMessage(), isGoneToken(), PushNote, ServiceAccount, signingKey(), db (+2 more)

### Community 72 - "order_placed_screen.dart"
Cohesion: 0.11
Nodes (16): _AlertOffer, _AlertOfferState, args, _burst, _busy, createState, dispose, initState (+8 more)

### Community 73 - "main.dart"
Cohesion: 0.22
Nodes (4): config, container, main, prefs

### Community 74 - "package:material_ui/material_ui.dart"
Cohesion: 0.12
Nodes (12): build, entry, LedgerRow, args, build, _busy, createState, _error (+4 more)

### Community 75 - "app_failure.dart"
Cohesion: 0.19
Nodes (15): main, AppFailure, AuthFailure, code, InsufficientBalanceFailure, message, NotAvailableYetFailure, shortByFils (+7 more)

### Community 76 - "typography.dart"
Cohesion: 0.05
Nodes (30): _DetailRoute, build, _build, child, createState, dark, _dx, _EdgeSwipeBack (+22 more)

### Community 77 - "cart_retry_test.dart"
Cohesion: 0.22
Nodes (7): _burger, fail, keys, main, placeOrder, watch, NetworkFailure

### Community 78 - "package:oasis_core/oasis_core.dart"
Cohesion: 0.20
Nodes (6): balanceFils, build, MemberTierCard, name, points, main

### Community 79 - "role_routing_test.dart"
Cohesion: 0.29
Nodes (3): _as, main, ServerFailure

### Community 80 - "onboarding_screen.dart"
Cohesion: 0.11
Nodes (19): art, body, build, child, createState, dispose, _index, OnboardingScreen (+11 more)

### Community 81 - "tier_card.dart"
Cohesion: 0.06
Nodes (30): build, card, _Chip, createState, diamond, _Face, finish, gold (+22 more)

### Community 82 - "my_qr_screen.dart"
Cohesion: 0.13
Nodes (12): body, createState, dispose, icon, _Info, initState, _rotation, _row (+4 more)

### Community 83 - "notification.dart"
Cohesion: 0.13
Nodes (13): body, copyWith, createdAt, id, kind, markRead, NotificationKind, offers (+5 more)

### Community 84 - "notifications_screen.dart"
Cohesion: 0.16
Nodes (11): notificationsProvider, _ago, build, createState, _icon, initState, note, _NotificationRow (+3 more)

### Community 85 - "package:go_router/go_router.dart"
Cohesion: 0.17
Nodes (7): cart, _CartBar, shell, build, _busy, createState, _error

### Community 86 - "loyalty.dart"
Cohesion: 0.17
Nodes (10): label, LoyaltyRules, LoyaltyTier, minPoints, next, pointsFor, pointsToNextReward, rewardStep (+2 more)

### Community 87 - "toast.dart"
Cohesion: 0.11
Nodes (15): build, _c, createState, dispose, entry, _hide, icon, initState (+7 more)

### Community 88 - "StatelessWidget"
Cohesion: 0.08
Nodes (19): build, GoldText, markSize, maxLines, OasisArabicName, OasisHeaderLogo, OasisLockup, OasisLogoMark (+11 more)

### Community 90 - "promo_carousel.dart"
Cohesion: 0.09
Nodes (23): active, _ArrowButton, build, child, createState, dispose, _Dot, _dwell (+15 more)

### Community 91 - "selectors.dart"
Cohesion: 0.12
Nodes (15): build, compact, index, label, labels, max, min, OasisChip (+7 more)

### Community 92 - "explore_filter.dart"
Cohesion: 0.25
Nodes (8): build, category, ExploreFilter, ExploreFilterController, ExploreTab, query, search, tab

### Community 93 - "notification_settings.dart"
Cohesion: 0.28
Nodes (6): build, change, NotificationSettingsController, notificationRepositoryProvider, _markRead, NotificationSettings

### Community 94 - "static const"
Cohesion: 0.28
Nodes (5): build, _key, sharedPreferencesProvider, ThemeModeController, toggle

### Community 95 - "pushServiceProvider"
Cohesion: 0.25
Nodes (8): authRepositoryProvider, SessionController, SessionState, signOut, pushServiceProvider, _ask, OrderPlacedScreen, _OrderPlacedScreenState

### Community 96 - "Al Marmoom Oasis brand guide (always apply)"
Cohesion: 0.13
Nodes (14): 10. Flutter tokens (starting point for `packages/oasis_ui`), 1. Personality, 2. Logo, 3. Colour, 4. Typography, 5. Shape and spacing, 6. Surfaces and liquid glass, 7. Motion (+6 more)

### Community 97 - "bottom_nav.dart"
Cohesion: 0.12
Nodes (13): badge, build, _DockButton, _height, icon, index, item, items (+5 more)

### Community 98 - "buttons.dart"
Cohesion: 0.12
Nodes (16): AddButton, badge, build, expand, icon, label, loading, OasisButton (+8 more)

### Community 99 - "states.dart"
Cohesion: 0.12
Nodes (13): action, actionLabel, build, EmptyState, ErrorView, icon, LoadingView, message (+5 more)

### Community 100 - "_DesertSceneState"
Cohesion: 0.67
Nodes (3): DesertScene, _DesertSceneState, _SceneClock

### Community 101 - "NotificationRepository"
Cohesion: 0.67
Nodes (3): SupabaseNotificationRepository, NotificationRepository, _StaticNotifications

### Community 110 - "surfaces.dart"
Cohesion: 0.12
Nodes (12): GlassStyle, borderColor, build, child, FrostedGlass, GlassCard, GoldTintCard, onTap (+4 more)

### Community 127 - "theme_mode_test.dart"
Cohesion: 0.20
Nodes (4): main, _settle, main, _settle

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
- **1200 isolated node(s):** `_public`, `null`, `rootNavigatorKey`, `refresh`, `redirectFor` (+1195 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 1460 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **6 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `NotificationRepository` connect `NotificationRepository` to `repositories.dart`, `supabase_backend.dart`, `providers.dart`, `static_backend.dart`?**
  _High betweenness centrality (0.007) - this node is a cross-community bridge._
- **What connects `_public`, `null`, `rootNavigatorKey` to the rest of the system?**
  _1200 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Paid Services and Tools` be split into smaller, more focused modules?**
  _Cohesion score 0.11904761904761904 - nodes in this community are weakly interconnected._
- **Why does `NotificationSettings` connect `notification_settings.dart` to `notification.dart`, `static_backend.dart`?**
  _High betweenness centrality (0.005) - this node is a cross-community bridge._
- **Should `Open Business Decisions` be split into smaller, more focused modules?**
  _Cohesion score 0.11578947368421053 - nodes in this community are weakly interconnected._
- **Should `tokens.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.022222222222222223 - nodes in this community are weakly interconnected._
- **Should `supabase_backend.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.031746031746031744 - nodes in this community are weakly interconnected._