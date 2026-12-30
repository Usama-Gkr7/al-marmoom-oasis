import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:oasis_core/oasis_core.dart';

import '../core/providers/session.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/auth/presentation/sign_up_details_screen.dart';
import '../features/auth/presentation/verify_code_screen.dart';
import '../features/auth/presentation/wallet_ready_screen.dart';
import '../features/admin/presentation/admin_edit_screens.dart';
import '../features/admin/presentation/admin_menu_screen.dart';
import '../features/admin/presentation/admin_money_screen.dart';
import '../features/admin/presentation/admin_overview_screen.dart';
import '../features/admin/presentation/admin_settings_screen.dart';
import '../features/admin/presentation/admin_shell.dart';
import '../features/admin/presentation/admin_user_screen.dart';
import '../features/admin/presentation/admin_users_screen.dart';
import '../features/cart/presentation/order_placed_screen.dart';
import '../features/cart/presentation/review_order_screen.dart';
import '../features/explore/presentation/explore_screen.dart';
import '../features/explore/presentation/search_screen.dart';
import '../features/orbit/presentation/orbit_explore_screen.dart';
import '../features/orbit/presentation/orbit_orders_screen.dart';
import '../features/orbit/presentation/orbit_parts.dart';
import '../features/orbit/presentation/orbit_profile_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/onboarding/presentation/splash_screen.dart';
import '../features/orders/presentation/order_detail_screen.dart';
import '../features/orders/presentation/orders_screen.dart';
import '../features/profile/presentation/rewards_screen.dart';
import '../features/profile/presentation/invite_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/profile/presentation/settings_screen.dart';
import '../features/profile/presentation/wallet_history_screen.dart';
import '../features/wallet/presentation/my_qr_screen.dart';
import '../features/wallet/presentation/payment_screen.dart';
import '../features/wallet/presentation/top_up_screen.dart';
import 'shell.dart';
import '../core/providers/staff.dart';
import '../core/widgets/notification_banners.dart';
import '../features/kitchen/presentation/kitchen_board_screen.dart';
import '../features/kitchen/presentation/kitchen_history_screen.dart';
import '../features/kitchen/presentation/kitchen_shell.dart';
import '../features/kitchen/presentation/kitchen_stock_screen.dart';
import '../features/staff/presentation/cash_screen.dart';
import '../features/staff/presentation/cash_top_up_screen.dart';
import '../features/staff/presentation/end_shift_screen.dart';
import '../features/staff/presentation/manual_order_screen.dart';
import '../features/staff/presentation/rides_screen.dart';
import '../features/staff/presentation/scan_guest_screen.dart';
import '../features/staff/presentation/staff_account_screen.dart';
import '../features/staff/presentation/staff_history_screen.dart';
import '../features/staff/presentation/staff_home_screen.dart';
import '../features/staff/presentation/staff_orders_screen.dart';
import '../features/staff/presentation/staff_shell.dart';

const _public = {'/splash', '/onboarding', '/sign-in', '/verify', '/details'};

/// Where a request for [path] must go instead, or null to allow it. One sign-up for everyone; the
/// role an admin sets decides the app: guests the guest app, staff the staff app, the kitchen the
/// kitchen board, admins the admin panel.
String? redirectFor(UserProfile? profile, String path) {
  if (profile == null) return _public.contains(path) ? null : '/sign-in';
  bool under(String root) => path == root || path.startsWith('$root/');
  switch (profile.userType) {
    case UserType.staff:
      return under('/staff') || path == '/splash' ? null : '/staff';
    case UserType.kitchen:
      return under('/kitchen') || path == '/splash' ? null : '/kitchen';
    case UserType.admin:
      return under('/admin') || path == '/splash' ? null : '/admin';
    case UserType.guest:
      if (under('/staff') ||
          under('/kitchen') ||
          under('/admin') ||
          const {'/sign-in', '/verify', '/details', '/home'}.contains(path)) {
        // Explore is the guest's first screen; '/home' is kept for old links and notifications.
        return '/explore';
      }
      return null;
  }
}

