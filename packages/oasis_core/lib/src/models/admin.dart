import 'catalog.dart';
import 'order.dart';
import 'staff.dart';
import 'user.dart';
import 'wallet.dart';

/// A user as the admin panel lists them: who they are, their role and their wallet.
class AdminUser {
  const AdminUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.userType,
    this.mobile,
    this.paidFils = 0,
    this.bonusFils = 0,
    this.points = 0,
  });

  final String id;
  final String email;
  final String fullName;
  final String? mobile;
  final UserType userType;

  /// The guest's own money (refundable) and bonus credit (never refunded).
  final int paidFils;
  final int bonusFils;
  final int points;

  int get balanceFils => paidFils + bonusFils;
  String get displayName => fullName.trim().isEmpty ? email : fullName;

  AdminUser withType(UserType type) => AdminUser(
    id: id,
    email: email,
    fullName: fullName,
    userType: type,
    mobile: mobile,
    paidFils: paidFils,
    bonusFils: bonusFils,
    points: points,
  );
}

/// One user with their recent wallet lines and orders.
class AdminUserDetail {
  const AdminUserDetail({required this.user, this.ledger = const [], this.orders = const []});
  final AdminUser user;
  final List<LedgerEntry> ledger;
  final List<Order> orders;
}

/// A dish as the admin edits it: the menu item plus the switches guests never see.
class AdminDish {
  const AdminDish({required this.item, this.active = true, this.soldOut = false, this.sortOrder = 0});
  final MenuItem item;

  /// Off hides the dish from guest and staff menus.
  final bool active;
  final bool soldOut;
  final int sortOrder;
}

/// One length and price of a ride, tour or henna session, with its row id (null until saved).
typedef AdminActivityOption = ({int? id, int? minutes, int priceFils});

/// A ride, tour or henna session as the admin edits it: its details, its prices and on or off.
class AdminActivity {
  const AdminActivity({
    required this.id,
    required this.name,
    required this.kind,
    required this.options,
    this.active = true,
    this.station = '',
    this.description = '',
    this.art = '',
    this.photo,
    this.waitMinutes = 5,
    this.sortOrder = 0,
  });
  final String id;
  final String name;
  final ActivityKind kind;
  final List<AdminActivityOption> options;
  final bool active;

  /// Where the guest goes, for example "Stables".
  final String station;
  final String description;
  final String art;
  final String? photo;
  final int waitMinutes;
  final int sortOrder;

  AdminActivity copyWith({bool? active, List<AdminActivityOption>? options}) => AdminActivity(
    id: id,
    name: name,
    kind: kind,
    options: options ?? this.options,
    active: active ?? this.active,
    station: station,
    description: description,
    art: art,
    photo: photo,
    waitMinutes: waitMinutes,
    sortOrder: sortOrder,
  );

  /// Henna is priced per hand; rides and tours per rider.
  String get unitName => kind == ActivityKind.henna ? 'hand' : 'rider';
  String? get unitLabel => kind == ActivityKind.henna ? 'Per hand' : null;

  /// The illustration shown until a photo is added.
  static String artFor(ActivityKind kind) => switch (kind) {
    ActivityKind.ride => 'horse',
    ActivityKind.tour => 'stud',
    ActivityKind.henna => 'henna',
  };
}

/// A carousel offer as the admin edits it.
class AdminPromo {
  const AdminPromo({required this.id, required this.promo, this.active = true, this.sortOrder = 0});

  /// Null for an offer not saved yet.
  final int? id;
  final Promo promo;
  final bool active;
  final int sortOrder;
}

/// A business setting from the settings table. Money settings end in `_fils`.
class AppSetting {
  const AppSetting({required this.key, required this.value, this.description = '', this.sample = true});
  final String key;
  final num value;
  final String description;

  /// True while the value is a starting sample the business has not confirmed.
  final bool sample;

  bool get isMoney => key.endsWith('_fils');
}

/// A money line in the day report: a top-up or a refund.
class ReportMoneyLine {
  const ReportMoneyLine({
    required this.id,
    required this.at,
    required this.kind,
    required this.amountFils,
    required this.guest,
    this.guestEmail,
    this.by,
    this.reference,
  });

  final String id;
  final DateTime at;

  /// The ledger kind: card_top_up, test_top_up, cash_top_up, refund or order_refund.
  final String kind;
  final int amountFils;
  final String guest;
  final String? guestEmail;

