import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/staff.dart';

/// The staff app's tabs: Home, Orders, Cash, Shift and Account. Same look as the guest app.
class StaffShell extends ConsumerWidget {
  const StaffShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ready = handOverBoard(ref.watch(staffOrdersProvider).value ?? const []).ready.length;
    final items = [
      const OasisNavItem(icon: Icons.home_outlined, label: 'Home'),
      OasisNavItem(icon: Icons.receipt_long_outlined, label: 'Orders', badge: ready),
      const OasisNavItem(icon: Icons.payments_outlined, label: 'Cash'),
      const OasisNavItem(icon: Icons.schedule_rounded, label: 'Shift'),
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
