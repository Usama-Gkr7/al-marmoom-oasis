import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The picture style used on empty screens and the invite card. Three are kept while the owner
/// compares them on the live app; the two not chosen will be removed.
enum OasisArtStyle {
  /// Warm light through a carved screen of eight-point stars (a mashrabiya).
  lantern('Lantern light'),

  /// Fine dune contours on midnight under a soft moon.
  dunes('Night dunes'),

  /// Pearl and sand, a satin sheen, an engraved rosette and a hairline frame.
  pearl('Pearl engraving');

  const OasisArtStyle(this.label);
  final String label;

  /// Whether text on the picture should be dark (pearl) rather than ivory.
  bool get light => this == pearl;
}

/// Hands the chosen [OasisArtStyle] down the tree, so [OasisArt] needs no argument.
class OasisArtScope extends InheritedWidget {
  const OasisArtScope({super.key, required this.style, required super.child});

  final OasisArtStyle style;

  static OasisArtStyle of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OasisArtScope>()?.style ?? OasisArtStyle.lantern;

  @override
  bool updateShouldNotify(OasisArtScope old) => old.style != style;
}

/// A decorative picture drawn in code (no photo), in the style from [OasisArtScope].
/// [focus] places its centre: the middle for empty screens, the right side behind text.
class OasisArt extends StatelessWidget {
  const OasisArt({super.key, this.focus = Alignment.center});

  final Alignment focus;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: switch (OasisArtScope.of(context)) {
            OasisArtStyle.lantern => _Lantern(focus),
            OasisArtStyle.dunes => _Dunes(focus),
            OasisArtStyle.pearl => _Pearl(focus),
          },
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

const _ink = Color(0xFF0B0B0C);
const _ivory = Color(0xFFF3EEE6);

/// An eight-point star of outer radius [r].
Path _star(double r, double inner) {
  final p = Path();
  for (var i = 0; i < 16; i++) {
    final a = i * math.pi / 8 - math.pi / 2;
    final rr = i.isEven ? r : inner;
    final o = Offset(math.cos(a) * rr, math.sin(a) * rr);
    i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
  }
  return p..close();
}

class _Lantern extends CustomPainter {
  const _Lantern(this.focus);
  final Alignment focus;

  static const _cell = 30.0;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = _ink);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: Alignment(focus.x, focus.y - 0.15),
          radius: 0.85,
          colors: const [Color(0xFFFFF0D2), Color(0xAAE9C99A), Color(0x00000000)],
          stops: const [0, 0.35, 1],
        ).createShader(rect),
    );
    // The screen: solid except for the star-shaped openings, offset every other row.
    final star = _star(11.5, 6.2);
    final screen = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(rect);
    final edges = Path();
    for (var y = -_cell / 2, row = 0; y < size.height + _cell; y += _cell, row++) {
      for (var x = (row.isOdd ? _cell / 2 : 0.0) - _cell; x < size.width + _cell; x += _cell) {
        screen.addPath(star, Offset(x, y));
        edges.addPath(star, Offset(x, y));
      }
    }
    canvas.drawPath(screen, Paint()..color = _ink.withValues(alpha: 0.94));
    canvas.drawPath(
      edges,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6
        ..color = const Color(0x1FFFE6BE),
    );
  }

  @override
  bool shouldRepaint(_Lantern old) => old.focus != focus;
}

class _Dunes extends CustomPainter {
  const _Dunes(this.focus);
  final Alignment focus;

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
    canvas.drawCircle(
      moon,
      34,
      Paint()
        ..color = _ivory.withValues(alpha: 0.2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26),
    );
    canvas.drawCircle(moon, 13, Paint()..color = _ivory);
    const lines = 18;
    for (var i = 0; i < lines; i++) {
      final t = i / (lines - 1);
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
  bool shouldRepaint(_Dunes old) => old.focus != focus;
}

class _Pearl extends CustomPainter {
  const _Pearl(this.focus);
  final Alignment focus;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFCFAF6), Color(0xFFEEE7DA)],
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-1, -0.6),
          end: Alignment(1, 0.6),
          colors: [Color(0x00FFFFFF), Color(0xB3FFFFFF), Color(0x00FFFFFF)],
          stops: [0.25, 0.45, 0.65],
        ).createShader(rect),
    );
    final c = focus.alongSize(size);
    final r = math.min(size.height * 0.3, 60.0);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..color = const Color(0xFFBFB29B);
    // An engraved rosette: rotated squares, nested stars and two rings, like a banknote's guilloché.
    for (var k = 0; k < 12; k++) {
      canvas
        ..save()
        ..translate(c.dx, c.dy)
        ..rotate(k * math.pi / 24)
        ..drawRect(Rect.fromCenter(center: Offset.zero, width: r * 1.42, height: r * 1.42), line)
        ..restore();
    }
    for (final f in [1.0, 0.72, 0.46]) {
      canvas.drawPath(_star(r * f, r * f * 0.62).shift(c), line);
    }
    canvas
      ..drawCircle(c, r * 1.06, line)
      ..drawCircle(c, r * 1.12, line)
      ..drawRRect(
        RRect.fromRectAndRadius(rect.deflate(9), const Radius.circular(14)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = const Color(0xFFD6CBB7),
      );
  }

  @override
  bool shouldRepaint(_Pearl old) => old.focus != focus;
}
