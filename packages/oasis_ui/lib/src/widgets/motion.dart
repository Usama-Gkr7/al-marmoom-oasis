import 'dart:math' as math;
import 'dart:ui' as ui show Gradient;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// Motion ported from the prototype's CSS keyframes. Every effect respects the
/// system "reduce motion" setting and stops animating when it is on.
bool _still(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// True while the user is scrolling or dragging. Ambient loops (glow drift, sheens, shimmers)
/// hold still meanwhile, so scrolling gets the whole frame budget; they carry on when it ends.
abstract final class OasisAmbient {
  static final paused = ValueNotifier<bool>(false);
}

/// Ambient motion that plays once when it appears, then rests. A screen with nothing moving
/// draws no frames at all, which keeps scrolling smooth and saves battery (on the web every
/// frame redraws the whole screen). It holds still while scrolling or with reduce motion on,
/// and finishes its one pass afterwards.
mixin AmbientLoop<T extends StatefulWidget> on State<T>, SingleTickerProviderStateMixin<T> {
  late final AnimationController loop = AnimationController(vsync: this, duration: loopDuration)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) _done = true;
    });
  Duration get loopDuration;

  /// Kept for older call sites; a single pass never reverses.
  bool get reverse => false;

  /// False for effects that should stay still (drawn at their first frame).
  bool get plays => true;
  bool _reduceMotion = false;
  bool _done = false;

  void _sync() {
    if (!plays || _done) return;
    if (_reduceMotion || OasisAmbient.paused.value) {
      loop.stop(canceled: false);
    } else if (!loop.isAnimating) {
      loop.forward();
    }
  }

  @override
  void initState() {
    super.initState();
    OasisAmbient.paused.addListener(_sync);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = _still(context);
    _sync();
  }

  @override
  void dispose() {
    OasisAmbient.paused.removeListener(_sync);
    loop.dispose();
    super.dispose();
  }
}

/// The app's warm glow background (`.app::before` + `drift`): five soft radial lights that
/// drift and turn slowly behind every screen, so the glass has something to bend.
class OasisBackdrop extends StatefulWidget {
  const OasisBackdrop({super.key, required this.child});
  final Widget child;

  @override
  State<OasisBackdrop> createState() => _OasisBackdropState();
}

class _OasisBackdropState extends State<OasisBackdrop> with SingleTickerProviderStateMixin, AmbientLoop {
  int _scrolling = 0;

