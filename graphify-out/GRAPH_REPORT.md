# Graph Report - al-marmoom-oasis  (2026-12-17)

## Corpus Check
- 93 files · ~48,361 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 15 file(s) not represented in the graph (top: (none) 7, .ttf 7, .lock 1)

## Summary
- 1742 nodes · 2594 edges · 102 communities (93 shown, 9 thin omitted)
- Extraction: 98% EXTRACTED · 2% INFERRED · 0% AMBIGUOUS · INFERRED: 62 edges (avg confidence: 0.92)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `f5658ed9`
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
- order_placed_screen.dart
- tokens.dart
- ConsumerState
- cartProvider
- providers.dart
- static_backend.dart
- sessionProvider
- glass.dart
- sign_in_screen.dart
- review_order_screen.dart
- verify_code_screen.dart
- build
- motion.dart
- String?
- orders_screen.dart
- List
- icons.dart
- package:oasis_core/oasis_core.dart
- package:material_ui/material_ui.dart
- desert_scene.dart
- catalog.dart
- CustomPainter
- AuthRepository
- OrderRepository
- WalletRepository
- celebration.dart
- StatelessWidget
- fly_to_cart.dart
- StatefulWidget
- wallet.dart
- State
- badges.dart
- order.dart
- my_qr_screen.dart
- oasis_ui/pubspec.yaml
- oasis_app/pubspec.yaml
- home_screen.dart
- side_nav.dart
- invite_screen.dart
- VoidCallback
- inputs.dart
- router.dart
- catalog_sheets.dart
- Widget
- user.dart
- providers/cart.dart
- explore_filter.dart
- repositories.dart
- catalog_widgets.dart
- profile_screen.dart
- List
- typography.dart
- CatalogRepository
- String?
- sign_up_details_screen.dart
- _PopOnChangeState
- static const
- session.dart
- explore_screen.dart
- sessionProvider
- top_up_screen.dart
- ../theme/tokens.dart
- SessionController
- package:oasis_ui/oasis_ui.dart
- Tilt
- app_failure.dart
- typography.dart
- onboarding_screen.dart
- wallet_card.dart
- domain/cart.dart
- toast.dart
- StatelessWidget
- promo_carousel.dart
- selectors.dart
- Al Marmoom Oasis brand guide (always apply)
- bottom_nav.dart
- buttons.dart
- states.dart
- surfaces.dart
- payment_screen.dart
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
1. `Al Marmoom Oasis App Project Brief` - 23 edges
2. `sessionProvider` - 21 edges
3. `walletSummaryProvider` - 18 edges
4. `Paid services and costs` - 16 edges
5. `build` - 15 edges
6. `Open decisions with starting points` - 15 edges
7. `cartProvider` - 14 edges
8. `AmbientLoop` - 13 edges
9. `Al Marmoom Oasis Staged Plan and Flows` - 12 edges
10. `Development standards` - 11 edges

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

## Communities (102 total, 9 thin omitted)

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
Cohesion: 0.14
Nodes (10): main, _settle, backend, container, main, _pumpSignedIn, pumpWidget, runAsync (+2 more)

### Community 10 - "order_placed_screen.dart"
Cohesion: 0.12
Nodes (15): args, _burst, _BurstPainter, createState, dispose, initState, order, OrderPlacedScreen (+7 more)

### Community 11 - "tokens.dart"
Cohesion: 0.03
Nodes (79): background, black, bronze, button, card, champagne, champagneLight, chip (+71 more)

### Community 12 - "ConsumerState"
Cohesion: 0.14
Nodes (18): _ActivitySheet, _ActivitySheetState, _ItemSheet, _ItemSheetState, SignUpDetailsScreen, _SignUpDetailsScreenState, VerifyCodeScreen, _VerifyCodeScreenState (+10 more)

### Community 13 - "cartProvider"
Cohesion: 0.19
Nodes (11): AppShell, build, cartProvider, activeOrderCountProvider, build, build, ItemGrid, WalletReadyScreen (+3 more)

### Community 14 - "providers.dart"
Cohesion: 0.13
Nodes (13): appConfigProvider, backend, catalogRepositoryProvider, comingSoonProvider, friendlyMessage, newIdempotencyKey, orderRepositoryProvider, staticBackendProvider (+5 more)

### Community 15 - "static_backend.dart"
Cohesion: 0.05
Nodes (36): _accounts, activities, auth, _b, catalog, comingSoon, createProfile, _credit (+28 more)

### Community 16 - "sessionProvider"
Cohesion: 0.16
Nodes (8): walletSummaryProvider, build, build, build, _place, build, build, _continue

### Community 17 - "glass.dart"
Cohesion: 0.04
Nodes (54): alignment, angle, banner, blur, body, border, borderRadius, borderWidth (+46 more)

