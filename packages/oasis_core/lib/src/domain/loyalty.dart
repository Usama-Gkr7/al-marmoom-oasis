/// Loyalty tier. Thresholds are samples until the business decides (docs/decisions.md).
enum LoyaltyTier {
  gold('Gold', 0),
  platinum('Platinum', 1000),
  diamond('Diamond', 3000);

  const LoyaltyTier(this.label, this.minPoints);
  final String label;
  final int minPoints;

  LoyaltyTier? get next => index + 1 < values.length ? values[index + 1] : null;
}

/// Points rules shown in the app. The server stays the source of truth.
abstract final class LoyaltyRules {
  /// Sample: 1 point per AED paid from the wallet.
  static int pointsFor(int fils) => fils ~/ 100;

  /// Sample: a reward every 500 points.
  static const rewardStep = 500;

  static LoyaltyTier tierFor(int points) => LoyaltyTier.values.lastWhere((t) => points >= t.minPoints);

  static int pointsToNextReward(int points) => rewardStep - points % rewardStep;

  /// Progress from 0 to 1 inside the current tier.
  static double tierProgress(int points) {
    final tier = tierFor(points);
    final next = tier.next;
    if (next == null) return 1;
    return (points - tier.minPoints) / (next.minPoints - tier.minPoints);
  }
}
