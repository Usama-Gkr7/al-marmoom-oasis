import 'package:oasis_core/oasis_core.dart';
import 'package:test/test.dart';

OrderLine _line(String id, [int qty = 1]) =>
    OrderLine(itemId: id, name: id, unitPriceFils: 1000, quantity: qty, art: '');

Order _order(String id, List<OrderLine> lines, int day, {OrderType type = OrderType.food, bool cancelled = false}) =>
    Order(
      id: id,
      number: id,
      type: type,
      lines: lines,
      status: cancelled ? OrderStatus.cancelled : OrderStatus.served,
      placedAt: DateTime(2026, 12, day),
      points: 0,
    );

void main() {
  group('DayMoment.at', () {
    test('maps the hours of the day', () {
      expect(DayMoment.at(7), DayMoment.morning);
      expect(DayMoment.at(12), DayMoment.lunch);
      expect(DayMoment.at(16), DayMoment.treat);
      expect(DayMoment.at(18), DayMoment.sunset);
      expect(DayMoment.at(21), DayMoment.dinner);
      expect(DayMoment.at(2), DayMoment.night);
    });
  });

  group('suggestedItem', () {
    final menu = CatalogFixtures.menu;

    test('picks karak in the morning', () {
      expect(suggestedItem(DayMoment.morning, menu, const {})?.id, 'karak');
    });

    test('skips a sold-out pick for the next keyword', () {
      expect(suggestedItem(DayMoment.morning, menu, const {'karak'})?.id, 'coffee');
    });

    test('falls back to the category when no keyword is in stock', () {
      final pick = suggestedItem(DayMoment.morning, menu, const {'karak', 'coffee'});
      expect(pick, isNull, reason: 'the fixtures have no other drinks');
    });

    test('suggests no dish at sunset, a camel ride instead', () {
      expect(suggestedItem(DayMoment.sunset, menu, const {}), isNull);
      expect(suggestedActivity(DayMoment.sunset, CatalogFixtures.activities)?.id, 'camel');
    });
  });

  group('usualOrder', () {
    test('is null with no food orders', () {
      expect(usualOrder(const []), isNull);
      expect(
        usualOrder([
          _order('r', [_line('camel')], 1, type: OrderType.activity),
        ]),
        isNull,
      );
    });

    test('is the latest order when nothing repeats', () {
      final u = usualOrder([
        _order('a', [_line('burger')], 1),
        _order('b', [_line('pizza')], 3),
      ])!;
      expect(u.lines.single.itemId, 'pizza');
      expect(u.isUsual, isFalse);
    });

    test('prefers the order placed most often, whatever the line order', () {
      final u = usualOrder([
        _order('a', [_line('machboos'), _line('karak', 2)], 1),
        _order('b', [_line('pizza')], 5),
        _order('c', [_line('karak', 2), _line('machboos')], 3),
      ])!;
      expect(u.times, 2);
      expect(u.isUsual, isTrue);
      expect(u.lines.map((l) => l.itemId), containsAll(['machboos', 'karak']));
    });

    test('ignores cancelled orders', () {
      final u = usualOrder([
        _order('a', [_line('pizza')], 1, cancelled: true),
        _order('b', [_line('pizza')], 2, cancelled: true),
        _order('c', [_line('burger')], 3),
      ])!;
      expect(u.lines.single.itemId, 'burger');
    });
  });
}
