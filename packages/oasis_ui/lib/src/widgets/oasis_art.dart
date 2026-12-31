import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The picture on empty screens and the invite card, drawn in code (no photo): fine dune contours
/// on midnight under a soft moon ("Night dunes"). [focus] places it: the middle for empty screens,
/// the right side behind text.
class OasisArt extends StatelessWidget {
  const OasisArt({super.key, this.focus = Alignment.center});

  final Alignment focus;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(painter: _NightDunes(focus), child: const SizedBox.expand()),
      ),
    );
  }
}

const _ivory = Color(0xFFF3EEE6);

class _NightDunes extends CustomPainter {
  const _NightDunes(this.focus);
  final Alignment focus;

  static const _lines = 18;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF181A24), Color(0xFF0A0A0D)],
        ).createShader(rect),
    );
    // The moon sits up and to the right of the focus.
    final moon = Alignment((focus.x + 0.5).clamp(-0.8, 0.8), -0.4).alongSize(size);
    canvas
      ..drawCircle(
        moon,
        34,
        Paint()
          ..color = _ivory.withValues(alpha: 0.2)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26),
      )
      ..drawCircle(moon, 13, Paint()..color = _ivory);
    for (var i = 0; i < _lines; i++) {
      final t = i / (_lines - 1);
      final base = size.height * (0.48 + t * 0.6);
      final path = Path()..moveTo(0, base);
      for (var x = 0.0; x <= size.width; x += 4) {
        final u = x / size.width;
        path.lineTo(
          x,
          base -
              18 * (1 - t * 0.5) * math.sin(u * math.pi * 1.6 + i * 0.35) -
              8 * math.sin(u * math.pi * 4.2 + i * 0.9),
        );
      }
      // Nearer dunes (lower lines) fade, so the eye goes to the horizon and the moon.
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9
          ..color = _ivory.withValues(alpha: 0.07 + 0.22 * (1 - t)),
      );
    }
  }

  @override
  bool shouldRepaint(_NightDunes old) => old.focus != focus;
}
