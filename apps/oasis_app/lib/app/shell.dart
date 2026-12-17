import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../core/providers/cart.dart';
import '../core/providers/providers.dart';
import '../core/widgets/fly_to_cart.dart';

/// Four-tab shell: Home, Explore, Orders, Profile, with the cart bar floating above the nav.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final active = ref.watch(activeOrderCountProvider);
    final showCart = !cart.isEmpty && shell.currentIndex < 2;
    final items = [
      const OasisNavItem(icon: Icons.home_outlined, label: 'Home'),
      const OasisNavItem(icon: Icons.explore_outlined, label: 'Explore'),
      OasisNavItem(icon: Icons.receipt_long_outlined, label: 'Orders', badge: active),
      const OasisNavItem(icon: Icons.person_outline_rounded, label: 'Profile'),
    ];
    void onTap(int i) => shell.goBranch(i, initialLocation: i == shell.currentIndex);
    final cartBar = AnimatedSwitcher(
      duration: OasisMotion.sheet,
      switchInCurve: OasisMotion.ease,
      transitionBuilder: (child, a) => SlideTransition(
        position: Tween(begin: const Offset(0, 0.6), end: Offset.zero).animate(a),
        child: FadeTransition(opacity: a, child: child),
      ),
      child: showCart ? _CartBar(key: const ValueKey('cart'), cart: cart) : const SizedBox.shrink(),
    );

    // Tablets and desktop: side menu on the left, cart bar floating bottom-right (prototype web mode).
    if (OasisLayout.isWide(context)) {
      return Scaffold(
        body: Row(
          children: [
            OasisSideNav(index: shell.currentIndex, onTap: onTap, items: items),
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(child: shell),
                  Positioned(
                    right: 8,
                    bottom: MediaQuery.paddingOf(context).bottom + 14,
                    width: OasisLayout.floating + 32,
                    child: cartBar,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      extendBody: true,
      body: shell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          cartBar,
          OasisBottomNav(index: shell.currentIndex, onTap: onTap, items: items),
        ],
      ),
    );
  }
}

class _CartBar extends StatelessWidget {
  const _CartBar({super.key, required this.cart});
  final Cart cart;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: PopOnChange(
        trigger: cart.itemCount,
        scale: 1.04,
        duration: const Duration(milliseconds: 500),
        child: GlassBox(
          style: GlassStyle.smoke,
          radius: 22,
          padding: const EdgeInsets.fromLTRB(18, 10, 10, 10),
          child: Row(
            children: [
              PopOnChange(
                trigger: cart.itemCount,
                scale: 1.4,
                duration: const Duration(milliseconds: 400),
                child: Container(
                  key: CartBadgeKey.instance,
                  constraints: const BoxConstraints(minWidth: 24),
                  height: 24,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: OasisColors.coral, borderRadius: BorderRadius.circular(12)),
                  child: Text(
                    '${cart.itemCount}',
                    style: OasisText.micro.copyWith(color: OasisColors.onInk, fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  Money.format(cart.totalFils),
                  style: OasisText.number.copyWith(color: OasisColors.onInk, fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              Pressable(
                onTap: () => context.push('/review'),
                semanticLabel: 'Review order',
                scale: 0.95,
                child: GlassBox(
                  style: GlassStyle.gold,
                  radius: 16,
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  alignment: Alignment.center,
                  child: Text('Review order', style: OasisText.bodyStrong.copyWith(color: const Color(0xFF2A1D0C))),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
