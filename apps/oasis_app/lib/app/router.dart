import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/providers/session.dart';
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
import '../features/orders/presentation/orders_screen.dart';
import '../features/profile/presentation/invite_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/wallet/presentation/my_qr_screen.dart';
import '../features/wallet/presentation/payment_screen.dart';
import '../features/wallet/presentation/top_up_screen.dart';
import 'shell.dart';

const _public = {'/splash', '/onboarding', '/sign-in', '/verify', '/details'};

/// App routes. Signed-out guests can only reach the sign-in flow.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: const String.fromEnvironment('START_ROUTE', defaultValue: '/splash'),
    refreshListenable: refresh,
    redirect: (context, state) {
      final signedIn = ref.read(sessionProvider).signedIn;
      final path = state.matchedLocation;
      if (!signedIn && !_public.contains(path)) return '/sign-in';
      if (signedIn && (path == '/sign-in' || path == '/verify' || path == '/details')) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/sign-in', builder: (_, _) => const SignInScreen()),
      GoRoute(path: '/verify', builder: (_, _) => const VerifyCodeScreen()),
      GoRoute(path: '/details', builder: (_, _) => const SignUpDetailsScreen()),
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
