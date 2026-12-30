import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../../../core/providers/session.dart';
import '../../../core/providers/theme_mode.dart';
import 'orbit_parts.dart';

/// Profile, Orbit design: the guest's initial inside a ring whose gold arc is the way to the next
/// reward; the wallet with Top up and My QR; then the short list of everything else.
class OrbitProfileScreen extends ConsumerWidget {
  const OrbitProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(sessionProvider).profile;
    final wallet = ref.watch(walletSummaryProvider);
    final points = wallet.points;
    final toNext = LoyaltyRules.pointsToNextReward(points);
    final tier = LoyaltyRules.tierFor(points);
    final name = profile?.fullName ?? 'Guest';
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();
    final top = MediaQuery.paddingOf(context).top;
    final bottom = math.max(120.0, MediaQuery.paddingOf(context).bottom + 24);
    final mode = ref.watch(themeModeProvider);
    final (themeIcon, themeLabel) = switch (mode) {
      ThemeMode.light => (Icons.dark_mode_outlined, 'Switch to dark theme'),
      ThemeMode.dark => (Icons.brightness_4_outlined, 'Switch to oasis time'),
      ThemeMode.system => (Icons.light_mode_outlined, 'Switch to light theme'),
    };

    return Scaffold(
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: EdgeInsets.fromLTRB(OasisSpace.screen, top + 14, OasisSpace.screen, bottom),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(header: true, child: Text('Profile', style: OasisText.h1)),
                  ),
                  OasisIconButton(
                    icon: themeIcon,
                    semanticLabel: themeLabel,
                    onPressed: () => ref.read(themeModeProvider.notifier).cycle(),
                  ),
                  const SizedBox(width: 8),
                  OasisIconButton(
                    icon: Icons.notifications_none_rounded,
                    semanticLabel: 'Notifications',
                    badge: ref.watch(unreadNotificationCountProvider) > 0,
                    onPressed: () => context.push('/notifications'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Semantics(
                label: '$points points. $toNext points to your next reward',
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const OrbitGlow(size: 270),
                    OrbitRing(
                      size: 212,
                      value: 1 - toNext / LoyaltyRules.rewardStep,
                      dashedTrack: true,
                      child: Container(
                        width: 140,
                        height: 140,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: OasisColors.surface,
                          border: Border.all(color: OasisColors.line),
                        ),
                        child: ExcludeSemantics(
                          child: Text(initials.isEmpty ? 'G' : initials, style: OasisText.h1.copyWith(fontSize: 44)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(name, textAlign: TextAlign.center, style: OasisText.h1.copyWith(fontSize: 30)),
              const SizedBox(height: 4),
              OrbitEyebrow('${tier.label} member · ${Money.group(points)} points', color: OasisOrbit.eyebrow),
              const SizedBox(height: 4),
              Text(
                '$toNext points to your next reward',
                textAlign: TextAlign.center,
                style: OasisText.caption.copyWith(color: OasisColors.inkSoft),
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: OasisColors.surface,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: OasisColors.line),
                ),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Wallet balance', style: OasisText.caption),
                              Text(Money.format(wallet.balanceFils), style: OasisText.h1.copyWith(fontSize: 34)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OasisButton(
                            label: 'Top up',
                            icon: Icons.add_rounded,
                            onPressed: () => context.push('/top-up'),
                          ),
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
                  ],
                ),
              ),
              const SizedBox(height: 12),
              for (final (title, route) in const [
                ('Rewards & levels', '/rewards'),
                ('Wallet history', '/wallet-history'),
                ('Share the oasis', '/invite'),
                ('Settings', '/settings'),
              ])
                Pressable(
                  onTap: () => context.push(route),
                  semanticLabel: title,
                  scale: 0.99,
                  child: Container(
                    height: 54,
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: OasisColors.line)),
                    ),
                    child: Row(
                      children: [
                        Expanded(child: Text(title, style: OasisText.title.copyWith(fontSize: 15))),
                        BrandIcon(Icons.chevron_right_rounded, size: OasisSize.icon, color: OasisColors.muted),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