  @override
  Duration get loopDuration => const Duration(seconds: 16);
  @override
  bool get plays => false;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: OasisColors.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Charcoal stone with faint marble veins behind the night theme.
          if (OasisColors.isDark)
            const Image(
              image: AssetImage('assets/textures/charcoal_stone.jpg', package: 'oasis_ui'),
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          // The glow is painted once and cached; each frame only moves the cached layer, which is cheap.
          AnimatedBuilder(
            animation: loop,
            child: const RepaintBoundary(child: CustomPaint(painter: _GlowPainter())),
            builder: (context, child) {
              final t = Curves.easeInOut.transform(loop.value);
              final size = MediaQuery.sizeOf(context);
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..translateByDouble(size.width * 1.4 * 0.04 * t, size.height * 1.4 * 0.03 * t, 0, 1)
                  ..rotateZ(4 * math.pi / 180 * t),
                child: child,
              );
            },
          ),
          RepaintBoundary(
            child: NotificationListener<ScrollNotification>(
              onNotification: (n) {
                // Counted, because a carousel can start and stop inside a page that is still scrolling.
                if (n is ScrollStartNotification) _scrolling++;
                if (n is ScrollEndNotification) _scrolling = math.max(0, _scrolling - 1);
                OasisAmbient.paused.value = _scrolling > 0;
                return false;
              },
              child: widget.child,
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowPainter extends CustomPainter {
  const _GlowPainter();

  // (rx%, ry%, cx%, cy%, colour) from the prototype's final `.app::before`.
  // Soft warm lights from the prototype, all in the gold family: white with a little golden feel.
  static const _lights = [
    (0.34, 0.26, 0.88, 0.04, Color(0x8CFFC98A)),
    (0.40, 0.30, 0.04, 0.28, Color(0x73F2C25F)),
    (0.36, 0.28, 0.96, 0.62, Color(0x47F6DC98)),
    (0.50, 0.36, 0.30, 1.04, Color(0x4DFFBE80)),
    (0.30, 0.24, 0.50, 0.45, Color(0x59FFE2AA)),
  ];

  // At night the same lights, dimmer and warmer, so the dark glass still has something to bend.
  static const _nightLights = [
    // Charcoal night: soft smoke-white light drifting over the stone, no colour.
    (0.44, 0.24, 0.88, 0.06, Color(0x12FFFFFF)),
    (0.50, 0.30, 0.06, 0.62, Color(0x0AFFFFFF)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final lights = OasisColors.isDark ? _nightLights : _lights;
    // The glow layer is 20% larger than the screen on every side, like `inset: -20%`.
    final w = size.width * 1.4;
    final h = size.height * 1.4;
    canvas.save();
    canvas.translate(size.width / 2 - w / 2, size.height / 2 - h / 2);
    for (final (rx, ry, cx, cy, color) in lights) {
      canvas.save();
      canvas.translate(w * cx, h * cy);
      canvas.scale(w * rx, h * ry);
      canvas.drawCircle(
        Offset.zero,
        1,
        Paint()..shader = ui.Gradient.radial(Offset.zero, 1, [color, color.withValues(alpha: 0)], [0, 0.7]),
      );
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlowPainter old) => false;
}

/// Content rises into place (`inU`): fades in and moves up 30 px. [index] staggers
/// siblings by 50 ms each, capped at 300 ms, like `.st > *:nth-child(n)`.
class EntryRise extends StatefulWidget {
  const EntryRise({super.key, required this.child, this.index = 0, this.distance = 16, this.duration});

  final Widget child;
  final int index;
  final double distance;
  final Duration? duration;

  @override
  State<EntryRise> createState() => _EntryRiseState();
}

class _EntryRiseState extends State<EntryRise> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration ?? const Duration(milliseconds: 600),
  );
  late final Animation<double> _a = CurvedAnimation(parent: _c, curve: OasisMotion.ease);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (_still(context)) {
      _c.value = 1;
      return;
    }
    final delay = Duration(milliseconds: math.min(widget.index, 6) * 50);
    Future.delayed(delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _a,
      child: AnimatedBuilder(
        animation: _a,
        child: widget.child,
        builder: (_, child) => Transform.translate(offset: Offset(0, widget.distance * (1 - _a.value)), child: child),
      ),
    );
  }
}

/// A bright diagonal sweep that crosses the child again and again (`holo` and `sheen`).
class Sheen extends StatefulWidget {
  const Sheen({
    super.key,
    required this.child,
    this.period = const Duration(seconds: 5),
    this.opacity = 0.28,
    this.borderRadius,
    this.travelFraction = 1,
    this.color = Colors.white,
  });

  final Widget child;
  final Duration period;
  final double opacity;
  final Color color;
  final BorderRadius? borderRadius;

  /// Share of the period spent crossing; the rest is a pause (the button sheen crosses in 60%).
  final double travelFraction;

  @override
  State<Sheen> createState() => _SheenState();
}

class _SheenState extends State<Sheen> with SingleTickerProviderStateMixin, AmbientLoop {
  @override
  Duration get loopDuration => widget.period;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        RepaintBoundary(child: widget.child),
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: ClipRRect(
                borderRadius: widget.borderRadius ?? BorderRadius.zero,
                child: AnimatedBuilder(
                  animation: loop,
                  builder: (_, _) {
                    final p = (loop.value / widget.travelFraction).clamp(0.0, 1.0);
                    return CustomPaint(
                      painter: _SheenPainter(Curves.easeInOut.transform(p), widget.opacity, widget.color),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A signature moment: one sweep of warm light across [child] and a soft tap on the phone,
/// played when [value] changes and [shouldGlint] agrees (for example, money arrived or an
/// order became ready). Nothing runs until then, so it costs no frames at rest.
class GlintOnChange<T> extends StatefulWidget {
  const GlintOnChange({
    super.key,
    required this.value,
    required this.child,
    this.shouldGlint,
    this.borderRadius,
    this.delay = Duration.zero,
  });

  final T value;
  final Widget child;

  /// Whether a change from the old to the new value deserves the moment; any change if null.
  final bool Function(T old, T now)? shouldGlint;
  final BorderRadius? borderRadius;

  /// Wait before the sweep, so it lands after the screen has moved into view.
  final Duration delay;

  @override
  State<GlintOnChange<T>> createState() => _GlintOnChangeState<T>();
}

class _GlintOnChangeState<T> extends State<GlintOnChange<T>> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void didUpdateWidget(GlintOnChange<T> old) {
    super.didUpdateWidget(old);
    if (old.value == widget.value || _still(context)) return;
    if (!(widget.shouldGlint?.call(old.value, widget.value) ?? true)) return;
    Future.delayed(widget.delay, () {
      if (!mounted) return;
      HapticFeedback.lightImpact();
      _c.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: ClipRRect(
              borderRadius: widget.borderRadius ?? BorderRadius.zero,
              child: AnimatedBuilder(
                animation: _c,
                builder: (_, _) => _c.isAnimating
                    ? CustomPaint(
                        painter: _SheenPainter(Curves.easeInOut.transform(_c.value), 0.35, const Color(0xFFFFE2A0)),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SheenPainter extends CustomPainter {
  _SheenPainter(this.p, this.opacity, this.color);
  final double p;
  final double opacity;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final band = size.width * 0.9;
    final x = -band + (size.width + band * 2) * p;
    final from = Offset(x - band / 2, 0);
    final to = Offset(x + band / 2, size.height * 0.35);
    final c = color.withValues(alpha: opacity);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(from, to, [c.withValues(alpha: 0), c, c.withValues(alpha: 0)], [0.3, 0.5, 0.7]),
    );
  }

  @override
  bool shouldRepaint(_SheenPainter old) => old.p != p;
}

/// Gold text that shimmers as the gradient slides along it (`.gold` + `shine`).
class ShineText extends StatefulWidget {
  const ShineText(
    this.text, {
    super.key,
    required this.style,
    this.colors = const [Color(0xFFA8741F), Color(0xFFE8B448), Color(0xFFC58A2A), Color(0xFFA8741F)],
    this.period = const Duration(milliseconds: 3500),
    this.maxLines,
    this.overflow,
    this.textAlign,
  });

  /// Pale champagne gold used on dark promo cards.
  static const champagne = [Color(0xFFFBEEC6), Color(0xFFE2B65C), Color(0xFFFFF3D0), Color(0xFFE2B65C)];

  final String text;
  final TextStyle style;
  final List<Color> colors;
  final Duration period;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;

  @override
  State<ShineText> createState() => _ShineTextState();
}

class _ShineTextState extends State<ShineText> with SingleTickerProviderStateMixin, AmbientLoop {
  @override
  Duration get loopDuration => widget.period;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      widget.text,
      maxLines: widget.maxLines,
      overflow: widget.overflow,
      textAlign: widget.textAlign,
      style: widget.style.copyWith(color: Colors.white),
    );
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: loop,
        child: text,
        builder: (_, child) => ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (r) {
            final period = r.width * 2;
            final shift = period * loop.value;
            final cs = [...widget.colors, widget.colors.first];
            return ui.Gradient.linear(Offset(r.left + shift, 0), Offset(r.left + shift + period, 0), cs, [
              for (var i = 0; i < cs.length; i++) i / (cs.length - 1),
            ], TileMode.repeated);
          },
          child: child,
        ),
      ),
    );
  }
}

/// White card with a slowly travelling rainbow-gold edge (`.glow` + `glowb`).
class GlowBorder extends StatefulWidget {
  const GlowBorder({super.key, required this.child, this.radius = 20, this.fill});
  final Widget child;
  final double radius;

  /// The card colour; the theme's surface when null.
  final Color? fill;

  @override
  State<GlowBorder> createState() => _GlowBorderState();
}

class _GlowBorderState extends State<GlowBorder> with SingleTickerProviderStateMixin, AmbientLoop {
  @override
  Duration get loopDuration => const Duration(seconds: 6);

  @override
  Widget build(BuildContext context) {
    // Lift shadow and white fill are static; only the thin rainbow edge repaints each frame.
    return CustomPaint(
      painter: _GlowLiftPainter(widget.radius, widget.fill ?? OasisColors.surface),
      child: RepaintBoundary(
        child: CustomPaint(
          foregroundPainter: _GlowBorderPainter(loop, widget.radius),
          child: RepaintBoundary(child: widget.child),
        ),
      ),
    );
  }
}

class _GlowLiftPainter extends CustomPainter {
  const _GlowLiftPainter(this.radius, this.fill);
  final double radius;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.save();
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(rect.inflate(80))
        ..addRRect(rr),
    );
    canvas.drawRRect(
      rr.shift(const Offset(0, 16)).deflate(18),
      Paint()
        ..color = const Color(0x47000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    canvas.restore();
    canvas.drawRRect(rr, Paint()..color = fill);
  }

  @override
  bool shouldRepaint(_GlowLiftPainter old) => old.radius != radius || old.fill != fill;
}

class _GlowBorderPainter extends CustomPainter {
  _GlowBorderPainter(this.t, this.radius) : super(repaint: t);
  final Animation<double> t;
  final double radius;

  static List<Color> get _colors => OasisColors.isDark ? _nightColors : _dayColors;
  static const _dayColors = [
    Color(0xFF3A3A3A),
    Color(0xFFF2C25F),
    Color(0xFFFF8A6B),
    Color(0xFFA993FF),
    Color(0xFF3A3A3A),
  ];
  // Night: golds only, so the moving edge reads as royal trim.
  static const _nightColors = [
    Color(0x33C9A96A),
    Color(0xFFD9C08A),
    Color(0xFF8C7344),
    Color(0xFFC9A96A),
    Color(0x33C9A96A),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rr = RRect.fromRectAndRadius((Offset.zero & size).deflate(0.5), Radius.circular(radius));
    final period = size.width * 3;
    final start = Offset(-period * 2 * t.value, 0);
    final a = 120 * math.pi / 180;
    final dir = Offset(math.sin(a), -math.cos(a));
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = ui.Gradient.linear(start, start + dir * period, _colors, const [
          0,
          0.25,
          0.5,
          0.75,
          1,
        ], TileMode.repeated),
    );
  }

  @override
  bool shouldRepaint(_GlowBorderPainter old) => old.t != t || old.radius != radius;
}

/// Coin flip every few seconds (`coinspin`): still for 70% of the loop, then a half turn and back.
class CoinSpin extends StatefulWidget {
  const CoinSpin({super.key, required this.child, this.period = const Duration(seconds: 3)});
  final Widget child;
  final Duration period;

  @override
  State<CoinSpin> createState() => _CoinSpinState();
}

class _CoinSpinState extends State<CoinSpin> with SingleTickerProviderStateMixin, AmbientLoop {
  @override
  Duration get loopDuration => widget.period;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: loop,
        child: RepaintBoundary(child: widget.child),
        builder: (_, child) {
          final v = loop.value;
          double turn = 0;
          if (v > 0.7 && v <= 0.85) turn = Curves.easeInOut.transform((v - 0.7) / 0.15);
          if (v > 0.85) turn = 1 - Curves.easeInOut.transform((v - 0.85) / 0.15);
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.002)
              ..rotateY(math.pi * turn),
            child: child,
          );
        },
      ),
    );
  }
}