### Community 18 - "sign_in_screen.dart"
Cohesion: 0.12
Nodes (14): build, _busy, createState, dispose, _email, _error, SignInScreen, _SignInScreenState (+6 more)

### Community 19 - "review_order_screen.dart"
Cohesion: 0.11
Nodes (19): big, _busy, color, createState, _error, icon, index, label (+11 more)

### Community 20 - "verify_code_screen.dart"
Cohesion: 0.14
Nodes (12): active, _busy, _code, createState, digit, _DigitBox, dispose, _error (+4 more)

### Community 21 - "build"
Cohesion: 0.30
Nodes (14): exploreFilterProvider, activitiesProvider, menuProvider, ordersProvider, promosProvider, soldOutProvider, build, ExploreScreen (+6 more)

### Community 22 - "motion.dart"
Cohesion: 0.04
Nodes (49): _a, borderRadius, build, _c, champagne, child, color, colors (+41 more)

### Community 23 - "String?"
Cohesion: 0.22
Nodes (6): art, build, CatalogImage, fit, photo, preferArt

### Community 24 - "orders_screen.dart"
Cohesion: 0.12
Nodes (16): complete, createState, done, _FoodOrderCard, label, now, order, OrdersScreen (+8 more)

### Community 25 - "List"
Cohesion: 0.20
Nodes (4): heroScope, items, maxColumns, soldOut

### Community 26 - "icons.dart"
Cohesion: 0.04
Nodes (49): apple, back, bag, bell, BrandIcon, _brandMap, build, cash (+41 more)

### Community 27 - "package:oasis_core/oasis_core.dart"
Cohesion: 0.10
Nodes (14): acts, c, camel, cart, createProfile, menu, placeOrder, seedDemo (+6 more)

### Community 28 - "package:material_ui/material_ui.dart"
Cohesion: 0.20
Nodes (5): build, OasisApp, routerProvider, container, main

### Community 29 - "desert_scene.dart"
Cohesion: 0.06
Nodes (35): _base, build, _camel, caravan, cast, clock, createState, DesertScene (+27 more)

### Community 30 - "catalog.dart"
Cohesion: 0.06
Nodes (30): action, ActivityKind, ActivityOption, art, category, ComingSoon, cta, description (+22 more)

### Community 31 - "CustomPainter"
Cohesion: 0.12
Nodes (15): _DashedRing, _QueueRing, _CelebrationPainter, _DesertPainter, GlassPainter, _GlowBorderPainter, _GlowLiftPainter, _GlowPainter (+7 more)

### Community 35 - "celebration.dart"
Cohesion: 0.06
Nodes (31): build, _c, child, coin, color, _colors, createState, delay (+23 more)

### Community 36 - "StatelessWidget"
Cohesion: 0.07
Nodes (34): build, ChampagneTile, child, children, createState, danger, FoilEdge, GlassGroup (+26 more)

### Community 37 - "fly_to_cart.dart"
Cohesion: 0.10
Nodes (18): box, build, _c, CartBadgeKey, createState, dispose, _Flyer, _FlyerState (+10 more)

### Community 38 - "StatefulWidget"
Cohesion: 0.11
Nodes (17): _SwipeToClose, Celebration, Bob, CoinSpin, EntryRise, GlowBorder, KenBurns, OasisBackdrop (+9 more)

### Community 39 - "wallet.dart"
Cohesion: 0.12
Nodes (15): amountFils, at, balanceFils, detail, empty, id, kind, label (+7 more)

### Community 40 - "State"
Cohesion: 0.32
Nodes (14): _SwipeToCloseState, _CelebrationState, AmbientLoop, _BobState, _CoinSpinState, _EntryRiseState, _GlowBorderState, _KenBurnsState (+6 more)

### Community 41 - "badges.dart"
Cohesion: 0.13
Nodes (13): build, GoldProgressBar, height, label, LiveBadge, onDark, points, PointsBadge (+5 more)

### Community 42 - "order.dart"
Cohesion: 0.08
Nodes (24): art, copyWith, description, id, isActive, itemId, label, lines (+16 more)

### Community 43 - "my_qr_screen.dart"
Cohesion: 0.13
Nodes (12): body, createState, dispose, icon, _Info, initState, _rotation, _row (+4 more)

### Community 44 - "oasis_ui/pubspec.yaml"
Cohesion: 0.08
Nodes (24): dependencies, flutter, flutter_svg, material_ui, description, dev_dependencies, flutter_lints, flutter_test (+16 more)

### Community 45 - "oasis_app/pubspec.yaml"
Cohesion: 0.08
Nodes (24): dependencies, flutter, flutter_riverpod, go_router, material_ui, oasis_core, oasis_ui, qr_flutter (+16 more)

### Community 46 - "home_screen.dart"
Cohesion: 0.15
Nodes (11): actions, balanceAed, _greeting, _group, _JourneyCard, onOpen, onTap, points (+3 more)

