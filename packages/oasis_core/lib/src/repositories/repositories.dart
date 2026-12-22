import '../models/catalog.dart';
import '../models/notification.dart';
import '../models/order.dart';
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
}

/// Wallet balance, points and history.
abstract interface class WalletRepository {
  Stream<WalletSummary> watch();
  List<TopUpPackage> packages();

  /// Credits the wallet after a confirmed payment. [idempotencyKey] stops double credits.
  Future<WalletSummary> topUp({required int amountFils, required PaymentMethod method, required String idempotencyKey});
}

/// Places orders and follows their status.
abstract interface class OrderRepository {
  Stream<List<Order>> watch();

  /// Charges the wallet and places one order per type. Throws [InsufficientBalanceFailure].
  Future<List<Order>> placeOrder({required List<OrderLine> lines, required String idempotencyKey});

  /// Usual minutes from payment until a food order is ready, for the estimate shown to guests.
  Future<int> foodPrepMinutes();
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
