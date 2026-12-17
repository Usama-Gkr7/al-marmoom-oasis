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

/// Colours of one metal: the polished bands, the engraved ink, and its lit and shaded edges.
class _Metal {
  const _Metal({
    required this.bands,
    required this.ink,
    required this.soft,
    required this.engrave,
    required this.highlight,
    required this.shade,
    required this.track,
    this.dark = false,
  });

  final List<Color> bands;
  final Color ink;
  final Color soft;
  final Color engrave;
  final Color highlight;
  final Color shade;
  final Color track;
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
  );

  static const diamond = _Metal(
    bands: [Color(0xFF0E1622), Color(0xFF1C2B40), Color(0xFF0B111A)],
    ink: Color(0xFFEAF4FF),
    soft: Color(0xFFA9C2E2),
    engrave: Color(0xFFBFD6F5),
    highlight: Color(0x40FFFFFF),
    shade: Color(0x80000000),
    track: Color(0x24FFFFFF),
    dark: true,
  );
}

/// A solid metal membership card in the offers carousel's shape: Gold, Platinum or Diamond.
/// Engraved guilloche lines, a rosette, dune contours and microtext sit under the guest's points,
/// wallet balance and progress; the palm mark sits unchanged in a black enamel medallion, and a
/// slow shine passes across the metal.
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

  @override
  State<TierCard> createState() => _TierCardState();
}

class _TierCardState extends State<TierCard> with SingleTickerProviderStateMixin, AmbientLoop {
  @override
  Duration get loopDuration => const Duration(seconds: 5);

  _Metal get _m => switch (widget.metal) {
    TierMetal.gold => _Metal.gold,
    TierMetal.platinum => _Metal.platinum,
    TierMetal.diamond => _Metal.diamond,
  };

  static String _group(int n) => n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

  @override
  Widget build(BuildContext context) {
    final m = _m;
    final r = BorderRadius.circular(TierCard.radius);
    final engraved = m.dark ? null : [Shadow(color: m.highlight, offset: const Offset(0, 1))];
    return Semantics(
      container: true,
      label:
          '${widget.tierLabel} member card. ${widget.name}. ${_group(widget.points)} points. '
          'Wallet AED ${_group(widget.walletAed)}. ${widget.nextLabel}.',
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: r,
            boxShadow: [
              BoxShadow(
                color: m.dark ? const Color(0xCC142850) : m.shade,
                offset: const Offset(0, 20),
                blurRadius: 34,
                spreadRadius: -18,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: r,
            child: SizedBox(
              height: TierCard.height,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: RepaintBoundary(child: CustomPaint(painter: _MetalPainter(m))),
                  ),
                  // The shine: a soft band that crosses the card in the last part of each loop.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedBuilder(
                        animation: loop,
                        builder: (context, _) {
                          final t = ((loop.value - 0.6) / 0.4).clamp(0.0, 1.0);
                          if (t <= 0 || t >= 1) return const SizedBox.shrink();
                          return CustomPaint(painter: _ShinePainter(Curves.easeInOut.transform(t), m.dark));
                        },
                      ),
                    ),
                  ),
                  Padding(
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
                                  _TierName(label: widget.tierLabel.toUpperCase(), metal: m, shadows: engraved),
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
                            const _Medallion(),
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
                                        value: widget.points,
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
                                Text(
                                  'WALLET',
                                  style: OasisText.micro.copyWith(color: m.soft, fontSize: 10, letterSpacing: 0.8),
                                ),
                                Text(
                                  'AED ${_group(widget.walletAed)}',
                                  style: OasisText.number.copyWith(fontSize: 15, color: m.ink),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _Progress(value: widget.progress, metal: m),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.name.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: OasisText.micro.copyWith(color: m.soft, fontSize: 10, letterSpacing: 0.6),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              widget.nextLabel.toUpperCase(),
                              style: OasisText.micro.copyWith(color: m.soft, fontSize: 10, letterSpacing: 0.6),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TierName extends StatelessWidget {
  const _TierName({required this.label, required this.metal, required this.shadows});
  final String label;
  final _Metal metal;
  final List<Shadow>? shadows;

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
        shadows: shadows,
      ),
    );
    if (!metal.dark) return text;
    // Diamond: an icy rainbow running through the letters.
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (b) =>
          const LinearGradient(colors: [Color(0xFFDDEBFF), Color(0xFFFFFFFF), Color(0xFFE7D8FF), Color(0xFFCFF6F6)])
              .createShader(b),
      child: text,
    );
  }
}

/// The palm mark, unchanged, in a small black enamel medallion with a bright rim.
class _Medallion extends StatelessWidget {
  const _Medallion();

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
        border: Border.all(color: const Color(0x8CFFFFFF), width: 2),
        boxShadow: const [BoxShadow(color: Color(0x2E000000), spreadRadius: 1.5)],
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

/// The metal itself, painted once: polished bands, brushed grain, the iridescence on diamond,
/// engraved watermarks and a fine double rim.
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
      canvas.drawRect(
        rect,
        Paint()
          ..blendMode = BlendMode.screen
          ..shader = ui.Gradient.sweep(
            Offset(size.width * 0.78, size.height * 0.22),
            const [Color(0x598CBEFF), Color(0x4DC896FF), Color(0x4D78E6E6), Color(0x66FFFFFF), Color(0x598CBEFF)],
            null,
            TileMode.clamp,
            200 * math.pi / 180,
            200 * math.pi / 180 + 2 * math.pi,
          ),
      );
    }
    // Brushed grain: fine near-vertical lines.
    final grain = Paint()..strokeWidth = 1;
    for (var x = -size.height * 0.4; x < size.width; x += 3) {
      grain.color = ((x / 3).round().isEven) ? const Color(0x0FFFFFFF) : const Color(0x09000000);
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height * 0.36, 0), grain);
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
    if (!m.dark) {
      canvas.drawRRect(
        inner.deflate(1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = m.engrave.withValues(alpha: 0.22),
      );
    }
    // Lit top edge, shaded bottom edge.
    final outer = RRect.fromRectAndRadius(rect.deflate(0.5), const Radius.circular(TierCard.radius));
    canvas.drawRRect(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = ui.Gradient.linear(
          rect.topCenter,
          rect.bottomCenter,
          [m.highlight, const Color(0x00FFFFFF), m.shade.withValues(alpha: 0.5)],
          [0, 0.5, 1],
        ),
    );
  }

  void _watermarks(Canvas canvas, Size size) {
    final k = m.dark ? 0.42 : 0.32;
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

class _ShinePainter extends CustomPainter {
  const _ShinePainter(this.t, this.dark);
  final double t;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final x = -0.4 * size.width + t * 1.7 * size.width;
    final band = size.width * 0.28;
    canvas.save();
    canvas.translate(x, 0);
    canvas.skew(-0.36, 0);
    final glint = dark ? const Color(0x8CC8E6FF) : const Color(0x99FFFFFF);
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

  @override
  bool shouldRepaint(_ShinePainter old) => old.t != t;
}
