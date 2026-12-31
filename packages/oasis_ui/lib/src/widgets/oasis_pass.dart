import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'motion.dart';
import 'tier_card.dart';

/// The guest's membership as a premium event ticket: a black pass with a faint star lattice, the
/// level in foil, points and wallet, and a metal stub (the pay code) behind a torn-off seam.
/// Inside a [Tilt] the foil catches the light as the phone moves; [tear] pulls the stub away.
class OasisPass extends StatelessWidget {
  const OasisPass({
    super.key,
    required this.finish,
    required this.tierLabel,
    required this.name,
    required this.points,
    required this.walletAed,
    required this.progress,
    required this.nextLabel,
    this.tear = 0,
  });

  final TierFinish finish;

  /// "Gold", "Platinum" or "Diamond".
  final String tierLabel;
  final String name;
  final int points;
  final int walletAed;

  /// Progress to the next level, 0 to 1.
  final double progress;

  /// e.g. "589 to Platinum", or "Top level".
  final String nextLabel;

  /// How far the stub is torn off, 0 (attached) to 1 (pulled away and tipped), for tap to pay.
  final double tear;

  static const height = 164.0;
  static const radius = 18.0;
  static const stubWidth = 80.0;
  static const _notch = 10.0;
  static const _maxTextScale = 1.15;
  static const _ink = Color(0xFFFFFFFF);
  static const _soft = Color(0xB8FFFFFF);

  /// The foil of each level, light to dark.
  static List<Color> metal(TierFinish finish) => switch (finish) {
    TierFinish.gold => const [Color(0xFFFBE7AE), Color(0xFFD9A94E), Color(0xFFA87A2A), Color(0xFFF1D58A)],
    TierFinish.platinum => const [Color(0xFFFFFFFF), Color(0xFFC9CDD3), Color(0xFF8E949C), Color(0xFFEEF0F2)],
    TierFinish.diamond => const [Color(0xFFEAF7FF), Color(0xFFB7A9F5), Color(0xFF7E6BE0), Color(0xFF9FE3F0)],
  };

  /// The foil as a gradient whose bright band slides with the [light] of a [Tilt] (zero at rest).
  static LinearGradient foil(TierFinish finish, Offset light) {
    final m = metal(finish);
    final band = (0.5 + light.dx * 1.2).clamp(0.12, 0.88);
    return LinearGradient(
      begin: Alignment(-1 + light.dx, -1 + light.dy),
      end: Alignment(1 + light.dx, 1 + light.dy),
      colors: [m[0], m[1], Color.lerp(m[0], const Color(0xFFFFFFFF), 0.55)!, m[2], m[3]],
      stops: [0, (band - 0.2).clamp(0.02, 0.9), band, (band + 0.2).clamp(0.1, 0.98), 1],
    );
  }

  static String _group(int n) => n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

