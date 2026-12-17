import 'dart:math' as math;
import 'dart:ui' as ui show Gradient;

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'glass.dart';
import 'icons.dart';
import 'motion.dart';
import 'pressable.dart';

/// The premium black stage: deep ink lit by slow gold and coral aurora, fine star dust and a
/// gold-foil edge. Holds the wallet on Home and the membership on Profile.
class AuroraPanel extends StatefulWidget {
  const AuroraPanel({super.key, required this.child, this.radius = 32, this.padding = const EdgeInsets.all(22)});

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;

  @override
  State<AuroraPanel> createState() => _AuroraPanelState();
}

class _AuroraPanelState extends State<AuroraPanel> with SingleTickerProviderStateMixin, AmbientLoop {
  @override
  Duration get loopDuration => const Duration(seconds: 14);
  @override
  bool get reverse => true;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(widget.radius);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: r, boxShadow: OasisShadows.hero),
      child: ClipRRect(
        borderRadius: r,
        child: Stack(
          children: [
            const Positioned.fill(
              child: RepaintBoundary(child: CustomPaint(painter: _InkPainter())),
            ),
            // The aurora is painted once; each frame only slides the cached layer.
            Positioned.fill(
              child: AnimatedBuilder(
                animation: loop,
                child: const RepaintBoundary(child: CustomPaint(painter: _AuroraPainter())),
                builder: (context, child) {
                  final t = Curves.easeInOut.transform(loop.value);
                  return FractionalTranslation(translation: Offset(0.06 * t - 0.03, 0.04 - 0.08 * t), child: child);
                },
              ),
            ),
            Padding(padding: widget.padding, child: widget.child),
            Positioned.fill(child: FoilEdge(radius: widget.radius)),
          ],
        ),
      ),
    );
  }
}

class _InkPainter extends CustomPainter {
  const _InkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          rect.topLeft,
          rect.bottomRight,
          const [OasisColors.panelLift, OasisColors.ink, OasisColors.panel],
          const [0, 0.5, 1],
        ),
    );
    // Star dust, seeded so it never shifts between frames.
    final rnd = math.Random(7);
    final dot = Paint();
    final n = (size.width * size.height / 1400).round();
    for (var i = 0; i < n; i++) {
      dot.color = OasisColors.onInk.withValues(alpha: 0.05 + rnd.nextDouble() * rnd.nextDouble() * 0.35);
      canvas.drawCircle(
        Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height),
        0.4 + rnd.nextDouble() * 0.8,
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(_InkPainter old) => false;
}

class _AuroraPainter extends CustomPainter {
  const _AuroraPainter();

  // (cx, cy, radius as a share of width, colour)
  static const _lights = [
    (0.95, -0.08, 0.62, Color(0x66D9A94E)),
    (-0.08, 1.08, 0.55, Color(0x33FF6F5B)),
    (0.55, 0.35, 0.45, Color(0x12F6DC98)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final (cx, cy, r, color) in _lights) {
      final c = Offset(size.width * cx, size.height * cy);
      final radius = size.width * r;
      canvas.drawCircle(
        c,
        radius,
        Paint()..shader = ui.Gradient.radial(c, radius, [color, color.withValues(alpha: 0)]),
      );
    }
  }

  @override
  bool shouldRepaint(_AuroraPainter old) => false;
}

/// A thin gold-foil edge for black cards; place it last in a Stack, filling the card.
class FoilEdge extends StatelessWidget {
  const FoilEdge({super.key, required this.radius});
  final double radius;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(child: CustomPaint(painter: _FoilEdgePainter(radius))),
  );
}

class _FoilEdgePainter extends CustomPainter {
  const _FoilEdgePainter(this.radius);
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(0.6);
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(radius - 0.6));
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = SweepGradient(
          colors: [
            OasisColors.goldLight.withValues(alpha: 0.9),
            OasisColors.goldMid.withValues(alpha: 0.05),
            OasisColors.gold.withValues(alpha: 0.55),
            OasisColors.goldMid.withValues(alpha: 0.05),
            OasisColors.goldLight.withValues(alpha: 0.9),
          ],
          stops: const [0, 0.22, 0.5, 0.78, 1],
          transform: const GradientRotation(-math.pi / 3),
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_FoilEdgePainter old) => old.radius != radius;
}

