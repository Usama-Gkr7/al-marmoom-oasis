import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/session.dart';
import '../../../core/widgets/member_tier_card.dart';
import '../../../core/widgets/page.dart';

/// "Marhaba" screen after sign-up, inviting the first top-up.
class WalletReadyScreen extends ConsumerWidget {
  const WalletReadyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final first = session.profile?.firstName ?? 'guest';
    return OasisPage(
      bottomPadding: 32,
      children: [
        const StepProgress(value: 1),
        const SizedBox(height: 20),
        ClipRRect(
          borderRadius: BorderRadius.circular(OasisRadius.hero),
          child: SizedBox(
            height: 220,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const DesertScene(),
                Celebration(
                  delay: const Duration(milliseconds: 900),
                  child: Align(
                    alignment: const Alignment(0, -0.35),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.4, end: 1),
                      duration: const Duration(milliseconds: 700),
                      curve: OasisMotion.spring,
                      builder: (context, s, child) => Transform.scale(scale: s, child: child),
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: OasisGradients.gold,
                          boxShadow: OasisShadows.hero,
                        ),
                        child: const BrandIcon(Icons.check_rounded, size: 52, color: OasisColors.onGold),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        Text('Marhaba, $first', textAlign: TextAlign.center, style: OasisText.h1),
        const SizedBox(height: 8),
        Text(
          'Your oasis wallet is ready. Add money to start ordering food and booking rides.',
          textAlign: TextAlign.center,
          style: OasisText.caption.copyWith(fontSize: 14),
        ),
        const SizedBox(height: 24),
        MemberTierCard(name: session.profile?.fullName ?? 'Guest', points: 0, balanceFils: 0),
        if (session.referralCode != null) ...[
          const SizedBox(height: 14),
          GoldTintCard(
            child: Row(
              children: [
                BrandIcon(Icons.card_giftcard_rounded, color: OasisColors.goldTextOnTint),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Code ${session.referralCode} added. Top up AED 100 or more to get your AED 20 bonus.',
                    style: OasisText.caption.copyWith(color: OasisColors.goldTextOnTint),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 22),
        OasisButton(label: 'Add money', icon: Icons.add_rounded, onPressed: () => context.push('/top-up')),
        const SizedBox(height: 10),
        OasisButton(label: 'Explore first', style: OasisButtonStyle.ghost, onPressed: () => context.go('/explore')),
      ],
    );
  }
}
