import 'package:oasis_core/oasis_core.dart';
import 'package:test/test.dart';

Order _o(String id, OrderType type, OrderStatus s, int minAgo, {String item = 'burger'}) => Order(
  id: id,
  number: id,
  type: type,
  lines: [OrderLine(itemId: item, name: item, unitPriceFils: 100, quantity: 1, art: '')],
  status: s,
  placedAt: DateTime(2026, 12, 22, 12).subtract(Duration(minutes: minAgo)),
  points: 0,
);

void main() {
  test('drawer total adds notes and coins', () {
    expect(drawerTotal({50000: 2, 10000: 3, 25: 4}), 130100);
    expect(drawerTotal({}), 0);
  });

  test('keypad appends digits, deletes, caps length and refuses a leading zero', () {
    expect(keypadPress('', '0'), '');
    expect(keypadPress('', '2'), '2');
    expect(keypadPress('20', '0'), '200');
    expect(keypadPress('200', '<'), '20');
    expect(keypadPress('', '<'), '');
    expect(keypadPress('99999', '1'), '99999');
    expect(keypadPress('1', 'x'), '1');
  });

  test('hand-over board splits food orders and ignores tickets', () {
    final b = handOverBoard([
      _o('a', OrderType.food, OrderStatus.ready, 1),
      _o('b', OrderType.food, OrderStatus.ready, 5),
      _o('c', OrderType.food, OrderStatus.cooking, 3),
      _o('d', OrderType.food, OrderStatus.paid, 2),
      _o('e', OrderType.food, OrderStatus.served, 9),
      _o('t', OrderType.activity, OrderStatus.ready, 1, item: 'camel'),
    ]);
    expect(b.ready.map((o) => o.id), ['b', 'a']);
    expect(b.kitchen.map((o) => o.id), ['c', 'd']);
    expect(b.served.map((o) => o.id), ['e']);
  });

  test('a station queue shows the called ticket first, then paid ones in order', () {
    final q = stationQueue([
      _o('1', OrderType.activity, OrderStatus.paid, 2, item: 'camel'),
      _o('2', OrderType.activity, OrderStatus.ready, 1, item: 'camel'),
      _o('3', OrderType.activity, OrderStatus.paid, 5, item: 'camel'),
      _o('4', OrderType.activity, OrderStatus.served, 9, item: 'camel'),
      _o('5', OrderType.activity, OrderStatus.paid, 1, item: 'henna'),
    ], 'camel');
    expect(q.map((o) => o.id), ['2', '3', '1']);
  });

  test('kitchen board splits food orders by step and ignores tickets', () {
    final b = kitchenBoard([
      _o('a', OrderType.food, OrderStatus.paid, 1),
      _o('b', OrderType.food, OrderStatus.paid, 6),
      _o('c', OrderType.food, OrderStatus.cooking, 3),
      _o('d', OrderType.food, OrderStatus.ready, 2),
      _o('e', OrderType.food, OrderStatus.served, 9),
      _o('t', OrderType.activity, OrderStatus.paid, 1, item: 'camel'),
    ]);
    expect(b.fresh.map((o) => o.id), ['b', 'a']);
    expect(b.cooking.map((o) => o.id), ['c']);
    expect(b.ready.map((o) => o.id), ['d']);
  });

  test('an order is late once it waits longer than the prep time, until it is ready', () {
    final now = DateTime(2026, 12, 22, 12);
    expect(isLate(_o('a', OrderType.food, OrderStatus.cooking, 15), 15, now), isTrue);
    expect(isLate(_o('a', OrderType.food, OrderStatus.paid, 14), 15, now), isFalse);
    expect(isLate(_o('a', OrderType.food, OrderStatus.ready, 40), 15, now), isFalse);
  });

  test('orders are found by number (with or without #) or guest name', () {
    Order o(String id, String number, String name) => Order(
      id: id,
      number: number,
      type: OrderType.food,
      lines: const [],
      status: OrderStatus.paid,
      placedAt: DateTime(2026),
      points: 0,
      guestName: name,
    );
    final a = o('1', 'A214', 'Sara Al Mansoori');
    final b = o('2', 'A215', 'Khalid');
    expect(matchingOrders([a, b], '#a214'), [a]);
    expect(matchingOrders([a, b], 'khal'), [b]);
    expect(matchingOrders([a, b], ' '), [a, b]);
  });
}
