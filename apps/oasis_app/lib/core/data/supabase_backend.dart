import 'dart:async';
import 'dart:convert';

import 'package:oasis_core/oasis_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Repositories backed by the live Supabase project. Screens see the same interfaces as the
/// static demo; only what the backend has so far is live (sign-in, catalog, wallet and points).
/// Top-up arrives with step 16 and ordering with step 17; until then they say so and charge nothing.
class SupabaseBackend {
  SupabaseBackend(this._db);
  final SupabaseClient _db;

  late final CatalogRepository catalog = SupabaseCatalogRepository(_db);
  late final AuthRepository auth = SupabaseAuthRepository(_db);
  late final WalletRepository wallet = SupabaseWalletRepository(_db);
  late final OrderRepository orders = const _NotYetOrderRepository();
}

/// How often live reads refresh until Realtime arrives (step 18).
// shortcut: polling every 20 s instead of Realtime, upgrade in step 18 (Realtime and push).
const _refreshEvery = Duration(seconds: 20);

class SupabaseCatalogRepository implements CatalogRepository {
  SupabaseCatalogRepository(this._db);
  final SupabaseClient _db;

  @override
  Future<List<MenuItem>> menu() => _guard(() async {
    final rows = await _db.from('menu_items').select().order('sort_order');
    return rows.map(menuItemFromRow).toList();
  });

  @override
  Future<List<Activity>> activities() => _guard(() async {
    final rows = await _db.from('activities').select('*, activity_options(minutes, price_fils)').order('sort_order');
    return rows.map(activityFromRow).whereType<Activity>().toList();
  });

  @override
  Future<List<Promo>> promos() => _guard(() async {
    final rows = await _db.from('promos').select().order('sort_order');
    return rows.map(promoFromRow).toList();
  });

  /// Coming-soon venues are not in the backend (Stage 3); they stay with the app.
  @override
  Future<List<ComingSoon>> comingSoon() async => CatalogFixtures.comingSoon;

  @override
  Stream<Set<String>> soldOut() => _poll(() async {
    final items = await _db.from('menu_items').select('id').eq('sold_out', true);
    final acts = await _db.from('activities').select('id').eq('sold_out', true);
    return {
      for (final r in [...items, ...acts]) r['id'] as String,
    };
  });
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._db);
  final SupabaseClient _db;

  @override
  Future<void> sendCode(String email) => _guard(() async {
    final clean = email.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(clean)) {
      throw const ValidationFailure('Enter a valid email address.');
    }
    await _db.auth.signInWithOtp(email: clean, shouldCreateUser: true);
  });

  @override
  Future<UserProfile?> verifyCode(String email, String code) => _guard(() async {
    if (!RegExp(r'^\d{6}$').hasMatch(code.trim())) throw const ValidationFailure('Enter the 6-digit code.');
    await _db.auth.verifyOTP(email: email.trim().toLowerCase(), token: code.trim(), type: OtpType.email);
    final profile = await _profile();
    // A new guest has no name yet; the app then asks for their details.
    return (profile.fullName.trim().isEmpty) ? null : profile;
  });

  @override
  Future<UserProfile> createProfile({
    required String email,
    required String fullName,
    String? mobile,
    String? referralCode,
  }) => _guard(() async {
    final name = fullName.trim();
    if (name.isEmpty || name.length > 100) throw const ValidationFailure('Enter your name (up to 100 characters).');
    final phone = mobile?.trim();
    if (phone != null && phone.length > 20) throw const ValidationFailure('That mobile number is too long.');
    // Referral codes arrive in Stage 2; the code is not stored yet.
    final row = await _db
        .from('profiles')
        .update({'full_name': name, 'mobile': (phone == null || phone.isEmpty) ? null : phone})
        .eq('id', _uid())
        .select()
        .single();
    return profileFromRow(row);
  });

  @override
  Future<void> signOut() => _guard(() => _db.auth.signOut());

  @override
  Future<UserProfile?> restore() async {
    if (_db.auth.currentUser == null) return null;
    try {
      final profile = await _profile();
      return profile.fullName.trim().isEmpty ? null : profile;
    } on Object {
      // A saved session that no longer works just means signing in again.
      return null;
    }
  }

  Future<UserProfile> _profile() async => profileFromRow(await _db.from('profiles').select().eq('id', _uid()).single());

  String _uid() {
    final id = _db.auth.currentUser?.id;
    if (id == null) throw const AuthFailure();
    return id;
  }
}

