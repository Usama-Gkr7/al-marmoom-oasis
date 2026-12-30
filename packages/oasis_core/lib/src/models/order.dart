enum OrderType { food, activity }

enum OrderStatus {
  paid('Paid', 'Paid · in the kitchen queue'),
  cooking('Cooking', 'Cooking now'),
  ready('Ready', 'Ready to collect'),
  served('Served', 'Served'),
  cancelled('Cancelled', 'Cancelled · refunded');

  const OrderStatus(this.label, this.description);
  final String label;
  final String description;

  /// The steps an order goes through, in order (a cancelled order leaves the path).
  static const steps = [paid, cooking, ready, served];

  bool get isActive => this != served && this != cancelled;
}

/// Why staff cancelled a food order; the server accepts these only (private.cancel_reasons).
const cancelReasons = ['Dish ran out', 'Guest changed their mind', 'Kitchen problem', 'Wrong order taken'];

/// Why staff cancelled a ride or tour ticket.
const rideCancelReasons = [
  'Not running right now',
  'Weather or safety',
  'Guest did not come',
  'Guest changed their mind',
  'Wrong ticket taken',
];

/// Why staff cancelled a henna ticket.
const hennaCancelReasons = [
  'Henna artist not available',
  'Guest did not come',
  'Guest changed their mind',
  'Wrong ticket taken',
];

/// The reasons staff can pick for [order]: food, henna (counted per hand) or a ride or tour.
List<String> cancelReasonsFor(Order order) => switch (order.type) {
  OrderType.food => cancelReasons,
  OrderType.activity when order.lines.isNotEmpty && order.lines.every((l) => l.unitName == 'hand') =>
    hennaCancelReasons,
  OrderType.activity => rideCancelReasons,
};

class OrderLine {
  const OrderLine({
    required this.itemId,
    required this.name,
    required this.unitPriceFils,
    required this.quantity,
    required this.art,
    this.photo,
    this.unitName,
    this.minutes,
    this.note,
  });

  final String itemId;
  final String name;
  final int unitPriceFils;
  final int quantity;
  final String art;
  final String? photo;
  final String? unitName;
  final int? minutes;

  /// The guest's pick from the dish's choices, for the kitchen (for example "Hot").
  final String? note;

  int get totalFils => unitPriceFils * quantity;
}

/// A paid food order or activity ticket.
class Order {
  const Order({
    required this.id,
    required this.number,
    required this.type,
    required this.lines,
    required this.status,
    required this.placedAt,
    required this.points,
    this.station,
    this.queuePosition = 0,
    this.guestName,
    this.paidInCash = false,
    this.atCounter = false,
    this.cancelReason,
    this.cancelNote,
  });

  final String id;

  /// Short number shown to guests, for example `A214`.
  final String number;
  final OrderType type;
  final List<OrderLine> lines;
  final OrderStatus status;
  final DateTime placedAt;
  final int points;
  final String? station;

  /// Activity tickets only: guests ahead in line (0 means "your turn").
  final int queuePosition;

  /// Who the order is for, for staff: the guest's name, or the name a walk-in gave.
  final String? guestName;

  /// A walk-in order paid in cash at the counter: no wallet, no points.
  final bool paidInCash;

  /// Taken by staff at the counter (for a walk-in, or a guest whose My QR was scanned), not in the app.
  final bool atCounter;

  /// Set when staff cancelled the order: the reason from [cancelReasons] and an optional note.
  final String? cancelReason;
  final String? cancelNote;

  int get totalFils => lines.fold(0, (sum, l) => sum + l.totalFils);

  Order copyWith({OrderStatus? status, int? queuePosition}) => Order(
    id: id,
    number: number,
    type: type,
    lines: lines,
    status: status ?? this.status,
    placedAt: placedAt,
    points: points,
    station: station,
    queuePosition: queuePosition ?? this.queuePosition,
    guestName: guestName,
    paidInCash: paidInCash,
    atCounter: atCounter,
    cancelReason: cancelReason,
    cancelNote: cancelNote,
  );
}
