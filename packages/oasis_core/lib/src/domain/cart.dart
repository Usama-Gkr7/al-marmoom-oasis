import '../models/order.dart';
import 'loyalty.dart';
import 'money.dart';

/// What the guest is about to order. Prices here are estimates; the server re-prices.
class Cart {
  const Cart([this.lines = const []]);

  final List<OrderLine> lines;

  bool get isEmpty => lines.isEmpty;
  int get itemCount => lines.fold(0, (n, l) => n + l.quantity);
  int get totalFils => lines.fold(0, (sum, l) => sum + l.totalFils);
  int get vatFils => Money.vatIncluded(totalFils);
  int get points => LoyaltyRules.pointsFor(totalFils);

  /// Adds [line], merging it with an identical line (same item, length and kitchen note).
  Cart add(OrderLine line) {
    final i = lines.indexWhere((l) => _same(l, line));
    if (i < 0) return Cart([...lines, line]);
    return _replace(i, lines[i].quantity + line.quantity);
  }

  /// Changes the quantity of line [index] by [delta]; a line at zero is removed.
  Cart changeQuantity(int index, int delta) => _replace(index, lines[index].quantity + delta);

  Cart _replace(int index, int quantity) {
    final next = [...lines];
    if (quantity <= 0) {
      next.removeAt(index);
    } else {
      final l = lines[index];
      next[index] = OrderLine(
        itemId: l.itemId,
        name: l.name,
        unitPriceFils: l.unitPriceFils,
        quantity: quantity,
        art: l.art,
        photo: l.photo,
        unitName: l.unitName,
        minutes: l.minutes,
        note: l.note,
      );
    }
    return Cart(next);
  }

  static bool _same(OrderLine a, OrderLine b) => a.itemId == b.itemId && a.minutes == b.minutes && a.note == b.note;
}
