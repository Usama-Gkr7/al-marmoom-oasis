import 'dart:math' as math;
import 'dart:ui' as ui show Gradient;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'brand.dart';
import 'horizon_line.dart';
import 'motion.dart';
import 'numbers.dart';

/// The metal trim of a membership card, one per loyalty tier.
enum TierFinish { gold, platinum, diamond }

/// The colours of one trim: the metal (edge, chip, bar) and the tier name.
class _Trim {
  const _Trim({required this.metal, required this.name});

  /// Light to deep, for the edge, the chip and the progress bar.
  final List<Color> metal;
  final Color name;

  static const gold = _Trim(
    metal: [Color(0xFFF6DC98), Color(0xFFD9A94E), Color(0xFFB9852E), Color(0xFFF6DC98)],
    name: Color(0xFFE8C77E),
  );
  // Night: brushed gold with less contrast, so the trim reads as metal, not shine.
  static const matteGold = _Trim(
    metal: [Color(0xFFD9C08A), Color(0xFFC2A266), Color(0xFF9E8150), Color(0xFFD9C08A)],
    name: Color(0xFFD4BC88),
  );
  static const platinum = _Trim(
    metal: [Color(0xFFF4F6F9), Color(0xFFC3C8D0), Color(0xFF9AA1AB), Color(0xFFF4F6F9)],
    name: Color(0xFFDDE1E7),
  );
  static const diamond = _Trim(
    metal: [Color(0xFF8FB8F0), Color(0xFFC7A2F2), Color(0xFF86E0E3), Color(0xFF8FB8F0)],
    name: Color(0xFFC7D6FF),
  );
}

_Trim _trimFor(TierFinish finish) => switch (finish) {
  TierFinish.gold => OasisColors.isDark ? _Trim.matteGold : _Trim.gold,
  TierFinish.platinum => _Trim.platinum,
  TierFinish.diamond => _Trim.diamond,
};

/// The printing on the card: carbon (night) or white ceramic (day).
class _Ink {
  const _Ink({required this.ink, required this.soft, required this.track, required this.etched});
  final Color ink;
  final Color soft;
  final Color track;

  /// Laser-etched on carbon: a dark cut above, a faint lit lip below. Plain print on ceramic.
  final List<Shadow> etched;

  static const carbon = _Ink(
    ink: Color(0xFFF2F2F2),
    soft: Color(0xFF9A9A9A),
    track: Color(0x38FFFFFF),
    etched: [
      Shadow(color: Color(0xCC000000), offset: Offset(0, -1)),
      Shadow(color: Color(0x1FFFFFFF), offset: Offset(0, 1)),
    ],
  );
  static const ceramic = _Ink(ink: Color(0xFF111111), soft: Color(0xFF86847F), track: Color(0x14000000), etched: []);
}

/// The tier name on white ceramic: deep enough to read on white, still the tier's metal.
Color _ceramicName(TierFinish finish) => switch (finish) {
  TierFinish.gold => const Color(0xFFA47629),
  TierFinish.platinum => const Color(0xFF4A515B),
  TierFinish.diamond => const Color(0xFF5E68C2),
};

/// The guest's membership card: black carbon fibre for every tier on the dark theme, like a
/// private members' card, and white ceramic on the light theme, like a premium phone. On carbon
/// the tier shows in its metal trim: a thin edge, the chip, the bar and the name. On ceramic the
/// metal is in the edge, a thin inner frame, the name and the chip, and a soft shadow lifts the
/// white off the page.
///
/// It is built like a real card: a darker edge shows its thickness and two shadows lift it off
/// the page. It flips up into place, then floats a little; light travels slowly around the
/// metal edge and a soft sheen crosses the weave once a loop. All of it holds still while
/// scrolling and when the phone asks for less motion.
class TierCard extends StatefulWidget {
  const TierCard({
    super.key,
    required this.finish,
    required this.tierLabel,
    required this.name,
    required this.points,
    required this.walletAed,
    required this.progress,
    required this.nextLabel,
    this.flipIn = true,
  });

  final TierFinish finish;

