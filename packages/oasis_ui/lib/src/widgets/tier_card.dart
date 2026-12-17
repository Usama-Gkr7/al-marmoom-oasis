import 'dart:math' as math;
import 'dart:ui' as ui show Gradient;

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'brand.dart';
import 'motion.dart';
import 'numbers.dart';

/// The sky of a membership card, one per loyalty tier: Gold is golden hour, Platinum is
/// moonlight, Diamond is a starry night.
enum TierSky { goldenHour, moonlight, starryNight }

/// Colours of one scene: the sky from top to horizon, three dune layers from back to front,
/// the lit crest on the dunes, and the text and edge colours that read on it.
class _Scene {
  const _Scene({
    required this.sky,
    required this.dunes,
    required this.crest,
    required this.palm,
    required this.ink,
    required this.soft,
    required this.track,
    required this.bar,
    required this.edge,
    required this.shade,
    this.goldLines = false,
  });

  final List<Color> sky;
  final List<Color> dunes;
  final Color crest;

  /// The palm silhouettes on the horizon.
  final Color palm;
  final Color ink;
  final Color soft;
  final Color track;
  final List<Color> bar;
  final Color edge;
  final Color shade;

  /// Dunes outlined in glowing gold contour lines, with gold dust in the air (Gold).
  final bool goldLines;

  static const goldenHour = _Scene(
    sky: [Color(0xFF1E0B10), Color(0xFF5A1F1A), Color(0xFFC2532A), Color(0xFFF6A64E)],
    dunes: [Color(0xFF3E1712), Color(0xFF26100C), Color(0xFF160807)],
    crest: Color(0xFFFFC96E),
    palm: Color(0xFF140706),
    ink: Color(0xFFFFF4DC),
    soft: Color(0xFFF1D7AE),
    track: Color(0x2EFFFFFF),
    bar: [Color(0xFFF6DC98), Color(0xFFD9A94E), Color(0xFFFFEDC2)],
    edge: Color(0xFF240B08),
    shade: Color(0xA6702A10),
    goldLines: true,
  );

  static const moonlight = _Scene(
    sky: [Color(0xFF222D44), Color(0xFF45526B), Color(0xFF77828F)],
    dunes: [Color(0xFF5A6373), Color(0xFF424A59), Color(0xFF2D333E)],
    crest: Color(0xFFD6DDE7),
    palm: Color(0xFF262B35),
    ink: Color(0xFFF6F8FB),
    soft: Color(0xFFD3D9E2),
    track: Color(0x33FFFFFF),
    bar: [Color(0xFFDDE2E9), Color(0xFFFFFFFF)],
    edge: Color(0xFF1E232B),
    shade: Color(0x99202838),
  );

  static const starryNight = _Scene(
    sky: [Color(0xFF050A1C), Color(0xFF101A3C), Color(0xFF262658)],
    dunes: [Color(0xFF30316A), Color(0xFF1F2049), Color(0xFF111230)],
    crest: Color(0xFFA9B6F0),
    palm: Color(0xFF0C0D22),
    ink: Color(0xFFEEF3FF),
    soft: Color(0xFFC3CDEB),
    track: Color(0x2EFFFFFF),
    bar: [Color(0xFF7FA8FF), Color(0xFFB88CFF), Color(0xFF5FE0E6)],
    edge: Color(0xFF070816),
    shade: Color(0xB3101433),
  );
}

/// The guest's membership card, drawn as the desert at Al Marmoom: dusk dunes traced in glowing
/// gold under a banded sun (Gold), moonlit dunes (Platinum), or a starry night (Diamond), with palms on the horizon.
///
/// It is built like a real card: a darker edge shows its thickness and two shadows lift it off
/// the page. It flips up into place, then floats a little; the dunes drift slowly, the sun
/// breathes, the moon glows, stars twinkle and a shooting star crosses the Diamond sky. All of
/// it holds still while scrolling and when the phone asks for less motion.
class TierCard extends StatefulWidget {
  const TierCard({
    super.key,
    required this.sky,
    required this.tierLabel,
    required this.name,
    required this.points,
    required this.walletAed,
    required this.progress,
    required this.nextLabel,
  });

