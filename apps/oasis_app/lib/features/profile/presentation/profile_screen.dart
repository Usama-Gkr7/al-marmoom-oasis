import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../../../core/providers/session.dart';
import '../../../core/providers/theme_mode.dart';
import '../../../core/widgets/device_tilt.dart';
import '../../../core/widgets/member_tier_card.dart';
import '../../../core/widgets/page.dart';
import '../../../core/widgets/popular_dishes.dart';

/// Profile, the guest's own space: the Oasis pass, Top up and My QR, and one short list for
/// everything else (rewards, wallet history, sharing, settings), then the best sellers.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(sessionProvider).profile;
    final wallet = ref.watch(walletSummaryProvider);
    final moment = DayMoment.at(DateTime.now().hour);

    return OasisPage(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(moment.greeting, style: OasisText.caption),
                  Semantics(header: true, child: Text(profile?.firstName ?? 'Guest', style: OasisText.headingLarge)),
                ],
              ),
            ),
            const _ThemeButton(),
            const SizedBox(width: 8),
            OasisIconButton(
              icon: Icons.notifications_none_rounded,
              semanticLabel: 'Notifications',
              badge: ref.watch(unreadNotificationCountProvider) > 0,
              onPressed: () => context.push('/notifications'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Tilt(
          maxDegrees: 6,
          motion: deviceTilt,
          glare: BorderRadius.circular(OasisPass.radius),
          child: Pressable(
            onTap: () => context.push('/my-qr'),
            semanticLabel: 'Membership card. Opens My QR to pay at the counter',
            scale: 0.98,
            child: Hero(
              tag: MemberTierCard.heroTag,
              flightShuttleBuilder: memberCardFlight,
              child: MemberTierCard(
                name: profile?.fullName ?? 'Guest',
                points: wallet.points,
                balanceFils: wallet.balanceFils,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OasisButton(label: 'Top up', icon: Icons.add_rounded, onPressed: () => context.push('/top-up')),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OasisButton(
                label: 'My QR',
                icon: Icons.qr_code_2_rounded,
                style: OasisButtonStyle.ghost,
                onPressed: () => context.push('/my-qr'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        GlassGroup(
          children: [
            _LinkRow(icon: Icons.workspace_premium_outlined, title: 'Rewards & levels', route: '/rewards'),
            _LinkRow(icon: Icons.history_rounded, title: 'Wallet history', route: '/wallet-history'),
            _LinkRow(icon: Icons.card_giftcard_rounded, title: 'Share the oasis', route: '/invite'),
            _LinkRow(icon: Icons.settings_outlined, title: 'Settings', route: '/settings'),
          ],
        ),
        const SectionHeader(title: 'Popular dishes'),
        const PopularDishes(),
        const SectionHeader(title: 'Popular rides'),
        const PopularRides(),
      ],
    );
  }
}

/// Sun in dark mode, moon in light: one tap switches the whole app, and the choice is kept.
class _ThemeButton extends ConsumerWidget {
  const _ThemeButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return OasisIconButton(
      icon: dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
      semanticLabel: dark ? 'Switch to light theme' : 'Switch to dark theme',
      onPressed: () => ref.read(themeModeProvider.notifier).toggle(Theme.of(context).brightness),
    );
  }
}

/// One row of the list at the end of Profile: icon, name, chevron.
class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.icon, required this.title, required this.route});
  final IconData icon;
  final String title;
  final String route;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: () => context.push(route),
    semanticLabel: title,
    scale: 0.99,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          BrandIcon(icon, size: OasisSize.icon),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: OasisText.title.copyWith(fontSize: 14))),
          BrandIcon(Icons.chevron_right_rounded, size: OasisSize.icon, color: OasisColors.muted),
        ],
      ),
    ),
  );
}