/// Slow Ken Burns zoom on photos (`kb`): scales to 110% and drifts 6 px, then back.
class KenBurns extends StatefulWidget {
  const KenBurns({super.key, required this.child, this.period = const Duration(seconds: 9)});
  final Widget child;
  final Duration period;

  @override
  State<KenBurns> createState() => _KenBurnsState();
}

class _KenBurnsState extends State<KenBurns> with SingleTickerProviderStateMixin, AmbientLoop {
  @override
  Duration get loopDuration => widget.period;
  @override
  bool get reverse => true;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: loop,
        child: RepaintBoundary(child: widget.child),
        builder: (_, child) {
          final v = Curves.easeInOut.transform(loop.value);
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..translateByDouble(-6 * v, 0, 0, 1)
              ..scaleByDouble(1 + 0.1 * v, 1 + 0.1 * v, 1, 1),
            child: child,
          );
        },
      ),
    );
  }
}

/// Small dot with a ring that keeps pulsing outward (`.live::before` + `pulse`).
class PulseDot extends StatefulWidget {
  const PulseDot({super.key, this.color = Colors.white, this.size = 7, this.ring = const Color(0xB3111111)});
  final Color color;
  final double size;
  final Color ring;

  @override
  State<PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<PulseDot> with SingleTickerProviderStateMixin, AmbientLoop {
  @override
  Duration get loopDuration => const Duration(milliseconds: 1400);

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: loop,
        builder: (_, _) {
          final v = loop.value;
          return SizedBox(
            width: widget.size,
            height: widget.size,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: widget.color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: widget.ring.withValues(alpha: widget.ring.a * (1 - v)),
                    spreadRadius: 10 * v,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Gentle floating bob (`float`, `bob`).
class Bob extends StatefulWidget {
  const Bob({super.key, required this.child, this.distance = 10, this.period = const Duration(seconds: 5)});
  final Widget child;
  final double distance;
  final Duration period;

  @override
  State<Bob> createState() => _BobState();
}

class _BobState extends State<Bob> with SingleTickerProviderStateMixin, AmbientLoop {
  @override
  Duration get loopDuration => widget.period;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: loop,
        child: RepaintBoundary(child: widget.child),
        builder: (_, child) =>
            Transform.translate(offset: Offset(0, -widget.distance * math.sin(loop.value * math.pi)), child: child),
      ),
    );
  }
}

/// Plays a one-shot springy "pop" (`pop`, `chipOn`, `cbump`, `ipop`) whenever [trigger] changes.
class PopOnChange extends StatefulWidget {
  const PopOnChange({
    super.key,
    required this.trigger,
    required this.child,
    this.scale = 1.08,
    this.rotate = 0,
    this.duration = const Duration(milliseconds: 450),
  });

