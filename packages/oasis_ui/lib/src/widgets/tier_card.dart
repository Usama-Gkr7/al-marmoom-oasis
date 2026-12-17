import 'dart:math' as math;
import 'dart:ui' as ui show Gradient;

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'brand.dart';
import 'motion.dart';
import 'numbers.dart';

/// The metal of a membership card, one per loyalty tier.
enum TierMetal { gold, platinum, diamond }

/// Colours of one metal: the polished bands, the engraved ink, its lit and shaded edges, and the
/// darker edge that shows the card's thickness.
class _Metal {
  const _Metal({
    required this.bands,
    required this.ink,
    required this.soft,
    required this.engrave,
    required this.highlight,
    required this.shade,
    required this.track,
    required this.edge,
    this.dark = false,
  });

  final List<Color> bands;
  final Color ink;
  final Color soft;
  final Color engrave;
  final Color highlight;
  final Color shade;
  final Color track;
  final Color edge;
  final bool dark;

  static const gold = _Metal(
    bands: [
      Color(0xFF7A4C0F),
      Color(0xFFD6A548),
      Color(0xFFFFF1C2),
      Color(0xFFE2B356),
      Color(0xFF94621A),
      Color(0xFFF0CB74),
      Color(0xFFA87425),
    ],
    ink: Color(0xFF2A1A04),
    soft: Color(0xFF4A300A),
    engrave: Color(0xFF5A3B0C),
    highlight: Color(0x8CFFFFFF),
    shade: Color(0xBF785010),
    track: Color(0x383C2406),
    edge: Color(0xFF6B4210),
  );

  static const platinum = _Metal(
    bands: [
      Color(0xFF5E636B),
      Color(0xFFBFC5CE),
      Color(0xFFFAFBFD),
      Color(0xFFAAB1BB),
      Color(0xFF6E747D),
      Color(0xFFDFE3EA),
      Color(0xFF8C929B),
    ],
    ink: Color(0xFF14171C),
    soft: Color(0xFF2B3037),
    engrave: Color(0xFF3A3F47),
    highlight: Color(0xB3FFFFFF),
    shade: Color(0x99232832),
    track: Color(0x3314171C),
    edge: Color(0xFF4A4F57),
  );

  static const diamond = _Metal(
    bands: [Color(0xFF101A2A), Color(0xFF223652), Color(0xFF0C1320)],
    ink: Color(0xFFEAF4FF),
    soft: Color(0xFFB4CBEA),
    engrave: Color(0xFFCFE2FF),
    highlight: Color(0x59FFFFFF),
    shade: Color(0xCC142850),
    track: Color(0x24FFFFFF),
    edge: Color(0xFF050A12),
    dark: true,
  );
}

/// A solid metal membership card in the offers carousel's shape: Gold, Platinum or Diamond.
///
/// It is built like a real card: a darker edge shows its thickness and two shadows lift it off
/// the page. Engraved guilloche lines, a rosette, dune contours and microtext sit under the
/// guest's points; Diamond is cut into crystal facets with a prism of colour that turns slowly.
/// The palm mark sits unchanged in a black enamel medallion.
///
/// Motion: the card flips up into place, then floats and tilts a little, a light moves over the
/// metal, glints twinkle and a shine sweeps across. All of it holds still while scrolling and when
/// the phone asks for less motion.
class TierCard extends StatefulWidget {
  const TierCard({
    super.key,
    required this.metal,
    required this.tierLabel,
    required this.name,
    required this.points,
    required this.walletAed,
    required this.progress,
    required this.nextLabel,
  });

  final TierMetal metal;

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
  Duration get loopDuration => const Duration(seconds: 8);

  _Metal get _m => switch (widget.metal) {
    TierMetal.gold => _Metal.gold,
    TierMetal.platinum => _Metal.platinum,
    TierMetal.diamond => _Metal.diamond,
  };

