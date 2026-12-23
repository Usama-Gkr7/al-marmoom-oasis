import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../../../core/providers/session.dart';
import '../../../core/widgets/page.dart';

/// Shown after sign-in to kitchen and admin accounts, whose screens are on the web.
class RoleScreen extends ConsumerStatefulWidget {
  const RoleScreen({super.key});

  @override
  ConsumerState<RoleScreen> createState() => _RoleScreenState();
}

class _RoleScreenState extends ConsumerState<RoleScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _signOut() async {
    final yes = await showOasisConfirm(
      context,
      title: 'Sign out?',
      message: 'You are signed in as ${ref.read(sessionProvider).profile?.email ?? ''}.',
      confirmLabel: 'Sign out',
    );
    if (!yes || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(sessionProvider.notifier).signOut();
      if (mounted) context.go('/sign-in');
    } catch (e) {
      if (mounted) setState(() => _error = friendlyMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(sessionProvider).profile;
    final (title, message, icon) = switch (profile?.userType) {
      UserType.kitchen => (
        'Use the kitchen board',
        'Your account is set up for the kitchen. Please sign in on the kitchen board on the web.',
        Icons.soup_kitchen_outlined,
      ),
      _ => (
        'Use the admin panel',
        'Your account is set up as admin. Please sign in on the admin panel on the web.',
        Icons.admin_panel_settings_outlined,
      ),
    };
    return OasisPage(
      bottomPadding: 32,
      children: [
        const SizedBox(height: 40),
        Center(
          child: Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: OasisGradients.gold,
              boxShadow: OasisShadows.hero,
            ),
            child: BrandIcon(icon, size: 44, color: OasisColors.onGold),
          ),
        ),
        const SizedBox(height: 22),
        Semantics(
          header: true,
          child: Text(title, textAlign: TextAlign.center, style: OasisText.h1),
        ),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center, style: OasisText.caption.copyWith(fontSize: 14)),
        if (profile != null) ...[
          const SizedBox(height: 6),
          Text(profile.email, textAlign: TextAlign.center, style: OasisText.caption),
        ],
        if (_error != null) ...[
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(
              _error!,
              textAlign: TextAlign.center,
              style: OasisText.caption.copyWith(color: OasisColors.danger),
            ),
          ),
        ],
        const SizedBox(height: 28),
        OasisButton(label: 'Sign out', loading: _busy, onPressed: _signOut),
      ],
    );
  }
}
