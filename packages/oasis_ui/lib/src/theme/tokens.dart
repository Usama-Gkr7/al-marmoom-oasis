import 'package:material_ui/material_ui.dart';

/// Brand colours from docs/brand-guide.md. Never use raw colours in widgets.
abstract final class OasisColors {
  static const background = Color(0xFFF5F4F1);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceAlt = Color(0xFFECEBE7);
  static const ink = Color(0xFF111111);
  static const inkSoft = Color(0xFF3A3A3A);
  static const muted = Color(0xFF666666);
  static const line = Color(0x1A000000);
  static const gold = Color(0xFFB8862F);
  static const goldLight = Color(0xFFF6DC98);
  static const goldMid = Color(0xFFD9A94E);
  static const goldDeep = Color(0xFFB9852E);
  static const goldTint = Color(0xFFFFF2CF);
  static const goldTextOnTint = Color(0xFF8A5A12);
  static const coral = Color(0xFFFF6F5B);
  static const danger = Color(0xFFD13F3F);
  static const success = Color(0xFF1D6B3A);
  static const successTint = Color(0xFFE7F2EA);
  static const warningTint = Color(0xFFFFF1D2);
  static const dangerTint = Color(0xFFFDECEA);
  static const onInk = Color(0xFFFFFFFF);

  /// Secondary text on black panels (about 9:1 on ink).
  static const onInkMuted = Color(0xB8FFFFFF);

  /// Hairlines and tracks on black panels.
  static const onInkLine = Color(0x24FFFFFF);

  /// The black premium panel behind the wallet and membership.
  static const panel = Color(0xFF0B0A09);
  static const panelLift = Color(0xFF2A2621);

  /// Champagne icon tiles: soft gold tint with a bronze icon (about 6.5:1).
  static const champagneLight = Color(0xFFFFF6DF);
  static const champagne = Color(0xFFF3DFAE);
  static const bronze = Color(0xFF7A4E0E);

  /// Solid champagne for the nav dock, light to deep.
  static const champagneSolid = Color(0xFFEFD8A6);
  static const champagneDeep = Color(0xFFE0C084);

  /// Idle icons on the white dock (about 4.8:1 on white).
  static const dockIdle = Color(0xFF77726A);

  /// Switch track when off.
  static const switchOff = Color(0xFFE6E1D8);
  static const onGold = Color(0xFF1B140A);
  static const glassFill = Color(0x94FFFFFF);
  static const glassFill2 = Color(0x57FFFFFF);
  static const glassEdge = Color(0xD9FFFFFF);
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
  static const glass = LinearGradient(
    begin: Alignment(-0.6, -1),
    end: Alignment(0.6, 1),
    colors: [OasisColors.glassFill, OasisColors.glassFill2],
  );
  static const goldTint = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFF2CF), Color(0xFFFFE0A6)],
  );
  static const champagne = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [OasisColors.champagneLight, OasisColors.champagne],
  );
  static const loyalty = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFF6E2), Color(0xFFFFE4D4), Color(0xFFF3F0EA), Color(0xFFE9E3FF)],
    stops: [0, 0.4, 0.75, 1],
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