  /// "Gold", "Platinum" or "Diamond".
  final String tierLabel;
  final String name;
  final int points;
  final int walletAed;

  /// Progress to the next tier, 0 to 1.
  final double progress;

  /// e.g. "740 to Platinum", or "Top tier".
  final String nextLabel;

  /// Whether the card flips up into place when it first appears. Off where it arrives by gliding
  /// in from another screen, so it does not turn over a second time.
  final bool flipIn;

  static const height = 178.0;
  static const radius = 16.0;

  /// The lettering colour of a tier's name, for showing tiers outside the card.
  static Color nameColor(TierFinish finish) => switch (finish) {
    TierFinish.gold => (OasisColors.isDark ? _Trim.matteGold : _Trim.gold).name,
    TierFinish.platinum => _Trim.platinum.name,
    TierFinish.diamond => _Trim.diamond.name,
  };

  /// The tier's metal, light to deep, as the current theme shows it: for progress towards a tier.
  static List<Color> metal(TierFinish finish) =>
      OasisColors.isDark ? _trimFor(finish).metal.sublist(0, 3) : _ceramicTrim(finish).edge;

  /// How thick the card looks: the edge below its face.
  static const thickness = 4.0;

  @override
  State<TierCard> createState() => _TierCardState();
}

class _TierCardState extends State<TierCard> with SingleTickerProviderStateMixin, AmbientLoop {
  @override
  Duration get loopDuration => const Duration(seconds: 6);

  /// The flip waits until the screen has settled, so the guest actually sees it.
  static const _flipDelay = Duration(milliseconds: 600);
  static const _flipDuration = Duration(milliseconds: 1300);
  bool _flipped = false;

  @override
  void initState() {
    super.initState();
    // Counted from the first drawn frame, not from build: on a cold start the first frame can
    // take longer than the delay itself.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(_flipDelay, () {
        if (mounted) setState(() => _flipped = true);
      });
    });
  }

  @override
  void didUpdateWidget(TierCard old) {
    super.didUpdateWidget(old);
    // A new tier is a moment: a firm tap as the card turns over to its new metal.
    if (old.finish != widget.finish) HapticFeedback.heavyImpact();
  }

  _Trim get _trim => _trimFor(widget.finish);

  @override
  Widget build(BuildContext context) {
    final trim = _trim;
    final ceramic = !OasisColors.isDark;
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
                child: CustomPaint(
                  painter: ceramic ? _CeramicPainter(_ceramicTrim(widget.finish)) : const _CarbonPainter(),
                ),
              ),
            ),
            if (!ceramic) ...[
              Positioned.fill(
                child: RepaintBoundary(child: CustomPaint(painter: _StarLatticePainter(trim.metal.first))),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: AnimatedBuilder(
                      animation: loop,
                      builder: (context, _) => CustomPaint(painter: _TrimPainter(loop.value, trim)),
                    ),
                  ),
                ),
              ),
            ],
            _Face(
              card: widget,
              trim: trim,
              ink: ceramic ? _Ink.ceramic : _Ink.carbon,
              name: ceramic ? _ceramicName(widget.finish) : trim.name,
              ceramic: ceramic,
            ),
          ],
        ),
      ),
    );
    // Money arriving: one sweep of light after the balance goes up (it counts up meanwhile).
    final lit = GlintOnChange<int>(
      value: widget.walletAed,
      shouldGlint: (old, now) => now > old,
      borderRadius: r,
      delay: const Duration(milliseconds: 400),
      // A new tier turns the card over once to show its new metal; the old face turns away first.
      child: AnimatedSwitcher(
        duration: still ? Duration.zero : const Duration(milliseconds: 1100),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, a) => AnimatedBuilder(
          animation: a,
          child: child,
          builder: (context, child) {
            final angle = (1 - a.value) * math.pi;
            return Opacity(
              opacity: angle < math.pi / 2 ? 1 : 0,
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY(angle),
                child: child,
              ),
            );
          },
        ),
        child: KeyedSubtree(key: ValueKey(widget.finish), child: face),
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
                color: ceramic ? const Color(0xFFE2E1DD) : const Color(0xFF050505),
                borderRadius: r,
                boxShadow: ceramic
                    ? const [
                        BoxShadow(color: Color(0x14000000), offset: Offset(0, 2), blurRadius: 5),
                        BoxShadow(color: Color(0x29000000), offset: Offset(0, 22), blurRadius: 38, spreadRadius: -14),
                      ]
                    : const [
                        BoxShadow(color: Color(0x40000000), offset: Offset(0, 3), blurRadius: 6),
                        BoxShadow(color: Color(0xB3000000), offset: Offset(0, 20), blurRadius: 34, spreadRadius: -16),
                      ],
              ),
            ),
          ),
          lit,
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
          tween: Tween(begin: still || !widget.flipIn ? 1 : 0, end: still || !widget.flipIn || _flipped ? 1 : 0),
          duration: _flipDuration,
          curve: Curves.easeOutCubic,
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

