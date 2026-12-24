import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';

/// Plays 0 → 1 when the chart first shows and again when its data changes; jumps straight to 1
/// when the system asks for reduced motion.
mixin _DrawIn<T extends StatefulWidget> on State<T>, SingleTickerProviderStateMixin<T> {
  late final AnimationController draw = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  late final Animation<double> progress = CurvedAnimation(parent: draw, curve: OasisMotion.spring);

  void replay() {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      draw.value = 1;
    } else {
      draw.forward(from: 0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (draw.status == AnimationStatus.dismissed) replay();
  }

  @override
  void dispose() {
    draw.dispose();
    super.dispose();
  }
}

/// A trend over time: one gold line with a soft fill, and the period before as a quiet dashed line.
/// Hover or touch shows a crosshair and a readout of both values at that point.
class TrendChart extends StatefulWidget {
  const TrendChart({
    super.key,
    required this.values,
    required this.labels,
    required this.format,
    this.axisFormat,
    this.previous,
    this.tooltipTitles,
    this.seriesName = 'This period',
    this.previousName = 'Period before',
    this.height = 240,
  });

  /// This period's values; it may be shorter than [labels] when the period is still running, and
  /// then the line stops at the last one (now).
  final List<num> values;

  /// The x-axis label of each point (a few are drawn, every one shows in the readout).
  final List<String> labels;
  final List<num>? previous;
  final List<String>? tooltipTitles;
  final String Function(num value) format;

  /// Shorter numbers for the grid labels; [format] when null.
  final String Function(num value)? axisFormat;
  final String seriesName;
  final String previousName;
  final double height;

  @override
  State<TrendChart> createState() => _TrendChartState();
}

class _TrendChartState extends State<TrendChart> with SingleTickerProviderStateMixin, _DrawIn {
  int? _hover;

  @override
  void didUpdateWidget(TrendChart old) {
    super.didUpdateWidget(old);
    if (!_same(old.values, widget.values) || !_same(old.previous ?? const [], widget.previous ?? const [])) {
      _hover = null;
      replay();
    }
  }

  static bool _same(List<num> a, List<num> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _point(Offset at, double width) {
    final n = widget.labels.length;
    if (n == 0) return;
    final x = (at.dx - _TrendPainter.left).clamp(0, width - _TrendPainter.left);
    final i = n == 1 ? 0 : (x / (width - _TrendPainter.left) * (n - 1)).round().clamp(0, n - 1);
    if (i != _hover) setState(() => _hover = i);
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.values;
    final total = v.fold<num>(0, (s, x) => s + x);
    return Semantics(
      label: '${widget.seriesName}: ${widget.format(total)} over ${v.length} points',
      // Its own layer, so drawing in and hovering never repaint the rest of the page.
      child: RepaintBoundary(
        child: SizedBox(
          height: widget.height,
          child: LayoutBuilder(
            builder: (context, box) => MouseRegion(
              onHover: (e) => _point(e.localPosition, box.maxWidth),
              onExit: (_) => setState(() => _hover = null),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (e) => _point(e.localPosition, box.maxWidth),
                onHorizontalDragUpdate: (e) => _point(e.localPosition, box.maxWidth),
                child: AnimatedBuilder(
                  animation: progress,
                  builder: (context, _) => Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _TrendPainter(
                            values: v,
                            previous: widget.previous,
                            labels: widget.labels,
                            format: widget.axisFormat ?? widget.format,
                            t: progress.value,
                            hover: _hover,
                            ink: OasisColors.ink,
                            muted: OasisColors.muted,
                            line: OasisColors.line,
                            surface: OasisColors.surface,
                          ),
                        ),
                      ),
                      if (_hover case final i? when i < widget.labels.length) _readout(i, box.maxWidth),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _readout(int i, double width) {
    final n = widget.labels.length;
    final plot = width - _TrendPainter.left;
    final x = _TrendPainter.left + (n == 1 ? plot / 2 : plot * i / (n - 1));
    const w = 180.0;
    final left = (x + 12 + w > width) ? x - 12 - w : x + 12;
    final prev = widget.previous;
    return Positioned(
      left: left.clamp(0, math.max(0, width - w)),
      top: 0,
      width: w,
      child: IgnorePointer(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: OasisColors.surface,
            borderRadius: BorderRadius.circular(OasisRadius.input),
            border: Border.all(color: OasisColors.line),
            boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 18, offset: Offset(0, 8))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text((widget.tooltipTitles ?? widget.labels)[i], style: OasisText.caption.copyWith(fontSize: 12)),
              const SizedBox(height: 4),
              if (i < widget.values.length)
                _key(OasisColors.accent, widget.format(widget.values[i]), widget.seriesName, dashed: false),
              if (prev != null && i < prev.length)
                _key(OasisColors.muted, widget.format(prev[i]), widget.previousName, dashed: true),
            ],
          ),
        ),
      ),
    );
  }

  // Values lead and labels follow; a short stroke keys the series.
  Widget _key(Color c, String value, String name, {required bool dashed}) => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: Row(
      children: [
        SizedBox(
          width: 14,
          height: 2,
          child: CustomPaint(painter: _Stroke(c, dashed: dashed)),
        ),
        const SizedBox(width: 8),
        Text(value, style: OasisText.title.copyWith(fontSize: 14, fontFeatures: const [FontFeature.tabularFigures()])),
        const SizedBox(width: 6),
        Expanded(
          child: Text(name, style: OasisText.caption.copyWith(fontSize: 11), overflow: TextOverflow.ellipsis),
        ),
      ],
    ),
  );
}

class _Stroke extends CustomPainter {
  _Stroke(this.color, {required this.dashed});
  final Color color;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final y = size.height / 2;
    if (!dashed) return canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    for (var x = 0.0; x < size.width; x += 6) {
      canvas.drawLine(Offset(x, y), Offset(math.min(x + 3, size.width), y), p);
    }
  }

  @override
  bool shouldRepaint(_Stroke old) => old.color != color;
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.values,
    required this.previous,
    required this.labels,
    required this.format,
    required this.t,
    required this.hover,
    required this.ink,
    required this.muted,
    required this.line,
    required this.surface,
  });

  /// Room for the value labels on the left and the dates at the bottom.
  static const left = 44.0;
  static const bottom = 26.0;
  static const top = 12.0;

  final List<num> values;
  final List<num>? previous;
  final List<String> labels;
  final String Function(num) format;
  final double t;
  final int? hover;
  final Color ink, muted, line, surface;

  @override
  void paint(Canvas canvas, Size size) {
    final plotW = size.width - left;
    final plotH = size.height - bottom - top;
    final all = [...values, ...?previous];
    final peak = all.fold<num>(0, math.max);
    final max = _niceMax(peak.toDouble());
    final n = labels.length;
    double x(int i) => left + (n <= 1 ? plotW / 2 : plotW * i / (n - 1));
    double y(num v) => top + plotH - plotH * (v / max) * t;

    // Recessive grid: four hairlines with their values.
    final grid = Paint()
      ..color = line
      ..strokeWidth = 1;
    for (var k = 0; k <= 3; k++) {
      final gy = top + plotH * (1 - k / 3);
      canvas.drawLine(Offset(left, gy), Offset(size.width, gy), grid);
      _text(canvas, format(max * k / 3), Offset(0, gy - 7), muted, 10, width: left - 8, alignRight: true);
    }
    // A handful of x labels, evenly spread, never colliding.
    final every = math.max(1, (n / math.max(1, plotW ~/ 72)).ceil());
    for (var i = 0; i < n; i += every) {
      _text(canvas, labels[i], Offset(x(i) - 30, size.height - bottom + 8), muted, 10, width: 60, center: true);
    }
    if (n == 0) return;

    final prev = previous;
    if (prev != null && prev.length == n) {
      final path = _path(prev, x, y);
      final dash = Paint()
        ..color = muted.withValues(alpha: 0.7)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      for (final m in path.computeMetrics()) {
        for (var d = 0.0; d < m.length; d += 7) {
          canvas.drawPath(m.extractPath(d, math.min(d + 4, m.length)), dash);
        }
      }
    }

    if (values.isEmpty) return;
    final path = _path(values, x, y);
    final fill = Path.from(path)
      ..lineTo(x(values.length - 1), top + plotH)
      ..lineTo(x(0), top + plotH)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = ui.Gradient.linear(Offset(0, top), Offset(0, top + plotH), [
          OasisColors.accent.withValues(alpha: 0.30 * t),
          OasisColors.accent.withValues(alpha: 0),
        ]),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = OasisColors.accent
        ..strokeWidth = 2.4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final h = hover;
    if (h != null && h < values.length) {
      canvas.drawLine(
        Offset(x(h), top),
        Offset(x(h), top + plotH),
        Paint()
          ..color = ink.withValues(alpha: 0.25)
          ..strokeWidth = 1,
      );
      // The dot wears a ring of the surface, so it reads over the line and the fill.
      canvas.drawCircle(Offset(x(h), y(values[h])), 6, Paint()..color = surface);
      canvas.drawCircle(Offset(x(h), y(values[h])), 4.5, Paint()..color = OasisColors.accent);
    }
  }

  /// A smooth line through the points (monotone, so it never overshoots below zero).
  static Path _path(List<num> v, double Function(int) x, double Function(num) y) {
    final p = Path()..moveTo(x(0), y(v[0]));
    for (var i = 1; i < v.length; i++) {
      final mid = (x(i - 1) + x(i)) / 2;
      p.cubicTo(mid, y(v[i - 1]), mid, y(v[i]), x(i), y(v[i]));
    }
    return p;
  }

  static double _niceMax(double v) {
    if (v <= 0) return 1;
    final mag = math.pow(10, (math.log(v) / math.ln10).floor()).toDouble();
    for (final step in [1, 1.5, 2, 3, 5, 7.5, 10]) {
      if (v <= step * mag) return step * mag;
    }
    return 10 * mag;
  }

  static void _text(
    Canvas c,
    String s,
    Offset at,
    Color color,
    double size, {
    required double width,
    bool alignRight = false,
    bool center = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: OasisText.caption.copyWith(
          fontSize: size,
          color: color,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      textAlign: alignRight ? TextAlign.right : (center ? TextAlign.center : TextAlign.left),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(minWidth: width, maxWidth: width);
    tp.paint(c, at);
    tp.dispose();
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.t != t || old.hover != hover || old.values != values || old.previous != previous || old.ink != ink;
}

/// One line of a ranked list: what it is, its value as text, and the number that sets the bar.
typedef RankedBar = ({String label, String value, num amount, String? detail});

/// A ranked list with thin gold bars that grow in one after another; values are written out, so
/// nothing hides behind a hover.
class RankedBars extends StatefulWidget {
  const RankedBars({super.key, required this.bars, this.empty = 'Nothing yet'});
  final List<RankedBar> bars;
  final String empty;

  @override
  State<RankedBars> createState() => _RankedBarsState();
}

class _RankedBarsState extends State<RankedBars> with SingleTickerProviderStateMixin, _DrawIn {
  @override
  void didUpdateWidget(RankedBars old) {
    super.didUpdateWidget(old);
    if (old.bars.length != widget.bars.length ||
        [for (var i = 0; i < old.bars.length; i++) old.bars[i].amount != widget.bars[i].amount].any((x) => x)) {
      replay();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bars = widget.bars;
    if (bars.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: OasisSpace.lg),
        child: Text(widget.empty, style: OasisText.caption),
      );
    }
    final max = bars.fold<num>(0, (m, b) => math.max(m, b.amount));
    return AnimatedBuilder(
      animation: draw,
      builder: (context, _) => Column(
        children: [
          for (final (i, b) in bars.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Semantics(
                label: '${b.label}: ${b.value}${b.detail == null ? '' : ', ${b.detail}'}',
                excludeSemantics: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            b.label,
                            style: OasisText.body.copyWith(fontSize: 14),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (b.detail case final d?) ...[
                          const SizedBox(width: 8),
                          Flexible(
                            flex: 2,
                            child: Text(
                              d,
                              style: OasisText.caption.copyWith(fontSize: 12),
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ],
                        const SizedBox(width: 10),
                        Text(
                          b.value,
                          style: OasisText.title.copyWith(
                            fontSize: 14,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LayoutBuilder(
                      builder: (context, box) {
                        // Each bar starts a little after the one above it.
                        final start = (i * 0.08).clamp(0.0, 0.6);
                        final local = ((draw.value - start) / (1 - start)).clamp(0.0, 1.0);
                        final share = max == 0 ? 0.0 : b.amount / max;
                        return Stack(
                          children: [
                            Container(
                              height: 8,
                              decoration: BoxDecoration(
                                color: OasisColors.surfaceAlt,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            Container(
                              height: 8,
                              width: box.maxWidth * share * OasisMotion.spring.transform(local),
                              decoration: BoxDecoration(
                                gradient: OasisGradients.gold,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Columns for a fixed set of slots (the hours of the day). The busiest one is gold, the rest quiet;
/// hover or touch a column for its value.
class ColumnBars extends StatefulWidget {
  const ColumnBars({
    super.key,
    required this.values,
    required this.labels,
    required this.describe,
    this.height = 160,
    this.labelEvery = 3,
  });

  final List<num> values;
  final List<String> labels;

  /// The readout for a column, for example "14:00 · 12 orders".
  final String Function(int index) describe;
  final double height;
  final int labelEvery;

  @override
  State<ColumnBars> createState() => _ColumnBarsState();
}

class _ColumnBarsState extends State<ColumnBars> with SingleTickerProviderStateMixin, _DrawIn {
  int? _hover;

  @override
  void didUpdateWidget(ColumnBars old) {
    super.didUpdateWidget(old);
    if (old.values.length != widget.values.length ||
        [for (var i = 0; i < old.values.length; i++) old.values[i] != widget.values[i]].any((x) => x)) {
      replay();
    }
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.values;
    final max = v.fold<num>(0, math.max);
    final peak = max == 0 ? -1 : v.indexOf(max);
    final shown = _hover ?? peak;
    // Drag across the columns to read each one: on a phone a column is too thin to aim at.
    return LayoutBuilder(
      builder: (context, box) => GestureDetector(
        onHorizontalDragUpdate: v.isEmpty
            ? null
            : (e) => setState(
                () => _hover = (e.localPosition.dx / box.maxWidth * v.length).floor().clamp(0, v.length - 1),
              ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 20,
              child: shown < 0
                  ? Text('No orders in this range', style: OasisText.caption)
                  : Text(widget.describe(shown), style: OasisText.title.copyWith(fontSize: 14)),
            ),
            const SizedBox(height: OasisSpace.sm),
            SizedBox(
              height: widget.height,
              child: AnimatedBuilder(
                animation: progress,
                builder: (context, _) => Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final (i, x) in v.indexed)
                      Expanded(
                        child: MouseRegion(
                          onEnter: (_) => setState(() => _hover = i),
                          onExit: (_) => setState(() => _hover = null),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTapDown: (_) => setState(() => _hover = i),
                            child: Semantics(
                              label: widget.describe(i),
                              excludeSemantics: true,
                              // The whole column is the hit target, not only the painted bar.
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 1.5),
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Container(
                                    height: math.max(
                                      2,
                                      (widget.height - 4) * (max == 0 ? 0 : x / max) * progress.value,
                                    ),
                                    decoration: BoxDecoration(
                                      color: i == shown
                                          ? OasisColors.accent
                                          : (x == 0
                                                ? OasisColors.surfaceAlt
                                                : OasisColors.accent.withValues(alpha: 0.45)),
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                    ),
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
            const SizedBox(height: 6),
            Row(
              children: [
                for (var i = 0; i < v.length; i++)
                  Expanded(
                    child: i % widget.labelEvery == 0
                        ? Text(
                            widget.labels[i],
                            style: OasisText.caption.copyWith(fontSize: 10),
                            maxLines: 1,
                            overflow: TextOverflow.visible,
                            softWrap: false,
                          )
                        : const SizedBox(),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
