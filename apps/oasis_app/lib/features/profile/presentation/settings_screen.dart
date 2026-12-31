import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/art_style.dart';
import '../../../core/push/push_service.dart';
import '../../../core/providers/notification_settings.dart';
import '../../../core/providers/session.dart';
import '../../../core/widgets/page.dart';

/// Settings, opened from Profile: alerts, theme, app info and the account.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  Future<void> _enableDevice() async {
    final problem = await ref.read(pushServiceProvider).enable();
    if (!mounted) return;
    showOasisToast(
      context,
      title: problem == null ? 'Alerts are on for this device' : 'Alerts are off',
      message: problem,
      icon: problem == null ? Icons.notifications_active_outlined : Icons.notifications_off_outlined,
    );
  }

  Future<void> _setAlerts(NotificationSettings next) async {
    try {
      await ref.read(notificationSettingsProvider.notifier).change(next);
    } on AppFailure catch (e) {
      if (mounted) showOasisToast(context, title: 'Not saved', message: e.message, icon: Icons.error_outline_rounded);
    }
  }

  Future<void> _confirmLogOut() async {
    final email = ref.read(sessionProvider).profile?.email ?? '';
    final yes = await showOasisConfirm(
      context,
      title: 'Log out?',
      message: 'You are signed in as $email. Your wallet and points stay safe; sign in again with a code.',
      confirmLabel: 'Log out',
    );
    if (yes && mounted) await _signOut();
  }

  Future<void> _confirmDelete() async {
    final yes = await showOasisConfirm(
      context,
      title: 'Delete your account?',
      message: 'Your profile and history will be removed. Any wallet balance must be used or refunded first.',
      confirmLabel: 'Delete account',
      cancelLabel: 'Keep account',
      icon: Icons.delete_outline_rounded,
      destructive: true,
    );
    if (yes && mounted) await _signOut();
  }

  Future<void> _signOut() async {
    try {
      await ref.read(sessionProvider.notifier).signOut();
      if (mounted) context.go('/sign-in');
    } on AppFailure catch (e) {
      if (!mounted) return;
      showOasisToast(context, title: 'Not signed out', message: e.message, icon: Icons.error_outline_rounded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(sessionProvider).profile;
    final alerts = ref.watch(notificationSettingsProvider).value ?? const NotificationSettings();

    return OasisPage(
      title: 'Settings',
      showBack: true,
      children: [
        const SectionHeader(title: 'Notifications'),
        GlassGroup(
          children: [
            _Toggle(
              icon: Icons.receipt_long_rounded,
              title: 'Order ready',
              subtitle: 'When the kitchen marks your food Ready',
              value: alerts.orders,
              onChanged: (v) => _setAlerts(alerts.copyWith(orders: v)),
            ),
            _Toggle(
              icon: Icons.explore_outlined,
              title: 'Ride alerts',
              subtitle: 'When your ride or henna ticket is ready',
              value: alerts.rides,
              onChanged: (v) => _setAlerts(alerts.copyWith(rides: v)),
            ),
            _Toggle(
              icon: Icons.card_giftcard_rounded,
              title: 'Offers & points',
              subtitle: 'Rewards news, now and then',
              value: alerts.offers,
              onChanged: (v) => _setAlerts(alerts.copyWith(offers: v)),
            ),
            if (ref.read(pushServiceProvider).available)
              _InfoRow(
                icon: Icons.notifications_active_outlined,
                title: 'Alerts on this device',
                subtitle: 'Tap to turn on push notifications here',
                onTap: _enableDevice,
              ),
          ],
        ),
        // shortcut: a temporary switch while the owner compares picture styles; remove once one is chosen.
        const SectionHeader(title: 'Picture style'),
        ClipRRect(
          borderRadius: BorderRadius.circular(OasisRadius.card),
          child: const SizedBox(height: 96, child: OasisArt()),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: OasisSpace.sm,
          children: [
            for (final style in OasisArtStyle.values)
              OasisChip(
                label: style.label,
                selected: ref.watch(artStyleProvider) == style,
                onTap: () => ref.read(artStyleProvider.notifier).set(style),
              ),
          ],
        ),
        Text('Shown on empty screens and the invite card', style: OasisText.caption.copyWith(fontSize: 12)),
        const SectionHeader(title: 'App'),
        GlassGroup(
          children: [
            const _InfoRow(
              icon: Icons.language_rounded,
              title: 'Language',
              subtitle: 'English · Arabic comes in Stage 2',
            ),
            const _InfoRow(icon: Icons.place_outlined, title: 'Al Marmoom Oasis', subtitle: 'Al Qudra, Dubai'),
            const _InfoRow(
              icon: Icons.help_outline_rounded,
              title: 'Help & wallet rules',
              subtitle: 'Top-ups, refunds, points',
            ),
          ],
        ),
        const SizedBox(height: 12),
        GlassGroup(
          children: [
            _InfoRow(icon: Icons.alternate_email_rounded, title: 'Signed in with', subtitle: profile?.email ?? ''),
            _InfoRow(icon: Icons.logout_rounded, title: 'Log out', onTap: _confirmLogOut),
            _InfoRow(
              icon: Icons.delete_outline_rounded,
              title: 'Delete account',
              subtitle: 'Removes your profile and history',
              danger: true,
              onTap: _confirmDelete,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Center(child: Text('Version 0.1.0 · Stage 1', style: OasisText.caption)),
      ],
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Pressable(
      onTap: () => onChanged(!value),
      scale: 0.99,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
        child: Row(
          children: [
            PorcelainTile(icon: icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: OasisText.title.copyWith(fontSize: 14)),
                  Text(subtitle, style: OasisText.caption.copyWith(fontSize: 12)),
                ],
              ),
            ),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.title, this.subtitle, this.onTap, this.danger = false});
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? OasisColors.danger : OasisColors.ink;
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          PorcelainTile(icon: icon, danger: danger),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: OasisText.title.copyWith(fontSize: 14, color: color)),
                if (subtitle != null) Text(subtitle!, style: OasisText.caption.copyWith(fontSize: 12)),
              ],
            ),
          ),
          if (onTap != null) BrandIcon(Icons.chevron_right_rounded, color: OasisColors.muted),
        ],
      ),
    );
    // The row's own text names it; a row that does nothing is read as one item.
    return onTap == null ? MergeSemantics(child: row) : Pressable(onTap: onTap, scale: 0.99, child: row);
  }
}