class SupabaseWalletRepository implements WalletRepository {
  SupabaseWalletRepository(this._db);
  final SupabaseClient _db;

  @override
  Stream<WalletSummary> watch() => _poll(() async {
    final uid = _db.auth.currentUser?.id;
    if (uid == null) return WalletSummary.empty;
    final balance = await _db.from('wallet_balances').select().eq('user_id', uid).maybeSingle();
    final lines = await _db
        .from('wallet_entries')
        .select('id, kind, paid_fils, bonus_fils, bonus_expires_at, reference, created_at')
        .eq('user_id', uid)
        .order('created_at', ascending: false)
        .limit(100);
    return WalletSummary(
      balanceFils: (balance?['balance_fils'] as num?)?.toInt() ?? 0,
      points: (balance?['points'] as num?)?.toInt() ?? 0,
      ledger: lines.map(ledgerEntryFromRow).toList(),
    );
  });

  @override
  List<TopUpPackage> packages() => CatalogFixtures.packages;

  @override
  Future<WalletSummary> topUp({
    required int amountFils,
    required PaymentMethod method,
    required String idempotencyKey,
  }) async =>
      throw const NotAvailableYetFailure('Top-up is not connected yet in this test version. Nothing was charged.');
}

class _NotYetOrderRepository implements OrderRepository {
  const _NotYetOrderRepository();

  @override
  Stream<List<Order>> watch() => Stream.value(const []);

  @override
  Future<List<Order>> placeOrder({required List<OrderLine> lines, required String idempotencyKey}) async =>
      throw const NotAvailableYetFailure('Ordering is not connected yet in this test version. Nothing was charged.');
}

// ---- Row mapping (public for tests) ----

MenuItem menuItemFromRow(Map<String, dynamic> r) => MenuItem(
  id: r['id'] as String,
  name: r['name'] as String,
  priceFils: (r['price_fils'] as num).toInt(),
  category: MenuCategory.values.byName(r['category'] as String),
  description: (r['description'] as String?) ?? '',
  art: (r['art'] as String?) ?? '',
  photo: r['photo'] as String?,
  unitLabel: r['unit_label'] as String?,
  tags: [for (final t in (r['tags'] as List? ?? const [])) t as String],
  samplePrice: (r['sample_price'] as bool?) ?? false,
);

/// Null for an activity with no options yet: it cannot be priced, so it is not shown.
Activity? activityFromRow(Map<String, dynamic> r) {
  final options = [
    for (final o in (r['activity_options'] as List? ?? const []))
      ActivityOption(minutes: (o['minutes'] as num?)?.toInt(), priceFils: (o['price_fils'] as num).toInt()),
  ]..sort((a, b) => (a.minutes ?? 0).compareTo(b.minutes ?? 0));
  if (options.isEmpty) return null;
  return Activity(
    id: r['id'] as String,
    name: r['name'] as String,
    kind: ActivityKind.values.byName(r['kind'] as String),
    station: (r['station'] as String?) ?? '',
    options: options,
    description: (r['description'] as String?) ?? '',
    art: (r['art'] as String?) ?? '',
    photo: r['photo'] as String?,
    unitLabel: r['unit_label'] as String?,
    unitName: (r['unit_name'] as String?) ?? 'rider',
    waitMinutes: (r['wait_minutes'] as num?)?.toInt() ?? 5,
  );
}

Promo promoFromRow(Map<String, dynamic> r) => Promo(
  tag: (r['tag'] as String?) ?? '',
  title: r['title'] as String,
  subtitle: (r['subtitle'] as String?) ?? '',
  cta: (r['cta'] as String?) ?? '',
  art: (r['art'] as String?) ?? '',
  photo: r['photo'] as String?,
  action: switch (r['action'] as String) {
    'open_item' => PromoAction.openItem,
    'add_deal' => PromoAction.addDeal,
    'open_rides' => PromoAction.openRides,
    'open_activity' => PromoAction.openActivity,
    _ => PromoAction.notify,
  },
  targetId: r['target_id'] as String?,
);