  @override
  Widget build(BuildContext context) {
    final night = OasisColors.isDark;
    final t = tear.clamp(0.0, 1.0);
    return Semantics(
      label: '$tierLabel pass. ${_group(points)} points, AED ${_group(walletAed)} in your wallet, $nextLabel',
      child: ExcludeSemantics(
        // A fixed-size card, like a bank card: its text grows only a little with larger text sizes
        // (the label above reads everything out, and the same figures show at full size elsewhere).
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: _maxTextScale,
          child: SizedBox(
            height: height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _Piece(
                    shape: const _TicketPiece(side: _Side.main, radius: radius, notch: _notch),
                    night: night,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF1B1B1E), Color(0xFF0C0C0D)],
                            ),
                          ),
                        ),
                        const RepaintBoundary(child: CustomPaint(painter: _LatticePainter())),
                        // A soft band of light that sweeps the lattice as the pass tilts.
                        _Lit(
                          builder: (light) => light == Offset.zero
                              ? const SizedBox.shrink()
                              : DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment(-1.6 + light.dx * 3, -1),
                                      end: Alignment(0.4 + light.dx * 3, 1),
                                      colors: [
                                        const Color(0x00FFFFFF),
                                        metal(finish)[0].withValues(alpha: (light.distance * 0.32).clamp(0.0, 0.14)),
                                        const Color(0x00FFFFFF),
                                      ],
                                    ),
                                  ),
                                ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 14, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _Lit(
                                builder: (light) {
                                  final c = metal(finish)[1];
                                  return Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          'AL MARMOOM OASIS',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: OasisText.micro.copyWith(color: c, letterSpacing: 1.6, fontSize: 10),
                                        ),
                                      ),
                                      Text('  واحة المرموم', style: OasisText.arabic.copyWith(color: c, fontSize: 11)),
                                    ],
                                  );
                                },
                              ),
                              const SizedBox(height: 4),
                              _Lit(
                                builder: (light) => ShaderMask(
                                  shaderCallback: foil(finish, light).createShader,
                                  child: Text(
                                    '$tierLabel Pass',
                                    maxLines: 1,
                                    style: OasisText.heading.copyWith(fontSize: 26, color: _ink, height: 1.05),
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  _Figure(label: 'Points', value: _group(points)),
                                  const SizedBox(width: 26),
                                  _Figure(label: 'Wallet', value: 'AED ${_group(walletAed)}'),
                                ],
                              ),
                              const SizedBox(height: 10),
                              _Progress(value: progress.clamp(0, 1).toDouble(), gradient: foil(finish, Offset.zero)),
                              const SizedBox(height: 6),
                              Text(
                                '$nextLabel · $name',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: OasisText.caption.copyWith(color: _soft, fontSize: 11.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // The stub tears along the seam: slides out and tips from its lower corner.
                Transform(
                  alignment: Alignment.bottomLeft,
                  transform: Matrix4.identity()
                    ..translateByDouble(t * 9, t * 7, 0, 1)
                    ..rotateZ(t * 0.07),
                  child: SizedBox(
                    width: stubWidth,
                    child: _Piece(
                      shape: const _TicketPiece(side: _Side.stub, radius: radius, notch: _notch),
                      night: night,
                      child: _Lit(
                        builder: (light) => DecoratedBox(
                          decoration: BoxDecoration(gradient: foil(finish, light)),
                          child: CustomPaint(
                            painter: const _SeamPainter(),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: _ink,
                                    borderRadius: BorderRadius.circular(10),
                                    boxShadow: const [
                                      BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 3)),
                                    ],
                                  ),
                                  child: const Icon(Icons.qr_code_2_rounded, size: 40, color: Color(0xFF111111)),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Tap to pay',
                                  style: OasisText.micro.copyWith(color: const Color(0xFF1A1A1A), fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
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

/// Rebuilds only its own foil when the [Tilt] above moves.
class _Lit extends StatelessWidget {
  const _Lit({required this.builder});
  final Widget Function(Offset light) builder;

  @override
  Widget build(BuildContext context) => builder(TiltLight.of(context));
}

/// One piece of the ticket, cut to shape with its own soft shadow.
class _Piece extends StatelessWidget {
  const _Piece({required this.shape, required this.night, required this.child});
  final _TicketPiece shape;
  final bool night;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _ShadowPainter(shape, night: night),
    child: ClipPath(clipper: shape, child: child),
  );
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(label, style: OasisText.caption.copyWith(color: OasisPass._soft, fontSize: 11.5, height: 1.2)),
      Text(value, style: OasisText.number.copyWith(color: OasisPass._ink, fontSize: 16, height: 1.25)),
    ],
  );
}

class _Progress extends StatelessWidget {
  const _Progress({required this.value, required this.gradient});
  final double value;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(2),
    child: SizedBox(
      height: 3,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: Color(0x24FFFFFF)),
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: value,
            child: DecoratedBox(decoration: BoxDecoration(gradient: gradient)),
          ),
        ],
      ),
    ),
  );
}

enum _Side { main, stub, whole }

/// The ticket, or one of its two pieces: rounded on the outer corners, with half-circles bitten
/// out of the top and bottom edge at the seam.
class _TicketPiece extends CustomClipper<Path> {
  const _TicketPiece({required this.side, required this.radius, required this.notch, this.seamFromRight = 0});
  final _Side side;
  final double radius;
  final double notch;

  /// Where the seam sits from the right edge; only for [_Side.whole].
  final double seamFromRight;

