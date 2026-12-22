import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:oasis_core/oasis_core.dart';

import '../core/providers/session.dart';
import '../features/auth/presentation/role_screen.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/auth/presentation/sign_up_details_screen.dart';
import '../features/auth/presentation/verify_code_screen.dart';
import '../features/auth/presentation/wallet_ready_screen.dart';
import '../features/cart/presentation/order_placed_screen.dart';
import '../features/cart/presentation/review_order_screen.dart';
import '../features/explore/presentation/explore_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/onboarding/presentation/splash_screen.dart';
import '../features/orders/presentation/order_detail_screen.dart';
import '../features/orders/presentation/orders_screen.dart';
import '../features/profile/presentation/rewards_screen.dart';
import '../features/profile/presentation/invite_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/wallet/presentation/my_qr_screen.dart';
import '../features/wallet/presentation/payment_screen.dart';
import '../features/wallet/presentation/top_up_screen.dart';
import 'shell.dart';

const _public = {'/splash', '/onboarding', '/sign-in', '/verify', '/details'};

/// Where a request for [path] must go instead, or null to allow it. Guests use the guest app;
/// staff, kitchen and admin accounts see the role screen until their own screens exist.
String? redirectFor(UserProfile? profile, String path) {
  if (profile == null) return _public.contains(path) ? null : '/sign-in';
  if (profile.userType != UserType.guest) return path == '/role' ? null : '/role';
  if (path == '/role' || path == '/sign-in' || path == '/verify' || path == '/details') return '/home';
  return null;
}

/// App routes. Signed-out guests can only reach the sign-in flow.
/// Lets services outside the widget tree (push banners) show messages on top of any screen.
final rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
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
      GoRoute(path: '/role', builder: (_, _) => const RoleScreen()),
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
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/home', builder: (_, _) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/explore', builder: (_, _) => const ExploreScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/orders', builder: (_, _) => const OrdersScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen())],
          ),
        ],
      ),
    ],
  );
});