/// Everything printed on the card: brand line, tier, chip, logo, points, wallet, progress, name.
class _Face extends StatelessWidget {
  const _Face({required this.card, required this.trim, required this.ink, required this.name, required this.ceramic});
  final TierCard card;
  final _Trim trim;
  final _Ink ink;

  /// The tier name's colour.
  final Color name;
  final bool ceramic;

  @override
  Widget build(BuildContext context) {
    final etched = ink.etched;
    final small = OasisText.micro.copyWith(
      color: ink.soft,
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
      shadows: etched,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 18, 11),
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
                    Text.rich(
                      TextSpan(
                        children: [
                          const TextSpan(text: 'Al Marmoom Oasis  '),
                          TextSpan(
                            text: 'واحة المرموم',
                            // Small print: grey on ceramic, where gold this small is hard to read.
                            style: OasisText.arabic.copyWith(
                              fontSize: 12,
                              color: ceramic ? ink.soft : trim.name,
                              shadows: etched,
                            ),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: small,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      card.tierLabel.toUpperCase(),
                      maxLines: 1,
                      style: OasisText.h2.copyWith(
                        fontFamily: OasisText.serifFamily,
                        package: 'oasis_ui',
                        fontSize: 24,
                        height: 1,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 4,
                        color: name,
                        shadows: etched,
                      ),
                    ),
                  ],
                ),
              ),
              OasisLogoMark(size: 30, onDark: !ceramic),
            ],
          ),
          const SizedBox(height: 8),
          _Chip(trim: trim),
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
                            fontSize: 32,
                            height: 1,
                            letterSpacing: -0.8,
                            color: ink.ink,
                            shadows: etched,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'points',
                      style: OasisText.label.copyWith(fontSize: 12, color: ink.soft, shadows: etched),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Wallet', style: small),
                  CountUpText(
                    value: card.walletAed,
                    format: (v) => 'AED ${_group(v)}',
                    style: OasisText.number.copyWith(fontSize: 15, color: ink.ink, shadows: etched),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 3),
          HorizonLine(
            value: card.progress,
            // Ceramic keeps gold to the name and chip: the bar is plain ink.
            colors: ceramic ? [ink.ink, ink.ink, ink.ink] : trim.metal.sublist(0, 3),
            track: ink.track,
            height: 10,
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: Text(card.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: small),
              ),
              const SizedBox(width: 8),
              Text(card.nextLabel, style: small),
            ],
          ),
        ],
      ),
    );
  }
}

/// A small metal chip in the tier's trim, with the contact lines of a real card chip.
class _Chip extends StatelessWidget {
  const _Chip({required this.trim});
  final _Trim trim;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 25,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: trim.metal.sublist(0, 3),
        ),
        boxShadow: const [BoxShadow(color: Color(0x80000000), offset: Offset(0, 1), blurRadius: 2)],
      ),
      child: const CustomPaint(painter: _ChipLinesPainter()),
    );
  }
}

