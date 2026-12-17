import 'package:material_ui/material_ui.dart';

/// Brand colours from docs/brand-guide.md. Never use raw colours in widgets.
///
/// Brand colours (golds, coral, the black panels) are the same in both themes. Role colours
/// (background, surfaces, text, lines, tints) follow the active theme: the app calls
/// [useBrightness] from its theme, and rebuilds the screens when it changes.
abstract final class OasisColors {
  static bool _dark = false;

  /// Whether the dark palette is active.
  static bool get isDark => _dark;

  /// Switches the role colours; called by the app before its screens build.
  static void useBrightness(Brightness b) => _dark = b == Brightness.dark;

  static Color _pick(Color light, Color dark) => _dark ? dark : light;

  // Roles: light value, then the "royal night" dark value (warm black, champagne gold).
  static const backgroundLight = Color(0xFFF5F4F1);
  static const backgroundDark = Color(0xFF0E0D0B);
  static Color get background => _pick(backgroundLight, backgroundDark);
  static Color get surface => _pick(const Color(0xFFFFFFFF), const Color(0xFF1B1916));
  static Color get surfaceAlt => _pick(const Color(0xFFECEBE7), const Color(0xFF26231F));

  /// Main text and icons: near-black on light, warm ivory on dark.
  static Color get ink => _pick(const Color(0xFF111111), const Color(0xFFF4EFE6));
  static Color get inkSoft => _pick(const Color(0xFF3A3A3A), const Color(0xFFD8D1C4));
  static Color get muted => _pick(const Color(0xFF666666), const Color(0xFFA59D90));
  static Color get line => _pick(const Color(0x1A000000), const Color(0x1FFFFFFF));
  static Color get goldTint => _pick(const Color(0xFFFFF2CF), const Color(0xFF2B2418));
  static Color get goldTextOnTint => _pick(const Color(0xFF8A5A12), const Color(0xFFF0CF85));
  static Color get danger => _pick(const Color(0xFFD13F3F), const Color(0xFFFF8579));
  static Color get success => _pick(const Color(0xFF1D6B3A), const Color(0xFF8FD3A8));
  static Color get successTint => _pick(const Color(0xFFE7F2EA), const Color(0xFF16261C));
  static Color get warningTint => _pick(const Color(0xFFFFF1D2), const Color(0xFF2B2418));
  static Color get dangerTint => _pick(const Color(0xFFFDECEA), const Color(0xFF34191A));

  /// Champagne icon tiles: soft gold tint with a bronze icon (about 6.5:1 either way).
  static Color get champagneLight => _pick(const Color(0xFFFFF6DF), const Color(0xFF332A1B));
  static Color get champagne => _pick(const Color(0xFFF3DFAE), const Color(0xFF2A2216));
  static Color get bronze => _pick(const Color(0xFF7A4E0E), const Color(0xFFEACB8A));

  /// Solid champagne for the nav's active pill, light to deep (the same in both themes).
  static const champagneSolid = Color(0xFFEFD8A6);
  static const champagneDeep = Color(0xFFE0C084);

  /// The text and icons on solid champagne.
  static const onChampagne = Color(0xFF7A4E0E);

  /// Idle icons on the nav dock (about 4.8:1).
  static Color get dockIdle => _pick(const Color(0xFF77726A), const Color(0xFFA59D90));

  /// Switch track when off.
  static Color get switchOff => _pick(const Color(0xFFE6E1D8), const Color(0xFF3A352E));
  static Color get glassFill => _pick(const Color(0x94FFFFFF), const Color(0x2EFFFFFF));
  static Color get glassFill2 => _pick(const Color(0x57FFFFFF), const Color(0x14FFFFFF));
  static Color get glassEdge => _pick(const Color(0xD9FFFFFF), const Color(0x24FFFFFF));

  // Brand: the same in both themes.
  static const gold = Color(0xFFB8862F);
  static const goldLight = Color(0xFFF6DC98);
  static const goldMid = Color(0xFFD9A94E);
  static const goldDeep = Color(0xFFB9852E);
  static const coral = Color(0xFFFF6F5B);
  static const onGold = Color(0xFF1B140A);

