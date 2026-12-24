import 'dart:math' as math;
import 'dart:ui' as ui show Gradient;
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// A CSS-style shadow. Outer shadows are never painted under the box (as in CSS), so
/// translucent glass stays clean instead of turning grey. Inset shadows draw the bright glass edges.
class CssShadow {
  const CssShadow(this.color, {this.dx = 0, this.dy = 0, this.blur = 0, this.spread = 0, this.inset = false});

  final Color color;
  final double dx;
  final double dy;
  final double blur;
  final double spread;
  final bool inset;
}

/// A CSS `linear-gradient(<angle>deg, …)`: the gradient line runs through the centre at [angle]
/// and is long enough to touch the corners, exactly as browsers draw it.
class CssLinear {
  const CssLinear(this.angle, this.colors, [this.stops]);

  final double angle;
  final List<Color> colors;
  final List<double>? stops;

  Shader shader(Rect rect, {double shift = 0}) {
    final a = angle * math.pi / 180;
    final dir = Offset(math.sin(a), -math.cos(a));
    final half = (rect.width * math.sin(a).abs() + rect.height * math.cos(a).abs()) / 2;
    final c = rect.center + dir * (shift * half * 2);
    final s = stops ?? [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)];
    return ui.Gradient.linear(c - dir * half, c + dir * half, colors, s);
  }
}

/// Everything that describes a glass surface from the prototype.
class GlassStyle {
  const GlassStyle({this.fill, this.color, this.border, this.borderWidth = 1, this.shadows = const [], this.blur = 0});

  final CssLinear? fill;
  final Color? color;
  final Color? border;
  final double borderWidth;
  final List<CssShadow> shadows;

  /// Backdrop blur radius in CSS px (0 = none). Use only on floating layers.
  final double blur;

  GlassStyle copyWith({CssLinear? fill, Color? color, Color? border, List<CssShadow>? shadows, double? blur}) =>
      GlassStyle(
        fill: fill ?? this.fill,
        color: color ?? this.color,
        border: border ?? this.border,
        borderWidth: borderWidth,
        shadows: shadows ?? this.shadows,
        blur: blur ?? this.blur,
      );

  static const _white90 = Color(0xE6FFFFFF);
  static const _white35 = Color(0x59FFFFFF);
  static const _edge = Color(0xD9FFFFFF);
  // Night: charcoal stone with a fine ivory hairline; selected things get a soft light rim, never gold.
  static const _darkEdge = Color(0x1FEBE1CD);
  static const _selectedRim = Color(0x40FFFFFF);
  static const _darkSoft = CssShadow(Color(0x99000000), dy: 16, blur: 30, spread: -14);
  static const _darkInsets = [CssShadow(Color(0x0DFFFFFF), dy: 1, blur: 1, inset: true)];
  static const _soft = CssShadow(Color(0x47281E0A), dy: 12, blur: 32, spread: -14);
  static const _glassInsets = [
    CssShadow(_white90, dy: 1, blur: 1, inset: true),
    CssShadow(_white35, dy: -1, blur: 1, inset: true),
  ];

  /// Cards, rows, chips and quick actions (`.glass`, `.card`, `.chip`).
  static GlassStyle get card => OasisColors.isDark ? _cardDark : _cardLight;
  // Cards sit lifted off the page: a lit top edge, a soft bevel at the foot, a tight contact
  // shadow and a long key shadow below.
  static const _cardDark = GlassStyle(
    // Matte charcoal, faintly lit from above, with an ivory hairline.
    fill: CssLinear(175, [Color(0xFF1F1F1F), Color(0xFF181818), Color(0xFF151515)], [0, 0.6, 1]),
    border: _darkEdge,
    shadows: [
      CssShadow(Color(0x0DFFFFFF), dy: 1, blur: 1, inset: true),
      CssShadow(Color(0x66000000), dy: 2, blur: 4),
      _darkSoft,
    ],
  );
  static const _cardLight = GlassStyle(
    fill: CssLinear(160, [Color(0xF7FFFFFF), Color(0xE6FFFBF3)]),
    border: _edge,
    shadows: [
      CssShadow(_white90, dy: 1, blur: 1, inset: true),
      CssShadow(Color(0x146B4A12), dy: -2, blur: 3, inset: true),
      CssShadow(Color(0x1A281E0A), dy: 2, blur: 4),
      CssShadow(Color(0x4D3C2A0E), dy: 18, blur: 34, spread: -16),
    ],
  );

