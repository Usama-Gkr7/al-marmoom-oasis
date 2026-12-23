import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_app/app/app.dart';
import 'package:oasis_app/core/providers/providers.dart';
import 'package:oasis_app/core/providers/session.dart';
import 'package:oasis_core/oasis_core.dart';

Future<void> _settle(WidgetTester t, [int ms = 1500]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('a ticket called by staff shows a banner on the guest screen', (t) async {
    t.view.physicalSize = const Size(390 * 3, 844 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final backend = StaticBackend(simulate: false, latency: Duration.zero);
    addTearDown(backend.dispose);
    final c = ProviderContainer(overrides: [staticBackendProvider.overrideWithValue(backend)]);
    addTearDown(c.dispose);

    await t.pumpWidget(UncontrolledProviderScope(container: c, child: const OasisApp()));
    late List<Order> made;
    await t.runAsync(() async {
      final session = c.read(sessionProvider.notifier);
      await session.sendCode('sara@example.com');
      await session.verify(CatalogFixtures.demoCode);
      await session.createProfile(fullName: 'Sara Al Mansoori');
      await backend.wallet.topUp(amountFils: 50000, method: PaymentMethod.card, idempotencyKey: 'k-top');
      final camel = CatalogFixtures.activities.firstWhere((a) => a.id == 'camel');
      made = await backend.orders.placeOrder(
        lines: [
          OrderLine(
            itemId: camel.id,
            name: camel.name,
            unitPriceFils: camel.options.first.priceFils,
            quantity: 1,
            art: camel.art,
            minutes: camel.options.first.minutes,
          ),
        ],
        idempotencyKey: 'k-camel',
      );
    });
    await _settle(t, 3200);
    expect(find.textContaining('is ready'), findsNothing);

    await t.runAsync(() => backend.staff.setStatus(made.single.id, OrderStatus.ready));
    await _settle(t);
    expect(find.text('Ticket ${made.single.number} is ready'), findsOneWidget);

    // Tapping the banner opens the ticket.
    await t.tap(find.text('Ticket ${made.single.number} is ready'));
    await _settle(t);
    expect(find.text('Ticket ${made.single.number} is ready'), findsNothing);
  });
}