/// A round frosted action for black panels: gold icon, white label.
class OrbAction extends StatelessWidget {
  const OrbAction({super.key, required this.icon, required this.label, required this.onTap, this.size = 54});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      scale: 0.92,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [OasisColors.onInk.withValues(alpha: 0.18), OasisColors.onInk.withValues(alpha: 0.04)],
              ),
              border: Border.all(color: OasisColors.onInkLine),
            ),
            child: BrandIcon(icon, size: size * 0.42, color: OasisColors.goldLight),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: OasisText.label.copyWith(fontSize: 12, color: OasisColors.onInkMuted),
          ),
        ],
      ),
    );
  }
}

/// The guest's initial inside a gold-foil ring, on black.
class GoldRingAvatar extends StatelessWidget {
  const GoldRingAvatar({super.key, required this.initial, this.size = 48});

  final String initial;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: const _RingPainter(),
        child: Padding(
          padding: EdgeInsets.all(size * 0.09),
          child: DecoratedBox(
            decoration: const BoxDecoration(shape: BoxShape.circle, gradient: OasisGradients.black),
            child: Center(
              child: Text(
                initial,
                style: OasisText.number.copyWith(fontSize: size * 0.4, color: OasisColors.goldLight, height: 1),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final w = size.width * 0.05;
    canvas.drawCircle(
      rect.center,
      size.width / 2 - w / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..shader = const SweepGradient(
          colors: [
            OasisColors.goldLight,
            OasisColors.goldMid,
            OasisColors.goldDeep,
            OasisColors.goldMid,
            OasisColors.goldLight,
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => false;
}

/// "Sand member" style chip with a star, for black panels.
class TierChip extends StatelessWidget {
  const TierChip({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(OasisRadius.pill),
        color: OasisColors.goldMid.withValues(alpha: 0.14),
        border: Border.all(color: OasisColors.goldMid.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BrandIcon(Icons.star_rounded, size: 13, color: OasisColors.goldLight),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: OasisText.micro.copyWith(color: OasisColors.goldLight),
            ),
          ),
        ],
      ),
    );
  }
}

/// A 270° gold gauge with ticks that fills to [progress]; [child] sits in its centre.
class TierGauge extends StatelessWidget {
  const TierGauge({super.key, required this.progress, required this.child, this.size = 200, this.semanticLabel});

  final double progress;
  final Widget child;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: progress.clamp(0, 1)),
        duration: OasisMotion.countUp * 1.5,
        curve: OasisMotion.ease,
        builder: (context, v, inner) => CustomPaint(painter: _GaugePainter(v), child: inner),
        child: SizedBox.square(
          dimension: size,
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter(this.v);
  final double v;

  static const _start = math.pi * 0.75;
  static const _sweep = math.pi * 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 18;
    final arc = Rect.fromCircle(center: c, radius: r);
    // Ticks round the outside; every ninth is longer and gold.
    const ticks = 37;
    for (var i = 0; i < ticks; i++) {
      final a = _start + _sweep * i / (ticks - 1);
      final major = i % 9 == 0;
      final lit = i / (ticks - 1) <= v;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        c + d * (r + 10),
        c + d * (r + (major ? 17 : 14)),
        Paint()
          ..strokeWidth = major ? 2 : 1.2
          ..strokeCap = StrokeCap.round
          ..color = lit ? OasisColors.goldMid.withValues(alpha: major ? 1 : 0.7) : OasisColors.onInkLine,
      );
    }
    canvas.drawArc(
      arc,
      _start,
      _sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..color = OasisColors.onInkLine,
    );
    if (v <= 0) return;
    final gold = SweepGradient(
      colors: const [OasisColors.goldDeep, OasisColors.goldMid, OasisColors.goldLight],
      stops: const [0, 0.45, 0.75],
      transform: const GradientRotation(_start),
    ).createShader(arc);
    canvas.drawArc(
      arc,
      _start,
      _sweep * v,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16
        ..strokeCap = StrokeCap.round
        ..color = OasisColors.goldMid.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawArc(
      arc,
      _start,
      _sweep * v,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..shader = gold,
    );
    final end = c + Offset(math.cos(_start + _sweep * v), math.sin(_start + _sweep * v)) * r;
    canvas.drawCircle(end, 9, Paint()..color = OasisColors.goldLight.withValues(alpha: 0.35));
    canvas.drawCircle(end, 5, Paint()..color = OasisColors.onInk);
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.v != v;
}

/// A journey line through milestones (tiers): nodes light up gold as they are reached.
/// Stops are spaced evenly; [value] fills each segment in proportion.
class MilestoneTrack extends StatelessWidget {
  const MilestoneTrack({super.key, required this.stops, required this.value});

  /// (label, value at which it is reached), in rising order.
  final List<(String, int)> stops;
  final int value;

  double get _fraction {
    for (var i = 0; i < stops.length - 1; i++) {
      final (_, a) = stops[i];
      final (_, b) = stops[i + 1];
      if (value < b) return (i + (value - a) / (b - a)) / (stops.length - 1);
    }
    return 1;
  }

  static String _group(int n) => n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

  @override
  Widget build(BuildContext context) {
    final n = stops.length;
    return Column(
      children: [
        SizedBox(
          height: 22,
          child: LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth - 22;
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: _fraction),
                duration: OasisMotion.countUp * 1.4,
                curve: OasisMotion.ease,
                builder: (context, f, _) => Stack(
                  children: [
                    Positioned(
                      left: 11,
                      right: 11,
                      top: 9,
                      height: 4,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: OasisColors.line,
                          borderRadius: BorderRadius.circular(OasisRadius.pill),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 11,
                      width: w * f,
                      top: 9,
                      height: 4,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: OasisGradients.gold,
                          borderRadius: BorderRadius.circular(OasisRadius.pill),
                        ),
                      ),
                    ),
                    for (var i = 0; i < n; i++)
                      Positioned(
                        left: w * i / (n - 1),
                        top: 0,
                        width: 22,
                        height: 22,
                        child: _Node(reached: f >= i / (n - 1) - 0.001),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < n; i++)
              Column(
                crossAxisAlignment: i == 0
                    ? CrossAxisAlignment.start
                    : i == n - 1
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.center,
                children: [
                  Text(stops[i].$1, style: OasisText.label.copyWith(fontSize: 12)),
                  Text('${_group(stops[i].$2)} pts', style: OasisText.caption.copyWith(fontSize: 11)),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({required this.reached});
  final bool reached;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: OasisMotion.chip,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: reached ? OasisGradients.gold : null,
        color: reached ? null : OasisColors.surface,
        border: Border.all(color: reached ? OasisColors.surface : OasisColors.line, width: reached ? 3 : 2),
        boxShadow: reached
            ? [BoxShadow(color: OasisColors.goldMid.withValues(alpha: 0.45), blurRadius: 10, spreadRadius: 1)]
            : null,
      ),
    );
  }
}

/// iOS-style inset group: one glass card, rows split by hairlines.
class GlassGroup extends StatelessWidget {
  const GlassGroup({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      style: GlassStyle.card,
      radius: OasisRadius.card,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, thickness: 1, indent: 70, endIndent: 16, color: OasisColors.line),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// A champagne icon tile: soft gold tint, bronze icon. [danger] turns it red for destructive rows.
class ChampagneTile extends StatelessWidget {
  const ChampagneTile({super.key, required this.icon, this.size = 44, this.danger = false});

  final IconData icon;
  final double size;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: danger ? null : OasisGradients.champagne,
        color: danger ? OasisColors.dangerTint : null,
        borderRadius: BorderRadius.circular(size * 0.32),
        border: Border.all(color: danger ? Colors.transparent : OasisColors.goldMid.withValues(alpha: 0.25)),
      ),
      child: BrandIcon(icon, size: size * 0.46, color: danger ? OasisColors.danger : OasisColors.bronze),
    );
  }
}