  /// Floating frosted layers: nav, tabs, bell, points pill (`blur(24px)`).
  static GlassStyle get frosted => OasisColors.isDark ? _frostedDark : _frostedLight;
  static const _frostedDark = GlassStyle(
    fill: CssLinear(135, [Color(0xE61D1D1D), Color(0xD9141414)]),
    border: _darkEdge,
    shadows: [..._darkInsets, _darkSoft],
    blur: 24,
  );
  static const _frostedLight = GlassStyle(
    fill: CssLinear(135, [Color(0xB8FFFFFF), Color(0x61FFFFFF)]),
    border: _edge,
    shadows: [..._glassInsets, _soft],
    blur: 24,
  );

  /// Frosted look without the blur, for frosted controls that sit inside scrolling content.
  static GlassStyle get frostedFlat => OasisColors.isDark ? _frostedFlatDark : _frostedFlatLight;
  static const _frostedFlatDark = GlassStyle(
    fill: CssLinear(135, [Color(0xF51D1D1D), Color(0xF0141414)]),
    border: _darkEdge,
    shadows: [..._darkInsets, _darkSoft],
  );
  static const _frostedFlatLight = GlassStyle(
    fill: CssLinear(135, [Color(0xB8FFFFFF), Color(0x61FFFFFF)]),
    border: _edge,
    shadows: [..._glassInsets, _soft],
  );

  /// Selected chip and other small black controls; a soft light rim at night.
  static GlassStyle get ink => OasisColors.isDark ? _inkDark : _inkLight;
  static const _inkDark = GlassStyle(
    fill: CssLinear(145, [Color(0xFF151515), Color(0xFF0A0A0A)]),
    border: _selectedRim,
    shadows: [
      CssShadow(Color(0x14FFFFFF), dy: 1, inset: true),
      CssShadow(Color(0x8C000000), dy: 12, blur: 26, spread: -12),
    ],
  );
  static const _inkLight = GlassStyle(
    fill: CssLinear(145, [Color(0xFF2B2B2B), Color(0xFF0D0D0D)]),
    border: Color(0x29FFFFFF),
    shadows: [
      CssShadow(Color(0x38FFFFFF), dy: 1, inset: true),
      CssShadow(Color(0x8C000000), dy: 12, blur: 26, spread: -12),
    ],
  );

  /// Primary black button (`.btn.pri`); soft ivory with dark text at night, like a fine-dining menu.
  static GlassStyle get primary => OasisColors.isDark ? _primaryDark : _primaryLight;
  static const _primaryDark = GlassStyle(
    fill: CssLinear(180, [Color(0xFFF1EADC), Color(0xFFDCD2BF)]),
    shadows: [
      CssShadow(Color(0xB3000000), dy: 14, blur: 30, spread: -12),
      CssShadow(Color(0x80FFFFFF), dy: 1, inset: true),
    ],
  );
  static const _primaryLight = GlassStyle(
    fill: CssLinear(135, [Color(0xFF3A3A3A), Color(0xFF111111), Color(0xFF0A0A0A)], [0, 0.55, 1]),
    shadows: [
      CssShadow(Color(0xA6000000), dy: 14, blur: 30, spread: -12),
      CssShadow(Color(0x59FFFFFF), dy: 1, inset: true),
    ],
  );

  /// Black call to action with a fine light edge (the cart bar's "Review order").
  static GlassStyle get gold => OasisColors.isDark ? _goldDark : _goldLight;
  static const _goldDark = GlassStyle(
    fill: CssLinear(135, [Color(0xFF1C1C1C), Color(0xFF0B0B0B)]),
    border: _selectedRim,
    shadows: [
      CssShadow(Color(0x14FFFFFF), dy: 1, inset: true),
      CssShadow(Color(0x99000000), dy: 10, blur: 22, spread: -10),
    ],
  );
  static const _goldLight = GlassStyle(
    fill: CssLinear(135, [Color(0xFF2A2A2A), Color(0xFF0C0C0C)]),
    border: Color(0x40FFFFFF),
    shadows: [
      CssShadow(Color(0x26FFFFFF), dy: 1, inset: true),
      CssShadow(Color(0x8C000000), dy: 10, blur: 22, spread: -10),
    ],
  );

