import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_app/app/app.dart';
import 'package:oasis_app/app/router.dart';
import 'package:oasis_app/core/providers/providers.dart';
import 'package:oasis_app/core/providers/session.dart';
import 'package:oasis_core/oasis_core.dart';

Future<void> _settle(WidgetTester t, [int ms = 1500]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('a kitchen account sees the board, cooks an order and marks a dish sold out', (t) async {
    t.view.physicalSize = const Size(390 * 3, 844 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final backend = StaticBackend(simulate: false, latency: Duration.zero);
    addTearDown(backend.dispose);
    final c = ProviderContainer(overrides: [staticBackendProvider.overrideWithValue(backend)]);
    addTearDown(c.dispose);

    await t.pumpWidget(UncontrolledProviderScope(container: c, child: const OasisApp()));
    late Order order;
    await t.runAsync(() async {
      final session = c.read(sessionProvider.notifier);
      await session.sendCode('chef@example.com');
      await session.verify(CatalogFixtures.demoCode);
      await session.createProfile(fullName: 'Hassan Chef');
      await backend.wallet.topUp(amountFils: 50000, method: PaymentMethod.card, idempotencyKey: 'k-top');
      final burger = CatalogFixtures.menu.firstWhere((m) => m.id == 'burger');
      order = (await backend.orders.placeOrder(
        lines: [
          OrderLine(
            itemId: burger.id,
            name: burger.name,
            unitPriceFils: burger.priceFils,
            quantity: 2,
            art: burger.art,
            note: 'Hot',
          ),
        ],
        idempotencyKey: 'k-burger',
      )).single;
    });
    await _settle(t, 3200);

    backend.changeRole(UserType.kitchen);
    await _settle(t);
    expect(c.read(routerProvider).routerDelegate.currentConfiguration.uri.path, '/kitchen');
    expect(find.text('#${order.number}'), findsOneWidget);
    expect(find.text('Hot'), findsOneWidget);

    await t.tap(find.text('Start cooking'));
    await _settle(t);
    expect(find.text('#${order.number}'), findsNothing);
    await t.tap(find.textContaining('Cooking ·'));
    await _settle(t);
    expect(find.text('#${order.number}'), findsOneWidget);
    expect(find.text('Mark ready'), findsWidgets);

    c.read(routerProvider).go('/kitchen/stock');
    await _settle(t);
    final row = find.ancestor(of: find.text('Al Marmoom Lamb Burger'), matching: find.byType(Row)).first;
    await t.tap(find.descendant(of: row, matching: find.byType(Switch)));
    await _settle(t);
    expect(c.read(soldOutProvider).value, contains('burger'));
  });
  testWidgets('the kitchen cancels an order it cannot make; the guest is refunded and it shows in history', (t) async {
    t.view.physicalSize = const Size(390 * 3, 844 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final backend = StaticBackend(simulate: false, latency: Duration.zero);
    addTearDown(backend.dispose);
    final c = ProviderContainer(overrides: [staticBackendProvider.overrideWithValue(backend)]);
    addTearDown(c.dispose);

    await t.pumpWidget(UncontrolledProviderScope(container: c, child: const OasisApp()));
    late Order order;
    await t.runAsync(() async {
      final session = c.read(sessionProvider.notifier);
      await session.sendCode('chef@example.com');
      await session.verify(CatalogFixtures.demoCode);
      await session.createProfile(fullName: 'Hassan Chef');
      await backend.wallet.topUp(amountFils: 50000, method: PaymentMethod.card, idempotencyKey: 'k-top');
      final burger = CatalogFixtures.menu.firstWhere((m) => m.id == 'burger');
      order = (await backend.orders.placeOrder(
        lines: [
          OrderLine(
            itemId: burger.id,
            name: burger.name,
            unitPriceFils: burger.priceFils,
            quantity: 2,
            art: burger.art,
            note: 'Hot',
          ),
        ],
        idempotencyKey: 'k-burger',
      )).single;
    });
    await _settle(t, 3200);

    final before = (await t.runAsync(() => backend.wallet.watch().first))!.balanceFils;
    backend.changeRole(UserType.kitchen);
    await _settle(t);

    await t.enterText(find.byType(TextField).first, order.number);
    await _settle(t, 400);
    await t.tap(find.text("Can't make it"));
    await _settle(t);
    await t.tap(find.text('Dish ran out'));
    await _settle(t, 400);
    // A quick tap does nothing: cancelling refunds money, so it has to be held.
    await t.tap(find.text('Cancel the order'));
    await _settle(t, 400);
    expect(find.text('#${order.number} cancelled'), findsNothing);
    final hold = await t.startGesture(t.getCenter(find.text('Cancel the order')));
    await _settle(t, 1400);
    await hold.up();
    await _settle(t);
    expect(find.text('#${order.number} cancelled'), findsOneWidget);
    final after = await t.runAsync(() => backend.wallet.watch().first);
    expect(after!.balanceFils, before + order.totalFils);

    c.read(routerProvider).go('/kitchen/history');
    await _settle(t);
    expect(find.textContaining('Cancelled: Dish ran out'), findsOneWidget);

    // Back as a guest: the order has left Active and shows as cancelled in History.
    backend.changeRole(UserType.guest);
    await _settle(t);
    c.read(routerProvider).go('/orders');
    await _settle(t);
    expect(find.text('#${order.number}'), findsNothing);
    await t.tap(find.text('History').last);
    await _settle(t);
    expect(find.text('#${order.number}'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.textContaining('back in your wallet · Dish ran out'), findsOneWidget);
  });
}
