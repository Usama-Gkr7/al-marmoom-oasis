import 'order.dart';

/// Where a staff member works during a shift.
enum Station {
  cafe('Café counter'),
  camel('Camel station'),
  stables('Stables'),
  henna('Henna corner');

  const Station(this.label);
  final String label;
}

enum ShiftStatus { open, submitted, approved }

/// A staff member's shift: the opening float and the cash that should be in the drawer.
class Shift {
  const Shift({
    required this.id,
    required this.station,
    required this.openingFils,
    required this.startedAt,
    required this.status,
    required this.expectedFils,
    this.cashTopUpsFils = 0,
    this.cashTopUpCount = 0,
    this.cashOrdersFils = 0,
    this.cashOrderCount = 0,
    this.walletOrdersFils = 0,
    this.orderCount = 0,
    this.endedAt,
    this.countedFils,
  });

  final String id;
  final Station station;
  final int openingFils;
  final DateTime startedAt;
  final DateTime? endedAt;
  final ShiftStatus status;
  final int cashTopUpsFils;
  final int cashTopUpCount;
  final int cashOrdersFils;
  final int cashOrderCount;

  /// Counter orders taken in this shift and paid from guests' wallets (no cash in the drawer).
  final int walletOrdersFils;

  /// Every counter order taken in this shift, cash and wallet.
  final int orderCount;

  /// Opening float + cash top-ups + cash orders, worked out by the server.
  final int expectedFils;
  final int? countedFils;

  /// Counted minus expected: negative means cash is missing.
  int? get differenceFils => countedFils == null ? null : countedFils! - expectedFils;
}

/// A guest found by staff, with enough to confirm who they are serving: name, email and the last
/// 4 digits of the mobile. The balance comes only from a scanned My QR code, never from a search.
class GuestMatch {
  const GuestMatch({required this.id, required this.fullName, this.mobile, this.email, this.balanceFils, this.points});

  final String id;
  final String fullName;
  final String? mobile;
  final String? email;
  final int? balanceFils;
  final int? points;

  String get initial => fullName.trim().isEmpty ? 'G' : fullName.trim()[0].toUpperCase();
}

/// Notes and coins counted into the drawer, in fils, largest first. The server accepts these only.
const drawerDenominations = [100000, 50000, 20000, 10000, 5000, 2000, 1000, 500, 100, 50, 25];

/// A My QR code from the server: single use, valid until [expiresAt].
typedef MyQrCode = ({String code, DateTime expiresAt});

/// Cash a staff member added to a guest's wallet.
class CashTopUpRecord {
  const CashTopUpRecord({
    required this.id,
    required this.at,
    required this.amountFils,
    required this.guestName,
    this.guestEmail,
    this.shiftId,
  });

  final String id;
  final DateTime at;
  final int amountFils;
  final String guestName;
  final String? guestEmail;
  final String? shiftId;
}

/// A counter order in the history, with the guest's email and the shift it was taken in.
typedef CounterOrderRecord = ({Order order, String? guestEmail, String? shiftId});

/// What one staff member took on one day: their shifts in order, and cash top-ups and counter
/// orders newest first. [forShift] narrows it to one shift.
class StaffHistory {
  const StaffHistory({required this.day, required this.topUps, required this.orders, this.shifts = const []});

  final DateTime day;
  final List<Shift> shifts;
  final List<CashTopUpRecord> topUps;
  final List<CounterOrderRecord> orders;

  StaffHistory forShift(String? shiftId) => shiftId == null
      ? this
      : StaffHistory(
          day: day,
          shifts: [
            for (final s in shifts)
              if (s.id == shiftId) s,
          ],
          topUps: [
            for (final t in topUps)
              if (t.shiftId == shiftId) t,
          ],
          orders: [
            for (final o in orders)
              if (o.shiftId == shiftId) o,
          ],
        );

  int get topUpsFils => topUps.fold(0, (s, t) => s + t.amountFils);
  // Cancelled orders took no money (wallet ones were refunded, cash handed back).
  Iterable<CounterOrderRecord> get _kept => orders.where((o) => o.order.status != OrderStatus.cancelled);
  int get cashOrdersFils => _kept.where((o) => o.order.paidInCash).fold(0, (s, o) => s + o.order.totalFils);
  int get walletOrdersFils => _kept.where((o) => !o.order.paidInCash).fold(0, (s, o) => s + o.order.totalFils);
}