  /// Black wallet card.
  static const wallet = GlassStyle(
    fill: CssLinear(135, [Color(0xFF3A3A3A), Color(0xFF151515), Color(0xFF050505)], [0, 0.55, 1]),
    shadows: [
      CssShadow(Color(0x59FFFFFF), dy: 1, inset: true),
      CssShadow(Color(0x1AFFFFFF), dy: -1, inset: true),
      CssShadow(Color(0x8C000000), dy: 28, blur: 50, spread: -26),
    ],
  );

  /// White pill that slides inside segmented tabs.
  static GlassStyle get tabPill => OasisColors.isDark ? _tabPillDark : _tabPillLight;
  static const _tabPillDark = GlassStyle(
    color: Color(0xFF0B0B0B),
    border: Color(0x26FFFFFF),
    shadows: [
      CssShadow(Color(0x0DFFFFFF), dy: 1, inset: true),
      CssShadow(Color(0x80000000), dy: 6, blur: 14, spread: -6),
    ],
  );
  static const _tabPillLight = GlassStyle(
    color: Color(0xEBFFFFFF),
    shadows: [
      CssShadow(Color(0xFFFFFFFF), dy: 1, inset: true),
      CssShadow(Color(0x4D281E0A), dy: 6, blur: 14, spread: -6),
    ],
  );

  /// Black pill under the active side-menu item; a soft light rim at night.
  static GlassStyle get navPill => OasisColors.isDark ? _inkDark : _navPillLight;
  static const _navPillLight = GlassStyle(
    fill: CssLinear(135, [Color(0xFF2E2E2E), Color(0xFF0C0C0C)]),
    shadows: [
      CssShadow(Color(0x40FFFFFF), dy: 1, inset: true),
      CssShadow(Color(0xB3000000), dy: 10, blur: 22, spread: -10),
    ],
  );

  /// The cart bar: solid black, so the page underneath never shows through its text.
  /// No backdrop blur: the bar is opaque, and blur is the costliest effect on the web.
  static GlassStyle get smoke => OasisColors.isDark ? _smokeDark : _smokeLight;
  static const _smokeDark = GlassStyle(
    fill: CssLinear(135, [Color(0xFF1D1D1D), Color(0xFF0B0B0B)]),
    border: Color(0x33EBE1CD),
    shadows: [
      CssShadow(Color(0x14FFFFFF), dy: 1, inset: true),
      CssShadow(Color(0xB3000000), dy: 20, blur: 40, spread: -14),
    ],
  );
  static const _smokeLight = GlassStyle(
    fill: CssLinear(135, [Color(0xFF1C1B19), Color(0xFF0B0A09)]),
    border: Color(0x2EFFFFFF),
    shadows: [
      CssShadow(Color(0x2EFFFFFF), dy: 1, inset: true),
      CssShadow(Color(0x8C000000), dy: 20, blur: 40, spread: -14),
    ],
  );

  /// The phone nav dock: frosted liquid glass, see-through enough to show the page moving behind.
  static GlassStyle get dock => OasisColors.isDark ? _dockDark : _dockLight;
  static const _dockDark = GlassStyle(
    fill: CssLinear(180, [Color(0xA62C2C2E), Color(0x8C1C1C1E)]),
    border: Color(0x26FFFFFF),
    shadows: [
      CssShadow(Color(0x1FFFFFFF), dy: 1, blur: 1, inset: true),
      CssShadow(Color(0x99000000), dy: 16, blur: 34, spread: -12),
    ],
    blur: 24,
  );
  static const _dockLight = GlassStyle(
    fill: CssLinear(180, [Color(0xB8FFFFFF), Color(0x8CFFFFFF)]),
    border: Color(0xCCFFFFFF),
    shadows: [
      CssShadow(Color(0xFFFFFFFF), dy: 1, blur: 1, inset: true),
      CssShadow(Color(0x0F000000), dy: -1, blur: 1, inset: true),
      CssShadow(Color(0x2E000000), dy: 14, blur: 30, spread: -12),
    ],
    blur: 24,
  );