  final TierSky sky;

  /// "Gold", "Platinum" or "Diamond".
  final String tierLabel;
  final String name;
  final int points;
  final int walletAed;

  /// Progress to the next tier, 0 to 1.
  final double progress;

  /// e.g. "740 to Platinum", or "Top tier".
  final String nextLabel;

  static const height = 178.0;
  static const radius = 24.0;

  /// How thick the card looks: the edge below its face.
  static const thickness = 4.0;

  @override
  State<TierCard> createState() => _TierCardState();
}

class _TierCardState extends State<TierCard> with SingleTickerProviderStateMixin, AmbientLoop {
  @override
  Duration get loopDuration => const Duration(seconds: 12);

  _Scene get _scene => switch (widget.sky) {
    TierSky.goldenHour => _Scene.goldenHour,
    TierSky.moonlight => _Scene.moonlight,
    TierSky.starryNight => _Scene.starryNight,
  };

  @override
  Widget build(BuildContext context) {
    final s = _scene;
    final r = BorderRadius.circular(TierCard.radius);
    final still = MediaQuery.disableAnimationsOf(context);

    final face = ClipRRect(
      borderRadius: r,
      child: SizedBox(
        height: TierCard.height,
        child: Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: loop,
                  builder: (context, _) => CustomPaint(painter: _DesertPainter(loop.value, widget.sky, s)),
                ),
              ),
            ),
            _Face(card: widget, scene: s),
          ],
        ),
      ),
    );

    // The card itself: its edge peeks out below the face, and two shadows lift it.
    final card = Padding(
      padding: const EdgeInsets.only(bottom: TierCard.thickness),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            top: TierCard.thickness,
            bottom: -TierCard.thickness,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: s.edge,
                borderRadius: r,
                boxShadow: [
                  const BoxShadow(color: Color(0x33000000), offset: Offset(0, 3), blurRadius: 6),
                  BoxShadow(color: s.shade, offset: const Offset(0, 20), blurRadius: 34, spreadRadius: -16),
                ],
              ),
            ),
          ),
          face,
        ],
      ),
    );

    // A slow float; the face is not rebuilt, only moved.
    final floating = AnimatedBuilder(
      animation: loop,
      child: card,
      builder: (context, child) {
        final a = 2 * math.pi * loop.value;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..translateByDouble(0, -2 * math.sin(a * 2), 0, 1)
            ..rotateX(0.025 * math.sin(a * 2))
            ..rotateY(0.035 * math.sin(a * 3 + 1)),
          child: child,
        );
      },
    );

    return Semantics(
      container: true,
      label:
          '${widget.tierLabel} member card. ${widget.name}. ${_group(widget.points)} points. '
          'Wallet AED ${_group(widget.walletAed)}. ${widget.nextLabel}.',
      child: ExcludeSemantics(
        // It flips up into place when it first appears.
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: still ? 1 : 0, end: 1),
          duration: const Duration(milliseconds: 950),
          curve: Curves.easeOutBack,
          child: floating,
          builder: (context, t, child) => Opacity(
            opacity: t.clamp(0.0, 1.0),
            child: Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0015)
                ..rotateX((1 - t) * 0.9)
                ..scaleByDouble(0.92 + 0.08 * t, 0.92 + 0.08 * t, 1, 1),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

String _group(int n) => n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

/// Everything printed on the card: brand line, tier, logo, points, wallet, progress and name.
class _Face extends StatelessWidget {
  const _Face({required this.card, required this.scene});
  final TierCard card;
  final _Scene scene;

  @override
  Widget build(BuildContext context) {
    final s = scene;
    const lift = [Shadow(color: Color(0x66000000), offset: Offset(0, 1), blurRadius: 4)];
    final small = OasisText.micro.copyWith(color: s.soft, fontSize: 10, letterSpacing: 0.8, shadows: lift);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 15, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AL MARMOOM OASIS · MEMBER',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: small.copyWith(letterSpacing: 1.4),
                    ),
                    const SizedBox(height: 3),
                    _TierName(label: card.tierLabel, scene: s, shadows: lift),
                  ],
                ),
              ),
              const OasisLogoMark(size: 30, onDark: true),
            ],
          ),
          const Spacer(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: CountUpText(
                          value: card.points,
                          format: _group,
                          style: OasisText.number.copyWith(
                            fontSize: 34,
                            height: 1,
                            letterSpacing: -0.8,
                            color: s.ink,
                            shadows: lift,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'pts',
                      style: OasisText.label.copyWith(fontSize: 12, color: s.soft, shadows: lift),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('WALLET', style: small),
                  Text(
                    'AED ${_group(card.walletAed)}',
                    style: OasisText.number.copyWith(fontSize: 15, color: s.ink, shadows: lift),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          _Progress(value: card.progress, scene: s),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(card.name.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: small),
              ),
              const SizedBox(width: 8),
              Text(card.nextLabel.toUpperCase(), style: small),
            ],
          ),
        ],
      ),
    );
  }
}

