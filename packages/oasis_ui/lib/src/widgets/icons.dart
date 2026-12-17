import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Line icon from the prototype's own set (24 px grid, 1.8 px rounded stroke).
class OasisIconData {
  const OasisIconData(this.paths);
  final String paths;
}

/// The prototype icon set, path for path.
abstract final class OasisIcons {
  static const back = OasisIconData(r'<path d="M15 18l-6-6 6-6"/>');
  static const home = OasisIconData(r'<path d="M3 11l9-7 9 7v9a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1z"/>');
  static const menu = OasisIconData(
    r'<path d="M7 3v8a2 2 0 0 0 2 2v8M11 3v8a2 2 0 0 1-2 2M7 3v4M17 21V3c-2 1.5-3 4-3 7 0 2 1 3 3 3"/>',
  );
  static const explore = OasisIconData(r'<circle cx="12" cy="12" r="9"/><path d="M15.5 8.5l-2 5-5 2 2-5z"/>');
  static const scan = OasisIconData(
    r'<path d="M4 8V5a1 1 0 0 1 1-1h3M16 4h3a1 1 0 0 1 1 1v3M20 16v3a1 1 0 0 1-1 1h-3M8 20H5a1 1 0 0 1-1-1v-3M4 12h16"/>',
  );
  static const orders = OasisIconData(r'<path d="M6 3h12v18l-3-2-3 2-3-2-3 2z"/><path d="M9 8h6M9 12h6"/>');
  static const wallet = OasisIconData(
    r'<rect x="3" y="6" width="18" height="14" rx="3"/><path d="M3 10h18M16 15h2"/><path d="M6 6l9-3 2 3"/>',
  );
  static const plus = OasisIconData(r'<path d="M12 5v14M5 12h14"/>');
  static const minus = OasisIconData(r'<path d="M5 12h14"/>');
  static const qr = OasisIconData(
    r'<rect x="4" y="4" width="6" height="6" rx="1"/><rect x="14" y="4" width="6" height="6" rx="1"/><rect x="4" y="14" width="6" height="6" rx="1"/><path d="M14 14h2v2h-2zM18 18h2v2h-2zM18 14h2M14 18v2"/>',
  );
  static const sun = OasisIconData(
    r'<circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"/>',
  );
  static const moon = OasisIconData(r'<path d="M20 14.5A8 8 0 0 1 9.5 4a8 8 0 1 0 10.5 10.5z"/>');
  static const bell = OasisIconData(r'<path d="M6 16V11a6 6 0 0 1 12 0v5l2 2H4z"/><path d="M10 21h4"/>');
  static const creditCard = OasisIconData(
    r'<rect x="3" y="5" width="18" height="14" rx="3"/><path d="M3 10h18M7 15h4"/>',
  );
  static const cash = OasisIconData(
    r'<rect x="2" y="6" width="20" height="12" rx="2"/><circle cx="12" cy="12" r="3"/><path d="M6 9v.01M18 15v.01"/>',
  );
  static const star = OasisIconData(
    r'<path d="M12 3l2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1L3.2 9.5l6.1-.9z"/>',
  );
  static const check = OasisIconData(r'<path d="M5 12l5 5 9-10"/>');
  static const close = OasisIconData(r'<path d="M6 6l12 12M18 6L6 18"/>');
  static const search = OasisIconData(r'<circle cx="11" cy="11" r="7"/><path d="M20 20l-4-4"/>');
  static const user = OasisIconData(r'<circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/>');
  static const lock = OasisIconData(
    r'<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>',
  );
  static const globe = OasisIconData(
    r'<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3a14 14 0 0 1 0 18M12 3a14 14 0 0 0 0 18"/>',
  );
  static const help = OasisIconData(
    r'<circle cx="12" cy="12" r="9"/><path d="M9.5 9a2.5 2.5 0 1 1 3.5 2.3c-.6.3-1 .9-1 1.7M12 17v.01"/>',
  );
  static const trash = OasisIconData(r'<path d="M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3"/>');
  static const signOut = OasisIconData(r'<path d="M15 4h4v16h-4M10 8l-4 4 4 4M6 12h10"/>');
  static const clock = OasisIconData(r'<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>');
  static const pin = OasisIconData(
    r'<path d="M12 21s-7-6.2-7-11a7 7 0 0 1 14 0c0 4.8-7 11-7 11z"/><circle cx="12" cy="10" r="2.5"/>',
  );
  static const phone = OasisIconData(r'<rect x="7" y="2" width="10" height="20" rx="2"/><path d="M11 18h2"/>');
  static const mail = OasisIconData(r'<rect x="3" y="5" width="18" height="14" rx="2"/><path d="M3 7l9 6 9-6"/>');
  static const wifi = OasisIconData(
    r'<path d="M2 9a15 15 0 0 1 20 0M5 12.5a10 10 0 0 1 14 0M8.5 16a5 5 0 0 1 7 0M12 19.5v.01"/><path d="M3 3l18 18"/>',
  );
  static const gift = OasisIconData(
    r'<rect x="3" y="8" width="18" height="4" rx="1"/><path d="M5 12v9h14v-9M12 8v13M12 8S10 3 7.5 4.5 9 8 12 8zM12 8s2-5 4.5-3.5S15 8 12 8z"/>',
  );
  static const apple = OasisIconData(
    r'<path d="M16 13c0-2.5 2-3.3 2-3.4-1.2-1.7-3-1.9-3.6-1.9-1.5-.2-3 .9-3.7.9-.8 0-2-.9-3.2-.9C5.8 7.8 4 9.3 4 12.5c0 2 .8 4.1 1.7 5.5.8 1.1 1.6 2.1 2.7 2 1-.1 1.5-.7 2.8-.7s1.6.7 2.8.7c1.1 0 1.9-1.1 2.6-2.1.5-.7.8-1.4 1-1.9-1.6-.7-1.6-2.2-1.6-3zM14 6c.6-.8 1-1.8.9-2.8-.9 0-2 .6-2.6 1.4-.6.7-1.1 1.7-.9 2.7 1 .1 2-.5 2.6-1.3z"/>',
  );
  static const spark = OasisIconData(
    r'<path d="M12 3v4M12 17v4M3 12h4M17 12h4M6 6l2.5 2.5M15.5 15.5L18 18M6 18l2.5-2.5M15.5 8.5L18 6"/>',
  );
  static const chevronRight = OasisIconData(r'<path d="M9 6l6 6-6 6"/>');
  static const copy = OasisIconData(
    r'<rect x="8" y="8" width="12" height="12" rx="2"/><path d="M16 8V6a2 2 0 0 0-2-2H6a2 2 0 0 0-2 2v8a2 2 0 0 0 2 2h2"/>',
  );
  static const info = OasisIconData(r'<circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8v.01"/>');
  static const tag = OasisIconData(r'<path d="M3 12V4h8l10 10-8 8z"/><circle cx="7.5" cy="7.5" r="1.5"/>');
  static const bag = OasisIconData(r'<path d="M5 8h14l-1 12H6z"/><path d="M9 8V6a3 3 0 0 1 6 0v2"/>');
}

