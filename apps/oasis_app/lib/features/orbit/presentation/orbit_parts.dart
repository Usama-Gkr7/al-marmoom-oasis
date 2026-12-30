import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/widgets/catalog_image.dart';

/// The Orbit design is on in this build. A trial on its own branch: build with
/// `--dart-define=ORBIT_DESIGN=false` to get the Heritage screens back without changing code.
const orbitDesign = bool.fromEnvironment('ORBIT_DESIGN', defaultValue: true);

/// Which design the guest tabs use; tests of the Heritage screens override it to false.
final orbitDesignProvider = Provider<bool>((_) => orbitDesign);

/// Orbit's colours, from the shared tokens.
typedef OrbitColors = OasisOrbit;

/// Small caps label used across Orbit screens ("ORDER #A149 · COOKING").
class OrbitEyebrow extends StatelessWidget {
  const OrbitEyebrow(this.text, {super.key, this.color});
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    textAlign: TextAlign.center,
    style: OasisText.caption.copyWith(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 2.2,
      color: color ?? OasisColors.muted,
    ),
  );
}

/// A soft round glow behind the plate or ring.
class OrbitGlow extends StatelessWidget {
  const OrbitGlow({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [OrbitColors.glow, OrbitColors.glow.withValues(alpha: 0)]),
      ),
    ),
  );
}

/// A dish or ride photo cut to a circle, with a thin edge and, when large, a soft shadow.
class OrbitPlate extends StatelessWidget {
  const OrbitPlate({super.key, required this.art, this.photo, required this.size, this.dim = false});
  final String art;
  final String? photo;
  final double size;

  /// Sold out: greyed.
  final bool dim;

  @override
  Widget build(BuildContext context) {
    final big = size > 120;
    Widget image = Transform.scale(
      scale: big ? 1.12 : 1,
      child: CatalogImage(art: art, photo: photo),
    );
    if (dim) {
      image = ColorFiltered(
        colorFilter: const ColorFilter.mode(OasisOrbit.soldOutTint, BlendMode.saturation),
        child: image,
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: OasisColors.surfaceAlt,
        border: Border.all(color: big ? OrbitColors.ring.withValues(alpha: 0.55) : OasisColors.line),
        boxShadow: big
            ? [BoxShadow(color: OasisOrbit.plateShadow, offset: const Offset(0, 28), blurRadius: 56, spreadRadius: -22)]
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: image,
    );
  }
}

/// A progress ring: a track, a gold arc from the top clockwise to [value] (0 to 1), and optional
/// step dots at fractions of the circle (filled once passed).
class OrbitRing extends StatelessWidget {
  const OrbitRing({
    super.key,
    required this.size,
    required this.value,
    this.steps = const [],
    this.stroke = 3,
    this.dashedTrack = false,
    this.child,
  });
  final double size;
  final double value;
  final List<double> steps;
  final double stroke;
  final bool dashedTrack;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: value.clamp(0, 1)),
        duration: reduce ? Duration.zero : const Duration(milliseconds: 900),
        curve: OasisMotion.spring,
        builder: (context, v, child) => CustomPaint(
          painter: _RingPainter(
            value: v,
            steps: steps,
            stroke: stroke,
            dashed: dashedTrack,
            track: OrbitColors.track,
            arc: OrbitColors.ring,
            hole: OasisColors.background,
          ),
          child: child,
        ),
        child: child == null ? null : Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.value,
    required this.steps,
    required this.stroke,
    required this.dashed,
    required this.track,
    required this.arc,
    required this.hole,
  });
  final double value;
  final List<double> steps;
  final double stroke;
  final bool dashed;
  final Color track;
  final Color arc;
  final Color hole;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2 - math.max(stroke, steps.isEmpty ? 0 : 6);
    final c = size.center(Offset.zero);
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;
    if (dashed) {
      const n = 72;
      for (var i = 0; i < n; i++) {
        final a = i / n * 2 * math.pi;
        canvas.drawArc(Rect.fromCircle(center: c, radius: r), a, 2 * math.pi / n / 3, false, trackPaint);
      }
    } else {
      canvas.drawCircle(c, r, trackPaint);
    }
    if (value > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        -math.pi / 2,
        2 * math.pi * value,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..color = arc,
      );
    }
    for (final s in steps) {
      final a = -math.pi / 2 + 2 * math.pi * s;
      final p = c + Offset(math.cos(a), math.sin(a)) * r;
      final done = value + 0.001 >= s;
      canvas.drawCircle(p, 6, Paint()..color = done ? arc : hole);
      if (!done) {
        canvas.drawCircle(
          p,
          6,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = track,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.arc != arc || old.track != track || old.hole != hole || old.steps != steps;
}

/// A thin dashed circle that turns slowly (still with reduced motion).
class OrbitTrack extends StatefulWidget {
  const OrbitTrack({super.key, required this.size});
  final double size;

  @override
  State<OrbitTrack> createState() => _OrbitTrackState();
}

class _OrbitTrackState extends State<OrbitTrack> with SingleTickerProviderStateMixin {
  late final _spin = AnimationController(vsync: this, duration: const Duration(seconds: 60));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _spin.stop() : _spin.repeat();
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RotationTransition(
      turns: _spin,
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _DashPainter(color: OrbitColors.ring.withValues(alpha: OasisColors.isDark ? 0.4 : 0.55)),
      ),
    ),
  );
}

class _DashPainter extends CustomPainter {
  _DashPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 1;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color;
    const n = 90;
    for (var i = 0; i < n; i++) {
      canvas.drawArc(Rect.fromCircle(center: c, radius: r), i / n * 2 * math.pi, math.pi / n, false, p);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}
