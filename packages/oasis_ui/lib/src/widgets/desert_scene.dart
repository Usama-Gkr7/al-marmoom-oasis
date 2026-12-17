import 'dart:math' as math;
import 'dart:ui' as ui show Gradient;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// What to show in a [DesertScene].
class DesertSceneCast {
  const DesertSceneCast({
    this.sun = true,
    this.palms = true,
    this.caravan = true,
    this.falcon = true,
    this.sparkles = true,
  });

  final bool sun;
  final bool palms;
  final bool caravan;
  final bool falcon;
  final bool sparkles;

  /// Splash: the full scene.
  static const full = DesertSceneCast();

  /// Empty states: a single camel wandering, quiet sky.
  static const quiet = DesertSceneCast(falcon: false, sparkles: false);

  /// Success screens: the falcon flies past over the dunes.
  static const flight = DesertSceneCast(caravan: false);
}

/// A living Al Marmoom desert drawn in code: a sun with slowly turning rays, three layers of
/// dunes drifting at different speeds, swaying palms, a camel caravan walking across and a
/// falcon gliding overhead. Sharp at any size, no image files, and it holds still with
/// "reduce motion" or while the user scrolls.
class DesertScene extends StatefulWidget {
  const DesertScene({
    super.key,
    this.cast = DesertSceneCast.full,
    this.rise = true,
    this.sky = true,
    this.semanticLabel,
  });

  final DesertSceneCast cast;

  /// Sun rises and dunes slide up when the scene first appears.
  final bool rise;

  /// Paint the warm sky gradient; turn off to let the app background show through.
  final bool sky;

  final String? semanticLabel;

  @override
  State<DesertScene> createState() => _DesertSceneState();
}

class _DesertSceneState extends State<DesertScene> with TickerProviderStateMixin, _SceneClock {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void initState() {
    super.initState();
    if (widget.rise) {
      _intro.forward();
    } else {
      _intro.value = 1;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) _intro.value = 1;
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scene = RepaintBoundary(
      child: CustomPaint(
        painter: _DesertPainter(
          clock: clock,
          intro: CurvedAnimation(parent: _intro, curve: const Cubic(0.2, 0.8, 0.2, 1)),
          cast: widget.cast,
          sky: widget.sky,
        ),
        size: Size.infinite,
      ),
    );
    final label = widget.semanticLabel;
    return label == null ? ExcludeSemantics(child: scene) : Semantics(image: true, label: label, child: scene);
  }
}

