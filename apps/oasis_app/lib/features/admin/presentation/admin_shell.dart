import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

/// The admin panel's sections: Overview, Users, Menu (dishes, rides and offers), Money and
/// Settings. A side rail on wide screens, the dock on phones (five tabs, as on the other apps).
class AdminShell extends ConsumerWidget {
  const AdminShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  static const items = [
    OasisNavItem(icon: Icons.dashboard_outlined, label: 'Overview'),
    OasisNavItem(icon: Icons.people_alt_outlined, label: 'Users'),
    OasisNavItem(icon: Icons.restaurant_menu_rounded, label: 'Menu'),
    OasisNavItem(icon: Icons.account_balance_wallet_outlined, label: 'Money'),
    OasisNavItem(icon: Icons.tune_rounded, label: 'Settings'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