  /// The clear glass lens that slides under the active dock icon.
  static GlassStyle get lens => OasisColors.isDark ? _lensDark : _lensLight;
  static const _lensDark = GlassStyle(
    fill: CssLinear(180, [Color(0x33FFFFFF), Color(0x14FFFFFF)]),
    border: Color(0x33FFFFFF),
    shadows: [CssShadow(Color(0x33FFFFFF), dy: 1, blur: 1, inset: true)],
  );
  static const _lensLight = GlassStyle(
    fill: CssLinear(180, [Color(0xFFFFFFFF), Color(0xF2F7F7F8)]),
    border: Color(0x0F000000),
    shadows: [
      CssShadow(Color(0x1F000000), dy: 4, blur: 12, spread: -4),
      CssShadow(Color(0xFFFFFFFF), dy: 1, blur: 1, inset: true),
    ],
  );

  /// Bottom sheet glass.
  static GlassStyle get sheet => OasisColors.isDark ? _sheetDark : _sheetLight;
  static const _sheetDark = GlassStyle(
    fill: CssLinear(160, [Color(0xF51D1D1D), Color(0xF0131313)]),
    border: _darkEdge,
    shadows: [..._darkInsets, _darkSoft],
    blur: 24,
  );
  static const _sheetLight = GlassStyle(
    fill: CssLinear(160, [Color(0xDBFFFCF6), Color(0xB8FFF8EE)]),
    border: _edge,
    shadows: [..._glassInsets, _soft],
    blur: 24,
  );

  /// Invite and points cards: the card surface with a fine neutral rule.
  static GlassStyle get goldTint => OasisColors.isDark ? _goldTintDark : _goldTintLight;
  static const _goldTintDark = GlassStyle(
    fill: CssLinear(175, [Color(0xFF1F1F1F), Color(0xFF181818), Color(0xFF151515)], [0, 0.6, 1]),
    border: _darkEdge,
    shadows: [..._darkInsets, _darkSoft],
  );
  static const _goldTintLight = GlassStyle(
    fill: CssLinear(160, [Color(0xFFFFFFFF), Color(0xFFFFFCF6)]),
    border: Color(0x14000000),
    shadows: [
      CssShadow(_white90, dy: 1, blur: 1, inset: true),
      CssShadow(Color(0x1A281E0A), dy: 2, blur: 4),
      CssShadow(Color(0x4D3C2A0E), dy: 18, blur: 34, spread: -16),
    ],
  );

  /// Coral-tinted info banner (`.banner`).
  static GlassStyle get banner => OasisColors.isDark ? _bannerDark : _bannerLight;
  static const _bannerDark = GlassStyle(
    fill: CssLinear(120, [Color(0xFF2B201D), Color(0xFF1E1C1A)]),
    border: Color(0x66FF8C6E),
  );
  static const _bannerLight = GlassStyle(
    fill: CssLinear(120, [Color(0xFFFFF0E8), Color(0xFFFFF8EF)]),
    border: Color(0xFFF4CBB7),
  );

  /// White secondary button (`.btn.ghost`).
  static GlassStyle get ghost => OasisColors.isDark ? _ghostDark : _ghostLight;
  static const _ghostDark = GlassStyle(
    color: Color(0x0DFFFFFF),
    border: _darkEdge,
    shadows: [..._darkInsets, _darkSoft],
  );
  static const _ghostLight = GlassStyle(
    color: Color(0xFFFFFFFF),
    border: Color(0x1A000000),
    shadows: [
      CssShadow(Color(0x0D000000), dy: 1, blur: 2),
      CssShadow(Color(0x47000000), dy: 16, blur: 36, spread: -18),
    ],
  );

  /// Solid white card that carries an animated glow border.
  static GlassStyle get white => OasisColors.isDark ? _whiteDark : _whiteLight;
  static const _whiteDark = GlassStyle(color: Color(0xFF1A1A1A), shadows: [..._darkInsets, _darkSoft]);
  static const _whiteLight = GlassStyle(
    color: Color(0xFFFFFFFF),
    shadows: [
      CssShadow(Color(0x0D000000), dy: 1, blur: 2),
      CssShadow(Color(0x47000000), dy: 16, blur: 36, spread: -18),
    ],
  );
}

