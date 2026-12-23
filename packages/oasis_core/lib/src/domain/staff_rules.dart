import '../models/order.dart';

/// The drawer total in fils from how many of each note and coin were counted.
int drawerTotal(Map<int, int> counts) => counts.entries.fold(0, (sum, e) => sum + e.key * e.value);

/// The cash keypad: digits append, '<' deletes, at most 5 digits (AED 99,999), no leading zero.
String keypadPress(String amount, String key) {
  if (key == '<') return amount.isEmpty ? amount : amount.substring(0, amount.length - 1);
  if (!RegExp(r'^\d$').hasMatch(key) || amount.length >= 5 || (amount.isEmpty && key == '0')) return amount;
  return amount + key;
}

/// Food orders for the hand-over board, split into ready, in the kitchen and served, oldest first.
({List<Order> ready, List<Order> kitchen, List<Order> served}) handOverBoard(List<Order> orders) {
  final food = orders.where((o) => o.type == OrderType.food).toList()..sort((a, b) => a.placedAt.compareTo(b.placedAt));
  return (
    ready: [
      for (final o in food)
        if (o.status == OrderStatus.ready) o,
    ],
    kitchen: [
      for (final o in food)
        if (o.status == OrderStatus.paid || o.status == OrderStatus.cooking) o,
    ],
    served: [
      for (final o in food.reversed)
        if (o.status == OrderStatus.served) o,
    ],
  );
}

/// Tickets waiting at one activity, in line order: the one being ridden (ready) first, then paid.
List<Order> stationQueue(List<Order> orders, String activityId) {
  final t = orders.where((o) => o.type == OrderType.activity && o.lines.first.itemId == activityId).toList()
    ..sort((a, b) => a.placedAt.compareTo(b.placedAt));
  return [
    for (final o in t)
      if (o.status == OrderStatus.ready) o,
    for (final o in t)
      if (o.status == OrderStatus.paid || o.status == OrderStatus.cooking) o,
  ];
}

/// Food orders on the kitchen board: new (paid), cooking and ready, oldest first so the longest
/// wait is on top.
({List<Order> fresh, List<Order> cooking, List<Order> ready}) kitchenBoard(List<Order> orders) {
  final food = orders.where((o) => o.type == OrderType.food).toList()..sort((a, b) => a.placedAt.compareTo(b.placedAt));
  return (
    fresh: [
      for (final o in food)
        if (o.status == OrderStatus.paid) o,
    ],
    cooking: [
      for (final o in food)
        if (o.status == OrderStatus.cooking) o,
    ],
    ready: [
      for (final o in food)
        if (o.status == OrderStatus.ready) o,
    ],
  );
}

/// An order still not ready after the prep time (the `food_prep_minutes` setting) is late.
bool isLate(Order o, int prepMinutes, DateTime now) =>
    (o.status == OrderStatus.paid || o.status == OrderStatus.cooking) &&
    now.difference(o.placedAt).inMinutes >= prepMinutes;

/// Orders whose number or guest name contains [query] (any case; a leading # is ignored).
List<Order> matchingOrders(List<Order> orders, String query) {
  final q = query.trim().toLowerCase().replaceFirst('#', '');
  if (q.isEmpty) return orders;
  return [
    for (final o in orders)
      if (o.number.toLowerCase().contains(q) || (o.guestName ?? '').toLowerCase().contains(q)) o,
  ];
}
