import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Type scale from the brand guide. Plus Jakarta Sans everywhere; Reem Kufi for the Arabic name.
abstract final class OasisText {
  static const family = 'PlusJakartaSans';
  static const arabicFamily = 'ReemKufi';
  static const _pkg = 'oasis_ui';
  static const _tabular = [FontFeature.tabularFigures()];

  static const display = TextStyle(
    fontFamily: family,
    package: _pkg,
    fontSize: 34,
    height: 38 / 34,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.8,
    color: OasisColors.ink,
    fontFeatures: _tabular,
  );
  static const h1 = TextStyle(
    fontFamily: family,
    package: _pkg,
    fontSize: 28,
    height: 31 / 28,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.7,
    color: OasisColors.ink,
  );
  static const h2 = TextStyle(
    fontFamily: family,
    package: _pkg,
    fontSize: 18,
    height: 22 / 18,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: OasisColors.ink,
  );
  static const title = TextStyle(
    fontFamily: family,
    package: _pkg,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w700,
    color: OasisColors.ink,
  );
  static const body = TextStyle(
    fontFamily: family,
    package: _pkg,
    fontSize: 16,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: OasisColors.ink,
  );
  static const bodyStrong = TextStyle(
    fontFamily: family,
    package: _pkg,
    fontSize: 16,
    height: 1.5,
    fontWeight: FontWeight.w800,
    color: OasisColors.ink,
    fontFeatures: _tabular,
  );
  static const label = TextStyle(
    fontFamily: family,
    package: _pkg,
    fontSize: 13,
    height: 1.5,
    fontWeight: FontWeight.w700,
    color: OasisColors.ink,
  );
  static const caption = TextStyle(
    fontFamily: family,
    package: _pkg,
    fontSize: 13,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: OasisColors.muted,
  );
  static const micro = TextStyle(
    fontFamily: family,
    package: _pkg,
    fontSize: 11,
    height: 16 / 11,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.3,
    color: OasisColors.ink,
  );
  static const arabic = TextStyle(
    fontFamily: arabicFamily,
    package: _pkg,
    fontWeight: FontWeight.w700,
    color: OasisColors.gold,
    height: 1.2,
  );
  static const number = TextStyle(
    fontFamily: family,
    package: _pkg,
    fontWeight: FontWeight.w800,
    color: OasisColors.ink,
    fontFeatures: _tabular,
  );
}
