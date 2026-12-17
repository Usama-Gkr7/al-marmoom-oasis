import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oasis_core/oasis_core.dart';

/// App configuration from `--dart-define-from-file`.
final appConfigProvider = Provider<AppConfig>((ref) => AppConfig.fromEnvironment());

/// Static stand-in backend. Part C swaps these repositories for Supabase ones.
final staticBackendProvider = Provider<StaticBackend>((ref) {
  final backend = StaticBackend();
  ref.onDispose(backend.dispose);
  return backend;
});

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) => ref.watch(staticBackendProvider).catalog);
final authRepositoryProvider = Provider<AuthRepository>((ref) => ref.watch(staticBackendProvider).auth);
final walletRepositoryProvider = Provider<WalletRepository>((ref) => ref.watch(staticBackendProvider).wallet);
final orderRepositoryProvider = Provider<OrderRepository>((ref) => ref.watch(staticBackendProvider).orders);

final menuProvider = FutureProvider<List<MenuItem>>((ref) => ref.watch(catalogRepositoryProvider).menu());
final activitiesProvider = FutureProvider<List<Activity>>((ref) => ref.watch(catalogRepositoryProvider).activities());
final promosProvider = FutureProvider<List<Promo>>((ref) => ref.watch(catalogRepositoryProvider).promos());
final comingSoonProvider = FutureProvider<List<ComingSoon>>((ref) => ref.watch(catalogRepositoryProvider).comingSoon());
final soldOutProvider = StreamProvider<Set<String>>((ref) => ref.watch(catalogRepositoryProvider).soldOut());

final walletProvider = StreamProvider<WalletSummary>((ref) => ref.watch(walletRepositoryProvider).watch());
final ordersProvider = StreamProvider<List<Order>>((ref) => ref.watch(orderRepositoryProvider).watch());

/// Wallet summary, or empty while loading, so headers never flash.
final walletSummaryProvider = Provider<WalletSummary>((ref) => ref.watch(walletProvider).value ?? WalletSummary.empty);

/// Number of orders still in progress, for the nav badge.
final activeOrderCountProvider = Provider<int>(
  (ref) => (ref.watch(ordersProvider).value ?? const []).where((o) => o.status.isActive).length,
);

/// A fresh key for each money action, so retries never charge twice.
String newIdempotencyKey() => '${DateTime.now().microsecondsSinceEpoch}-${Object().hashCode}';

/// Turns any error into a message safe to show guests.
String friendlyMessage(Object error) => error is AppFailure ? error.message : const UnknownFailure().message;
