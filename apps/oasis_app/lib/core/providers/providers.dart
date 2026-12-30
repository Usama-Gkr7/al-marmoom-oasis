import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/supabase_backend.dart';
import 'session.dart';

/// App configuration from `--dart-define-from-file`.
final appConfigProvider = Provider<AppConfig>((ref) => AppConfig.fromEnvironment());

/// Static stand-in backend. Part C swaps these repositories for Supabase ones.
final staticBackendProvider = Provider<StaticBackend>((ref) {
  final backend = StaticBackend();
  ref.onDispose(backend.dispose);
  return backend;
});

/// The live backend, used when `USE_STATIC_DATA` is false. `main` initialises Supabase first.
final supabaseBackendProvider = Provider<SupabaseBackend>(
  (ref) => SupabaseBackend(Supabase.instance.client)..startRealtime(),
);

bool _live(Ref ref) => !ref.watch(appConfigProvider).useStaticData;

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => _live(ref) ? ref.watch(supabaseBackendProvider).catalog : ref.watch(staticBackendProvider).catalog,
);
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => _live(ref) ? ref.watch(supabaseBackendProvider).auth : ref.watch(staticBackendProvider).auth,
);
final walletRepositoryProvider = Provider<WalletRepository>(
  (ref) => _live(ref) ? ref.watch(supabaseBackendProvider).wallet : ref.watch(staticBackendProvider).wallet,
);
final orderRepositoryProvider = Provider<OrderRepository>(
  (ref) => _live(ref) ? ref.watch(supabaseBackendProvider).orders : ref.watch(staticBackendProvider).orders,
);
final staffRepositoryProvider = Provider<StaffRepository>(
  (ref) => _live(ref) ? ref.watch(supabaseBackendProvider).staff : ref.watch(staticBackendProvider).staff,
);
final kitchenRepositoryProvider = Provider<KitchenRepository>(
  (ref) => _live(ref) ? ref.watch(supabaseBackendProvider).kitchen : ref.watch(staticBackendProvider).kitchen,
);
final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) =>
      _live(ref) ? ref.watch(supabaseBackendProvider).notifications : ref.watch(staticBackendProvider).notifications,
);

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => _live(ref) ? ref.watch(supabaseBackendProvider).admin : ref.watch(staticBackendProvider).admin,
);

/// Counts the admin's changes to dishes, rides and offers, so the menus below reload at once.
final catalogVersionProvider = StreamProvider<int>((ref) {
  var version = 0;
  return ref.watch(catalogRepositoryProvider).changes().map((_) => ++version);
});

final menuProvider = FutureProvider<List<MenuItem>>((ref) {
  ref.watch(catalogVersionProvider);
  return ref.watch(catalogRepositoryProvider).menu();
});
final activitiesProvider = FutureProvider<List<Activity>>((ref) {
  ref.watch(catalogVersionProvider);
  return ref.watch(catalogRepositoryProvider).activities();
});
final promosProvider = FutureProvider<List<Promo>>((ref) {
  ref.watch(catalogVersionProvider);
  return ref.watch(catalogRepositoryProvider).promos();
});

/// The kitchen wait and ride queues for Explore's "Right now" strip.
final rightNowProvider = StreamProvider<RightNow>((ref) => ref.watch(catalogRepositoryProvider).watchRightNow());
final soldOutProvider = StreamProvider<Set<String>>((ref) => ref.watch(catalogRepositoryProvider).soldOut());

/// Restarts when the signed-in guest changes, so a new sign-in shows its own wallet at once.
final walletProvider = StreamProvider<WalletSummary>((ref) {
  ref.watch(sessionProvider.select((s) => s.profile?.id));
  return ref.watch(walletRepositoryProvider).watch();
});

/// The kitchen's usual preparation time, for the estimated ready time on an order.
final foodPrepMinutesProvider = FutureProvider<int>((ref) => ref.watch(orderRepositoryProvider).foodPrepMinutes());

final ordersProvider = StreamProvider<List<Order>>((ref) {
  ref.watch(sessionProvider.select((s) => s.profile?.id));
  return ref.watch(orderRepositoryProvider).watch();
});

/// The guest's notifications, newest first; restarts when the signed-in guest changes.
final notificationsProvider = StreamProvider<List<AppNotification>>((ref) {
  ref.watch(sessionProvider.select((s) => s.profile?.id));
  return ref.watch(notificationRepositoryProvider).watch();
});

/// Unread notifications, for the bell badge.
final unreadNotificationCountProvider = Provider<int>(
  (ref) => (ref.watch(notificationsProvider).value ?? const []).where((n) => !n.read).length,
);

/// Wallet summary, or empty while loading, so headers never flash.
final walletSummaryProvider = Provider<WalletSummary>((ref) => ref.watch(walletProvider).value ?? WalletSummary.empty);

/// The live food order furthest along, as the Orders ring shows it: paid a third, cooking two
/// thirds, ready full. Null when no food is on its way (ride tickets keep their own screen).
final liveOrderProgressProvider = Provider<({double value, bool ready})?>(
  (ref) => liveOrderProgress(ref.watch(ordersProvider).value ?? const []),
);

/// See [liveOrderProgressProvider].
({double value, bool ready})? liveOrderProgress(List<Order> orders) {
  final steps = [
    for (final o in orders)
      if (o.type == OrderType.food && o.status.isActive) OrderStatus.steps.indexOf(o.status),
  ];
  if (steps.isEmpty) return null;
  final step = steps.reduce((a, b) => a > b ? a : b);
  return (value: ((step + 1) / 3).clamp(0.0, 1.0), ready: step >= 2);
}

/// Number of orders still in progress, for the nav badge.
final activeOrderCountProvider = Provider<int>(
  (ref) => (ref.watch(ordersProvider).value ?? const []).where((o) => o.status.isActive).length,
);

/// A fresh key for each money action, so retries never charge twice.
String newIdempotencyKey() => '${DateTime.now().microsecondsSinceEpoch}-${Object().hashCode}';

/// Turns any error into a message safe to show guests.
String friendlyMessage(Object error) => error is AppFailure ? error.message : const UnknownFailure().message;