  final Object? trigger;
  final Widget child;
  final double scale;

  /// Peak rotation in degrees (the nav icon tilts -6°).
  final double rotate;
  final Duration duration;

  @override
  State<PopOnChange> createState() => _PopOnChangeState();
}

class _PopOnChangeState extends State<PopOnChange> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration);

  @override
  void didUpdateWidget(PopOnChange old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger && !_still(context)) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (_, child) {
        // Peak at 40% of the run, as in the keyframes.
        final v = _c.value;
        final k = v < 0.4 ? Curves.easeOut.transform(v / 0.4) : 1 - Curves.easeInOut.transform((v - 0.4) / 0.6);
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..rotateZ(widget.rotate * math.pi / 180 * k)
            ..scaleByDouble(1 + (widget.scale - 1) * k, 1 + (widget.scale - 1) * k, 1, 1),
          child: child,
        );
      },
    );
  }
}

/// Endless slow rotation (`spin`), clockwise or reversed.
class Spin extends StatefulWidget {
  const Spin({super.key, required this.child, required this.period, this.reverse = false});
  final Widget child;
  final Duration period;
  final bool reverse;

  @override
  State<Spin> createState() => _SpinState();
}

class _SpinState extends State<Spin> with SingleTickerProviderStateMixin, AmbientLoop {
  @override
  Duration get loopDuration => widget.period;