  /// Who took the cash or made the refund; null for the guest's own card top-up.
  final String? by;
  final String? reference;

  String get kindLabel => switch (kind) {
    'card_top_up' => 'Card',
    'test_top_up' => 'Test top-up',
    'cash_top_up' => 'Cash',
    'order_refund' => 'Cancelled order',
    'refund' => 'Refund',
    _ => kind,
  };
}

/// An order in the day report, with the guest's email and who took it at the counter.
typedef ReportOrder = ({Order order, String? guestEmail, String? placedBy});

/// The day's totals for finance. Cancelled orders are counted apart, not in sales.
class DayTotals {
  const DayTotals({
    this.cardTopUpsFils = 0,
    this.cashTopUpsFils = 0,
    this.walletSalesFils = 0,
    this.cashSalesFils = 0,
    this.orderCount = 0,
    this.averageOrderFils = 0,
    this.refundsFils = 0,
    this.cancelledCount = 0,
    this.cancelledFils = 0,
    this.pointsIssued = 0,
    this.cashHandedBackFils = 0,
  });

  final int cardTopUpsFils;
  final int cashTopUpsFils;
  final int walletSalesFils;
  final int cashSalesFils;
  final int orderCount;
  final int averageOrderFils;
  final int refundsFils;
  final int cancelledCount;
  final int cancelledFils;
  final int pointsIssued;

  /// Cash an admin handed back for orders cancelled after their shift was counted (outside any drawer).
  final int cashHandedBackFils;
}

/// One Dubai day of money: totals, lists and shifts, plus what needs the admin now.
class DayReport {
  const DayReport({
    required this.day,
    this.totals = const DayTotals(),
    this.topUps = const [],
    this.refunds = const [],
    this.orders = const [],
    this.shifts = const [],
    this.waitingSignOff = 0,
    this.live = const {},
    this.ordersTruncated = false,
  });

  final DateTime day;
  final DayTotals totals;
  final List<ReportMoneyLine> topUps;
  final List<ReportMoneyLine> refunds;
  final List<ReportOrder> orders;
  final List<Shift> shifts;

  /// Counted shifts on any day still waiting for the admin's sign-off.
  final int waitingSignOff;

  /// Orders in progress right now, by status.
  final Map<OrderStatus, int> live;

  /// More orders than the list holds (the totals still cover them all).
  final bool ordersTruncated;
}

/// How the trend is grouped: by the hour for one day, by day up to two months, by month beyond.
enum ReportBucket { hour, day, month }

/// One point of the trend; [previousSalesFils] is the same point of the period before.
class TrendPoint {
  const TrendPoint({
    required this.at,
    this.salesFils = 0,
    this.orders = 0,
    this.topUpsFils = 0,
    this.previousSalesFils = 0,
  });
  final DateTime at;
  final int salesFils;
  final int orders;
  final int topUpsFils;
  final int previousSalesFils;
}

/// A ranked line of an analytics list: a dish or an area, with what it sold.
typedef RankedSales = ({String label, int salesFils, int count});

/// Analytics for a range of Dubai days, compared with the period just before it.
class RangeReport {
  const RangeReport({
    required this.from,
    required this.to,
    this.bucket = ReportBucket.day,
    this.totals = const DayTotals(),
    this.previous = const DayTotals(),
    this.series = const [],
    this.topItems = const [],
    this.byArea = const [],
    this.topUpsByMethod = const {},
    this.peakHours = const [],
    this.waitingSignOff = 0,
    this.live = const {},
    this.soFar = false,
  });

  final DateTime from;
  final DateTime to;
  final ReportBucket bucket;
  final DayTotals totals;

  /// The same totals for the period of the same length that ends the day before [from].
  final DayTotals previous;
  final List<TrendPoint> series;
  final List<RankedSales> topItems;
  final List<RankedSales> byArea;

  /// Card, test and cash top-ups in fils.
  final Map<String, int> topUpsByMethod;

  /// Orders in each hour of the day, 0 to 23 (Dubai time).
  final List<int> peakHours;
  final int waitingSignOff;
  final Map<OrderStatus, int> live;

  /// The range runs to now: [previous] covers the same stretch of the period before (up to this time).
  final bool soFar;

  int get days => to.difference(from).inDays + 1;
}

/// Change from [before] to [now] as a share (0.12 is +12%); null when there was nothing before.
double? changeShare(int now, int before) => before == 0 ? null : (now - before) / before;
