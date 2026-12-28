import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import 'member_tier_card.dart';

/// "Unlock next": the next membership card, how far away it is, and the three levels. Opens Rewards.
class JourneyCard extends StatelessWidget {
  const JourneyCard({super.key, required this.points, required this.tier, this.onTap});

  final int points;
  final LoyaltyTier tier;

  /// Opens Rewards & levels; null where the card is already on that screen.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final next = tier.next;
    final goal = next ?? tier;
    final left = next == null ? 0 : next.minPoints - points;
    return GlassCard(
      onTap: onTap,
      semanticLabel: next == null
          ? 'You reached ${tier.label}, the top level${onTap == null ? '' : '. Open Rewards'}'
          : '${Money.group(left)} points to unlock ${next.label}${onTap == null ? '' : '. Open Rewards'}',
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 14, 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        next == null ? 'TOP LEVEL' : 'UNLOCK NEXT',
                        style: OasisText.micro.copyWith(letterSpacing: 2, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(goal.label, style: OasisText.display.copyWith(fontSize: 26, height: 1.15)),
                      const SizedBox(height: 2),
                      Text(
                        next == null
                            ? 'Thank you for being one of our best guests'
                            : '${Money.group(left)} points to go',
                        style: OasisText.caption.copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 6, right: 4),
                  // A new level turns the preview over to the next card.
                  child: AnimatedSwitcher(
                    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : OasisMotion.pill,
                    transitionBuilder: (child, a) => ScaleTransition(
                      scale: Tween(begin: 0.8, end: 1.0).animate(CurvedAnimation(parent: a, curve: OasisMotion.spring)),
                      child: FadeTransition(opacity: a, child: child),
                    ),
                    child: OasisPassPreview(key: ValueKey(goal), finish: finishFor(goal), label: goal.label),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
            child: UnlockBar(
              value: LoyaltyRules.tierProgress(points),
              colors: OasisPass.metal(finishFor(goal)).take(3).toList(),
            ),
          ),
          if (next != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 2, 18, 0),
              child: Row(
                children: [
                  Text('${tier.label} · ${Money.group(tier.minPoints)}', style: OasisText.micro),
                  const Spacer(),
                  Text(Money.group(next.minPoints), style: OasisText.micro),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Container(
            color: OasisColors.ink.withValues(alpha: 0.03),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
            child: Row(
              children: [
                Expanded(
                  // Shrinks rather than overflows on a narrow phone or with large text.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final t in LoyaltyTier.values) ...[
                          if (t != LoyaltyTier.values.first)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              child: Text('—', style: OasisText.caption.copyWith(color: OasisColors.line)),
                            ),
                          if (points >= t.minPoints)
                            Icon(Icons.check_rounded, size: 15, color: OasisColors.ink)
                          else if (t == next)
                            Icon(Icons.diamond_outlined, size: 14, color: OasisPass.metal(finishFor(t))[2]),
                          const SizedBox(width: 4),
                          Text(
                            t.label,
                            style: OasisText.label.copyWith(
                              fontSize: 12,
                              fontWeight: t == next ? FontWeight.w700 : FontWeight.w500,
                              color: points >= t.minPoints || t == next ? OasisColors.ink : OasisColors.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right_rounded, size: 18, color: OasisColors.muted),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