  @override
  Widget build(BuildContext context) =>
      RotationTransition(turns: widget.reverse ? ReverseAnimation(loop) : loop, child: widget.child);
}

/// Card tilts toward the finger in 3D and springs back on release (prototype `tilt()`).
/// With [glare], a soft light follows the finger across the surface, clipped to that shape.
class Tilt extends StatefulWidget {
  const Tilt({super.key, required this.child, this.maxDegrees = 5, this.glare});
  final Widget child;
  final double maxDegrees;
  final BorderRadius? glare;

  @override
  State<Tilt> createState() => _TiltState();
}

class _TiltState extends State<Tilt> {
  Offset _t = Offset.zero;

  void _move(PointerEvent e) {
    if (_still(context)) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final p = e.localPosition;
    setState(() => _t = Offset(p.dx / box.size.width - 0.5, p.dy / box.size.height - 0.5));
  }

  void _reset([PointerEvent? _]) => setState(() => _t = Offset.zero);

  @override
  Widget build(BuildContext context) {
    final k = widget.maxDegrees * 2 * math.pi / 180;
    return Listener(
      onPointerDown: _move,
      onPointerMove: _move,
      onPointerUp: _reset,
      onPointerCancel: _reset,
      child: TweenAnimationBuilder<Offset>(
        tween: Tween(end: _t),
        duration: Duration(milliseconds: _t == Offset.zero ? 450 : 120),
        curve: _t == Offset.zero ? OasisMotion.spring : Curves.easeOut,
        child: widget.child,
        builder: (_, t, child) {
          final glare = widget.glare;
          // Strongest at the edges, gone at rest; never above 22% white.
          final light = (t.distance * 0.5).clamp(0.0, 0.22);
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 1 / 700)
              ..rotateY(t.dx * k)
              ..rotateX(-t.dy * k),
            // Same tree at rest and in motion, so the card's own animations never restart.
            child: glare == null
                ? child
                : Stack(
                    children: [
                      child!,
                      Positioned.fill(
                        child: IgnorePointer(
                          child: ClipRRect(
                            borderRadius: glare,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: RadialGradient(
                                  center: Alignment(t.dx * 2, t.dy * 2),
                                  radius: 0.9,
                                  colors: [
                                    Colors.white.withValues(alpha: light),
                                    Colors.white.withValues(alpha: 0),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }
}
