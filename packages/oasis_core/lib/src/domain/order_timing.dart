import '../models/order.dart';

/// When a food order should be ready, from the kitchen's usual preparation time.
abstract final class OrderTiming {
  /// Whole minutes left until [order] is likely ready: at least 1 while it is being prepared, and
  /// null once it is ready or served (or for an activity ticket, which has a queue instead).
  static int? minutesLeft(Order order, {required DateTime now, required int prepMinutes}) {
    if (order.type != OrderType.food) return null;
    if (order.status != OrderStatus.paid && order.status != OrderStatus.cooking) return null;
    final readyAt = order.placedAt.add(Duration(minutes: prepMinutes));
    final left = (readyAt.difference(now).inSeconds / 60).ceil();
    return left < 1 ? 1 : left;
  }

  /// True when a food order still being prepared is past its usual ready time, so the app says it
  /// is taking longer instead of promising "1 min".
  static bool isLate(Order order, {required DateTime now, required int prepMinutes}) =>
      order.type == OrderType.food &&
      (order.status == OrderStatus.paid || order.status == OrderStatus.cooking) &&
      now.isAfter(order.placedAt.add(Duration(minutes: prepMinutes)));

  /// How far along the steps paid, cooking, ready, served the order is, from 0 to 1.
  static double progress(OrderStatus status) => switch (status) {
    OrderStatus.paid => 0.12,
    OrderStatus.cooking => 0.45,
    OrderStatus.ready => 0.8,
    OrderStatus.served || OrderStatus.cancelled => 1,
  };
}