/// The tier's name; on Gold it is set in a gold foil gradient.
class _TierName extends StatelessWidget {
  const _TierName({required this.label, required this.scene, required this.shadows});
  final String label;
  final _Scene scene;
  final List<Shadow> shadows;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      maxLines: 1,
      style: OasisText.h2.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.2,
        color: scene.goldLines ? Colors.white : scene.ink,
        shadows: scene.goldLines ? null : shadows,
      ),
    );
    if (!scene.goldLines) return text;
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (b) => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFF1C2), Color(0xFFF6DC98), Color(0xFFD9A94E), Color(0xFFFFE3A0)],
      ).createShader(b),
      child: text,
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.value, required this.scene});
  final double value;
  final _Scene scene;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: SizedBox(
        height: 4,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: scene.track),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value.clamp(0, 1)),
              duration: OasisMotion.countUp * 1.4,
              curve: OasisMotion.ease,
              builder: (context, v, _) => FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: v,
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: LinearGradient(colors: scene.bar)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A star: where it sits (0 to 1 of the card), how big, and when it twinkles.
typedef _Star = ({double x, double y, double r, double phase});

/// Stars, made once with a fixed seed so they never jump between frames.
final List<_Star> _stars = () {
  final rnd = math.Random(7);
  return [
    for (var i = 0; i < 70; i++)
      (
        x: rnd.nextDouble(),
        y: rnd.nextDouble() * 0.7,
        r: 0.4 + rnd.nextDouble() * (i % 9 == 0 ? 1.3 : 0.7),
        phase: rnd.nextDouble(),
      ),
  ];
}();

