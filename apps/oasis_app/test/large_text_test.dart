import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oasis_app/app/app.dart';
import 'package:oasis_app/app/demo_seed.dart';
import 'package:oasis_app/app/router.dart';
import 'package:oasis_app/core/providers/cart.dart';
import 'package:oasis_app/core/providers/providers.dart';
import 'package:oasis_core/oasis_core.dart';

Future<void> _settle(WidgetTester t, [int ms = 1500]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

/// The real fonts, so text measures as it does on a phone (tests otherwise use a wider stand-in font).
Future<void> _loadFonts() async {
  final byFamily = <String, List<File>>{};
  for (final f in Directory('../../packages/oasis_ui/fonts').listSync().whereType<File>()) {
    if (f.path.endsWith('.ttf')) byFamily.putIfAbsent(f.uri.pathSegments.last.split('-').first, () => []).add(f);
  }
  for (final e in byFamily.entries) {
    final loader = FontLoader('packages/oasis_ui/${e.key}');
    for (final f in e.value) {
      loader.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
    }
    await loader.load();
  }
}

const _guestScreens = [
  '/explore',
  '/orders',
  '/profile',
  '/notifications',
  '/review',
  '/top-up',
  '/my-qr',
  '/rewards',
  '/invite',
  '/search',
  '/settings',
  '/wallet-history',
];

void main() {
  setUpAll(_loadFonts);

  // 135% is iPhone's largest standard text size; 200% is well into the accessibility sizes.
  for (final scale in [1.35, 2.0]) {
    testWidgets('guest screens lay out without overflow at text size ${(scale * 100).round()}%', (t) async {
      t.view.physicalSize = const Size(390, 844) * 3;
      t.view.devicePixelRatio = 3;
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      final backend = StaticBackend(simulate: false, latency: Duration.zero);
      addTearDown(backend.dispose);
      final c = ProviderContainer(overrides: [staticBackendProvider.overrideWithValue(backend)]);
      addTearDown(c.dispose);
      await t.runAsync(() => seedDemo(c));
      final menu = await t.runAsync(() => c.read(menuProvider.future));
      c.read(cartProvider.notifier).addItem(menu!.first);
      final order = (await t.runAsync(() => backend.orders.watch().first))!.first;
      await t.pumpWidget(UncontrolledProviderScope(container: c, child: const OasisApp()));
      await _settle(t, 3000);

      for (final route in [..._guestScreens, '/order/${order.id}']) {
        c.read(routerProvider).go(route);
        await _settle(t);
        expect(t.takeException(), isNull, reason: '$route at ${(scale * 100).round()}%');
      }
    });
  }
}
