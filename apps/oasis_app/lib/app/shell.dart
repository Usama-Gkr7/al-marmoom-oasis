import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../core/providers/cart.dart';
import '../core/providers/providers.dart';
import '../core/widgets/fly_to_cart.dart';

/// Three-tab shell: Explore (first), Orders, Profile, with the cart bar floating above the nav.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final active = ref.watch(activeOrderCountProvider);
    final live = ref.watch(liveOrderProgressProvider);
    // The cart follows the guest wherever they can add dishes: Explore and Profile's best sellers.
    final showCart = !cart.isEmpty && shell.currentIndex != 1;
    final items = [
      const OasisNavItem(icon: Icons.explore_outlined, label: 'Explore'),
      OasisNavItem(
        icon: Icons.receipt_long_outlined,
        label: 'Orders',
        badge: active,
        progress: live?.value,
        ready: live?.ready ?? false,
      ),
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
                  Positioned.fill(
                    child: _TabFade(index: shell.currentIndex, child: shell),
                  ),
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
      body: _TabFade(index: shell.currentIndex, child: shell),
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

/// A soft fade and 8 px rise each time the tab changes. Only the opacity and position animate,
/// and the tabs keep their state (the child is never rebuilt).
class _TabFade extends StatefulWidget {
  const _TabFade({required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  State<_TabFade> createState() => _TabFadeState();
}

class _TabFadeState extends State<_TabFade> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 260), value: 1);
  late final _a = CurvedAnimation(parent: _c, curve: OasisMotion.ease);

  @override
  void didUpdateWidget(_TabFade old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index && !MediaQuery.disableAnimationsOf(context)) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _a,
    child: AnimatedBuilder(
      animation: _a,
      child: widget.child,
      builder: (_, child) => Transform.translate(offset: Offset(0, 8 * (1 - _a.value)), child: child),
    ),
  );
}

class _CartBar extends StatelessWidget {
  const _CartBar({super.key, required this.cart});
  final Cart cart;

  @override
  Widget build(BuildContext context) {
    // A slim bar; the whole bar opens the order, so the small button is not the only target.
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
      child: PopOnChange(
        trigger: cart.itemCount,
        scale: 1.02,
        duration: const Duration(milliseconds: 500),
        child: Pressable(
          onTap: () => context.push('/review'),
          semanticLabel: 'Review order, ${cart.itemCount} items, ${Money.format(cart.totalFils)}',
          scale: 0.98,
          child: GlassBox(
            style: GlassStyle.smoke,
            radius: OasisRadius.card + 2,
            height: OasisSize.tap,
            padding: const EdgeInsets.fromLTRB(12, 5, 5, 5),
            child: Row(
              children: [
                PopOnChange(
                  trigger: cart.itemCount,
                  scale: 1.15,
                  duration: const Duration(milliseconds: 400),
                  child: Container(
                    key: CartBadgeKey.instance,
                    constraints: const BoxConstraints(minWidth: 20),
                    height: 20,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    alignment: Alignment.center,
                    // White on the black cart bar in both themes.
                    decoration: BoxDecoration(color: OasisColors.onInk, borderRadius: BorderRadius.circular(10)),
                    child: Text(
                      '${cart.itemCount}',
                      style: OasisText.micro.copyWith(color: OasisColors.black, fontSize: 11),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    Money.format(cart.totalFils),
                    style: OasisText.number.copyWith(
                      color: OasisColors.onInk,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                GlassBox(
                  style: GlassStyle.gold,
                  radius: OasisRadius.button - 2,
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  child: Text('Review order', style: OasisText.label.copyWith(color: OasisColors.onCta, fontSize: 13)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
