import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../../../core/providers/session.dart';
import '../../../core/providers/theme_mode.dart';
import '../../../core/widgets/catalog_image.dart';
import '../../../core/widgets/device_tilt.dart';
import '../../../core/widgets/journey_card.dart';
import '../../../core/widgets/member_tier_card.dart';
import '../../../core/widgets/page.dart';

/// Profile, the guest's own space: membership card and wallet, the next level, rewards, and one
/// short list for everything else. One main action: Top up (My QR next to it).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const _rewards = [
    ('Free Karak Chai', 300, 'karak'),
    ('Luqaimat on us', 600, 'luqaimat'),
    ('10-min pony ride', 1200, 'pony'),
    ('Horse ride upgrade', 2000, 'horse'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(sessionProvider).profile;
    final wallet = ref.watch(walletSummaryProvider);
    final tier = LoyaltyRules.tierFor(wallet.points);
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
        const SizedBox(height: 14),
        JourneyCard(points: wallet.points, tier: tier, onTap: () => context.push('/rewards')),
        const SectionHeader(title: 'Rewards'),
        SizedBox(
          height: 180,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: _rewards.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final (name, pts, art) = _rewards[i];
              return _RewardCard(name: name, points: pts, art: art, have: wallet.points);
            },
          ),
        ),
        const SizedBox(height: 8),
        Text('Reward names and point values are samples until the points rules are set.', style: OasisText.caption),
        const SizedBox(height: 16),
        GlassGroup(
          children: [
            _LinkRow(icon: Icons.history_rounded, title: 'Wallet history', route: '/wallet-history'),
            _LinkRow(icon: Icons.card_giftcard_rounded, title: 'Share the oasis', route: '/invite'),
            _LinkRow(icon: Icons.settings_outlined, title: 'Settings', route: '/settings'),
          ],
        ),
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

/// A reward as a photo card: name and progress sit on a dark fade at the bottom.
class _RewardCard extends StatelessWidget {
  const _RewardCard({required this.name, required this.points, required this.art, required this.have});
  final String name;
  final int points;
  final String art;
  final int have;

  @override
  Widget build(BuildContext context) {
    final ready = have >= points;
    return SizedBox(
      width: 148,
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(OasisRadius.card), boxShadow: OasisShadows.hero),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(OasisRadius.card),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // The photo of the same name when there is one, otherwise the illustration.
              CatalogImage(art: art, photo: art),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00111111), Color(0x14111111), Color(0xE6111111)],
                    stops: [0, 0.35, 0.78],
                  ),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ready ? 'Ready to redeem' : '${points - have} points to go',
                      style: OasisText.micro.copyWith(color: OasisColors.onInk),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: OasisText.title.copyWith(fontSize: 14, color: OasisColors.onInk),
                    ),
                    const SizedBox(height: 8),
                    HorizonLine(
                      value: have / points,
                      colors: const [Color(0x99FFFFFF), Colors.white],
                      track: const Color(0x40FFFFFF),
                      height: 10,
                    ),
                  ],
                ),
              ),
              const FoilEdge(radius: OasisRadius.card),
            ],
          ),
        ),
      ),
    );
  }
}
