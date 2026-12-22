import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Type scale from the brand guide. Plus Jakarta Sans for the interface; Cormorant Garamond for
/// large titles only; Reem Kufi for the Arabic name.
abstract final class OasisText {
  static const family = 'PlusJakartaSans';
  static const arabicFamily = 'ReemKufi';
  static const serifFamily = 'CormorantGaramond';
  static const _pkg = 'oasis_ui';
  static const _tabular = [FontFeature.tabularFigures()];

  static TextStyle get display => TextStyle(
    fontFamily: family,
    package: _pkg,
    fontSize: 34,
    height: 38 / 34,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.8,
    color: OasisColors.ink,
    fontFeatures: _tabular,
  );

  /// Section and screen titles: an engraved serif, set larger because its letters run small.
  static TextStyle get heading => TextStyle(
    fontFamily: serifFamily,
    package: _pkg,
    fontSize: 25,
    height: 1.1,
    fontWeight: FontWeight.w600,
    color: OasisColors.ink,
  );

  /// The one big title on a screen, such as the guest's name on Home.
  static TextStyle get headingLarge => heading.copyWith(fontSize: 32, height: 1.05);

  static TextStyle get h1 => TextStyle(
    fontFamily: family,
    package: _pkg,
    fontSize: 28,
    height: 31 / 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.7,
    color: OasisColors.ink,
  );
  static TextStyle get h2 => TextStyle(
    fontFamily: family,
    package: _pkg,
    fontSize: 18,
    height: 22 / 18,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    color: OasisColors.ink,
  );
  static TextStyle get title => TextStyle(
    fontFamily: family,
    package: _pkg,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
    color: OasisColors.ink,
  );
  static TextStyle get body => TextStyle(
    fontFamily: family,
    package: _pkg,
    fontSize: 16,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: OasisColors.ink,
  );
  static TextStyle get bodyStrong => TextStyle(
    fontFamily: family,
    package: _pkg,
    fontSize: 16,
    height: 1.5,
    fontWeight: FontWeight.w700,
    color: OasisColors.ink,
    fontFeatures: _tabular,
  );
  static TextStyle get label => TextStyle(
    fontFamily: family,
    package: _pkg,
    fontSize: 13,
    height: 1.5,
    fontWeight: FontWeight.w600,
    color: OasisColors.ink,
  );
  static TextStyle get caption => TextStyle(
    fontFamily: family,
    package: _pkg,
    fontSize: 13,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: OasisColors.muted,
  );
  static TextStyle get micro => TextStyle(
    fontFamily: family,
    package: _pkg,
    fontSize: 11,
    height: 16 / 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.3,
    color: OasisColors.ink,
  );
  static TextStyle get arabic => TextStyle(
    fontFamily: arabicFamily,
    package: _pkg,
    fontWeight: FontWeight.w700,
    color: OasisColors.gold,
    height: 1.2,
  );
  static TextStyle get number => TextStyle(
    fontFamily: family,
    package: _pkg,
    fontWeight: FontWeight.w700,
    color: OasisColors.ink,
    fontFeatures: _tabular,
  );
}
