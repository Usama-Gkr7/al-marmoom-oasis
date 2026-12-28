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
              ? const [Color(0xFF2E2B36), Color(0xFF2E2B36)]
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
          colors: dark ? const [Color(0xFF1C1A22), Color(0xFF1C1A22)] : const [Colors.white, Color(0xFFF2F2F4)],
        ),
        border: Border.all(color: dark ? const Color(0x14FFFFFF) : const Color(0x14000000), width: 0.5),
        // Matte at night: no shadow, only the hairline.
        boxShadow: dark
            ? null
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
