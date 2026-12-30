import 'package:oasis_core/oasis_core.dart';
import 'package:test/test.dart';

const _burger = OrderLine(itemId: 'burger', name: 'Burger', unitPriceFils: 7900, quantity: 1, art: 'burger');

void main() {
  group('Money', () {
    test('formats whole and fractional AED with grouping', () {
      expect(Money.format(7900), 'AED 79');
      expect(Money.format(476), 'AED 4.76');
      expect(Money.format(123456700), 'AED 1,234,567');
      expect(Money.format(-1200), '-AED 12');
    });
    test('VAT included is 5/105 of the total', () => expect(Money.vatIncluded(10000), 476));
  });

  group('LoyaltyRules', () {
    test('1 point per AED', () => expect(LoyaltyRules.pointsFor(7950), 79));
    test('tiers by threshold', () {
      expect(LoyaltyRules.tierFor(0), LoyaltyTier.gold);
      expect(LoyaltyRules.tierFor(1000), LoyaltyTier.platinum);
      expect(Money.group(1840), '1,840');
      expect(Money.group(260), '260');
      expect(LoyaltyRules.tierFor(5000), LoyaltyTier.diamond);
    });
    test('points to next reward', () => expect(LoyaltyRules.pointsToNextReward(260), 240));
  });

  group('Cart', () {
    test('merges the same item and removes at zero', () {
      var cart = const Cart().add(_burger).add(_burger);
      expect(cart.lines.single.quantity, 2);
      expect(cart.totalFils, 15800);
      cart = cart.changeQuantity(0, -2);
      expect(cart.isEmpty, isTrue);
    });
    test('keeps dishes with different kitchen notes apart and their notes through quantity changes', () {
      const hot = OrderLine(
        itemId: 'burger',
        name: 'Burger',
        unitPriceFils: 7900,
        quantity: 1,
        art: 'burger',
        note: 'Hot',
      );
      var cart = const Cart().add(_burger).add(hot).add(hot);
      expect(cart.lines.length, 2);
      expect(cart.lines.last.quantity, 2);
      cart = cart.changeQuantity(1, -1);
      expect(cart.lines.last.note, 'Hot');
    });
  });

  group('OrderTiming', () {
    final placed = DateTime(2026, 12, 22, 12, 0);
    Order food(OrderStatus s) => Order(
      id: 'o1',
      number: 'A1',
      type: OrderType.food,
      lines: const [_burger],
      status: s,
      placedAt: placed,
      points: 79,
    );
    test('counts down from the usual preparation time', () {
      expect(OrderTiming.minutesLeft(food(OrderStatus.paid), now: placed, prepMinutes: 15), 15);
      expect(
        OrderTiming.minutesLeft(
          food(OrderStatus.cooking),
          now: placed.add(const Duration(minutes: 9, seconds: 30)),
          prepMinutes: 15,
        ),
        6,
      );
    });
    test('never shows less than a minute while still being prepared', () {
      expect(
        OrderTiming.minutesLeft(food(OrderStatus.cooking), now: placed.add(const Duration(hours: 1)), prepMinutes: 15),
        1,
      );
    });
    test('is late only once past the usual time while still being prepared', () {
      final later = placed.add(const Duration(minutes: 16));
      expect(OrderTiming.isLate(food(OrderStatus.paid), now: placed, prepMinutes: 15), isFalse);
      expect(OrderTiming.isLate(food(OrderStatus.cooking), now: later, prepMinutes: 15), isTrue);
      expect(OrderTiming.isLate(food(OrderStatus.ready), now: later, prepMinutes: 15), isFalse);
    });
    test('has no estimate once ready or served, or for a ride ticket', () {
      expect(OrderTiming.minutesLeft(food(OrderStatus.ready), now: placed, prepMinutes: 15), isNull);
      expect(OrderTiming.minutesLeft(food(OrderStatus.served), now: placed, prepMinutes: 15), isNull);
      final ride = Order(
        id: 'r1',
        number: 'R2',
        type: OrderType.activity,
        lines: const [_burger],
        status: OrderStatus.paid,
        placedAt: placed,
        points: 0,
      );
      expect(OrderTiming.minutesLeft(ride, now: placed, prepMinutes: 15), isNull);
    });
  });

  group('StaticBackend', () {
    late StaticBackend b;
    setUp(() => b = StaticBackend(simulate: false, latency: Duration.zero));
    tearDown(() => b.dispose());

    test('rejects an order when the balance is short and charges nothing', () async {
      await expectLater(
        b.orders.placeOrder(lines: [_burger], idempotencyKey: 'k1'),
        throwsA(isA<InsufficientBalanceFailure>()),
      );
      expect((await b.wallet.watch().first).balanceFils, 0);
    });

    test('top-up then order debits the wallet once and adds points', () async {
      await b.wallet.topUp(amountFils: 10000, method: PaymentMethod.card, idempotencyKey: 't1');
      await b.wallet.topUp(amountFils: 10000, method: PaymentMethod.card, idempotencyKey: 't1');
      await b.orders.placeOrder(lines: [_burger], idempotencyKey: 'o1');
      await b.orders.placeOrder(lines: [_burger], idempotencyKey: 'o1');
      final w = await b.wallet.watch().first;
      expect(w.balanceFils, 2100);
      expect(w.points, 79);
      expect((await b.orders.watch().first).length, 1);
    });

    test('sold-out items cannot be ordered', () async {
      await b.wallet.topUp(amountFils: 10000, method: PaymentMethod.card, idempotencyKey: 't2');
      const line = OrderLine(
        itemId: 'mashakik',
        name: 'Lamb Mashakik',
        unitPriceFils: 4000,
        quantity: 1,
        art: 'mashakik',
      );
      await expectLater(b.orders.placeOrder(lines: [line], idempotencyKey: 'o2'), throwsA(isA<SoldOutFailure>()));
    });

    test('an admin adds a henna session with its own prices and guests can book it', () async {
      const bridal = AdminActivity(
        id: 'bridal-henna',
        name: 'Bridal henna',
        kind: ActivityKind.henna,
        station: 'Henna corner',
        options: [(id: null, minutes: null, priceFils: 15000)],
      );
      await b.admin.saveActivity(bridal);
      final added = (await b.catalog.activities()).firstWhere((a) => a.id == 'bridal-henna');
      expect(added.fromPriceFils, 15000);
      expect(added.unitName, 'hand');
      expect((await b.admin.activities()).firstWhere((a) => a.id == 'bridal-henna').options.single.id, isNotNull);
    });

    test('a removed ride leaves the guest list; stopping one hides it too', () async {
      expect(await b.admin.deleteActivity('pony'), isTrue);
      expect((await b.catalog.activities()).any((a) => a.id == 'pony'), isFalse);
      expect((await b.admin.activities()).any((a) => a.id == 'pony'), isFalse);
      final camel = (await b.admin.activities()).firstWhere((a) => a.id == 'camel');
      await b.admin.saveActivity(camel.copyWith(active: false));
      expect((await b.catalog.activities()).any((a) => a.id == 'camel'), isFalse);
    });

    test('a ride needs a price and a different length for each price', () async {
      AdminActivity ride(List<AdminActivityOption> options) =>
          AdminActivity(id: 'sunset', name: 'Sunset ride', kind: ActivityKind.ride, options: options);
      await expectLater(b.admin.saveActivity(ride(const [])), throwsA(isA<ValidationFailure>()));
      await expectLater(
        b.admin.saveActivity(
          ride(const [(id: null, minutes: 15, priceFils: 100), (id: null, minutes: 15, priceFils: 200)]),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('tickets take ride or henna cancel reasons, food keeps its own', () {
      Order order(OrderType type, String unit) => Order(
        id: 'x',
        number: 'R1',
        type: type,
        lines: [OrderLine(itemId: 'i', name: 'n', unitPriceFils: 1, quantity: 1, art: 'a', unitName: unit)],
        status: OrderStatus.paid,
        placedAt: DateTime(2026),
        points: 0,
      );
      expect(cancelReasonsFor(order(OrderType.food, 'rider')), contains('Dish ran out'));
      expect(cancelReasonsFor(order(OrderType.activity, 'rider')), isNot(contains('Dish ran out')));
      expect(cancelReasonsFor(order(OrderType.activity, 'hand')), contains('Henna artist not available'));
    });

    test('wrong code and bad email are rejected', () async {
      await expectLater(b.auth.sendCode('nope'), throwsA(isA<ValidationFailure>()));
      await expectLater(b.auth.verifyCode('a@b.co', '000000'), throwsA(isA<ValidationFailure>()));
      expect(await b.auth.verifyCode('a@b.co', CatalogFixtures.demoCode), isNull);
    });
  });

  group('AppConfig', () {
    test('runs against the local backend when no APP_ENV is given', () {
      expect(AppConfig.fromEnvironment().environment, AppEnvironment.local);
    });
  });
}
