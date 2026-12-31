import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_app/app/app.dart';
import 'package:oasis_app/app/demo_seed.dart';
import 'package:oasis_app/app/router.dart';
import 'package:oasis_app/core/providers/art_style.dart';
import 'package:oasis_app/core/providers/cart.dart';
import 'package:oasis_app/core/providers/providers.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

Future<void> _settle(WidgetTester t, [int ms = 1500]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('Settings switches the picture style used on empty screens and the invite card', (t) async {
    t.view.physicalSize = const Size(390, 844) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final backend = StaticBackend(simulate: false, latency: Duration.zero);
    addTearDown(backend.dispose);
    final c = ProviderContainer(overrides: [staticBackendProvider.overrideWithValue(backend)]);
    addTearDown(c.dispose);
    await t.runAsync(() => seedDemo(c));
    // The demo leaves one dish in the basket; take it out so Review order shows its empty state.
    final cart = c.read(cartProvider.notifier);
    while (c.read(cartProvider).lines.isNotEmpty) {
      cart.changeQuantity(0, -c.read(cartProvider).lines.first.quantity);
    }
    await t.pumpWidget(UncontrolledProviderScope(container: c, child: const OasisApp()));
    await _settle(t, 3000);
    expect(c.read(artStyleProvider), OasisArtStyle.lantern);

    for (final style in OasisArtStyle.values) {
      c.read(routerProvider).go('/settings');
      await _settle(t);
      await t.ensureVisible(find.text(style.label));
      await t.tap(find.text(style.label));
      await _settle(t, 500);
      expect(c.read(artStyleProvider), style);
      for (final route in ['/review', '/invite']) {
        c.read(routerProvider).go(route);
        await _settle(t);
        expect(find.byType(OasisArt), findsWidgets, reason: '$route with ${style.label}');
      }
    }
  });
}
