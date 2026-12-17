import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Celebrates over the whole screen (coins and confetti from [origin]) and keeps playing while
/// the app moves to the next screen, e.g. after a successful top-up.
void showCelebration(BuildContext context, {Alignment origin = const Alignment(0, -0.35)}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => Positioned.fill(
      child: IgnorePointer(
        child: Celebration(origin: origin, pieces: 60, onDone: () => entry.remove(), child: const SizedBox.expand()),
      ),
    ),
  );
  overlay.insert(entry);
}

/// One-shot celebration over [child]: gold coins and confetti burst from [origin] (a point in
/// the child's box, as an alignment), arc up and fall with gravity, spinning, then fade.
/// Plays when the widget first appears and again whenever [trigger] changes.
class Celebration extends StatefulWidget {
  const Celebration({
    super.key,
    required this.child,
    this.trigger,
    this.origin = Alignment.center,
    this.pieces = 46,
    this.delay = Duration.zero,
    this.onDone,
  });

  final VoidCallback? onDone;
  final Widget child;
  final Object? trigger;
  final Alignment origin;
  final int pieces;
  final Duration delay;

  @override
  State<Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends State<Celebration> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
  List<_Piece> _pieces = const [];
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _play();
  }

  @override
  void didUpdateWidget(Celebration old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger) _play();
  }

  Future<void> _play() async {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      widget.onDone?.call();
      return;
    }
    if (widget.delay > Duration.zero) await Future<void>.delayed(widget.delay);
    if (!mounted) return;
    final rnd = math.Random();
    _pieces = List.generate(widget.pieces, (i) => _Piece.random(rnd, coin: i % 3 == 0));
    HapticFeedback.mediumImpact();
    await _c.forward(from: 0);
    widget.onDone?.call();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(child: CustomPaint(painter: _CelebrationPainter(_c, () => _pieces, widget.origin))),
          ),
        ),
      ],
    );
  }
}

class _Piece {
  _Piece(this.vx, this.vy, this.spin, this.size, this.color, this.coin, this.wobble);

  factory _Piece.random(math.Random r, {required bool coin}) {
    final angle = -math.pi / 2 + (r.nextDouble() - 0.5) * math.pi * 0.95;
    final speed = 380 + r.nextDouble() * 420;
    return _Piece(
      math.cos(angle) * speed,
      math.sin(angle) * speed,
      (r.nextDouble() - 0.5) * 14,
      coin ? 9 + r.nextDouble() * 5 : 6 + r.nextDouble() * 6,
      _colors[r.nextInt(_colors.length)],
      coin,
      r.nextDouble() * math.pi * 2,
    );
  }

  static const _colors = [
    Color(0xFFF6DC98),
    Color(0xFFD9A94E),
    Color(0xFFB9852E),
    Color(0xFFFF6F5B),
    Color(0xFF111111),
    Color(0xFFFFF4DC),
  ];

  final double vx;
  final double vy;
  final double spin;
  final double size;
  final Color color;
  final bool coin;
  final double wobble;
}

class _CelebrationPainter extends CustomPainter {
  _CelebrationPainter(this.t, this.pieces, this.origin) : super(repaint: t);
  final Animation<double> t;
  final List<_Piece> Function() pieces;
  final Alignment origin;

  static const _gravity = 1100.0;

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    if (v == 0 || v == 1) return;
    final secs = v * 2.2;
    final o = origin.alongSize(size);
    final fade = v < 0.7 ? 1.0 : 1 - (v - 0.7) / 0.3;
    for (final p in pieces()) {
      final drag = math.exp(-secs * 1.2);
      final x = o.dx + p.vx * (1 - drag) / 1.2 + math.sin(secs * 6 + p.wobble) * 6;
      final y = o.dy + p.vy * (1 - drag) / 1.2 + 0.5 * _gravity * secs * secs * 0.55;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.spin * secs);
      if (p.coin) {
        // A gold coin turning: squash its width as it spins.
        final squash = math.cos(secs * 9 + p.wobble).abs() * 0.8 + 0.2;
        final rect = Rect.fromCenter(center: Offset.zero, width: p.size * 2 * squash, height: p.size * 2);
        canvas.drawOval(rect, Paint()..color = const Color(0xFFB9852E).withValues(alpha: fade));
        canvas.drawOval(rect.deflate(1.6), Paint()..color = const Color(0xFFF2C25F).withValues(alpha: fade));
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(-p.size * 0.25 * squash, -p.size * 0.3),
            width: p.size * squash * 0.6,
            height: p.size * 0.5,
          ),
          Paint()..color = Colors.white.withValues(alpha: 0.55 * fade),
        );
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.55),
            const Radius.circular(1.5),
          ),
          Paint()..color = p.color.withValues(alpha: fade),
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_CelebrationPainter old) => false;
}
