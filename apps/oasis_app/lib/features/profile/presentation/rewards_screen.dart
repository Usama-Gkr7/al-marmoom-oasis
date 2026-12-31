import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../../../core/widgets/journey_card.dart';
import '../../../core/widgets/member_tier_card.dart';
import '../../../core/widgets/page.dart';

/// The guest's membership: their card, how far they are from the next tier, and the three
/// tiers. What each tier unlocks is added once the business sets the perks.
class RewardsScreen extends ConsumerWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletSummaryProvider);
    final points = wallet.points;
    final tier = LoyaltyRules.tierFor(points);
    return OasisPage(
      title: 'Rewards & levels',
      showBack: true,
      bottomPadding: 40,
      children: [
        JourneyCard(points: points, tier: tier),
        const SizedBox(height: 8),
        Text('Every order earns points from your wallet.', style: OasisText.caption),
        const SectionHeader(title: 'Levels'),
        for (final t in LoyaltyTier.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _TierRow(tier: t, points: points, current: t == tier),
          ),
      ],
    );
  }
}

/// One tier as a slim black card in its own metal colour, with where the guest stands.
class _TierRow extends StatelessWidget {
  const _TierRow({required this.tier, required this.points, required this.current});
  final LoyaltyTier tier;
  final int points;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final color = TierCard.nameColor(finishFor(tier));
    final reached = points >= tier.minPoints;
    final status = current
        ? 'Your tier'
        : reached
        ? 'Reached'
        : '${Money.group(tier.minPoints - points)} points to go';
    return Semantics(
      label: '${tier.label} tier, from ${tier.minPoints} points. $status',
      child: ExcludeSemantics(
        child: Container(
          constraints: const BoxConstraints(minHeight: 84),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            gradient: OasisGradients.black,
            borderRadius: BorderRadius.circular(OasisRadius.card),
            border: Border.all(color: current ? color : color.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tier.label.toUpperCase(),
                      style: OasisText.heading.copyWith(fontSize: 22, letterSpacing: 4, color: color),
                    ),
                    Text(
                      tier.minPoints == 0 ? 'From your first order' : 'From ${Money.group(tier.minPoints)} points',
                      style: OasisText.caption.copyWith(fontSize: 12, color: OasisColors.onInkMuted),
                    ),
                  ],
                ),
              ),
              Text(status, style: OasisText.label.copyWith(color: current ? color : OasisColors.onInkMuted)),
            ],
          ),
        ),
      ),
    );
  }
}