/// Material icon → prototype icon, so existing `IconData` call sites draw the prototype set.
final Map<IconData, OasisIconData> _brandMap = {
  Icons.add_rounded: OasisIcons.plus,
  Icons.remove_rounded: OasisIcons.minus,
  Icons.place_outlined: OasisIcons.pin,
  Icons.card_giftcard_rounded: OasisIcons.gift,
  Icons.star_rounded: OasisIcons.star,
  Icons.credit_card_rounded: OasisIcons.creditCard,
  Icons.chevron_right_rounded: OasisIcons.chevronRight,
  Icons.chevron_left_rounded: OasisIcons.back,
  Icons.check_rounded: OasisIcons.check,
  Icons.account_balance_wallet_outlined: OasisIcons.wallet,
  Icons.receipt_long_rounded: OasisIcons.orders,
  Icons.receipt_long_outlined: OasisIcons.orders,
  Icons.payments_outlined: OasisIcons.cash,
  Icons.lock_outline_rounded: OasisIcons.lock,
  Icons.schedule_rounded: OasisIcons.clock,
  Icons.qr_code_2_rounded: OasisIcons.qr,
  Icons.person_outline_rounded: OasisIcons.user,
  Icons.light_mode_outlined: OasisIcons.sun,
  Icons.dark_mode_outlined: OasisIcons.moon,
  Icons.notifications_active_outlined: OasisIcons.bell,
  Icons.notifications_none_rounded: OasisIcons.bell,
  Icons.explore_outlined: OasisIcons.explore,
  Icons.home_outlined: OasisIcons.home,
  Icons.shopping_bag_outlined: OasisIcons.bag,
  Icons.search_rounded: OasisIcons.search,
  Icons.restaurant_menu_rounded: OasisIcons.menu,
  Icons.phone_iphone_rounded: OasisIcons.phone,
  Icons.mail_outline_rounded: OasisIcons.mail,
  Icons.logout_rounded: OasisIcons.signOut,
  Icons.local_offer_outlined: OasisIcons.tag,
  Icons.language_rounded: OasisIcons.globe,
  Icons.info_outline_rounded: OasisIcons.info,
  Icons.help_outline_rounded: OasisIcons.help,
  Icons.delete_outline_rounded: OasisIcons.trash,
  Icons.copy_rounded: OasisIcons.copy,
  Icons.wifi_off_rounded: OasisIcons.wifi,
};

/// Drop-in for [Icon] that draws the prototype's line icon when one exists.
class BrandIcon extends StatelessWidget {
  const BrandIcon(this.icon, {super.key, this.size, this.color});

  final IconData? icon;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final brand = _brandMap[icon];
    if (brand == null) return Icon(icon, size: size, color: color);
    // The star is drawn filled, as on the prototype's coin badges.
    if (icon == Icons.star_rounded) return Icon(icon, size: size, color: color);
    return OasisIcon(brand, size: size, color: color);
  }
}

/// Draws an [OasisIconData] in the current icon colour, like the prototype's `.icn`.
class OasisIcon extends StatelessWidget {
  const OasisIcon(this.icon, {super.key, this.size, this.color, this.strokeWidth = 1.8});

  final OasisIconData icon;
  final double? size;
  final Color? color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 22;
    final c = color ?? theme.color ?? const Color(0xFF111111);
    // Keep the icon at its own size even inside a fixed-size tile (Icon behaves the same way).
    return Align(
      widthFactor: 1,
      heightFactor: 1,
      child: SvgPicture.string(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" '
        'stroke-width="$strokeWidth" stroke-linecap="round" stroke-linejoin="round">${icon.paths}</svg>',
        width: s,
        height: s,
        colorFilter: ColorFilter.mode(c, BlendMode.srcIn),
        excludeFromSemantics: true,
      ),
    );
  }
}
