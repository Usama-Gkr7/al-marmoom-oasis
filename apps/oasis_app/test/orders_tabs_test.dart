import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_app/app/app.dart';
import 'package:oasis_app/app/demo_seed.dart';
import 'package:oasis_app/app/router.dart';
import 'package:oasis_app/core/providers/providers.dart';
import 'package:oasis_core/oasis_core.dart';

Future<void> _settle(WidgetTester t, [int ms = 1500]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('active orders open on the kitchen; Rides & tours shows the tickets', (t) async {
    t.view.physicalSize = const Size(390, 844) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final backend = StaticBackend(simulate: false, latency: Duration.zero);
    addTearDown(backend.dispose);
    final c = ProviderContainer(overrides: [staticBackendProvider.overrideWithValue(backend)]);
    addTearDown(c.dispose);
    await t.runAsync(() => seedDemo(c));
    final orders = (await t.runAsync(() => backend.orders.watch().first))!.where((o) => o.status.isActive);
    final food = orders.where((o) => o.type == OrderType.food).toList();
    final ride = orders.firstWhere((o) => o.type != OrderType.food);

    await t.pumpWidget(UncontrolledProviderScope(container: c, child: const OasisApp()));
    await _settle(t, 3000);
    c.read(routerProvider).go('/orders');
    await _settle(t);

    expect(find.text('Kitchen · ${food.length}'), findsOneWidget);
    expect(find.text('Rides & tours · 1'), findsOneWidget);
    expect(find.text('#${ride.number}'), findsNothing);
    expect(find.text('#${food.first.number}', findRichText: true), findsNothing); // food shows "#A12 · time · AED"
    expect(find.textContaining('#${food.first.number} ·'), findsOneWidget);

    await t.tap(find.text('Rides & tours · 1'));
    await _settle(t);
    expect(find.text('#${ride.number}'), findsOneWidget);
    expect(find.textContaining('#${food.first.number} ·'), findsNothing);
  });
}
