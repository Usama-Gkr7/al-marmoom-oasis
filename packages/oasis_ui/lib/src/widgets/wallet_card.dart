import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'badges.dart';
import 'glass.dart';
import 'motion.dart';
import 'numbers.dart';
import 'premium.dart';

/// Black wallet card with live balance, points ring and next-reward hint.
class WalletCard extends StatelessWidget {
  const WalletCard({
    super.key,
    required this.balanceAed,
    required this.points,
    required this.rewardProgress,
    required this.pointsToNextReward,
    this.formatAed,
  });

  /// Whole AED (display only; money logic uses fils elsewhere).
  final int balanceAed;
  final int points;
  final double rewardProgress;
  final int pointsToNextReward;
  final String Function(int)? formatAed;

  static String _group(int n) => n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      style: GlassStyle.wallet,
      radius: OasisRadius.hero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(OasisRadius.hero),
        child: Sheen(
          period: const Duration(seconds: 5),
          opacity: 0.2,
          child: Stack(
            children: [
              Positioned(
                right: -60,
                top: -60,
                width: 200,
                height: 200,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [const Color(0x8CFFAA6E), const Color(0x8CFFAA6E).withValues(alpha: 0)],
                      stops: const [0, 0.65],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Oasis wallet',
                          style: OasisText.label.copyWith(color: const Color(0xC7FFFFFF), fontSize: 12),
                        ),
                        const Spacer(),
                        const LiveBadge(onDark: true),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          'AED',
                          style: OasisText.number.copyWith(
                            color: const Color(0xFFF5D59C),
                            fontSize: 16,
                            letterSpacing: -0.84,
                          ),
                        ),
                        const SizedBox(width: 6),
                        CountUpText(
                          value: balanceAed,
                          format: _group,
                          semanticsFormat: (v) => 'Wallet balance AED ${_group(v)}',
                          style: OasisText.number.copyWith(
                            color: OasisColors.onInk,
                            fontSize: 42,
                            height: 1.15,
                            letterSpacing: -0.84,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _PointsRing(progress: rewardProgress),
                        const SizedBox(width: 10),
                        CountUpText(
                          value: points,
                          format: (v) => '${_group(v)} pts',
                          style: OasisText.number.copyWith(color: OasisColors.onInk, fontSize: 16),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '$pointsToNextReward pts to next reward',
                            textAlign: TextAlign.right,
                            style: OasisText.caption.copyWith(color: const Color(0xC7FFFFFF), fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned.fill(child: FoilEdge(radius: OasisRadius.hero)),
            ],
          ),
        ),
      ),
    );
  }
}

class _PointsRing extends StatelessWidget {
  const _PointsRing({required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress),
      duration: OasisMotion.countUp,
      curve: OasisMotion.ease,
      builder: (context, v, _) => CustomPaint(size: const Size(36, 36), painter: _RingPainter(v)),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.v);
  final double v;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    final bg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = OasisColors.onInk.withValues(alpha: 0.15);
    final fg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..shader = OasisGradients.gold.createShader(r);
    canvas.drawArc(r.deflate(3), 0, math.pi * 2, false, bg);
    canvas.drawArc(r.deflate(3), -math.pi / 2, math.pi * 2 * v, false, fg);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.v != v;
}
