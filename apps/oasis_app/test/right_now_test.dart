import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_app/app/app.dart';
import 'package:oasis_app/app/demo_seed.dart';
import 'package:oasis_app/app/router.dart';
import 'package:oasis_app/core/push/order_links.dart';
import 'package:oasis_app/core/providers/providers.dart';
import 'package:oasis_app/features/explore/presentation/right_now.dart';
import 'package:oasis_core/oasis_core.dart';

Future<void> _settle(WidgetTester t, [int ms = 1500]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

const _karak = MenuItem(
  id: 'karak',
  name: 'Karak Chai',
  priceFils: 1200,
  category: MenuCategory.drinks,
  description: '',
  art: 'karak',
);
const _burger = MenuItem(
  id: 'burger',
  name: 'Burger',
  priceFils: 7900,
  category: MenuCategory.mains,
  description: '',
  art: 'burger',
);

Order _order(String id, OrderStatus status, DateTime at, List<OrderLine> lines) =>
    Order(id: id, number: id, type: OrderType.food, lines: lines, status: status, placedAt: at, points: 0);

OrderLine _line(String id, int qty, {String? note}) =>
    OrderLine(itemId: id, name: id, unitPriceFils: 1, quantity: qty, art: id, note: note);

void main() {
  test('order again takes the latest collected food order, keeps notes, drops what is gone or sold out', () {
    final orders = [
      _order('old', OrderStatus.served, DateTime(2026, 12, 1), [_line('burger', 1)]),
      _order('new', OrderStatus.served, DateTime(2026, 12, 2), [
        _line('karak', 2, note: 'Hot'),
        _line('burger', 1),
        _line('gone', 1),
      ]),
      _order('live', OrderStatus.cooking, DateTime(2026, 12, 3), [_line('burger', 3)]),
    ];
    final lines = OrderAgainCard.againLines(orders, const [_karak, _burger], {'burger'});
    expect(lines.map((e) => e.item.id), ['karak']);
    expect(lines.single.line.quantity, 2);
    expect(lines.single.line.note, 'Hot');
    expect(OrderAgainCard.againLines(const [], const [_karak], const {}), isEmpty);
  });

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

  testWidgets('Explore shows the kitchen wait and ride queues, and a pending notification opens its order', (t) async {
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
    expect(find.byType(RightNowStrip), findsNothing, reason: 'the order screen opened on top of Explore');

    c.read(routerProvider).pop();
    await _settle(t);
    expect(find.text('RIGHT NOW'), findsOneWidget);
    expect(find.text('Kitchen wait'), findsOneWidget);
  });
}