/// Seconds since the scene started, advancing only while ambient motion is allowed.
mixin _SceneClock<T extends StatefulWidget> on State<T>, TickerProviderStateMixin<T> {
  final clock = ValueNotifier<double>(0);
  late final _ticker = createTicker(_tick);
  double _base = 0;
  bool _still = false;

  void _tick(Duration elapsed) => clock.value = _base + elapsed.inMicroseconds / 1e6;

  void _sync() {
    final run = !_still && !OasisAmbient.paused.value;
    if (run && !_ticker.isActive) {
      _base = clock.value;
      _ticker.start();
    } else if (!run && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void initState() {
    super.initState();
    OasisAmbient.paused.addListener(_sync);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _sync();
  }

  @override
  void dispose() {
    OasisAmbient.paused.removeListener(_sync);
    _ticker.dispose();
    clock.dispose();
    super.dispose();
  }
}

class _DesertPainter extends CustomPainter {
  _DesertPainter({required this.clock, required this.intro, required this.cast, required this.sky})
    : super(repaint: Listenable.merge([clock, intro]));

  final ValueListenable<double> clock;
  final Animation<double> intro;
  final DesertSceneCast cast;
  final bool sky;

  static const _ink = Color(0xFF3B2A15);

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    final r = intro.value;
    final w = size.width;
    final h = size.height;
    canvas.save();
    canvas.clipRect(Offset.zero & size);

    if (sky) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset.zero,
            Offset(0, h),
            const [Color(0xFFFFF4E2), Color(0xFFFBE3C2), Color(0xFFF6D3A4)],
            const [0, 0.55, 1],
          ),
      );
    }

    // Sun: rises during the intro, then breathes; rays turn slowly.
    if (cast.sun) {
      final c = Offset(w * 0.5, h * (0.62 - 0.2 * r));
      final radius = math.min(w, h) * 0.17;
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(t * 0.05);
      final ray = Paint()..color = const Color(0xFFFFC978).withValues(alpha: 0.16 * r);
      for (var i = 0; i < 12; i++) {
        canvas.rotate(math.pi / 6);
        canvas.drawPath(
          Path()
            ..moveTo(-radius * 0.18, 0)
            ..lineTo(0, -radius * 2.6)
            ..lineTo(radius * 0.18, 0)
            ..close(),
          ray,
        );
      }
      canvas.restore();
      final glow = 1 + 0.04 * math.sin(t * 1.3);
      canvas.drawCircle(
        c,
        radius * 1.9 * glow,
        Paint()
          ..shader = ui.Gradient.radial(c, radius * 1.9 * glow, [const Color(0x66FFD38A), const Color(0x00FFD38A)]),
      );
      canvas.drawCircle(
        c,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(
            c.translate(-radius * 0.3, -radius * 0.3),
            radius * 1.3,
            const [Color(0xFFFFE7A8), Color(0xFFF4B45E), Color(0xFFE9934E)],
            const [0, 0.6, 1],
          ),
      );
    }

    // Falcon: glides on a wide loop across the sky, flapping now and then.
    if (cast.falcon) {
      const period = 11.0;
      final p = (t % period) / period;
      final x = -w * 0.15 + (w * 1.3) * p;
      final y = h * (0.2 + 0.05 * math.sin(p * math.pi * 2)) + (1 - r) * h * 0.1;
      final flapping = (t % 3.0) < 1.2;
      final flap = flapping ? math.sin(t * 14) : 0.25;
      _falcon(canvas, Offset(x, y), math.min(w, h) * 0.07, flap, tilt: 0.12 * math.cos(p * math.pi * 2));
    }

    // Dunes: far, middle and near, each drifting at its own pace (parallax).
    final rise = (1 - r) * h * 0.35;
    _dunes(
      canvas,
      size,
      base: h * 0.66 + rise,
      amp: h * 0.05,
      drift: t * 6,
      waves: 1.3,
      color: const Color(0xFFF1DDB4),
    );
    if (cast.palms) {
      _palm(canvas, Offset(w * 0.16, h * 0.78 + rise), h * 0.26, t, 0);
      _palm(canvas, Offset(w * 0.24, h * 0.79 + rise), h * 0.19, t, 1.7);
      _palm(canvas, Offset(w * 0.86, h * 0.78 + rise), h * 0.23, t, 0.9);
    }
    _dunes(
      canvas,
      size,
      base: h * 0.75 + rise,
      amp: h * 0.045,
      drift: t * 11,
      waves: 1.0,
      color: const Color(0xFFE6C186),
    );

    if (cast.caravan) {
      // Camels walk left to right along the middle dune, then loop.
      const period = 26.0;
      final s = math.min(w, h) * 0.09;
      // Starts a third of the way across, so even a short splash shows the camels.
      final lead = ((t / period + 0.38) % 1.0) * (w + s * 8) - s * 4;
      final camels = cast.falcon ? 3 : 1;
      for (var i = 0; i < camels; i++) {
        final x = lead - i * s * 1.55;
        final ground = h * 0.75 + rise + h * 0.045 * math.sin((x + t * 11) / w * math.pi * 2 * 1.0) - s * 0.05;
        _camel(canvas, Offset(x, ground), s, t * 2.4 + i * 0.9);
      }
    }

    _dunes(
      canvas,
      size,
      base: h * 0.86 + rise,
      amp: h * 0.04,
      drift: t * 18,
      waves: 0.8,
      color: const Color(0xFFD7A666),
    );

    if (cast.sparkles) {
      final sp = Paint()..color = const Color(0xFFFFF6DC);
      for (var i = 0; i < 9; i++) {
        final phase = (t * 0.6 + i * 0.37) % 1.0;
        final a = math.sin(phase * math.pi);
        final x = w * ((i * 0.137 + 0.07) % 1.0);
        final y = h * (0.88 + 0.08 * ((i * 0.61) % 1.0)) + rise;
        sp.color = const Color(0xFFFFF6DC).withValues(alpha: 0.85 * a * r);
        _sparkle(canvas, Offset(x, y), 2.5 + 2.5 * a, sp);
      }
    }
    canvas.restore();
  }

  void _dunes(
    Canvas canvas,
    Size size, {
    required double base,
    required double amp,
    required double drift,
    required double waves,
    required Color color,
  }) {
    final w = size.width;
    final path = Path()..moveTo(0, size.height);
    const steps = 48;
    for (var i = 0; i <= steps; i++) {
      final x = w * i / steps;
      final y = base + amp * math.sin((x + drift) / w * math.pi * 2 * waves);
      path.lineTo(x, y);
    }
    path
      ..lineTo(w, size.height)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.linear(Offset(0, base - amp), Offset(0, size.height), [
          color,
          Color.lerp(color, const Color(0xFFB9852E), 0.35)!,
        ]),
    );
  }

  void _palm(Canvas canvas, Offset foot, double height, double t, double phase) {
    final sway = 0.05 * math.sin(t * 0.9 + phase);
    final paint = Paint()..color = _ink.withValues(alpha: 0.82);
    canvas.save();
    canvas.translate(foot.dx, foot.dy);
    canvas.rotate(sway);
    // Trunk: a gently curved, tapering stem.
    final top = Offset(height * 0.12, -height);
    final trunk = Path()
      ..moveTo(-height * 0.035, 0)
      ..quadraticBezierTo(height * 0.08, -height * 0.5, top.dx - height * 0.015, top.dy)
      ..lineTo(top.dx + height * 0.015, top.dy)
      ..quadraticBezierTo(height * 0.11, -height * 0.5, height * 0.035, 0)
      ..close();
    canvas.drawPath(trunk, paint);
    // Fronds fan out from the crown and flutter.
    for (var i = 0; i < 7; i++) {
      final angle = -math.pi / 2 + (i - 3) * 0.48 + 0.06 * math.sin(t * 1.6 + i + phase);
      final len = height * (0.42 + 0.06 * (i % 2));
      final tip = top + Offset(math.cos(angle) * len, math.sin(angle) * len + len * 0.35);
      final ctrl = top + Offset(math.cos(angle) * len * 0.5, math.sin(angle) * len * 0.5 - len * 0.12);
      final leaf = Path()
        ..moveTo(top.dx, top.dy)
        ..quadraticBezierTo(ctrl.dx, ctrl.dy - len * 0.08, tip.dx, tip.dy)
        ..quadraticBezierTo(ctrl.dx, ctrl.dy + len * 0.06, top.dx, top.dy)
        ..close();
      canvas.drawPath(leaf, paint);
    }
    canvas.restore();
  }

  /// Side-on camel walking right; [step] advances the leg cycle.
  void _camel(Canvas canvas, Offset feet, double s, double step) {
    final paint = Paint()..color = _ink.withValues(alpha: 0.88);
    final legPaint = Paint()
      ..color = _ink.withValues(alpha: 0.88)
      ..strokeWidth = s * 0.09
      ..strokeCap = StrokeCap.round;
    final bob = math.sin(step * 2) * s * 0.03;
    canvas.save();
    canvas.translate(feet.dx, feet.dy - s * 0.95 + bob);
    // Legs: pairs swing in opposite phase.
    final legLen = s * 0.62;
    for (final (x, ph) in [(-0.34, 0.0), (-0.22, math.pi), (0.2, math.pi), (0.32, 0.0)]) {
      final a = 0.32 * math.sin(step + ph);
      final hip = Offset(x * s, s * 0.32);
      final knee = hip + Offset(math.sin(a) * legLen * 0.5, legLen * 0.5);
      final hoof = knee + Offset(math.sin(a * 0.6) * legLen * 0.5, legLen * 0.5);
      canvas.drawLine(hip, knee, legPaint);
      canvas.drawLine(knee, hoof, legPaint);
    }
    // Body with its hump.
    final body = Path()
      ..moveTo(-s * 0.46, s * 0.3)
      ..quadraticBezierTo(-s * 0.5, s * 0.02, -s * 0.28, -s * 0.02)
      ..quadraticBezierTo(-s * 0.08, -s * 0.42, s * 0.14, -s * 0.04)
      ..quadraticBezierTo(s * 0.36, s * 0.0, s * 0.4, s * 0.2)
      ..quadraticBezierTo(s * 0.3, s * 0.42, s * 0.0, s * 0.4)
      ..quadraticBezierTo(-s * 0.34, s * 0.44, -s * 0.46, s * 0.3)
      ..close();
    canvas.drawPath(body, paint);
    // Neck curves forward and up to the head.
    final nod = math.sin(step * 2 + 0.6) * s * 0.025;
    final neck = Path()
      ..moveTo(s * 0.3, s * 0.06)
      ..quadraticBezierTo(s * 0.52, s * 0.1, s * 0.56, -s * 0.24 + nod)
      ..lineTo(s * 0.66, -s * 0.24 + nod)
      ..quadraticBezierTo(s * 0.6, s * 0.18, s * 0.38, s * 0.24)
      ..close();
    canvas.drawPath(neck, paint);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(s * 0.66, -s * 0.28 + nod), width: s * 0.26, height: s * 0.13),
      paint,
    );
    // Tail.
    canvas.drawLine(
      Offset(-s * 0.46, s * 0.12),
      Offset(-s * 0.54, s * 0.32 + math.sin(step) * s * 0.03),
      legPaint..strokeWidth = s * 0.04,
    );
    canvas.restore();
  }

  void _falcon(Canvas canvas, Offset c, double s, double flap, {required double tilt}) {
    final paint = Paint()..color = _ink.withValues(alpha: 0.85);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(tilt);
    final lift = flap * s * 0.55;
    // Two swept wings meeting at a small body.
    final wings = Path()
      ..moveTo(-s * 1.2, -lift)
      ..quadraticBezierTo(-s * 0.5, -s * 0.1 - lift * 0.4, 0, s * 0.08)
      ..quadraticBezierTo(s * 0.5, -s * 0.1 - lift * 0.4, s * 1.2, -lift)
      ..quadraticBezierTo(s * 0.45, s * 0.12 - lift * 0.2, 0, s * 0.22)
      ..quadraticBezierTo(-s * 0.45, s * 0.12 - lift * 0.2, -s * 1.2, -lift)
      ..close();
    canvas.drawPath(wings, paint);
    canvas.drawOval(Rect.fromCenter(center: Offset(s * 0.12, s * 0.1), width: s * 0.5, height: s * 0.2), paint);
    canvas.restore();
  }

  void _sparkle(Canvas canvas, Offset c, double r, Paint paint) {
    canvas.drawPath(
      Path()
        ..moveTo(c.dx, c.dy - r)
        ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
        ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
        ..close(),
      paint,
    );
  }

  @override
  bool shouldRepaint(_DesertPainter old) => old.cast != cast || old.sky != sky || old.clock != clock;
}