### Community 47 - "side_nav.dart"
Cohesion: 0.15
Nodes (9): build, _gap, index, _item, items, OasisSideNav, onTap, selected (+1 more)

### Community 48 - "invite_screen.dart"
Cohesion: 0.15
Nodes (9): color, _DashedBorder, highlight, _Kpi, label, paint, radius, shouldRepaint (+1 more)

### Community 49 - "VoidCallback"
Cohesion: 0.12
Nodes (14): build, onTap, PointsStrip, subtitle, title, trailing, build, child (+6 more)

### Community 50 - "inputs.dart"
Cohesion: 0.09
Nodes (17): autofillHints, autofocus, build, controller, errorText, hint, icon, inputFormatters (+9 more)

### Community 52 - "catalog_sheets.dart"
Cohesion: 0.05
Nodes (37): activity, art, _back, barrierColor, barrierDismissible, barrierLabel, buildPage, buildTransitions (+29 more)

### Community 53 - "Widget"
Cohesion: 0.20
Nodes (7): build, child, PhotoHero, radius, _RoundedPhoto, _shuttle, tag

### Community 54 - "user.dart"
Cohesion: 0.18
Nodes (9): email, firstName, fullName, id, initial, mobile, referralCode, UserProfile (+1 more)

### Community 55 - "providers/cart.dart"
Cohesion: 0.29
Nodes (5): addActivity, addItem, build, changeQuantity, placeOrder

### Community 56 - "explore_filter.dart"
Cohesion: 0.25
Nodes (8): build, category, ExploreFilter, ExploreFilterController, ExploreTab, query, search, tab

### Community 57 - "repositories.dart"
Cohesion: 0.12
Nodes (13): activities, comingSoon, createProfile, menu, packages, placeOrder, promos, sendCode (+5 more)

### Community 58 - "catalog_widgets.dart"
Cohesion: 0.09
Nodes (19): activity, ActivityTile, art, build, FeatureCard, heroTag, item, ItemCard (+11 more)

### Community 59 - "profile_screen.dart"
Cohesion: 0.09
Nodes (22): _allHistory, art, createState, danger, have, _HeroStat, icon, _InfoRow (+14 more)

### Community 60 - "List"
Cohesion: 0.25
Nodes (6): AdaptiveColumns, build, children, gap, maxColumns, minItemWidth

### Community 61 - "typography.dart"
Cohesion: 0.12
Nodes (16): arabic, arabicFamily, body, bodyStrong, caption, display, family, h1 (+8 more)

### Community 63 - "String?"
Cohesion: 0.17
Nodes (10): bottomPadding, build, children, maxWidth, OasisPage, onBack, showBack, StepProgress (+2 more)

### Community 64 - "sign_up_details_screen.dart"
Cohesion: 0.11
Nodes (15): build, _busy, _Check, createState, dispose, _error, label, _mobile (+7 more)

### Community 66 - "static const"
Cohesion: 0.15
Nodes (10): label, LoyaltyRules, LoyaltyTier, minPoints, next, pointsFor, pointsToNextReward, rewardStep (+2 more)

### Community 67 - "session.dart"
Cohesion: 0.13
Nodes (13): _auth, build, copyWith, createProfile, email, finishOnboarding, onboarded, profile (+5 more)

### Community 68 - "explore_screen.dart"
Cohesion: 0.17
Nodes (6): a, b, c, _categories, filter, _HeritageHeader

### Community 69 - "sessionProvider"
Cohesion: 0.25
Nodes (7): sessionProvider, _send, build, _verify, _finish, build, _confirmDelete

### Community 70 - "top_up_screen.dart"
Cohesion: 0.22
Nodes (7): _amountFils, createState, _custom, dispose, _method, PaymentArgs, PaymentMethod

### Community 71 - "../theme/tokens.dart"
Cohesion: 0.22
Nodes (6): build, createState, didUpdateWidget, _from, style, value

### Community 72 - "SessionController"
Cohesion: 0.33
Nodes (5): CartController, authRepositoryProvider, SessionController, SessionState, Cart

### Community 73 - "package:oasis_ui/oasis_ui.dart"
Cohesion: 0.33
Nodes (4): build, entry, LedgerRow, LedgerEntry

### Community 75 - "app_failure.dart"
Cohesion: 0.17
Nodes (14): AppFailure, AuthFailure, code, InsufficientBalanceFailure, message, NetworkFailure, ServerFailure, shortByFils (+6 more)

### Community 76 - "typography.dart"
Cohesion: 0.12
Nodes (12): _DetailRoute, build, child, createState, _dx, _EdgeSwipeBack, _EdgeSwipeBackState, light (+4 more)