  @override
  Widget build(BuildContext context) {
    final m = _m;
    final r = BorderRadius.circular(TierCard.radius);
    final still = MediaQuery.disableAnimationsOf(context);

    final face = ClipRRect(
      borderRadius: r,
      child: SizedBox(
        height: TierCard.height,
        child: Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(child: CustomPaint(painter: _MetalPainter(m))),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: loop,
                    builder: (context, _) => CustomPaint(painter: _LightPainter(loop.value, m)),
                  ),
                ),
              ),
            ),
            _Face(card: widget, metal: m),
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
                color: m.edge,
                borderRadius: r,
                boxShadow: [
                  const BoxShadow(color: Color(0x40000000), offset: Offset(0, 3), blurRadius: 6),
                  BoxShadow(color: m.shade, offset: const Offset(0, 22), blurRadius: 36, spreadRadius: -16),
                ],
              ),
            ),
          ),
          face,
        ],
      ),
    );

    // Float and tilt in 3D on the loop; the face is not rebuilt, only moved.
    final floating = AnimatedBuilder(
      animation: loop,
      child: card,
      builder: (context, child) {
        final a = 2 * math.pi * loop.value;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..translateByDouble(0, -2.5 * math.sin(a), 0, 1)
            ..rotateX(0.035 * math.sin(a))
            ..rotateY(0.05 * math.sin(a * 2 + 1)),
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

/// Everything printed on the card: tier, medallion, points, wallet, progress and name.
class _Face extends StatelessWidget {
  const _Face({required this.card, required this.metal});
  final TierCard card;
  final _Metal metal;

  @override
  Widget build(BuildContext context) {
    final m = metal;
    final engraved = m.dark
        ? const [Shadow(color: Color(0x99000000), offset: Offset(0, 1), blurRadius: 2)]
        : [Shadow(color: m.highlight, offset: const Offset(0, 1))];
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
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
                    _TierName(label: card.tierLabel.toUpperCase(), metal: m, shadows: engraved),
                    const SizedBox(height: 2),
                    Text(
                      'AL MARMOOM OASIS · MEMBER',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: OasisText.micro.copyWith(color: m.soft, letterSpacing: 1.4, fontSize: 10),
                    ),
                  ],
                ),
              ),
              _Medallion(diamond: m.dark),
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
                            color: m.ink,
                            shadows: engraved,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text('pts', style: OasisText.label.copyWith(fontSize: 12, color: m.soft)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('WALLET', style: OasisText.micro.copyWith(color: m.soft, fontSize: 10, letterSpacing: 0.8)),
                  Text(
                    'AED ${_group(card.walletAed)}',
                    style: OasisText.number.copyWith(fontSize: 15, color: m.ink, shadows: engraved),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          _Progress(value: card.progress, metal: m),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  card.name.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: OasisText.micro.copyWith(color: m.soft, fontSize: 10, letterSpacing: 0.6),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                card.nextLabel.toUpperCase(),
                style: OasisText.micro.copyWith(color: m.soft, fontSize: 10, letterSpacing: 0.6),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TierName extends StatelessWidget {
  const _TierName({required this.label, required this.metal, required this.shadows});
  final String label;
  final _Metal metal;
  final List<Shadow> shadows;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: OasisText.h2.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: 4.4,
        color: metal.dark ? Colors.white : metal.ink,
        shadows: metal.dark ? null : shadows,
      ),
    );
    if (!metal.dark) return text;
    // Diamond: an icy prism running through the letters.
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (b) => const LinearGradient(
        colors: [Color(0xFFCFE4FF), Color(0xFFFFFFFF), Color(0xFFE3D2FF), Color(0xFFC6F4F4), Color(0xFFFFFFFF)],
      ).createShader(b),
      child: text,
    );
  }
}

