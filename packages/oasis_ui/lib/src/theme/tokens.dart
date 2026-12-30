import 'package:material_ui/material_ui.dart';

/// Brand colours from docs/brand-guide.md. Never use raw colours in widgets.
///
/// Brand colours (golds, the black panels) are the same in both themes. Role colours
/// (background, surfaces, text, lines, tints) follow the active theme: the app calls
/// [useBrightness] from its theme, and rebuilds the screens when it changes.
abstract final class OasisColors {
  static bool _dark = false;

  /// Whether the dark palette is active.
  static bool get isDark => _dark;

  /// Switches the role colours; called by the app before its screens build.
  static void useBrightness(Brightness b) => _dark = b == Brightness.dark;

  static Color _pick(Color light, Color dark) => _dark ? dark : light;

  // Roles: light value, then the "Midnight Majlis" dark value: fully matte plum-charcoal over
  // charcoal stone with soft purple and brown light, ivory text and accents; gold on the card and carousels.
  static const backgroundLight = Color(0xFFF5F4F1);
  static const backgroundDark = Color(0xFF131118);
  static Color get background => _pick(backgroundLight, backgroundDark);
  static Color get surface => _pick(const Color(0xFFFFFFFF), const Color(0xFF1C1A22));
  static Color get surfaceAlt => _pick(const Color(0xFFECEBE7), const Color(0xFF26232D));

  /// Main text and icons: near-black on light, warm ivory on dark.
  static Color get ink => _pick(const Color(0xFF111111), const Color(0xFFF3EEE6));
  static Color get inkSoft => _pick(const Color(0xFF3A3A3A), const Color(0xFFD6D1C8));
  static Color get muted => _pick(const Color(0xFF666666), const Color(0xFFA09C95));
  static Color get line => _pick(const Color(0x1A000000), const Color(0x1AFFFFFF));

  /// The one accent for controls, selection, progress and highlights: matte graphite on light,
  /// warm ivory on dark. Gold is kept for the membership card and the logo only.
  static Color get accent => _pick(const Color(0xFF1C1C1E), const Color(0xFFEDE7DC));

  /// Text and icons on [accent].
  static Color get onAccent => _pick(const Color(0xFFFFFFFF), const Color(0xFF111111));

  /// Soft neutral tint for highlighted panels (the old gold tint, now neutral).
  static Color get goldTint => _pick(const Color(0xFFF0EEEA), const Color(0xFF26232D));
  static Color get goldTextOnTint => _pick(const Color(0xFF3A3A3C), const Color(0xFFE5DFD5));
  static Color get danger => _pick(const Color(0xFFD13F3F), const Color(0xFFFF9E92));
  static Color get success => _pick(const Color(0xFF1D6B3A), const Color(0xFF8FD3A8));
  static Color get successTint => _pick(const Color(0xFFE7F2EA), const Color(0xFF1D2420));
  static Color get warningTint => _pick(const Color(0xFFFFF1D2), const Color(0xFF26231D));
  static Color get dangerTint => _pick(const Color(0xFFFDECEA), const Color(0xFF2E1F1D));

  /// Secondary accent text and icons (neutral; about 7:1 either way).
  static Color get bronze => _pick(const Color(0xFF48484A), const Color(0xFFCFC9BF));

  /// Idle icons on the nav dock (about 4.8:1).
  static Color get dockIdle => _pick(const Color(0xFF77726A), const Color(0xFF8F8B85));

  /// Switch track when off.
  static Color get switchOff => _pick(const Color(0xFFE6E1D8), const Color(0xFF30313C));
  static Color get glassFill => _pick(const Color(0x94FFFFFF), const Color(0x14FFFFFF));
  static Color get glassFill2 => _pick(const Color(0x57FFFFFF), const Color(0x14FFFFFF));
  static Color get glassEdge => _pick(const Color(0xD9FFFFFF), const Color(0x1AFFFFFF));

  /// Matte gold for the night theme's carousels: flat, low contrast, no shine.
  static const matteGold = Color(0xFFD0B47C);

  /// Text on call-to-action buttons: dark on the night theme's ivory, white on black by day.
  static Color get onCta => _pick(const Color(0xFFFFFFFF), const Color(0xFF14161F));

  // Brand gold: the membership card, the logo, and on the night theme call-to-action buttons
  // and carousels (matte). Never general controls.
  static const gold = Color(0xFFB8862F);
  static const goldLight = Color(0xFFF6DC98);
  static const goldMid = Color(0xFFD9A94E);
  static const goldDeep = Color(0xFFB9852E);

  /// Count badges and dots: black on light, ivory at night. Never a bright alert colour.
  static Color get badge => _pick(const Color(0xFF111111), const Color(0xFFEDE7DC));
  static Color get onBadge => _pick(const Color(0xFFFFFFFF), const Color(0xFF111111));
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

/// The oasis sky by the hour (local time at the oasis), for the day page and the night theme.
enum OasisSky {
  dawn,
  day,
  sunset,
  evening;

  static OasisSky at(int hour) => switch (hour) {
    >= 6 && < 9 => dawn,
    >= 9 && < 16 => day,
    >= 16 && < 19 => sunset,
    _ => evening,
  };

