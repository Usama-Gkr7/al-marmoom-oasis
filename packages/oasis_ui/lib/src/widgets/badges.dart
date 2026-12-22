import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'motion.dart';

/// `+79 pts` pill in soft gold.
class PointsBadge extends StatelessWidget {
  const PointsBadge({super.key, required this.points, this.prefix = '+'});

  final int points;
  final String prefix;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        gradient: OasisGradients.goldTint,
        borderRadius: BorderRadius.circular(OasisRadius.pill),
        border: Border.all(color: OasisColors.gold.withValues(alpha: 0.25)),
      ),
      child: Text(
        '$prefix$points points',
        style: OasisText.micro.copyWith(fontSize: 12, color: OasisColors.goldTextOnTint),
      ),
    );
  }
}

/// Small pill with a pulsing dot, for live data.
class LiveBadge extends StatelessWidget {
  const LiveBadge({super.key, this.label = 'Live', this.onDark = false});

  final String label;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final fg = onDark ? OasisColors.onInk : OasisColors.ink;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PulseDot(
          color: onDark ? Colors.white : OasisColors.ink,
          ring: onDark ? const Color(0xB3FFFFFF) : const Color(0xB3111111),
        ),
        const SizedBox(width: 6),
        Text(label, style: OasisText.micro.copyWith(color: fg)),
      ],
    );
  }
}

enum StatusTone { neutral, success, warning, danger, dark }

/// Coloured status pill, for example "Waiting" or "Sold out".
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, this.tone = StatusTone.neutral});

  final String label;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      StatusTone.neutral => (OasisColors.surfaceAlt, OasisColors.ink),
      StatusTone.success => (OasisColors.successTint, OasisColors.success),
      StatusTone.warning => (OasisColors.warningTint, OasisColors.goldTextOnTint),
      StatusTone.danger => (OasisColors.dangerTint, const Color(0xFFA8432A)),
      StatusTone.dark => (OasisColors.black, OasisColors.onInk),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(OasisRadius.pill)),
      child: Text(label, style: OasisText.micro.copyWith(color: fg)),
    );
  }
}

/// Rounded progress bar with the gold gradient.
class GoldProgressBar extends StatelessWidget {
  const GoldProgressBar({super.key, required this.value, this.height = 8});

  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      value: '${(value * 100).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(OasisRadius.pill),
        child: Container(
          height: height,
          color: OasisColors.ink.withValues(alpha: 0.08),
          alignment: Alignment.centerLeft,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.clamp(0, 1)),
            duration: OasisMotion.countUp,
            curve: OasisMotion.ease,
            builder: (context, v, _) => FractionallySizedBox(
              widthFactor: v,
              heightFactor: 1,
              child: const DecoratedBox(decoration: BoxDecoration(gradient: OasisGradients.gold)),
            ),
          ),
        ),
      ),
    );
  }
}