class _ChipLinesPainter extends CustomPainter {
  const _ChipLinesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = const Color(0x40000000)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;
    final w = size.width, h = size.height;
    canvas.drawLine(Offset(0, h / 3), Offset(w * 0.32, h / 3), line);
    canvas.drawLine(Offset(0, h * 2 / 3), Offset(w * 0.32, h * 2 / 3), line);
    canvas.drawLine(Offset(w * 0.68, h / 3), Offset(w, h / 3), line);
    canvas.drawLine(Offset(w * 0.68, h * 2 / 3), Offset(w, h * 2 / 3), line);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.32, h * 0.2, w * 0.68, h * 0.8), const Radius.circular(2)),
      line,
    );
  }

  @override
  bool shouldRepaint(_ChipLinesPainter old) => false;
}

/// The carbon itself, painted once: a soft pool of light at the top left over black, and a
/// twill weave of fine diagonal bands.
class _CarbonPainter extends CustomPainter {
  const _CarbonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width * 0.2, 0),
          size.width * 0.9,
          const [Color(0xFF2A2A2A), Color(0xFF0B0B0B)],
          const [0, 0.75],
        ),
    );
    // The twill: lit threads one way, shaded threads the other, 3 px apart.
    final lit = Paint()
      ..color = const Color(0x08FFFFFF)
      ..strokeWidth = 2.2;
    final shade = Paint()
      ..color = const Color(0x40000000)
      ..strokeWidth = 2.2;
    // Each set of threads is one path, so the weave is two draw calls.
    final span = size.width + size.height;
    final litPath = Path();
    final shadePath = Path();
    for (var d = -size.height; d < span; d += 6) {
      litPath
        ..moveTo(d, 0)
        ..lineTo(d + size.height, size.height);
      shadePath
        ..moveTo(d + size.height, 0)
        ..lineTo(d, size.height);
    }
    canvas.drawPath(litPath, lit..style = PaintingStyle.stroke);
    canvas.drawPath(shadePath, shade..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(_CarbonPainter old) => false;
}

/// The metal edge and inner frame of a white ceramic card, one per tier.
typedef _CeramicTrim = ({List<Color> edge, Color frame});

_CeramicTrim _ceramicTrim(TierFinish finish) => switch (finish) {
  TierFinish.gold => (
    edge: const [Color(0xFFEDD7A0), Color(0xFFC39A4B), Color(0xFFE3C88A)],
    frame: const Color(0x80B8862F),
  ),
  TierFinish.platinum => (
    edge: const [Color(0xFFDDE1E6), Color(0xFFAEB5BF), Color(0xFFD3D8DE)],
    frame: const Color(0x73788290),
  ),
  TierFinish.diamond => (
    edge: const [Color(0xFFCCD8F6), Color(0xFF9AA2E6), Color(0xFFBDE5EA)],
    frame: const Color(0x736A73C9),
  ),
};

/// White ceramic, painted once: a soft pool of light at the top left fading to a warm white, a
/// metal edge in the tier's colour and a thin inner frame, like an engraved members' card.
class _CeramicPainter extends CustomPainter {
  const _CeramicPainter(this.trim);
  final _CeramicTrim trim;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width * 0.15, 0),
          size.width * 1.1,
          const [Color(0xFFFFFFFF), Color(0xFFF1F0EC)],
          const [0, 1],
        ),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(1), const Radius.circular(TierCard.radius - 1)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..shader = ui.Gradient.linear(Offset.zero, Offset(size.width, size.height), trim.edge, const [0, 0.55, 1]),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(5.5), const Radius.circular(TierCard.radius - 5)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = trim.frame,
    );
  }

  @override
  bool shouldRepaint(_CeramicPainter old) => old.trim != trim;
}

/// A faint Arabic eight-point star lattice in the tier's metal, pressed into the carbon.
/// Painted once and cached, so it costs nothing per frame.
class _StarLatticePainter extends CustomPainter {
  const _StarLatticePainter(this.metal);
  final Color metal;

  @override
  void paint(Canvas canvas, Size size) {
    const cell = 30.0;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..color = metal.withValues(alpha: 0.07);
    // One path for the whole lattice: a single draw call however many stars there are.
    final stars = Path();
    const h = cell * 0.25;
    final d = h * math.sqrt2;
    for (var y = 0.0; y < size.height + cell; y += cell) {
      for (var x = size.width; x > -cell; x -= cell) {
        // Two squares, one turned 45 degrees: the khatam star.
        stars.addRect(Rect.fromLTRB(x - h, y - h, x + h, y + h));
        stars.addPolygon([Offset(x, y - d), Offset(x + d, y), Offset(x, y + d), Offset(x - d, y)], true);
      }
    }
    canvas.drawPath(stars, line);
  }

