import '../models/catalog.dart';
import '../models/order.dart';

/// A part of the day at the oasis, with what Home suggests for it.
enum DayMoment {
  morning('Good morning', 'Start the day with karak', ['karak', 'coffee'], MenuCategory.drinks),
  lunch('Good afternoon', 'Lunch at the oasis', ['machboos', 'visit'], MenuCategory.mains),
  treat('Good afternoon', 'Something sweet before sunset', ['luqaimat', 'regag'], MenuCategory.bites),
  sunset('Good evening', 'Catch the sunset on a camel ride', ['camel'], null),
  dinner('Good evening', 'Dinner under the stars', ['ouzi', 'visit', 'machboos'], MenuCategory.mains),
  night('Good night', 'A late karak before you head home', ['karak'], MenuCategory.drinks);

  const DayMoment(this.greeting, this.line, this.keywords, this.category);

  final String greeting;

  /// The suggestion's headline on Home.
  final String line;

  /// Matched against item ids and names, first match wins; the live catalog uses its own ids.
  final List<String> keywords;

  /// Fallback when no keyword matches. Null means the moment suggests an activity, not food.
  final MenuCategory? category;

  bool get isActivity => category == null;

  /// The moment for a local hour, 0 to 23.
  static DayMoment at(int hour) => switch (hour) {
    >= 5 && < 11 => morning,
    >= 11 && < 15 => lunch,
    >= 15 && < 17 => treat,
    >= 17 && < 19 => sunset,
    >= 19 => dinner,
    _ => night,
  };
}

bool _matches(String id, String name, String keyword) =>
    id.toLowerCase().contains(keyword) || name.toLowerCase().contains(keyword);

/// The dish to suggest for [moment]: the first keyword that matches an item in stock, else the
/// first item in stock in the moment's category. Null for activity moments or an empty menu.
MenuItem? suggestedItem(DayMoment moment, List<MenuItem> menu, Set<String> soldOut) {
  final category = moment.category;
  if (category == null) return null;
  final inStock = menu.where((m) => !soldOut.contains(m.id)).toList();
  for (final k in moment.keywords) {
    for (final m in inStock) {
      if (_matches(m.id, m.name, k)) return m;
    }
  }
  for (final m in inStock) {
    if (m.category == category) return m;
  }
  return null;
}

/// The activity to suggest for an activity moment (a sunset camel ride), or null.
Activity? suggestedActivity(DayMoment moment, List<Activity> activities) {
  if (!moment.isActivity) return null;
  for (final k in moment.keywords) {
    for (final a in activities) {
      if (_matches(a.id, a.name, k)) return a;
    }
  }
  return null;
}

/// A food order the guest can place again in one tap.
class UsualOrder {
  const UsualOrder({required this.lines, required this.times});

  final List<OrderLine> lines;

  /// How many times the guest has placed this same order. 1 means it is simply their last one.
  final int times;

  bool get isUsual => times >= 2;
}

/// The guest's usual food order: the same items and quantities placed most often (at least
/// twice; the latest wins a tie). With no repeat, their latest food order. Cancelled orders and
/// cash walk-in orders do not count. Null when there is no food order yet.
UsualOrder? usualOrder(List<Order> orders) {
  final sorted =
      orders.where((o) => o.type == OrderType.food && o.status != OrderStatus.cancelled && !o.paidInCash).toList()
        ..sort((a, b) => b.placedAt.compareTo(a.placedAt));
  if (sorted.isEmpty) return null;
  String sig(Order o) => (o.lines.map((l) => '${l.itemId}x${l.quantity}').toList()..sort()).join(',');
  final counts = <String, int>{};
  for (final o in sorted) {
    counts[sig(o)] = (counts[sig(o)] ?? 0) + 1;
  }
  var best = sorted.first;
  var bestCount = counts[sig(best)]!;
  for (final o in sorted) {
    // Newest first, so a strictly higher count is needed to replace a later order.
    if (counts[sig(o)]! > bestCount) {
      best = o;
      bestCount = counts[sig(o)]!;
    }
  }
  return UsualOrder(lines: best.lines, times: bestCount);
}