RRect _grow(RRect r, double d) => RRect.fromRectAndCorners(
  r.outerRect.inflate(d),
  topLeft: Radius.circular(math.max(0, r.tlRadiusX + d)),
  topRight: Radius.circular(math.max(0, r.trRadiusX + d)),
  bottomLeft: Radius.circular(math.max(0, r.blRadiusX + d)),
  bottomRight: Radius.circular(math.max(0, r.brRadiusX + d)),
);

double _sigma(double blur) => blur <= 0 ? 0 : blur / 2;

/// Paints a [GlassStyle]. [outer] paints only the outer shadows; [body] paints fill, inset edges and border.
class GlassPainter extends CustomPainter {
  const GlassPainter(this.style, this.radius, {this.outer = true, this.body = true, this.fillShift = 0});

  final GlassStyle style;
  final BorderRadius radius;
  final bool outer;
  final bool body;
  final double fillShift;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rr = radius.toRRect(rect);
    if (outer) {
      for (final s in style.shadows.where((s) => !s.inset)) {
        final reach = s.blur * 2 + s.spread.abs() + s.dx.abs() + s.dy.abs() + 4;
        canvas.save();
        canvas.clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(rect.inflate(reach))
            ..addRRect(rr),
        );
        final paint = Paint()..color = s.color;
        if (s.blur > 0) paint.maskFilter = MaskFilter.blur(BlurStyle.normal, _sigma(s.blur));
        canvas.drawRRect(_grow(rr.shift(Offset(s.dx, s.dy)), s.spread), paint);
        canvas.restore();
      }
    }
    if (!body) return;
    if (style.color != null) canvas.drawRRect(rr, Paint()..color = style.color!);
    if (style.fill != null) canvas.drawRRect(rr, Paint()..shader = style.fill!.shader(rect, shift: fillShift));
    final insets = style.shadows.where((s) => s.inset).toList();
    if (insets.isNotEmpty) {
      canvas.save();
      canvas.clipRRect(rr);
      for (final s in insets) {
        final hole = _grow(rr.shift(Offset(s.dx, s.dy)), -s.spread);
        final paint = Paint()..color = s.color;
        if (s.blur > 0) paint.maskFilter = MaskFilter.blur(BlurStyle.normal, _sigma(s.blur));
        canvas.drawPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(rect.inflate(s.blur * 2 + 4))
            ..addRRect(hole),
          paint,
        );
      }
      canvas.restore();
    }
    if (style.border != null && style.borderWidth > 0) {
      canvas.drawRRect(
        rr.deflate(style.borderWidth / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = style.borderWidth
          ..color = style.border!,
      );
    }
  }

  @override
  bool shouldRepaint(GlassPainter old) =>
      old.style != style ||
      old.radius != radius ||
      old.outer != outer ||
      old.body != body ||
      old.fillShift != fillShift;
}

/// A box drawn with a [GlassStyle], exactly like the prototype's CSS surfaces.
class GlassBox extends StatelessWidget {
  const GlassBox({
    super.key,
    required this.style,
    this.child,
    this.radius = 22,
    this.borderRadius,
    this.padding,
    this.width,
    this.height,
    this.alignment,
  });

  final GlassStyle style;
  final Widget? child;
  final double radius;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final AlignmentGeometry? alignment;

  @override
  Widget build(BuildContext context) {
    final br = borderRadius ?? BorderRadius.circular(radius);
    Widget content = child ?? const SizedBox.shrink();
    if (alignment != null) {
      content = Align(
        alignment: alignment!,
        widthFactor: width == null ? 1 : null,
        heightFactor: height == null ? 1 : null,
        child: content,
      );
    }
    if (padding != null) content = Padding(padding: padding!, child: content);
    if (style.blur <= 0) {
      return SizedBox(
        width: width,
        height: height,
        child: CustomPaint(painter: GlassPainter(style, br), child: content),
      );
    }
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: GlassPainter(style, br, body: false),
        child: ClipRRect(
          borderRadius: br,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: _sigma(style.blur), sigmaY: _sigma(style.blur)),
            child: CustomPaint(painter: GlassPainter(style, br, outer: false), child: content),
          ),
        ),
      ),
    );
  }
}