  /// Solid black for fills (buttons, chips, tiles), not text.
  static const black = Color(0xFF111111);
  static const onInk = Color(0xFFFFFFFF);

  /// Secondary text on black panels (about 9:1 on black).
  static const onInkMuted = Color(0xB8FFFFFF);

  /// Hairlines and tracks on black panels.
  static const onInkLine = Color(0x24FFFFFF);

  /// The black premium panel behind the wallet and membership.
  static const panel = Color(0xFF0B0A09);
  static const panelLift = Color(0xFF2A2621);
}

abstract final class OasisGradients {
  static const black = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3A3A3A), Color(0xFF111111), Color(0xFF0A0A0A)],
    stops: [0, 0.55, 1],
  );
  static const wallet = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3A3A3A), Color(0xFF151515), Color(0xFF050505)],
    stops: [0, 0.55, 1],
  );
  static const gold = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [OasisColors.goldLight, OasisColors.goldMid, OasisColors.goldDeep],
    stops: [0, 0.55, 1],
  );
  static LinearGradient get glass => LinearGradient(
    begin: const Alignment(-0.6, -1),
    end: const Alignment(0.6, 1),
    colors: [OasisColors.glassFill, OasisColors.glassFill2],
  );
  static LinearGradient get goldTint => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: OasisColors.isDark
        ? const [Color(0xFF2E2617), Color(0xFF3B2E19)]
        : const [Color(0xFFFFF2CF), Color(0xFFFFE0A6)],
  );
  static LinearGradient get champagne => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [OasisColors.champagneLight, OasisColors.champagne],
  );
}

abstract final class OasisRadius {
  static const small = 12.0;
  static const input = 16.0;
  static const row = 18.0;
  static const button = 18.0;
  static const card = 22.0;
  static const nav = 26.0;
  static const hero = 28.0;
  static const pill = 999.0;
}

/// 4 px grid.
abstract final class OasisSpace {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const xxxl = 32.0;
  static const screen = 20.0;
}

/// Screen sizes, from the prototype's phone, tablet and web modes.
abstract final class OasisLayout {
  /// From this window width the app uses the side menu instead of the bottom nav (tablets, desktop).
  static const wide = 700.0;

  /// Side menu width.
  static const sideNav = 200.0;

  /// Content wider than this splits Home into two columns.
  static const split = 720.0;

  /// Single-column screens (profile, top-up, review) stay this wide on big screens.
  static const narrow = 520.0;

  /// Widest the content area gets on large desktops.
  static const maxContent = 1180.0;

  /// Item grids fit as many columns of at least this width as there is room for.
  static const gridMinTile = 160.0;

  /// Bottom sheets become centred cards this wide on big screens.
  static const dialog = 480.0;

  /// Cart bar and toasts float at this width on big screens.
  static const floating = 360.0;

  /// Big-screen page padding.
  static const widePadH = 32.0;
  static const widePadTop = 28.0;

  static bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= wide;

  /// Columns for an item grid of [width], at least two.
  static int gridColumns(double width, {double gap = 12}) => ((width + gap) / (gridMinTile + gap)).floor().clamp(2, 8);
}

abstract final class OasisMotion {
  static const spring = Cubic(0.34, 1.56, 0.64, 1);
  static const ease = Cubic(0.2, 0.8, 0.2, 1);
  static const press = Duration(milliseconds: 180);
  static const chip = Duration(milliseconds: 400);
  static const pill = Duration(milliseconds: 550);
  static const sheet = Duration(milliseconds: 600);
  static const countUp = Duration(milliseconds: 900);
}

abstract final class OasisShadows {
  static const glass = [
    BoxShadow(color: Color(0x47281E0A), offset: Offset(0, 12), blurRadius: 32, spreadRadius: -14),
    BoxShadow(color: Color(0x14281E0A), offset: Offset(0, 2), blurRadius: 6, spreadRadius: -2),
  ];
  static const primaryButton = [
    BoxShadow(color: Color(0xA6000000), offset: Offset(0, 14), blurRadius: 30, spreadRadius: -12),
  ];
  static const hero = [BoxShadow(color: Color(0x8C000000), offset: Offset(0, 28), blurRadius: 50, spreadRadius: -26)];
}
