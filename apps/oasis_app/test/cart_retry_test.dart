import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oasis_app/core/providers/cart.dart';
import 'package:oasis_app/core/providers/providers.dart';
import 'package:oasis_core/oasis_core.dart';

class _FlakyOrders implements OrderRepository {
  final keys = <String>[];
  bool fail = true;

  @override
  Stream<List<Order>> watch() => const Stream.empty();

  @override
  Future<List<Order>> placeOrder({required List<OrderLine> lines, required String idempotencyKey}) async {
    keys.add(idempotencyKey);
    if (fail) throw const NetworkFailure();
    return const [];
  }

  @override
  Future<int> foodPrepMinutes() async => 15;
}

const _burger = MenuItem(
  id: 'burger',
  name: 'Burger',
  priceFils: 7900,
  category: MenuCategory.mains,
  description: '',
  art: '',
);

void main() {
  test('retrying the same cart reuses its key, so it is charged once; a changed cart gets a new key', () async {
    final orders = _FlakyOrders();
    final c = ProviderContainer(overrides: [orderRepositoryProvider.overrideWithValue(orders)]);
    addTearDown(c.dispose);
    final cart = c.read(cartProvider.notifier)..addItem(_burger);

    await expectLater(cart.placeOrder(), throwsA(isA<NetworkFailure>()));
    await expectLater(cart.placeOrder(), throwsA(isA<NetworkFailure>()));
    expect(orders.keys[0], orders.keys[1]);

    cart.changeQuantity(0, 1);
    orders.fail = false;
    await cart.placeOrder();
    expect(orders.keys[2], isNot(orders.keys[0]));
    expect(c.read(cartProvider).lines, isEmpty);
  });
}
