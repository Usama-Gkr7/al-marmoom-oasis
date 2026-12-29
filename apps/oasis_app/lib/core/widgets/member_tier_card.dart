import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

/// The guest's membership, shown as the Oasis pass: Gold, Platinum or Diamond by points.
class MemberTierCard extends StatelessWidget {
  const MemberTierCard({super.key, required this.name, required this.points, required this.balanceFils, this.tear = 0});

  final String name;
  final int points;
  final int balanceFils;

  /// See [OasisPass.tear]: 1 on My QR, where the stub has been torn off to pay.
  final double tear;

  /// The card glides between Home and the My QR pass under this tag.
  static const heroTag = 'member-card';

  @override
  Widget build(BuildContext context) {
    final tier = LoyaltyRules.tierFor(points);
    final next = tier.next;
    return OasisPass(
      finish: finishFor(tier),
      tierLabel: tier.label,
      name: name,
      points: points,
      walletAed: balanceFils ~/ 100,
      progress: LoyaltyRules.tierProgress(points),
      nextLabel: next == null ? 'Top level' : '${Money.group(next.minPoints - points)} to ${next.label}',
      tear: tear,
    );
  }
}

/// The metal trim that shows [tier].
TierFinish finishFor(LoyaltyTier tier) => switch (tier) {
  LoyaltyTier.gold => TierFinish.gold,
  LoyaltyTier.platinum => TierFinish.platinum,
  LoyaltyTier.diamond => TierFinish.diamond,
};

/// The card in flight between Home and the My QR pass. Carries the destination card on a
/// transparent Material, so its text keeps its style mid-air.
Widget memberCardFlight(
  BuildContext context,
  Animation<double> animation,
  HeroFlightDirection direction,
  BuildContext from,
  BuildContext to,
) => Material(type: MaterialType.transparency, child: (direction == HeroFlightDirection.push ? to : from).widget);
