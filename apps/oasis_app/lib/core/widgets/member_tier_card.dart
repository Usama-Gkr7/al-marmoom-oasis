import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

/// The guest's metal membership card: Gold, Platinum or Diamond by points.
class MemberTierCard extends StatelessWidget {
  const MemberTierCard({super.key, required this.name, required this.points, required this.balanceFils});

  final String name;
  final int points;
  final int balanceFils;

  @override
  Widget build(BuildContext context) {
    final tier = LoyaltyRules.tierFor(points);
    final next = tier.next;
    return TierCard(
      metal: switch (tier) {
        LoyaltyTier.gold => TierMetal.gold,
        LoyaltyTier.platinum => TierMetal.platinum,
        LoyaltyTier.diamond => TierMetal.diamond,
      },
      tierLabel: tier.label,
      name: name,
      points: points,
      walletAed: balanceFils ~/ 100,
      progress: LoyaltyRules.tierProgress(points),
      nextLabel: next == null ? 'Top tier' : '${Money.group(next.minPoints - points)} to ${next.label}',
    );
  }
}
