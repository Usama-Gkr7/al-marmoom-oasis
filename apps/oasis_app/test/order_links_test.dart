import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_app/app/app.dart';
import 'package:oasis_app/app/demo_seed.dart';
import 'package:oasis_app/app/router.dart';
import 'package:oasis_app/core/push/order_links.dart';
import 'package:oasis_app/core/providers/providers.dart';
import 'package:oasis_core/oasis_core.dart';

Future<void> _settle(WidgetTester t, [int ms = 1500]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  test('notification links pass order ids only', () async {
    final links = OrderLinks();
    addTearDown(links.dispose);
    links.open('/admin');
    links.open(42);
    expect(await links.takePending(), isNull);
    links.open('3f2b8c1e-9a4d-4e6f-8b2a-1c3d5e7f9a0b');
    expect(await links.takePending(), '3f2b8c1e-9a4d-4e6f-8b2a-1c3d5e7f9a0b');
    expect(await links.takePending(), isNull);
  });

  testWidgets('a notification tapped before the app opened opens its order over Explore', (t) async {
    t.view.physicalSize = const Size(390, 844) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final backend = StaticBackend(simulate: false, latency: Duration.zero);
    addTearDown(backend.dispose);
    final c = ProviderContainer(overrides: [staticBackendProvider.overrideWithValue(backend)]);
    addTearDown(c.dispose);
    await t.runAsync(() => seedDemo(c));
    // Live order ids are UUIDs; the demo's are not, so a made-up one stands in (it shows "not found").
    const id = '3f2b8c1e-9a4d-4e6f-8b2a-1c3d5e7f9a0b';
    c.read(orderLinksProvider).open(id);
    await t.pumpWidget(UncontrolledProviderScope(container: c, child: const OasisApp()));
    await _settle(t, 3500);
    expect(c.read(routerProvider).routerDelegate.currentConfiguration.last.matchedLocation, '/order/$id');

    c.read(routerProvider).pop();
    await _settle(t);
    expect(c.read(routerProvider).routerDelegate.currentConfiguration.last.matchedLocation, '/explore');
  });
}