/// The palm mark, unchanged, in a small black enamel medallion with a bright rim.
class _Medallion extends StatelessWidget {
  const _Medallion({required this.diamond});
  final bool diamond;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.3, -0.4),
          colors: [Color(0xFF3A3A3A), OasisColors.panel],
          stops: [0, 0.7],
        ),
        border: Border.all(color: diamond ? const Color(0xB3CFE2FF) : const Color(0x8CFFFFFF), width: 2),
        boxShadow: const [
          BoxShadow(color: Color(0x33000000), spreadRadius: 1.5),
          BoxShadow(color: Color(0x59000000), offset: Offset(0, 3), blurRadius: 6),
        ],
      ),
      child: const OasisLogoMark(size: 30, onDark: true),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.value, required this.metal});
  final double value;
  final _Metal metal;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: SizedBox(
        height: 4,
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: metal.track)),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value.clamp(0, 1)),
              duration: OasisMotion.countUp * 1.4,
              curve: OasisMotion.ease,
              builder: (context, v, _) => FractionallySizedBox(
                widthFactor: v,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: metal.dark ? null : metal.ink,
                    gradient: metal.dark
                        ? const LinearGradient(colors: [Color(0xFF8FB8F0), Color(0xFFC7A2F2), Color(0xFF86E0E3)])
                        : null,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The metal itself, painted once: polished bands, brushed grain (crystal facets on Diamond),
/// engraved watermarks, a fine double rim and a bevel.
class _MetalPainter extends CustomPainter {
  const _MetalPainter(this.m);
  final _Metal m;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Bands at 115°, like light running across a polished card.
    final a = (115 - 90) * math.pi / 180;
    final d = Offset(math.cos(a), math.sin(a)) * size.width / 2;
    final n = m.bands.length;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(rect.center - d, rect.center + d, m.bands, [
          for (var i = 0; i < n; i++) i / (n - 1),
        ]),
    );
    if (m.dark) {
      _facets(canvas, size);
    } else {
      // Brushed grain: fine near-vertical lines.
      final grain = Paint()..strokeWidth = 1;
      for (var x = -size.height * 0.4; x < size.width; x += 3) {
        grain.color = ((x / 3).round().isEven) ? const Color(0x0FFFFFFF) : const Color(0x09000000);
        canvas.drawLine(Offset(x, size.height), Offset(x + size.height * 0.36, 0), grain);
      }
    }
    _watermarks(canvas, size);
    // A fine double rim, inset like a stamped edge.
    final inner = RRect.fromRectAndRadius(rect.deflate(6.5), const Radius.circular(TierCard.radius - 6));
    canvas.drawRRect(
      inner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = m.dark ? const Color(0x8CBEDCFF) : m.highlight,
    );
    canvas.drawRRect(
      inner.deflate(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = m.engrave.withValues(alpha: m.dark ? 0.16 : 0.22),
    );
    // Lit top edge, shaded bottom edge: a bevel round the face.
    final outer = RRect.fromRectAndRadius(rect.deflate(0.75), const Radius.circular(TierCard.radius));
    canvas.drawRRect(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..shader = ui.Gradient.linear(
          rect.topCenter,
          rect.bottomCenter,
          [
            m.dark ? const Color(0x99DCEBFF) : const Color(0xE6FFFFFF),
            const Color(0x00FFFFFF),
            m.shade.withValues(alpha: 0.6),
          ],
          [0, 0.45, 1],
        ),
    );
  }

  /// Diamond: the face cut into crystal facets, each catching a little more or less light.
  void _facets(Canvas canvas, Size size) {
    final rnd = math.Random(11);
    const cols = 9;
    const rows = 4;
    final cw = size.width / cols;
    final rh = size.height / rows;
    final pts = [
      for (var y = 0; y <= rows; y++)
        [
          for (var x = 0; x <= cols; x++)
            Offset(
              x * cw + ((x > 0 && x < cols) ? (rnd.nextDouble() - 0.5) * cw * 0.7 : 0),
              y * rh + ((y > 0 && y < rows) ? (rnd.nextDouble() - 0.5) * rh * 0.7 : 0),
            ),
        ],
    ];
    const tints = [Color(0xFFBFD8FF), Color(0xFFE6D6FF), Color(0xFFC8F2F2), Color(0xFFFFFFFF)];
    final fill = Paint();
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = const Color(0x2ECFE2FF);
    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < cols; x++) {
        final p00 = pts[y][x], p10 = pts[y][x + 1], p01 = pts[y + 1][x], p11 = pts[y + 1][x + 1];
        for (final tri in [
          [p00, p10, p11],
          [p00, p11, p01],
        ]) {
          // Brighter towards the top right, where the light comes from.
          final c = (tri[0] + tri[1] + tri[2]) / 3;
          final lit = 0.35 + 0.65 * (c.dx / size.width) * (1 - c.dy / size.height);
          final alpha = (0.03 + rnd.nextDouble() * 0.11) * (0.5 + lit);
          fill.color = tints[rnd.nextInt(tints.length)].withValues(alpha: alpha);
          final path = Path()..addPolygon(tri, true);
          canvas.drawPath(path, fill);
          canvas.drawPath(path, edge);
        }
      }
    }
  }

  void _watermarks(Canvas canvas, Size size) {
    final k = m.dark ? 0.5 : 0.32;
    final w = size.width;
    final h = size.height;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..color = m.engrave.withValues(alpha: k * 0.9)
      ..strokeWidth = 0.7;
    // Guilloche: interlaced waves across the middle of the card.
    for (var j = 0; j < 9; j++) {
      final p = Path();
      for (var x = -10.0; x <= w + 10; x += 6) {
        final y = h * 0.54 + j * 7 + math.sin(x / 22 + j * 0.7) * 14 + math.sin(x / 9 + j) * 3;
        x == -10 ? p.moveTo(x, y) : p.lineTo(x, y);
      }
      canvas.drawPath(p, line);
    }
    // Rosette, like the security seal on a banknote.
    line
      ..color = m.engrave.withValues(alpha: k * 0.8)
      ..strokeWidth = 0.55;
    final c = Offset(w * 0.79, h * 0.55);
    for (var j = 0; j < 18; j++) {
      final turn = j * math.pi / 18;
      final p = Path();
      for (var t = 0; t <= 360; t += 6) {
        final rad = t * math.pi / 180;
        final rr = 34 + 10 * math.cos(6 * rad);
        final pt = c + Offset(rr * math.cos(rad + turn), rr * math.sin(rad + turn) * 0.9);
        t == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
      }
      canvas.drawPath(p..close(), line);
    }
    // Two dune contours along the bottom.
    line
      ..color = m.engrave.withValues(alpha: k)
      ..strokeWidth = 1;
    for (final (y0, y1) in [(0.84, 0.80), (0.91, 0.86)]) {
      canvas.drawPath(
        Path()
          ..moveTo(-5, h * y0)
          ..quadraticBezierTo(w * 0.14, h * y1 - 12, w * 0.29, h * y0 - 4)
          ..quadraticBezierTo(w * 0.45, h * y1 + 6, w * 0.6, h * y0 - 6)
          ..quadraticBezierTo(w * 0.8, h * y1 - 4, w + 5, h * y0),
        line,
      );
    }
    // Microtext: the name of the place, repeated in a hairline band.
    final micro = TextPainter(
      text: TextSpan(
        text: 'AL MARMOOM OASIS · AL QUDRA · ' * 10,
        style: OasisText.micro.copyWith(
          fontSize: 5.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: m.engrave.withValues(alpha: k * 1.3),
        ),
      ),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout();
    micro.paint(canvas, Offset(0, h * 0.4));
  }

  @override
  bool shouldRepaint(_MetalPainter old) => old.m != m;
}

