import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'glass.dart';
import 'icons.dart';

/// A thin light edge for black cards, brighter at one corner like light catching a bevel;
/// place it last in a Stack, filling the card.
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
        ..strokeWidth = 1
        ..shader = const SweepGradient(
          colors: [Color(0x59FFFFFF), Color(0x0DFFFFFF), Color(0x26FFFFFF), Color(0x0DFFFFFF), Color(0x59FFFFFF)],
          stops: [0, 0.22, 0.5, 0.78, 1],
          transform: GradientRotation(-math.pi / 3),
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_FoilEdgePainter old) => old.radius != radius;
}

/// The guest's initial in a quiet filled circle, like a system contact monogram.
class MonogramAvatar extends StatelessWidget {
  const MonogramAvatar({super.key, required this.initial, this.size = 48});

  final String initial;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          // Flat at night (matte), a soft fall of light by day.
          colors: OasisColors.isDark
              ? const [Color(0xFF2A2B38), Color(0xFF2A2B38)]
              : const [Color(0xFFD1D1D6), Color(0xFFAEAEB2)],
        ),
      ),
      child: Text(
        initial,
        style: OasisText.number.copyWith(
          fontSize: size * 0.42,
          fontWeight: FontWeight.w600,
          color: OasisColors.isDark ? OasisColors.ink : Colors.white,
          height: 1,
        ),
      ),
    );
  }
}

/// A journey line through milestones (tiers): nodes fill with the accent as they are reached.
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

/// A raised porcelain tile with a graphite icon: white with a lit top edge and a soft drop shadow
/// in light, a lifted charcoal tile with an ivory icon in dark. [danger] gives the icon the danger colour.
class PorcelainTile extends StatelessWidget {
  const PorcelainTile({super.key, required this.icon, this.size = 44, this.danger = false});

  final IconData icon;
  final double size;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final dark = OasisColors.isDark;
    final glyph = BrandIcon(icon, size: size * 0.46, color: danger ? OasisColors.danger : OasisColors.accent);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.32),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark ? const [Color(0xFF1F2029), Color(0xFF1F2029)] : const [Colors.white, Color(0xFFF2F2F4)],
        ),
        border: Border.all(color: dark ? const Color(0x14FFFFFF) : const Color(0x14000000), width: 0.5),
        boxShadow: dark
            ? const [
                BoxShadow(color: Color(0x40140E06), offset: Offset(0, 2), blurRadius: 4),
                BoxShadow(color: Color(0x66140E06), offset: Offset(0, 10), blurRadius: 18, spreadRadius: -8),
              ]
            : const [
                BoxShadow(color: Color(0x1A000000), offset: Offset(0, 1), blurRadius: 2),
                BoxShadow(color: Color(0x33000000), offset: Offset(0, 10), blurRadius: 18, spreadRadius: -10),
              ],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.32),
        // The lit top edge of the glaze.
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.center,
          colors: [
            // No glaze at night: the tile stays matte.
            Colors.white.withValues(alpha: dark ? 0 : 0.9),
            Colors.white.withValues(alpha: 0),
          ],
          stops: const [0, 0.08],
        ),
      ),
      alignment: Alignment.center,
      child: glyph,
    );
  }
}