/// The whole scene, from the loop's value [t]: sky, sun, moon or stars, three drifting dune
/// layers with lit crests, palms on the horizon, and a scrim where the text needs it.
class _DesertPainter extends CustomPainter {
  const _DesertPainter(this.t, this.sky, this.s);
  final double t;
  final TierSky sky;
  final _Scene s;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final a = 2 * math.pi * t;
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(rect.topCenter, Offset(w / 2, h * 0.72), s.sky, [
          for (var i = 0; i < s.sky.length; i++) i / (s.sky.length - 1),
        ]),
    );

    switch (sky) {
      case TierSky.goldenHour:
        _rays(canvas, Offset(w * 0.72, h * 0.4), a);
        _sun(canvas, Offset(w * 0.72, h * 0.4), a);
      case TierSky.moonlight:
        _starsLayer(canvas, size, 0.35, 18);
        _moon(canvas, Offset(w * 0.7, h * (0.3 + 0.015 * math.sin(a))), a);
      case TierSky.starryNight:
        _milkyWay(canvas, size);
        _starsLayer(canvas, size, 1, _stars.length);
        _shootingStar(canvas, size);
    }

    // Three dune layers, back to front; nearer layers drift further, for depth.
    final crests = [0.56, 0.71, 0.86];
    for (var i = 0; i < 3; i++) {
      final dx = (6.0 + i * 5) * math.sin(a + i * 0.7);
      final path = _dune(w, h, h * crests[i], i, dx);
      canvas.drawPath(path, Paint()..color = s.dunes[i]);
      if (i == 0) _palms(canvas, w, h, dx);
      if (s.goldLines) {
        _contours(canvas, w, h * crests[i], i, dx);
        continue;
      }
      // The wind-lit crest along the top of each dune.
      canvas.drawPath(
        _duneTop(w, h * crests[i], i, dx),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..shader = ui.Gradient.linear(
            Offset.zero,
            Offset(w, 0),
            [s.crest.withValues(alpha: 0), s.crest.withValues(alpha: 0.55 - i * 0.12), s.crest.withValues(alpha: 0.1)],
            const [0, 0.6, 1],
          ),
      );
    }

    if (s.goldLines) _dust(canvas, size);

    // A soft shade on the left and at the foot, so the light text reads on any part of the sky.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, Offset(w * 0.7, 0), const [Color(0x59000000), Color(0x00000000)]),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.62, w, h * 0.38),
      Paint()
        ..shader = ui.Gradient.linear(Offset(0, h * 0.62), Offset(0, h), const [Color(0x00000000), Color(0x4D000000)]),
    );

    // A thin inner rim, like a pressed card edge, kept faint so nothing glints.
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(0.5), const Radius.circular(TierCard.radius)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.white.withValues(alpha: 0.12),
    );
  }

  // The dune's top edge: a smooth wave through a few (x, rise) points; [i] picks the shape,
  // [dx] shifts it sideways. Each segment eases flat at both ends, like a wind-shaped crest.
  Path _duneTop(double w, double y, int i, double dx) {
    const shapes = [
      [(-0.1, 0.0), (0.2, -0.06), (0.45, 0.05), (0.72, -0.09), (1.1, 0.02)],
      [(-0.1, 0.03), (0.25, -0.07), (0.52, 0.05), (0.8, -0.04), (1.1, 0.03)],
      [(-0.1, -0.02), (0.3, 0.05), (0.62, -0.05), (0.9, 0.03), (1.1, 0.0)],
    ];
    const amp = 110.0;
    final pts = [for (final (x, rise) in shapes[i]) Offset(w * x + dx, y + rise * amp)];
    final p = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var j = 1; j < pts.length; j++) {
      final a = pts[j - 1], b = pts[j];
      final mx = (a.dx + b.dx) / 2;
      p.cubicTo(mx, a.dy, mx, b.dy, b.dx, b.dy);
    }
    return p;
  }

  Path _dune(double w, double h, double y, int i, double dx) {
    return _duneTop(w, y, i, dx)
      ..lineTo(w + 40, h)
      ..lineTo(-40, h)
      ..close();
  }

  // Two date palms on the far dune: the oasis on the horizon.
  void _palms(Canvas canvas, double w, double h, double dx) {
    final paint = Paint()..color = s.palm;
    for (final (x, size) in [(0.47, 34.0), (0.52, 26.0), (0.555, 19.0)]) {
      final base = Offset(w * x + dx, h * 0.6);
      final top = base + Offset(size * 0.12, -size);
      canvas.drawPath(
        Path()
          ..moveTo(base.dx - size * 0.05, base.dy)
          ..quadraticBezierTo(base.dx + size * 0.01, base.dy - size * 0.5, top.dx - size * 0.03, top.dy)
          ..lineTo(top.dx + size * 0.04, top.dy)
          ..quadraticBezierTo(base.dx + size * 0.1, base.dy - size * 0.5, base.dx + size * 0.07, base.dy)
          ..close(),
        paint,
      );
      for (final ang in [-2.85, -2.4, -1.9, -1.25, -0.75, -0.3]) {
        final tip = top + Offset(math.cos(ang), math.sin(ang) + 0.7) * size * 0.6;
        final mid = Offset.lerp(top, tip, 0.5)! + Offset(0, -size * 0.14);
        canvas.drawPath(
          Path()
            ..moveTo(top.dx, top.dy)
            ..quadraticBezierTo(mid.dx, mid.dy - size * 0.08, tip.dx, tip.dy)
            ..quadraticBezierTo(mid.dx, mid.dy + size * 0.1, top.dx, top.dy)
            ..close(),
          paint,
        );
      }
    }
  }

  // The dusk sun: a big glow that breathes, and a disc cut by bands that slide down slowly,
  // like a sun setting through heat haze.
  void _sun(Canvas canvas, Offset c, double a) {
    final glow = 70 + 8 * math.sin(a * 2);
    canvas.drawCircle(
      c,
      glow * 1.8,
      Paint()..shader = ui.Gradient.radial(c, glow * 1.8, const [Color(0x66FF8A3C), Color(0x00FF8A3C)]),
    );
    canvas.drawCircle(
      c,
      glow,
      Paint()..shader = ui.Gradient.radial(c, glow, const [Color(0x99FFD27A), Color(0x00FFD27A)]),
    );
    const r = 34.0;
    var disc = Path()..addOval(Rect.fromCircle(center: c, radius: r));
    final slide = (t * 4 % 1) * 7;
    for (var k = 0; k < 6; k++) {
      final y = c.dy + 2 + k * 7 + slide;
      final gap = 0.8 + k * 0.7;
      disc = Path.combine(PathOperation.difference, disc, Path()..addRect(Rect.fromLTWH(c.dx - r, y, r * 2, gap)));
    }
    canvas.drawPath(
      disc,
      Paint()
        ..shader = ui.Gradient.linear(
          c - const Offset(0, r),
          c + const Offset(0, r),
          const [Color(0xFFFFF6D2), Color(0xFFFFD27A), Color(0xFFFF8A3C)],
          const [0, 0.5, 1],
        ),
    );
  }

  // Soft light rays fanning out from the sun, turning very slowly.
  void _rays(Canvas canvas, Offset c, double a) {
    final paint = Paint()..color = const Color(0x14FFE2A6);
    for (var k = 0; k < 14; k++) {
      final ang = a / 6 + k * math.pi / 7;
      final p = Path()
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + math.cos(ang - 0.05) * 260, c.dy + math.sin(ang - 0.05) * 260)
        ..lineTo(c.dx + math.cos(ang + 0.05) * 260, c.dy + math.sin(ang + 0.05) * 260)
        ..close();
      canvas.drawPath(p, paint);
    }
  }

  // Gold contour lines on a dark dune: a glowing crest, then fainter lines below it, like a
  // topographic map lit from within.
  void _contours(Canvas canvas, double w, double y, int i, double dx) {
    final fade = ui.Gradient.linear(
      Offset.zero,
      Offset(w, 0),
      [s.crest.withValues(alpha: 0.15), s.crest, s.crest.withValues(alpha: 0.35)],
      const [0, 0.65, 1],
    );
    canvas.drawPath(
      _duneTop(w, y, i, dx),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..shader = fade
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    for (var k = 0; k < 4; k++) {
      canvas.drawPath(
        _duneTop(w, y + k * 6.0, i, dx * (1 - k * 0.1)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = k == 0 ? 1.2 : 0.6
          ..color = s.crest.withValues(alpha: (k == 0 ? 0.95 : 0.4 - k * 0.08) * (1 - i * 0.15)),
      );
    }
  }

  // Gold dust rising slowly through the warm air, each mote twinkling.
  void _dust(Canvas canvas, Size size) {
    final paint = Paint();
    for (final st in _stars.take(28)) {
      final rise = (st.phase + t * 2) % 1;
      final x = st.x * size.width + 6 * math.sin(2 * math.pi * (t * 3 + st.phase));
      final y = size.height * (1.02 - rise * 1.1);
      final tw = 0.5 + 0.5 * math.sin(2 * math.pi * (t * 5 + st.phase));
      paint.color = const Color(0xFFFFD98A).withValues(alpha: (0.25 + 0.6 * tw) * math.sin(math.pi * rise));
      canvas.drawCircle(Offset(x, y), st.r * 0.9, paint);
    }
  }

  // A crescent moon with a soft halo.
  void _moon(Canvas canvas, Offset c, double a) {
    final halo = 46 + 3 * math.sin(a * 2);
    canvas.drawCircle(
      c,
      halo,
      Paint()..shader = ui.Gradient.radial(c, halo, const [Color(0x40F1F4FA), Color(0x00F1F4FA)]),
    );
    final disc = Path()..addOval(Rect.fromCircle(center: c, radius: 16));
    final bite = Path()..addOval(Rect.fromCircle(center: c + const Offset(7, -5), radius: 14.5));
    canvas.drawPath(Path.combine(PathOperation.difference, disc, bite), Paint()..color = const Color(0xFFF3F5F9));
  }

  void _starsLayer(Canvas canvas, Size size, double strength, int count) {
    final paint = Paint();
    for (final st in _stars.take(count)) {
      final tw = 0.5 + 0.5 * math.sin(2 * math.pi * (t * 3 + st.phase));
      paint.color = Colors.white.withValues(alpha: strength * (0.25 + 0.75 * tw) * (st.r > 1 ? 1 : 0.7));
      canvas.drawCircle(Offset(st.x * size.width, st.y * size.height), st.r, paint);
      if (st.r > 1.2) {
        // The brightest stars carry a small four-point sparkle.
        final c = Offset(st.x * size.width, st.y * size.height);
        final l = st.r * (2 + 2 * tw);
        final line = Paint()
          ..color = Colors.white.withValues(alpha: strength * 0.6 * tw)
          ..strokeWidth = 0.7;
        canvas.drawLine(c - Offset(l, 0), c + Offset(l, 0), line);
        canvas.drawLine(c - Offset(0, l), c + Offset(0, l), line);
      }
    }
  }

  // A faint band of the Milky Way across the Diamond sky.
  void _milkyWay(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width * 0.62, size.height * 0.3);
    canvas.rotate(-0.45);
    final band = Rect.fromCenter(center: Offset.zero, width: size.width * 1.4, height: 56);
    canvas.drawOval(
      band,
      Paint()
        ..shader = ui.Gradient.linear(
          band.topCenter,
          band.bottomCenter,
          const [Color(0x00A98BE8), Color(0x2EA98BE8), Color(0x267FB2F0), Color(0x007FB2F0)],
          const [0, 0.45, 0.6, 1],
        )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.restore();
  }

  // Once a loop, a shooting star crosses the upper sky.
  void _shootingStar(Canvas canvas, Size size) {
    final k = ((t - 0.4) / 0.08).clamp(0.0, 1.0);
    if (k == 0 || k == 1) return;
    final start = Offset(size.width * 0.35, size.height * 0.08);
    final end = Offset(size.width * 0.62, size.height * 0.34);
    final head = Offset.lerp(start, end, Curves.easeIn.transform(k))!;
    final tail = Offset.lerp(start, head, 0.45)!;
    canvas.drawLine(
      tail,
      head,
      Paint()
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.linear(tail, head, [
          Colors.white.withValues(alpha: 0),
          Colors.white.withValues(alpha: 0.9 * (1 - k)),
        ]),
    );
  }

  @override
  bool shouldRepaint(_DesertPainter old) => old.t != t || old.sky != sky;
}
