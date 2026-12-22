import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oasis_core/oasis_core.dart';

import 'providers.dart';

/// The guest's cart and the place-order action.
class CartController extends Notifier<Cart> {
  @override
  Cart build() => const Cart();

  void addItem(MenuItem item, {int quantity = 1, String? note}) => state = state.add(
    OrderLine(
      itemId: item.id,
      name: item.name,
      unitPriceFils: item.priceFils,
      quantity: quantity,
      art: item.art,
      photo: item.photo,
      note: note,
    ),
  );

  void addActivity(Activity activity, ActivityOption option, {int quantity = 1}) => state = state.add(
    OrderLine(
      itemId: activity.id,
      name: option.minutes == null ? activity.name : '${activity.name} · ${option.minutes} min',
      unitPriceFils: option.priceFils,
      quantity: quantity,
      art: activity.art,
      photo: activity.photo,
      unitName: activity.unitName,
      minutes: option.minutes,
    ),
  );

  void changeQuantity(int index, int delta) => state = state.changeQuantity(index, delta);

  String? _key;
  Cart? _keyFor;

  /// Places the order. Clears the cart only when payment succeeded. Throws [AppFailure].
  /// Retrying the same cart (after a timeout or a double tap) reuses its key, so the server
  /// charges once; any change to the cart starts a new order.
  Future<List<Order>> placeOrder() async {
    final cart = state;
    if (!identical(_keyFor, cart)) {
      _key = newIdempotencyKey();
      _keyFor = cart;
    }
    final made = await ref.read(orderRepositoryProvider).placeOrder(lines: cart.lines, idempotencyKey: _key!);
    _key = null;
    _keyFor = null;
    state = const Cart();
    return made;
  }
}

final cartProvider = NotifierProvider<CartController, Cart>(CartController.new);