/// App routes. Signed-out guests can only reach the sign-in flow.
/// Lets services outside the widget tree (push banners) show messages on top of any screen.
final rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final orbit = ref.watch(orbitDesignProvider);
  final refresh = ValueNotifier(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: const String.fromEnvironment('START_ROUTE', defaultValue: '/splash'),
    refreshListenable: refresh,
    redirect: (context, state) => redirectFor(ref.read(sessionProvider).profile, state.matchedLocation),
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/sign-in', builder: (_, _) => const SignInScreen()),
      GoRoute(path: '/verify', builder: (_, _) => const VerifyCodeScreen()),
      GoRoute(path: '/details', builder: (_, _) => const SignUpDetailsScreen()),
      GoRoute(path: '/notifications', builder: (_, _) => const NotificationsScreen()),
      GoRoute(path: '/ready', builder: (_, _) => const WalletReadyScreen()),
      GoRoute(path: '/review', builder: (_, _) => const ReviewOrderScreen()),
      GoRoute(
        path: '/order-placed',
        redirect: (_, state) => state.extra is OrderPlacedArgs ? null : '/orders',
        builder: (_, state) => OrderPlacedScreen(args: state.extra! as OrderPlacedArgs),
      ),
      GoRoute(path: '/top-up', builder: (_, _) => const TopUpScreen()),
      GoRoute(
        path: '/pay',
        redirect: (_, state) => state.extra is PaymentArgs ? null : '/top-up',
        builder: (_, state) => PaymentScreen(args: state.extra! as PaymentArgs),
      ),
      GoRoute(path: '/my-qr', builder: (_, _) => const MyQrScreen()),
      GoRoute(
        path: '/order/:id',
        builder: (_, state) => OrderDetailScreen(orderId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/rewards', builder: (_, _) => const RewardsScreen()),
      GoRoute(path: '/invite', builder: (_, _) => const InviteScreen()),
      // Search fades in while its bar flies up from Explore.
      GoRoute(
        path: '/search',
        pageBuilder: (_, state) => CustomTransitionPage(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 280),
          reverseTransitionDuration: const Duration(milliseconds: 220),
          child: const SearchScreen(),
          transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
        ),
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/wallet-history', builder: (_, _) => const WalletHistoryScreen()),
      // Staff app: the same sign-up; the router sends staff here once an admin gives them the role.
      GoRoute(path: '/staff/scan', builder: (_, _) => const ScanGuestScreen()),
      GoRoute(
        path: '/staff/top-up',
        redirect: (_, state) => state.extra is GuestMatch ? null : '/staff/cash',
        builder: (_, state) => CashTopUpScreen(guest: state.extra! as GuestMatch),
      ),
      GoRoute(
        path: '/staff/order',
        builder: (_, state) =>
            ManualOrderScreen(scanned: state.extra is ScannedGuest ? state.extra! as ScannedGuest : null),
      ),
      GoRoute(path: '/staff/rides', builder: (_, _) => const RidesScreen()),
      GoRoute(
        path: '/staff/history',
        builder: (_, state) => StaffHistoryScreen(ordersFirst: state.uri.queryParameters['tab'] == 'orders'),
      ),
      // Admin panel: shown when the role is admin.
      GoRoute(
        path: '/admin/users/:id',
        builder: (_, state) => AdminUserScreen(userId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/admin/menu/dish/:id',
        builder: (_, state) => AdminDishScreen(dishId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/admin/menu/activity/:id',
        builder: (_, state) => AdminActivityScreen(activityId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/admin/menu/offer/:id',
        builder: (_, state) => AdminOfferScreen(offerId: state.pathParameters['id']!),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AdminShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/admin', builder: (_, _) => const AdminOverviewScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/admin/users', builder: (_, _) => const AdminUsersScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/admin/menu', builder: (_, _) => const AdminMenuScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/admin/money', builder: (_, _) => const AdminMoneyScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/admin/settings', builder: (_, _) => const AdminSettingsScreen())],
          ),
        ],
      ),
      // Kitchen board: shown when an admin sets the role to kitchen.
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => KitchenShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/kitchen', builder: (_, _) => const KitchenBoardScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/kitchen/history', builder: (_, _) => const KitchenHistoryScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/kitchen/stock', builder: (_, _) => const KitchenStockScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/kitchen/account', builder: (_, _) => const StaffAccountScreen(withShift: false))],
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => StaffShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/staff', builder: (_, _) => const StaffHomeScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/staff/orders', builder: (_, _) => const StaffOrdersScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/staff/cash', builder: (_, _) => const CashScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/staff/shift', builder: (_, _) => const EndShiftScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/staff/account', builder: (_, _) => const StaffAccountScreen())],
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => NotificationBanners(child: AppShell(shell: shell)),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/explore',
                builder: (_, _) => orbit ? const OrbitExploreScreen() : const ExploreScreen(),
                // Orbit's list button: the Heritage grid, for scanning the whole menu.
                routes: [GoRoute(path: 'list', builder: (_, _) => const ExploreScreen())],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/orders', builder: (_, _) => orbit ? const OrbitOrdersScreen() : const OrdersScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/profile', builder: (_, _) => orbit ? const OrbitProfileScreen() : const ProfileScreen()),
            ],
          ),
        ],
      ),
    ],
  );
});