### Community 80 - "onboarding_screen.dart"
Cohesion: 0.11
Nodes (19): art, body, build, child, createState, dispose, _index, OnboardingScreen (+11 more)

### Community 81 - "wallet_card.dart"
Cohesion: 0.12
Nodes (12): balanceAed, build, _group, paint, points, _PointsRing, pointsToNextReward, progress (+4 more)

### Community 82 - "domain/cart.dart"
Cohesion: 0.13
Nodes (10): add, changeQuantity, isEmpty, itemCount, lines, points, _replace, _same (+2 more)

### Community 87 - "toast.dart"
Cohesion: 0.11
Nodes (15): build, _c, createState, dispose, entry, _hide, icon, initState (+7 more)

### Community 88 - "StatelessWidget"
Cohesion: 0.12
Nodes (13): build, GoldText, markSize, maxLines, OasisArabicName, OasisHeaderLogo, OasisLockup, OasisLogoMark (+5 more)

### Community 90 - "promo_carousel.dart"
Cohesion: 0.09
Nodes (23): active, _ArrowButton, build, child, createState, dispose, _Dot, _dwell (+15 more)

### Community 91 - "selectors.dart"
Cohesion: 0.12
Nodes (15): build, compact, index, label, labels, max, min, OasisChip (+7 more)

### Community 96 - "Al Marmoom Oasis brand guide (always apply)"
Cohesion: 0.13
Nodes (14): 10. Flutter tokens (starting point for `packages/oasis_ui`), 1. Personality, 2. Logo, 3. Colour, 4. Typography, 5. Shape and spacing, 6. Surfaces and liquid glass, 7. Motion (+6 more)

### Community 97 - "bottom_nav.dart"
Cohesion: 0.12
Nodes (14): badge, build, _DockButton, _height, icon, index, item, items (+6 more)

### Community 98 - "buttons.dart"
Cohesion: 0.12
Nodes (16): AddButton, badge, build, expand, icon, label, loading, OasisButton (+8 more)

### Community 99 - "states.dart"
Cohesion: 0.12
Nodes (13): action, actionLabel, build, EmptyState, ErrorView, icon, LoadingView, message (+5 more)

### Community 110 - "surfaces.dart"
Cohesion: 0.13
Nodes (12): GlassStyle, borderColor, build, child, FrostedGlass, GlassCard, GoldTintCard, onTap (+4 more)

### Community 127 - "payment_screen.dart"
Cohesion: 0.20
Nodes (8): args, build, _busy, createState, _error, _key, _line, _pay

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
Cohesion: 0.25
Nodes (7): Architecture, Layers and data flow, Repository layout, Routes, Running, State (Riverpod), Static data (Part A)

### Community 213 - "app_config.dart"
Cohesion: 0.25
Nodes (7): AppConfig, AppEnvironment, environment, fromEnvironment, supabaseAnonKey, supabaseUrl, useStaticData

### Community 214 - "pubspec.yaml"
Cohesion: 0.25
Nodes (7): dev_dependencies, lints, environment, sdk, name, publish_to, workspace

### Community 243 - "oasis_app/analysis_options.yaml"
Cohesion: 0.33
Nodes (5): analyzer, exclude, formatter, page_width, include

### Community 268 - "money.dart"
Cohesion: 0.33
Nodes (5): aed, format, _group, Money, vatIncluded

### Community 269 - "oasis_ui/analysis_options.yaml"
Cohesion: 0.33
Nodes (5): analyzer, exclude, formatter, page_width, include

### Community 306 - "oasis_core/analysis_options.yaml"
Cohesion: 0.50
Nodes (3): formatter, page_width, include

## Knowledge Gaps
- **964 isolated node(s):** `OasisColors`, `OasisGradients`, `OasisRadius`, `OasisSpace`, `OasisLayout` (+959 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 1159 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **9 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `AppConfig` connect `app_config.dart` to `providers.dart`?**
  _High betweenness centrality (0.011) - this node is a cross-community bridge._
- **What connects `OasisColors`, `OasisGradients`, `OasisRadius` to the rest of the system?**
  _964 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Paid Services and Tools` be split into smaller, more focused modules?**
  _Cohesion score 0.11904761904761904 - nodes in this community are weakly interconnected._
- **Why does `_send` connect `sessionProvider` to `sign_in_screen.dart`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **Should `Open Business Decisions` be split into smaller, more focused modules?**
  _Cohesion score 0.11578947368421053 - nodes in this community are weakly interconnected._
- **Why does `sessionProvider` connect `sessionProvider` to `session.dart`, `ConsumerState`, `cartProvider`, `sessionProvider`, `onboarding_screen.dart`, `sign_in_screen.dart`, `build`?**
  _High betweenness centrality (0.002) - this node is a cross-community bridge._
- **Should `package:material_ui/material_ui.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.13970588235294118 - nodes in this community are weakly interconnected._