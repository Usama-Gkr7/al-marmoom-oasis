import 'package:flutter_test/flutter_test.dart';
import 'package:oasis_app/core/providers/providers.dart';
import 'package:oasis_core/oasis_core.dart';

Order _order(OrderStatus status, {OrderType type = OrderType.food}) => Order(
  id: '${status.name}-${type.name}',
  number: 'A1',
  type: type,
  lines: const [],
  status: status,
  placedAt: DateTime(2026),
  points: 0,
);

void main() {
  test('no ring without a food order on its way', () {
    expect(liveOrderProgress(const []), isNull);
    expect(liveOrderProgress([_order(OrderStatus.served), _order(OrderStatus.cancelled)]), isNull);
    expect(liveOrderProgress([_order(OrderStatus.paid, type: OrderType.activity)]), isNull);
  });

  test('the ring fills paid, cooking, ready and follows the order furthest along', () {
    expect(liveOrderProgress([_order(OrderStatus.paid)])!.value, closeTo(1 / 3, 1e-9));
    expect(liveOrderProgress([_order(OrderStatus.cooking)])!.value, closeTo(2 / 3, 1e-9));
    final ready = liveOrderProgress([_order(OrderStatus.paid), _order(OrderStatus.ready)])!;
    expect(ready.value, 1.0);
    expect(ready.ready, isTrue);
    expect(liveOrderProgress([_order(OrderStatus.cooking)])!.ready, isFalse);
  });
}