UserProfile profileFromRow(Map<String, dynamic> r) => UserProfile(
  id: r['id'] as String,
  email: (r['email'] as String?) ?? '',
  fullName: (r['full_name'] as String?) ?? '',
  mobile: r['mobile'] as String?,
  userType:
      UserType.values.asNameMap()[r['user_type']] ??
      (throw const ServerFailure('Your account type is not recognised. Please contact the oasis team.')),
);

LedgerEntry ledgerEntryFromRow(Map<String, dynamic> r) {
  final kind = r['kind'] as String;
  final reference = (r['reference'] as String?) ?? '';
  final (title, detail, ledgerKind) = switch (kind) {
    'card_top_up' => ('Card top-up', 'Card', LedgerKind.card),
    'cash_top_up' => ('Cash top-up', 'At the counter', LedgerKind.cash),
    'bonus_credit' => ('Bonus credit', 'Expires after 30 days', LedgerKind.bonus),
    'bonus_expiry' => ('Bonus expired', 'Unused bonus credit', LedgerKind.bonus),
    'refund' => ('Refund', reference, LedgerKind.refund),
    _ => ('Order', reference, LedgerKind.order),
  };
  return LedgerEntry(
    id: '${r['id']}',
    title: title,
    detail: detail,
    amountFils: (r['paid_fils'] as num).toInt() + (r['bonus_fils'] as num).toInt(),
    kind: ledgerKind,
    at: DateTime.parse(r['created_at'] as String).toLocal(),
  );
}

/// Turns any error from Supabase or the network into an [AppFailure] the screens can show.
AppFailure appFailureFrom(Object error) {
  if (error is AppFailure) return error;
  if (error is AuthException) {
    final code = error.code ?? '';
    if (error.statusCode == '429' || code.contains('rate_limit')) {
      return const ValidationFailure('Please wait a minute before asking for another code.');
    }
    if (code == 'otp_expired' || code.contains('otp') || error.statusCode == '403') {
      return const ValidationFailure('That code is wrong or has expired. Ask for a new one.');
    }
    return const AuthFailure();
  }
  if (error is PostgrestException) {
    switch (error.message) {
      case 'INSUFFICIENT_BALANCE':
        final details = error.details is String ? jsonDecode(error.details as String) as Map<String, dynamic> : null;
        return InsufficientBalanceFailure((details?['missing_fils'] as num?)?.toInt() ?? 0);
      case 'WALLET_LIMIT_EXCEEDED':
        return const WalletLimitFailure();
      case 'VALIDATION_FAILED':
        return ValidationFailure(error.hint ?? 'Please check the details and try again.');
      case 'FORBIDDEN':
        return const AuthFailure('You are not allowed to do this.');
    }
    if (error.code == '42501' || error.code == 'PGRST301') return const AuthFailure();
    return const ServerFailure();
  }
  if (error is TimeoutException) return const NetworkFailure();
  final text = error.toString();
  // The http client's network errors have no shared type across web and mobile.
  if (text.contains('ClientException') || text.contains('SocketException') || text.contains('XMLHttpRequest')) {
    return const NetworkFailure();
  }
  return const UnknownFailure();
}

Future<T> _guard<T>(Future<T> Function() body) async {
  try {
    return await body().timeout(const Duration(seconds: 20));
  } on Object catch (e) {
    throw appFailureFrom(e);
  }
}

/// Reads now, then again every [_refreshEvery], until the listener goes away. A failed read is
/// reported as an error and the next one is still tried, so a dropped connection recovers.
Stream<T> _poll<T>(Future<T> Function() read) {
  Timer? timer;
  late final StreamController<T> controller;
  Future<void> tick() async {
    try {
      final value = await _guard(read);
      if (!controller.isClosed) controller.add(value);
    } on AppFailure catch (e) {
      if (!controller.isClosed) controller.addError(e);
    }
  }

  controller = StreamController<T>(
    onListen: () {
      tick();
      timer = Timer.periodic(_refreshEvery, (_) => tick());
    },
    onCancel: () => timer?.cancel(),
  );
  return controller.stream;
}