  @override
  bool shouldRepaint(_StarLatticePainter old) => old.metal != metal;
}

/// The living part, from the loop's value [t]: the metal edge with a light that travels
/// around it, and a soft sheen that crosses the weave once a loop.
class _TrimPainter extends CustomPainter {
  const _TrimPainter(this.t, this.trim);
  final double t;
  final _Trim trim;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final a = 2 * math.pi * t;

    // The sheen: a wide, faint band, so the carbon catches light without glinting.
    final s = ((t - 0.55) / 0.45).clamp(0.0, 1.0);
    if (s > 0 && s < 1) {
      final x = -0.5 * size.width + Curves.easeInOut.transform(s) * 2 * size.width;
      final band = size.width * 0.45;
      canvas.save();
      canvas.translate(x, 0);
      canvas.skew(-0.4, 0);
      canvas.drawRect(
        Rect.fromLTWH(0, -size.height * 0.2, band, size.height * 1.4),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset.zero,
            Offset(band, 0),
            const [Color(0x00FFFFFF), Color(0x12FFFFFF), Color(0x00FFFFFF)],
            const [0, 0.5, 1],
          ),
      );
      canvas.restore();
    }

    // The metal edge: the trim colours swept around the card, turning slowly, so a highlight
    // travels along the rim.
    final edge = RRect.fromRectAndRadius(rect.deflate(0.9), const Radius.circular(TierCard.radius - 0.9));
    canvas.drawRRect(
      edge,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..shader = ui.Gradient.sweep(
          rect.center,
          trim.metal,
          const [0, 0.3, 0.65, 1],
          TileMode.clamp,
          a,
          a + 2 * math.pi,
        ),
    );
  }

  @override
  bool shouldRepaint(_TrimPainter old) => old.t != t || old.trim != trim;
}

/// A small, tilted preview of a tier's card (ceramic by day, carbon at night), for showing the
/// card a guest is working towards. Only the chip and the tier name, no numbers. Decorative: the
/// text beside it says which tier it is.
class TierCardPreview extends StatelessWidget {
  const TierCardPreview({super.key, required this.finish, required this.label, this.width = 104});

  final TierFinish finish;
  final String label;
  final double width;

  @override
  Widget build(BuildContext context) {
    final ceramic = !OasisColors.isDark;
    final trim = _trimFor(finish);
    final height = width * 0.64;
    final r = BorderRadius.circular(width * 0.09);
    return ExcludeSemantics(
      child: Transform.rotate(
        angle: -0.1,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: r,
            boxShadow: [
              BoxShadow(
                color: ceramic ? const Color(0x24000000) : const Color(0x66000000),
                offset: const Offset(0, 8),
                blurRadius: 18,
                spreadRadius: -4,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: r,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: ceramic ? _CeramicPainter(_ceramicTrim(finish)) : const _CarbonPainter()),
                ),
                if (!ceramic) ...[
                  Positioned.fill(child: CustomPaint(painter: _StarLatticePainter(trim.metal.first))),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: r,
                        border: Border.all(color: trim.metal[1], width: 1.2),
                      ),
                    ),
                  ),
                ],
                Padding(
                  padding: EdgeInsets.all(width * 0.1),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Transform.scale(
                        alignment: Alignment.topLeft,
                        scale: width / 190,
                        child: _Chip(trim: trim),
                      ),
                      Text(
                        label.toUpperCase(),
                        maxLines: 1,
                        style: OasisText.h2.copyWith(
                          fontFamily: OasisText.serifFamily,
                          package: 'oasis_ui',
                          fontWeight: FontWeight.w600,
                          height: 1,
                          fontSize: width * 0.105,
                          letterSpacing: width * 0.02,
                          color: ceramic ? _ceramicName(finish) : trim.name,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
