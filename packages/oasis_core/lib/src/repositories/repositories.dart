import '../models/catalog.dart';
import '../models/notification.dart';
import '../models/order.dart';
import '../models/staff.dart';
import '../models/user.dart';
import '../models/wallet.dart';

/// Menu, activities and offers.
abstract interface class CatalogRepository {
  Future<List<MenuItem>> menu();
  Future<List<Activity>> activities();
  Future<List<Promo>> promos();
  Future<List<ComingSoon>> comingSoon();

  /// Ids of items the kitchen has marked sold out.
  Stream<Set<String>> soldOut();
}

/// Email sign-in with a one-time code.
abstract interface class AuthRepository {
  Future<void> sendCode(String email);

  /// Returns the profile when the account exists, or null for a new guest.
  Future<UserProfile?> verifyCode(String email, String code);
  Future<UserProfile> createProfile({
    required String email,
    required String fullName,
    String? mobile,
    String? referralCode,
  });
  Future<void> signOut();

  /// The signed-in guest from a saved session, or null.
  Future<UserProfile?> restore();

  /// The signed-in user's profile as it changes, for example when an admin gives them a new role.
  Stream<UserProfile> watchProfile();
}

/// Wallet balance, points and history.
abstract interface class WalletRepository {
  Stream<WalletSummary> watch();
  List<TopUpPackage> packages();

  /// Credits the wallet after a confirmed payment. [idempotencyKey] stops double credits.
  Future<WalletSummary> topUp({required int amountFils, required PaymentMethod method, required String idempotencyKey});

  /// A fresh My QR code for staff to scan: one charge, a couple of minutes.
  Future<MyQrCode> myQrCode();
}

/// Places orders and follows their status.
abstract interface class OrderRepository {
  Stream<List<Order>> watch();

  /// Charges the wallet and places one order per type. Throws [InsufficientBalanceFailure].
  Future<List<Order>> placeOrder({required List<OrderLine> lines, required String idempotencyKey});

  /// Usual minutes from payment until a food order is ready, for the estimate shown to guests.
  Future<int> foodPrepMinutes();
}

/// What staff do at the counter and stations. Every action needs an open shift; the server checks
/// the role, the limits and the money.
abstract interface class StaffRepository {
  /// The staff member's open shift, or null.
  Future<Shift?> currentShift();
  Future<Shift> startShift({required Station station, required int openingFils});

  /// Ends the shift with the drawer count ([counts] maps a note or coin in fils to how many).
  Future<Shift> endShift({required Map<int, int> counts});

  /// Guests for a cash top-up, by the start of a name, a full email or a mobile number.
  Future<List<GuestMatch>> findGuests(String query);

  /// The guest behind a scanned My QR code, with their balance.
  Future<GuestMatch> scanGuest(String qrCode);

  /// Adds cash the guest handed over; returns their new balance. Throws over the cash limit.
  Future<int> cashTopUp({required String guestId, required int amountFils, required String idempotencyKey});

  /// An order paid from the wallet of the guest whose My QR code was just scanned. Uses the code up.
  Future<List<Order>> orderForGuest({
    required String qrCode,
    required List<OrderLine> lines,
    required String idempotencyKey,
  });

  /// A walk-in order paid in cash, for a guest with no app.
  Future<List<Order>> cashOrder({
    required String guestName,
    required List<OrderLine> lines,
    required String idempotencyKey,
  });

  /// Every order still in progress plus today's served ones, newest first, live.
  Stream<List<Order>> watchOrders();

  /// The cash top-ups and counter orders this staff member took on [day].
  Future<StaffHistory> history(DateTime day);

  /// Cancels an order that is not ready yet; a wallet order is refunded at once and the guest told.
  Future<void> cancel(String orderId, {required String reason, String? note});

  /// Moves an order on: a ticket to ready (called) or served, food to served (handed over).
  Future<void> setStatus(String orderId, OrderStatus status);
}

/// The kitchen board: food orders as they move from new to cooking to ready, and the stock switch.
abstract interface class KitchenRepository {
  /// Every order in progress plus today's served ones, newest first, live.
  Stream<List<Order>> watchOrders();

  /// Start cooking (cooking) or mark ready (ready); the guest is told when it is ready.
  Future<void> setStatus(String orderId, OrderStatus status);

  /// Marks a dish sold out, or back on; it vanishes from guest and staff menus at once.
  Future<void> setSoldOut(String itemId, {required bool soldOut});

  /// Cancels an order that is not ready yet; a wallet order is refunded at once and the guest told.
  Future<void> cancel(String orderId, {required String reason, String? note});

  /// Every food order placed on [day], newest first, whatever happened to it.
  Future<List<Order>> history(DateTime day);
}

/// The guest's notifications, their switches and the devices that receive push.
abstract interface class NotificationRepository {
  /// Newest first.
  Stream<List<AppNotification>> watch();
  Future<void> markAllRead();
  Future<NotificationSettings> settings();
  Future<NotificationSettings> saveSettings(NotificationSettings settings);

  /// Links this device's push token to the signed-in guest.
  Future<void> registerDevice({required String token, required String platform});

  /// Stops push to this device, for example on sign-out.
  Future<void> forgetDevice(String token);
}