  /// After sunset and before dawn: when "Oasis time" switches to the night theme.
  bool get isNight => this == evening;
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

  /// Matte gold fill for call-to-action buttons on the night theme: an almost flat, soft champagne.
  static const matteGold = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFD6BC85), Color(0xFFC5A86E)],
  );

  /// The day theme's page: warm pearl, with the coloured glows of the prototype painted over it by
  /// the backdrop. A breath warmer at sunset and after dark. Muted text keeps 4.5:1 or more.
  static LinearGradient daySky(int hour) => LinearGradient(
    begin: const Alignment(-0.6, -1),
    end: const Alignment(0.6, 1),
    stops: const [0, 0.55, 1],
    colors: switch (OasisSky.at(hour)) {
      OasisSky.dawn => const [Color(0xFFF8F5F1), Color(0xFFF5F3EF), Color(0xFFF3F0EB)],
      OasisSky.day => const [Color(0xFFF7F6F3), Color(0xFFF5F4F1), Color(0xFFF2F1ED)],
      OasisSky.sunset => const [Color(0xFFF8F4EE), Color(0xFFF6F2EB), Color(0xFFF3EEE6)],
      OasisSky.evening => const [Color(0xFFF5F2EC), Color(0xFFF2EFE8), Color(0xFFEFEBE3)],
    },
  );

  /// The glow at the top right of the day page, in the colour of the sky at [hour]: rose at dawn,
  /// the prototype's peach by day, amber at sunset, a soft dusk after dark.
  static Color dayGlow(int hour) => switch (OasisSky.at(hour)) {
    OasisSky.dawn => const Color(0x8CF5B2B0),
    OasisSky.day => const Color(0x8CFFA878),
    OasisSky.sunset => const Color(0x99FF9C5A),
    OasisSky.evening => const Color(0x73D9B88A),
  };

  /// Real brand gold, for cards and card details only (membership card, card chip, card figures),
  /// and the finished Ready step of a live order.
  static const brandGold = _gold;
  static const _gold = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [OasisColors.goldLight, OasisColors.goldMid, OasisColors.goldDeep],
    stops: [0, 0.55, 1],
  );

  /// The accent fill for progress, the current step and small highlights: matte graphite on
  /// light, ivory on dark (kept under its old name; it is no longer gold).
  static LinearGradient get gold => OasisColors.isDark ? _ivory : _graphite;
  static const _graphite = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3A3A3C), Color(0xFF1C1C1E)],
  );
  static const _ivory = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF3EEE6), Color(0xFFDCD5C9)],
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
        ? const [Color(0xFF1F1D26), Color(0xFF26232D)]
        : const [Color(0xFFF7F7F5), Color(0xFFEFEEEB)],
  );
}

abstract final class OasisRadius {
  // Tighter corners read as tailored rather than playful.
  static const small = 10.0;
  static const input = 11.0;
  static const row = 12.0;
  static const button = 12.0;
  static const card = 13.0;
  static const nav = 22.0;
  static const hero = 18.0;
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
  static const screen = 16.0;
}

/// Control sizes, close to iPhone apps. Visible sizes; every tap area stays 44 or more.
abstract final class OasisSize {
  static const button = 42.0;
  static const field = 40.0;
  static const search = 34.0;
  static const tabs = 30.0;
  static const chip = 28.0;
  static const iconButton = 32.0;
  static const tap = 44.0;
  static const nav = 48.0;
  static const navIcon = 19.0;
  static const icon = 17.0;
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
  static const gridMinTile = 150.0;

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

/// The Orbit design's ring, glow and display-price colours: matte gold at night; by day the brand
/// gold, used only for rings and marks (gold text on white fails contrast).
abstract final class OasisOrbit {
  static Color get ring => OasisColors.isDark ? OasisColors.matteGold : OasisColors.gold;
  static Color get track => OasisColors.isDark ? const Color(0x24F4EFE6) : const Color(0xFFE3E0DA);
  static Color get glow => OasisColors.isDark ? const Color(0x47D9A94E) : const Color(0x33D9A94E);
  static Color get price => OasisColors.isDark ? OasisColors.matteGold : OasisColors.ink;
  static Color get plateShadow => OasisColors.isDark ? const Color(0xB3000000) : const Color(0x73503710);
  static Color get eyebrow => OasisColors.isDark ? OasisColors.matteGold : OasisColors.bronze;
  static const soldOutTint = Color(0xFF888888);
}

abstract final class OasisMotion {
  /// Settles smoothly with no overshoot: weighted, never bouncy.
  static const spring = Cubic(0.22, 1, 0.36, 1);
  static const ease = Cubic(0.2, 0.8, 0.2, 1);
  static const press = Duration(milliseconds: 180);
  static const chip = Duration(milliseconds: 400);
  static const pill = Duration(milliseconds: 550);
  static const sheet = Duration(milliseconds: 600);
  static const countUp = Duration(milliseconds: 900);

  /// How long a button's success tick shows before the screen moves on.
  static const doneBeat = Duration(milliseconds: 650);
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
