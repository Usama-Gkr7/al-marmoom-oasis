import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// The app's signature progress mark: the oasis horizon, a hairline that rises over two soft
/// dunes, lit in metal up to [value] (0 to 1) with a small sun at the head. Used wherever
/// something advances: tier progress, order status, the QR timer.
class HorizonLine extends StatelessWidget {
  const HorizonLine({super.key, required this.value, this.colors, this.track, this.height = 12, this.animate = true});

  final double value;

  /// The lit part, light to deep; defaults to the theme's accent (graphite by day, ivory at night).
  final List<Color>? colors;

  /// The unlit horizon; defaults to the theme's hairline.
  final Color? track;
  final double height;

  /// Fill from empty when first shown. Turn off when the caller drives [value] itself.
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final end = value.clamp(0.0, 1.0);
    final still = MediaQuery.disableAnimationsOf(context);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: still || !animate ? end : 0, end: end),
        duration: animate ? OasisMotion.countUp * 1.4 : Duration.zero,
        curve: OasisMotion.ease,
        builder: (context, v, _) => CustomPaint(
          painter: _HorizonPainter(
            v,
            colors ?? [OasisColors.accent.withValues(alpha: 0.55), OasisColors.accent],
            track ?? OasisColors.line,
          ),
        ),
      ),
    );
  }
}

class _HorizonPainter extends CustomPainter {
  const _HorizonPainter(this.value, this.colors, this.track);
  final double value;
  final List<Color> colors;
  final Color track;

  /// Height of the horizon at [x] (0 to 1 of the width): flat sand with two low dunes.
  static double _y(double x, double h) {
    final base = h * 0.72;
    final dune1 = math.exp(-math.pow((x - 0.30) / 0.13, 2)) * h * 0.38;
    final dune2 = math.exp(-math.pow((x - 0.72) / 0.17, 2)) * h * 0.28;
    return base - dune1 - dune2;
  }

  Path _path(Size s, double upTo) {
    final p = Path()..moveTo(0, _y(0, s.height));
    const steps = 64;
    for (var i = 1; i <= steps; i++) {
      final x = i / steps * upTo;
      p.lineTo(x * s.width, _y(x, s.height));
    }
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(_path(size, 1), line..color = track);
    if (value <= 0) return;
    final lit = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawPath(
      _path(size, value),
      line
        ..strokeWidth = 2
        ..shader = LinearGradient(colors: colors).createShader(lit),
    );
    final head = Offset(value * size.width, _y(value, size.height));
    canvas.drawCircle(head, 4.5, Paint()..color = colors.first.withValues(alpha: 0.25));
    canvas.drawCircle(head, 2.5, Paint()..color = colors.first);
  }

  @override
  bool shouldRepaint(_HorizonPainter old) => old.value != value || old.track != track || old.colors != colors;
}
