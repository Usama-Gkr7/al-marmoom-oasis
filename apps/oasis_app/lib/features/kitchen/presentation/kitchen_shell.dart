import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import 'kitchen_board_screen.dart';

/// The kitchen's tabs: Board, History, Stock and Account. Same look as the guest and staff apps.
class KitchenShell extends ConsumerWidget {
  const KitchenShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fresh = kitchenBoard(ref.watch(kitchenOrdersProvider).value ?? const []).fresh.length;
    final items = [
      OasisNavItem(icon: Icons.restaurant_rounded, label: 'Board', badge: fresh),
      const OasisNavItem(icon: Icons.history_rounded, label: 'History'),
      const OasisNavItem(icon: Icons.inventory_2_outlined, label: 'Stock'),
      const OasisNavItem(icon: Icons.lock_outline_rounded, label: 'Account'),
    ];
    void onTap(int i) => shell.goBranch(i, initialLocation: i == shell.currentIndex);
    if (OasisLayout.isWide(context)) {
      return Scaffold(
        body: Row(
          children: [
            OasisSideNav(index: shell.currentIndex, onTap: onTap, items: items),
            Expanded(child: shell),
          ],
        ),
      );
    }
    return Scaffold(
      extendBody: true,
      body: shell,
      bottomNavigationBar: OasisBottomNav(index: shell.currentIndex, onTap: onTap, items: items),
    );
  }
}