/// The living light on the metal, from the loop's value [t]: a soft light that drifts over the
/// face, glints that twinkle, a shine that sweeps across once a loop, and on Diamond a prism of
/// colour that turns slowly.
class _LightPainter extends CustomPainter {
  const _LightPainter(this.t, this.m);
  final double t;
  final _Metal m;

  // (x, y, size, phase) of the glints; Diamond gets them all, the metals the first three.
  static const _glints = [
    (0.86, 0.18, 7.0, 0.0),
    (0.18, 0.30, 5.0, 0.4),
    (0.62, 0.78, 6.0, 0.7),
    (0.42, 0.14, 4.5, 0.2),
    (0.94, 0.62, 5.5, 0.55),
    (0.08, 0.70, 4.0, 0.85),
    (0.70, 0.36, 3.5, 0.3),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final a = 2 * math.pi * t;
    if (m.dark) {
      // The prism: a ring of soft colour that turns once a loop.
      canvas.drawRect(
        rect,
        Paint()
          ..blendMode = BlendMode.screen
          ..shader = ui.Gradient.sweep(
            Offset(size.width * (0.7 + 0.08 * math.sin(a)), size.height * 0.25),
            const [
              Color(0x668CBEFF),
              Color(0x59C896FF),
              Color(0x5978E6E6),
              Color(0x73FFFFFF),
              Color(0x59FFC8E6),
              Color(0x668CBEFF),
            ],
            null,
            TileMode.clamp,
            a,
            a + 2 * math.pi,
          ),
      );
    }
    // A soft light drifting over the face in a slow figure of eight.
    final light = Offset(size.width * (0.5 + 0.38 * math.sin(a)), size.height * (0.35 + 0.25 * math.sin(2 * a)));
    final r = size.width * 0.55;
    canvas.drawCircle(
      light,
      r,
      Paint()
        ..blendMode = BlendMode.softLight
        ..shader = ui.Gradient.radial(light, r, [
          Colors.white.withValues(alpha: m.dark ? 0.35 : 0.55),
          Colors.white.withValues(alpha: 0),
        ]),
    );
    // Glints: four-point stars, two slow twinkles each per loop.
    final count = m.dark ? _glints.length : 3;
    for (var i = 0; i < count; i++) {
      final (x, y, s, phase) = _glints[i];
      final k = math.max(0.0, math.sin(2 * math.pi * (t * 2 + phase)));
      if (k < 0.05) continue;
      final c = Offset(size.width * x, size.height * y);
      final len = s * (0.5 + 0.8 * k);
      final star = Path()
        ..moveTo(c.dx, c.dy - len)
        ..quadraticBezierTo(c.dx, c.dy, c.dx + len, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + len)
        ..quadraticBezierTo(c.dx, c.dy, c.dx - len, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - len);
      canvas.drawPath(star, Paint()..color = Colors.white.withValues(alpha: 0.85 * k));
      canvas.drawCircle(c, len * 0.9, Paint()..color = Colors.white.withValues(alpha: 0.18 * k));
    }
    // The shine: a bright band that crosses the card in the last third of each loop.
    final s = ((t - 0.66) / 0.34).clamp(0.0, 1.0);
    if (s > 0 && s < 1) {
      final x = -0.4 * size.width + Curves.easeInOut.transform(s) * 1.8 * size.width;
      final band = size.width * 0.3;
      canvas.save();
      canvas.translate(x, 0);
      canvas.skew(-0.36, 0);
      final glint = m.dark ? const Color(0x99C8E6FF) : const Color(0xB3FFFFFF);
      canvas.drawRect(
        Rect.fromLTWH(0, -size.height * 0.2, band, size.height * 1.4),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset.zero,
            Offset(band, 0),
            [glint.withValues(alpha: 0), glint, glint.withValues(alpha: 0)],
            [0, 0.5, 1],
          ),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_LightPainter old) => old.t != t || old.m != m;
}
