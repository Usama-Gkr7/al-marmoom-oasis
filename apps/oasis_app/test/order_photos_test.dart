import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_app/app/app.dart';
import 'package:oasis_app/app/demo_seed.dart';
import 'package:oasis_app/core/providers/providers.dart';
import 'package:oasis_app/core/widgets/catalog_image.dart';
import 'package:oasis_app/features/orbit/presentation/orbit_parts.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

Future<void> _settle(WidgetTester t, [int ms = 1500]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('an order card shows the photos of what was ordered, then +N for the rest', (t) async {
    t.view.physicalSize = const Size(390 * 3, 844 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final backend = StaticBackend(simulate: false, latency: Duration.zero);
    addTearDown(backend.dispose);
    final c = ProviderContainer(
      overrides: [staticBackendProvider.overrideWithValue(backend), orbitDesignProvider.overrideWithValue(false)],
    );
    addTearDown(c.dispose);

    late Order mine;
    await t.runAsync(() async {
      await seedDemo(c);
      await backend.wallet.topUp(amountFils: 100000, method: PaymentMethod.card, idempotencyKey: 'k-top');
      final dishes = CatalogFixtures.menu.take(4).toList();
      mine = (await backend.orders.placeOrder(
        lines: [
          // The first dish twice as separate lines: it still shows one photo.
          for (final d in [dishes.first, ...dishes])
            OrderLine(itemId: d.id, name: d.name, unitPriceFils: d.priceFils, quantity: 1, art: d.art, photo: d.photo),
        ],
        idempotencyKey: 'k-four',
      )).single;
    });
    await t.pumpWidget(UncontrolledProviderScope(container: c, child: const OasisApp()));
    await _settle(t, 3500);

    await t.tap(find.descendant(of: find.byType(OasisBottomNav), matching: find.bySemanticsLabel(RegExp('^Orders'))));
    await _settle(t);

    // Four different dishes: two photos, then a +2 tile.
    final card = find.ancestor(of: find.textContaining('#${mine.number} ·'), matching: find.byType(Pressable));
    expect(card, findsOneWidget);
    expect(find.descendant(of: card, matching: find.text('+2')), findsOneWidget);
    expect(find.descendant(of: card, matching: find.byType(CatalogImage)), findsNWidgets(2));
  });
}