  Path pathFor(Size size) {
    final r = Radius.circular(radius);
    final rect = Offset.zero & size;
    final RRect body;
    final double x;
    switch (side) {
      case _Side.main:
        body = RRect.fromRectAndCorners(rect, topLeft: r, bottomLeft: r);
        x = size.width;
      case _Side.stub:
        body = RRect.fromRectAndCorners(rect, topRight: r, bottomRight: r);
        x = 0;
      case _Side.whole:
        body = RRect.fromRectAndRadius(rect, r);
        x = size.width - seamFromRight;
    }
    final bites = Path()
      ..addOval(Rect.fromCircle(center: Offset(x, 0), radius: notch))
      ..addOval(Rect.fromCircle(center: Offset(x, size.height), radius: notch));
    return Path.combine(PathOperation.difference, Path()..addRRect(body), bites);
  }

  @override
  Path getClip(Size size) => pathFor(size);

  @override
  bool shouldReclip(_TicketPiece old) =>
      old.side != side || old.radius != radius || old.notch != notch || old.seamFromRight != seamFromRight;
}

/// The soft shadow (a clip cannot carry one), and a faint light rim on the night theme.
class _ShadowPainter extends CustomPainter {
  const _ShadowPainter(this.shape, {required this.night});
  final _TicketPiece shape;
  final bool night;

  @override
  void paint(Canvas canvas, Size size) {
    final path = shape.pathFor(size);
    canvas.drawPath(
      path.shift(const Offset(0, 12)),
      Paint()
        ..color = const Color(0x3D000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );
    if (night) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0x1FFFFFFF),
      );
    }
  }

  @override
  bool shouldRepaint(_ShadowPainter old) => old.night != night;
}

/// The torn-off line between pass and stub.
class _SeamPainter extends CustomPainter {
  const _SeamPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x47000000)
      ..strokeWidth = 1.5;
    for (var y = OasisPass._notch + 4; y < size.height - OasisPass._notch - 4; y += 9) {
      canvas.drawLine(Offset(0.75, y), Offset(0.75, y + 5), paint);
    }
  }

  @override
  bool shouldRepaint(_SeamPainter old) => false;
}

/// A faint lattice of eight-point stars, as in a majlis screen.
class _LatticePainter extends CustomPainter {
  const _LatticePainter();

  @override
  void paint(Canvas canvas, Size size) {
    const cell = 28.0;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0x17FFFFFF);
    final star = Path();
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 - math.pi / 2;
      final r = i.isEven ? 12.0 : 4.6;
      final p = Offset(math.cos(a) * r, math.sin(a) * r);
      i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
    }
    star.close();
    for (var y = cell / 2; y < size.height + cell; y += cell) {
      for (var x = cell / 2; x < size.width + cell; x += cell) {
        canvas.drawPath(star.shift(Offset(x, y)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_LatticePainter old) => false;
}

/// A small tilted pass in a level's foil, for "Unlock next".
class OasisPassPreview extends StatelessWidget {
  const OasisPassPreview({super.key, required this.finish, required this.label, this.width = 108});

  final TierFinish finish;
  final String label;
  final double width;

  @override
  Widget build(BuildContext context) {
    final foil = OasisPass.metal(finish);
    final gradient = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: foil);
    final height = width * 0.58;
    final shape = _TicketPiece(
      side: _Side.whole,
      radius: width * 0.08,
      notch: width * 0.045,
      seamFromRight: width * 0.28,
    );
    return ExcludeSemantics(
      child: Transform.rotate(
        angle: -0.1,
        child: SizedBox(
          width: width,
          height: height,
          child: CustomPaint(
            painter: _ShadowPainter(shape, night: OasisColors.isDark),
            child: ClipPath(
              clipper: shape,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ColoredBox(
                      color: const Color(0xFF141416),
                      child: Padding(
                        padding: EdgeInsets.all(width * 0.07),
                        child: Align(
                          alignment: Alignment.bottomLeft,
                          child: ShaderMask(
                            shaderCallback: gradient.createShader,
                            child: Text(
                              label,
                              maxLines: 1,
                              style: OasisText.heading.copyWith(fontSize: width * 0.14, color: OasisPass._ink),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: width * 0.28,
                    child: DecoratedBox(
                      decoration: BoxDecoration(gradient: gradient),
                      child: Icon(Icons.qr_code_2_rounded, size: width * 0.17, color: const Color(0xCC111111)),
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
