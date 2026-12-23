import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/session.dart';

/// Friendly text for any error a staff screen can meet.
String failureMessage(Object error) => error is AppFailure ? error.message : 'Something went wrong. Please try again.';

/// Shows a failed action as a toast, so the screen keeps what the staff member typed.
void showFailure(BuildContext context, Object error) =>
    showOasisToast(context, title: 'Not done', message: failureMessage(error), icon: Icons.error_outline_rounded);

/// Page title for staff screens: a small line above, the title, and who is signed in.
class StaffHeader extends ConsumerWidget {
  const StaffHeader({super.key, required this.eyebrow, required this.title});
  final String eyebrow;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(sessionProvider.select((s) => s.profile?.firstName ?? ''));
    final role = switch (ref.watch(sessionProvider.select((s) => s.profile?.userType))) {
      UserType.kitchen => 'Kitchen',
      UserType.admin => 'Admin',
      _ => 'Staff',
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: OasisSpace.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(eyebrow, style: OasisText.caption),
                Semantics(header: true, child: Text(title, style: OasisText.heading)),
              ],
            ),
          ),
          StatusPill(label: '$role · $name', tone: StatusTone.dark),
        ],
      ),
    );
  }
}

/// A number with its label, for the shift overview.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, this.highlight = false});
  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) => GlassCard(
    padding: const EdgeInsets.all(OasisSpace.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: OasisText.caption),
        const SizedBox(height: 4),
        Text(value, style: OasisText.number.copyWith(fontSize: 24, color: highlight ? OasisColors.gold : null)),
      ],
    ),
  );
}

/// A big square action button; the dark one is the main job.
class ActionTile extends StatelessWidget {
  const ActionTile({super.key, required this.icon, required this.label, required this.onTap, this.dark = false});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final fg = dark ? OasisColors.goldLight : OasisColors.ink;
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        constraints: const BoxConstraints(minHeight: 88),
        padding: const EdgeInsets.all(OasisSpace.md),
        decoration: BoxDecoration(
          color: dark ? OasisColors.black : OasisColors.surface,
          borderRadius: BorderRadius.circular(OasisRadius.card),
          border: Border.all(color: dark ? OasisColors.gold : OasisColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BrandIcon(icon, color: dark ? OasisColors.goldLight : OasisColors.gold, size: 22),
            const SizedBox(height: OasisSpace.md),
            Text(label, style: OasisText.title.copyWith(fontSize: 15, color: fg)),
          ],
        ),
      ),
    );
  }
}

/// A guest found by a scan or a search: name, masked mobile and, from a scan, the wallet.
class GuestCard extends StatelessWidget {
  const GuestCard({super.key, required this.guest, this.onTap});
  final GuestMatch guest;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GlassCard(
    onTap: onTap,
    semanticLabel: onTap == null ? null : 'Choose ${guest.fullName}',
    borderColor: onTap == null ? OasisColors.gold : null,
    padding: const EdgeInsets.all(OasisSpace.md),
    child: Row(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: OasisColors.black,
          child: Text(guest.initial, style: OasisText.title.copyWith(color: OasisColors.goldLight)),
        ),
        const SizedBox(width: OasisSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(guest.fullName, style: OasisText.title.copyWith(fontSize: 16)),
              if (guest.email != null)
                Text(guest.email!, maxLines: 1, overflow: TextOverflow.ellipsis, style: OasisText.caption),
              if (guest.mobile != null) Text(guest.mobile!, style: OasisText.caption),
            ],
          ),
        ),
        if (guest.balanceFils != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Wallet', style: OasisText.caption),
              Text(Money.format(guest.balanceFils!), style: OasisText.title.copyWith(fontSize: 16)),
            ],
          )
        else if (onTap != null)
          BrandIcon(Icons.chevron_right_rounded, color: OasisColors.muted),
      ],
    ),
  );
}

/// Signs out after a confirm, on the shared tablets of staff, the kitchen and admins.
class SignOutButton extends ConsumerWidget {
  const SignOutButton({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) => OasisButton(
    label: 'Sign out',
    icon: Icons.logout_rounded,
    style: OasisButtonStyle.ghost,
    onPressed: () async {
      final yes = await showOasisConfirm(context, title: 'Sign out?', message: message, confirmLabel: 'Sign out');
      if (!yes) return;
      try {
        await ref.read(sessionProvider.notifier).signOut();
        if (context.mounted) context.go('/sign-in');
      } on AppFailure catch (e) {
        if (context.mounted) showFailure(context, e);
      }
    },
  );
}
