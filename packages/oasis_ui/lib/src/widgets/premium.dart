import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'glass.dart';
import 'icons.dart';

/// A thin gold-foil edge for black cards; place it last in a Stack, filling the card.
class FoilEdge extends StatelessWidget {
  const FoilEdge({super.key, required this.radius});
  final double radius;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(child: CustomPaint(painter: _FoilEdgePainter(radius, OasisColors.isDark))),
  );
}

class _FoilEdgePainter extends CustomPainter {
  const _FoilEdgePainter(this.radius, this.dark);
  final double radius;

  /// Night uses a softer, matte gold so the edge never glints.
  final bool dark;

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
            (dark ? _matteLight : OasisColors.goldLight).withValues(alpha: dark ? 0.55 : 0.9),
            OasisColors.goldMid.withValues(alpha: 0.05),
            (dark ? _matteDeep : OasisColors.gold).withValues(alpha: dark ? 0.35 : 0.55),
            OasisColors.goldMid.withValues(alpha: 0.05),
            (dark ? _matteLight : OasisColors.goldLight).withValues(alpha: dark ? 0.55 : 0.9),
          ],
          stops: const [0, 0.22, 0.5, 0.78, 1],
          transform: const GradientRotation(-math.pi / 3),
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_FoilEdgePainter old) => old.radius != radius || old.dark != dark;
}

// Brushed gold for the night theme: little contrast, so it reads as metal, not shine.
const _matteLight = Color(0xFFD9C08A);
const _matteMid = Color(0xFFC2A266);
const _matteDeep = Color(0xFF9E8150);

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
        painter: _RingPainter(OasisColors.isDark),
        child: Padding(
          padding: EdgeInsets.all(size * 0.09),
          child: DecoratedBox(
            decoration: const BoxDecoration(shape: BoxShape.circle, gradient: OasisGradients.black),
            child: Center(
              child: Text(
                initial,
                style: OasisText.number.copyWith(
                  fontSize: size * 0.4,
                  color: OasisColors.isDark ? _matteLight : OasisColors.goldLight,
                  height: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.dark);
  final bool dark;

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
        ..shader = SweepGradient(
          colors: dark
              ? const [_matteLight, _matteMid, _matteDeep, _matteMid, _matteLight]
              : const [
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
  bool shouldRepaint(_RingPainter old) => old.dark != dark;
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
            if (i > 0) Divider(height: 1, thickness: 1, indent: 70, endIndent: 16, color: OasisColors.line),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// A raised porcelain tile with a gold icon: white with a lit top edge and a soft drop shadow
/// in light, a lifted warm-black tile in dark. [danger] gives the icon the danger colour.
class PorcelainTile extends StatelessWidget {
  const PorcelainTile({super.key, required this.icon, this.size = 44, this.danger = false});

  final IconData icon;
  final double size;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final dark = OasisColors.isDark;
    final glyph = BrandIcon(icon, size: size * 0.46, color: danger ? OasisColors.danger : Colors.white);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.32),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark ? const [Color(0xFF262626), Color(0xFF161616)] : const [Colors.white, Color(0xFFF3EFE7)],
        ),
        border: Border.all(color: dark ? const Color(0x1FEBE1CD) : const Color(0x14000000), width: 0.5),
        boxShadow: dark
            ? const [
                BoxShadow(color: Color(0x40140E06), offset: Offset(0, 2), blurRadius: 4),
                BoxShadow(color: Color(0x66140E06), offset: Offset(0, 10), blurRadius: 18, spreadRadius: -8),
              ]
            : const [
                BoxShadow(color: Color(0x1A000000), offset: Offset(0, 1), blurRadius: 2),
                BoxShadow(color: Color(0x663C2A0E), offset: Offset(0, 10), blurRadius: 18, spreadRadius: -10),
              ],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.32),
        // The lit top edge of the glaze.
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.center,
          colors: [
            Colors.white.withValues(alpha: dark ? 0.03 : 0.9),
            Colors.white.withValues(alpha: 0),
          ],
          stops: const [0, 0.08],
        ),
      ),
      alignment: Alignment.center,
      child: danger
          ? glyph
          : ShaderMask(
              blendMode: BlendMode.srcIn,
              // The deeper end of the gold, so the icon stays clear on white (WCAG 3:1 for icons).
              shaderCallback: (b) => LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                // Matte gold at night, so the icon reads as brushed metal, not shine.
                colors: dark
                    ? const [Color(0xFFD9C08A), Color(0xFFC9A96A), Color(0xFFB39459)]
                    : const [OasisColors.goldMid, OasisColors.goldDeep, Color(0xFF94621A)],
              ).createShader(b),
              child: glyph,
            ),
    );
  }
}
