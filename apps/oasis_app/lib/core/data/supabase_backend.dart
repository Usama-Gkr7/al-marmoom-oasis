import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:oasis_core/oasis_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Repositories backed by the live Supabase project. Screens see the same interfaces as the
/// static demo. Until Stripe is connected (step 16), top-up adds money without a card through the
/// server's switchable test top-up.
class SupabaseBackend {
  SupabaseBackend(this._db);
  final SupabaseClient _db;

  /// Fires after a top-up or an order, so the wallet and orders refresh at once.
  final _changed = StreamController<void>.broadcast();

  /// Fires when the signed-in user's profile row changes, for example a new role from an admin.
  final _profileChanged = StreamController<void>.broadcast();

  /// Fires when a dish or activity changes (sold out, back on), so menus update at once.
  final _catalogChanged = StreamController<void>.broadcast();

  late final CatalogRepository catalog = SupabaseCatalogRepository(_db, _catalogChanged);
  late final KitchenRepository kitchen = SupabaseKitchenRepository(_db, _changed);
  late final AuthRepository auth = SupabaseAuthRepository(_db, _profileChanged);
  late final StaffRepository staff = SupabaseStaffRepository(_db, _changed);
  late final WalletRepository wallet = SupabaseWalletRepository(_db, _changed);
  late final OrderRepository orders = SupabaseOrderRepository(_db, _changed);
  late final NotificationRepository notifications = SupabaseNotificationRepository(_db, _changed);
  late final AdminRepository admin = SupabaseAdminRepository(_db, _changed, _catalogChanged);

  RealtimeChannel? _channel;
  String? _followed;
  StreamSubscription<AuthState>? _authSub;

  /// Follows the signed-in user's profile, orders, wallet, points and notifications with Realtime, so every
  /// screen refreshes the moment the server changes them. Orders are not filtered: the database
  /// sends guests only their own and staff every order.
  void startRealtime() {
    _authSub ??= _db.auth.onAuthStateChange.listen((state) => _follow(state.session?.user.id));
    _follow(_db.auth.currentUser?.id);
  }

  void _follow(String? uid) {
    if (uid == _followed && (uid == null || _channel != null)) return;
    _followed = uid;
    final old = _channel;
    _channel = null;
    if (old != null) unawaited(_db.removeChannel(old));
    if (uid == null) return;
    var channel = _db
        .channel('user-$uid')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'profiles',
          filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'id', value: uid),
          callback: (_) => _profileChanged.add(null),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'orders',
          callback: (_) => _changed.add(null),
        );
    for (final table in ['menu_items', 'activities', 'activity_options', 'promos']) {
      channel = channel.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: table,
        callback: (_) => _catalogChanged.add(null),
      );
    }
    for (final table in ['wallet_entries', 'points_entries', 'notifications']) {
      channel = channel.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: table,
        filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'user_id', value: uid),
        callback: (_) => _changed.add(null),
      );
    }
    _channel = channel..subscribe();
  }
}

/// How often live reads refresh until Realtime arrives (step 18).
// Realtime does the live work; this slow refresh only covers a dropped connection.
const _refreshEvery = Duration(seconds: 60);

/// How often an open app checks whether an admin changed the menu, rides or offers.
const _catalogCheckEvery = Duration(seconds: 15);

class SupabaseCatalogRepository implements CatalogRepository {
  SupabaseCatalogRepository(this._db, this._changed);
  final SupabaseClient _db;
  final StreamController<void> _changed;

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
  Stream<RightNow> watchRightNow() => _poll(() async {
    final r = await _db.rpc<dynamic>('right_now') as Map<String, dynamic>;
    return RightNow(
      kitchenMinutes: (r['kitchen_minutes'] as num?)?.toInt() ?? 15,
      kitchenOpen: (r['kitchen_open'] as num?)?.toInt() ?? 0,
      waiting: {
        for (final q in (r['queues'] as List? ?? const []).cast<Map<String, dynamic>>())
          q['activity_id'] as String: (q['waiting'] as num?)?.toInt() ?? 0,
      },
    );
  }, every: const Duration(seconds: 30));

  /// Realtime nudges at once; a light check every [_catalogCheckEvery] also catches what Realtime
  /// does not deliver, such as a ride an admin hid (the guest can no longer read that row).
  @override
  Stream<void> changes() {
    String? last;
    final checked = _poll(_catalogFingerprint, every: _catalogCheckEvery)
        .handleError((Object _) {})
        .where((f) {
          final changed = last != null && f != last;
          last = f;
          return changed;
        })
        .map((_) {});
    late final StreamController<void> out;
    final subs = <StreamSubscription<void>>[];
    out = StreamController<void>.broadcast(
      onListen: () => subs.addAll([_changed.stream.listen(out.add), checked.listen(out.add)]),
      onCancel: () {
        for (final s in subs) {
          s.cancel();
        }
        subs.clear();
      },
    );
    return out.stream;
  }

  /// Which dishes, rides and offers a guest can see, and when each last changed. Saving a ride's
  /// prices also saves the ride row, so its time changes too.
  Future<String> _catalogFingerprint() async {
    final parts = await Future.wait([
      for (final t in ['menu_items', 'activities', 'promos'])
        _db
            .from(t)
            .select('id, updated_at')
            .order('id')
            .then((rows) => '$t:${rows.map((r) => '${r['id']}@${r['updated_at']}').join(',')}'),
    ]);
    return parts.join('|');
  }

  @override
  Stream<Set<String>> soldOut() => _poll(() async {
    final items = await _db.from('menu_items').select('id').eq('sold_out', true);
    final acts = await _db.from('activities').select('id').eq('sold_out', true);
    return {
      for (final r in [...items, ...acts]) r['id'] as String,
    };
  }, nudge: _changed.stream);
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._db, this._profileChanged);
  final SupabaseClient _db;
  final StreamController<void> _profileChanged;

  @override
  Stream<UserProfile> watchProfile() => _poll(_profile, nudge: _profileChanged.stream);

  @override
  Future<void> sendCode(String email) => _guard(() async {
    final clean = email.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(clean)) {
      throw const ValidationFailure('Enter a valid email address.');
    }
    if (_isReviewEmail(clean)) return; // the store-review account has a fixed code: no email is sent
    await _db.auth.signInWithOtp(email: clean, shouldCreateUser: true);
  });

  @override
  Future<UserProfile?> verifyCode(String email, String code) => _guard(() async {
    if (!RegExp(r'^\d{6}$').hasMatch(code.trim())) throw const ValidationFailure('Enter the 6-digit code.');
    final clean = email.trim().toLowerCase();
    if (_isReviewEmail(clean)) {
      // The App Store / Play Store review account: the server checks its fixed code.
      if (!await _reviewSignIn(clean, code)) throw const ValidationFailure('That code is not right.');
    } else {
      await _db.auth.verifyOTP(email: clean, token: code.trim(), type: OtpType.email);
    }
    final profile = await _profile();
    // A new guest has no name yet; the app then asks for their details.
    return (profile.fullName.trim().isEmpty) ? null : profile;
  });

  /// The store-review email from the build config (REVIEW_EMAIL); empty turns the review sign-in off.
  static const _reviewEmail = String.fromEnvironment('REVIEW_EMAIL');
  bool _isReviewEmail(String clean) => _reviewEmail.isNotEmpty && clean == _reviewEmail.trim().toLowerCase();

  /// Tries the store-review sign-in (review-sign-in Edge Function). True when it opened a session.
  Future<bool> _reviewSignIn(String email, String code) async {
    try {
      final r = await _db.functions.invoke('review-sign-in', body: {'email': email.trim(), 'code': code.trim()});
      final token = ((r.data as Map?)?['data'] as Map?)?['refresh_token'];
      if (token is! String || token.isEmpty) return false;
      await _db.auth.setSession(token);
      return true;
    } on FunctionException catch (e) {
      if (e.status == 429) throw const ValidationFailure('Too many wrong codes. Wait 15 minutes and try again.');
      return false;
    }
  }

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
  SupabaseWalletRepository(this._db, this._changed);
  final SupabaseClient _db;
  final StreamController<void> _changed;

  @override
  Stream<WalletSummary> watch() => _poll(_read, nudge: _changed.stream);

  Future<WalletSummary> _read() async {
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
  }

  @override
  List<TopUpPackage> packages() => CatalogFixtures.packages;

  @override
  Future<MyQrCode> myQrCode() => _guard(() async {
    final r = await _db.rpc<dynamic>('my_qr_code') as Map<String, dynamic>;
    return (code: r['code'] as String, expiresAt: DateTime.parse(r['expires_at'] as String).toLocal());
  });

  /// Card, Apple Pay and Google Pay use the server's test top-up until Stripe is connected; no
  /// card is charged. Cash is added by staff at the counter.
  @override
  Future<WalletSummary> topUp({
    required int amountFils,
    required PaymentMethod method,
    required String idempotencyKey,
  }) => _guard(() async {
    if (method == PaymentMethod.cash) {
      throw const NotAvailableYetFailure('Hand the cash to staff at the counter and show them My QR.');
    }
    await _db.rpc<dynamic>('test_top_up', params: {'p_amount_fils': amountFils, 'p_idempotency_key': idempotencyKey});
    _changed.add(null);
    return _read();
  });
}

class SupabaseOrderRepository implements OrderRepository {
  SupabaseOrderRepository(this._db, this._changed);
  final SupabaseClient _db;
  final StreamController<void> _changed;

  @override
  Stream<List<Order>> watch() => _poll(() async {
    final uid = _db.auth.currentUser?.id;
    if (uid == null) return const <Order>[];
    final rows = await _db
        .from('orders')
        .select('*, order_items(*)')
        .eq('user_id', uid)
        .order('created_at', ascending: false)
        .order('id', referencedTable: 'order_items')
        .limit(50);
    return rows.map(orderFromRow).toList();
  }, nudge: _changed.stream);

  /// The server prices every line and takes the money; the app sends only items and quantities.
  @override
  Future<List<Order>> placeOrder({required List<OrderLine> lines, required String idempotencyKey}) => _guard(() async {
    final result = await _db.rpc<dynamic>(
      'place_order',
      params: {'p_lines': orderLinesJson(lines), 'p_idempotency_key': idempotencyKey},
    );
    _changed.add(null);
    final orders = (result as Map<String, dynamic>)['orders'] as List<dynamic>;
    return orders.map((o) => orderFromRow(o as Map<String, dynamic>)).toList();
  });

  /// From the settings table, which admins change; the sample default when the row is missing.
  @override
  Future<int> foodPrepMinutes() => _guard(() async {
    final row = await _db.from('settings').select('value').eq('key', 'food_prep_minutes').maybeSingle();
    return (row?['value'] as num?)?.toInt() ?? 15;
  });
}

/// Staff actions, all through server functions that check the role, the shift and the money.
class SupabaseStaffRepository implements StaffRepository {
  SupabaseStaffRepository(this._db, this._changed);
  final SupabaseClient _db;
  final StreamController<void> _changed;

  Future<Map<String, dynamic>?> _call(String fn, [Map<String, dynamic>? params]) async =>
      await _db.rpc<dynamic>(fn, params: params) as Map<String, dynamic>?;

  @override
  Future<Shift?> currentShift() => _guard(() async {
    final r = await _call('current_shift');
    return r == null ? null : shiftFromJson(r);
  });

  @override
  Future<Shift> startShift({required Station station, required int openingFils}) => _guard(
    () async =>
        shiftFromJson((await _call('start_shift', {'p_station': station.name, 'p_opening_fils': openingFils}))!),
  );

  @override
  Future<Shift> endShift({required Map<int, int> counts}) => _guard(
    () async => shiftFromJson(
      (await _call('end_shift', {
        'p_counts': {for (final e in counts.entries) '${e.key}': e.value},
      }))!,
    ),
  );

  @override
  Future<List<GuestMatch>> findGuests(String query) => _guard(() async {
    final rows = await _db.rpc<dynamic>('staff_find_guest', params: {'p_query': query}) as List<dynamic>;
    return rows.map((r) => guestMatchFromJson(r as Map<String, dynamic>)).toList();
  });

  @override
  Future<GuestMatch> scanGuest(String qrCode) => _guard(() async {
    final r = await _call('staff_scan_guest', {'p_code': qrCode.trim()});
    if (r == null) throw const QrExpiredFailure();
    return guestMatchFromJson(r);
  });

  @override
  Future<int> cashTopUp({required String guestId, required int amountFils, required String idempotencyKey}) =>
      _guard(() async {
        final r = await _call('staff_cash_top_up', {
          'p_guest': guestId,
          'p_amount_fils': amountFils,
          'p_idempotency_key': idempotencyKey,
        });
        _changed.add(null);
        return (r!['balance_fils'] as num).toInt();
      });

  @override
  Future<List<Order>> orderForGuest({
    required String qrCode,
    required List<OrderLine> lines,
    required String idempotencyKey,
  }) => _orders('staff_order_for_guest', {
    'p_code': qrCode.trim(),
    'p_lines': orderLinesJson(lines),
    'p_idempotency_key': idempotencyKey,
  });

  @override
  Future<List<Order>> cashOrder({
    required String guestName,
    required List<OrderLine> lines,
    required String idempotencyKey,
  }) => _orders('staff_cash_order', {
    'p_guest_name': guestName.trim(),
    'p_lines': orderLinesJson(lines),
    'p_idempotency_key': idempotencyKey,
  });

  Future<List<Order>> _orders(String fn, Map<String, dynamic> params) => _guard(() async {
    final r = await _call(fn, params);
    _changed.add(null);
    return (r!['orders'] as List<dynamic>).map((o) => orderFromRow(o as Map<String, dynamic>)).toList();
  });

  @override
  Stream<List<Order>> watchOrders() => _watchActiveOrders(_db, _changed);

  @override
  Future<StaffHistory> history(DateTime day) => _guard(() async {
    final d = '${day.year}-${'${day.month}'.padLeft(2, '0')}-${'${day.day}'.padLeft(2, '0')}';
    final r = (await _call('staff_history', {'p_day': d}))!;
    return StaffHistory(
      day: day,
      shifts: [for (final s in r['shifts'] as List<dynamic>? ?? const []) shiftFromJson(s as Map<String, dynamic>)],
      topUps: [
        for (final t in r['top_ups'] as List<dynamic>)
          CashTopUpRecord(
            id: '${(t as Map<String, dynamic>)['id']}',
            at: DateTime.parse(t['created_at'] as String).toLocal(),
            amountFils: (t['amount_fils'] as num).toInt(),
            guestName: (t['guest_name'] as String?) ?? 'Guest',
            guestEmail: t['guest_email'] as String?,
            shiftId: t['shift_id'] as String?,
          ),
      ],
      orders: [
        for (final o in r['orders'] as List<dynamic>)
          (
            order: orderFromRow(o as Map<String, dynamic>),
            guestEmail: o['guest_email'] as String?,
            shiftId: o['shift_id'] as String?,
          ),
      ],
    );
  });

  @override
  Future<void> setStatus(String orderId, OrderStatus status) => _setOrderStatus(_db, _changed, orderId, status);

  @override
  Future<void> cancel(String orderId, {required String reason, String? note}) =>
      _cancelOrder(_db, _changed, orderId, reason, note);
}

/// The kitchen board: the same live orders as staff, the status moves, and the stock switch.
class SupabaseKitchenRepository implements KitchenRepository {
  SupabaseKitchenRepository(this._db, this._changed);
  final SupabaseClient _db;
  final StreamController<void> _changed;

  @override
  Stream<List<Order>> watchOrders() => _watchActiveOrders(_db, _changed);

  @override
  Future<void> setStatus(String orderId, OrderStatus status) => _setOrderStatus(_db, _changed, orderId, status);

  @override
  Future<void> cancel(String orderId, {required String reason, String? note}) =>
      _cancelOrder(_db, _changed, orderId, reason, note);

  @override
  Future<List<Order>> history(DateTime day) => _guard(() async {
    final from = DateTime(day.year, day.month, day.day);
    final rows = await _db
        .from('orders')
        .select('*, order_items(*)')
        .eq('type', 'food')
        .gte('created_at', from.toUtc().toIso8601String())
        .lt('created_at', from.add(const Duration(days: 1)).toUtc().toIso8601String())
        .order('created_at', ascending: false)
        .order('id', referencedTable: 'order_items')
        .limit(500);
    return rows.map(orderFromRow).toList();
  });

  @override
  Future<void> setSoldOut(String itemId, {required bool soldOut}) =>
      _guard(() => _db.rpc<dynamic>('set_sold_out', params: {'p_item': itemId, 'p_sold_out': soldOut}));
}

/// Orders still in progress plus today's served ones; Realtime nudges a refresh on every change.
Stream<List<Order>> _watchActiveOrders(SupabaseClient db, StreamController<void> changed) => _poll(() async {
  final today = DateTime.now();
  final since = DateTime(today.year, today.month, today.day).toUtc().toIso8601String();
  final rows = await db
      .from('orders')
      .select('*, order_items(*)')
      .or('status.in.(paid,cooking,ready),created_at.gte.$since')
      .order('created_at', ascending: false)
      .order('id', referencedTable: 'order_items')
      .limit(150);
  return rows.map(orderFromRow).toList();
}, nudge: changed.stream);

Future<void> _cancelOrder(
  SupabaseClient db,
  StreamController<void> changed,
  String orderId,
  String reason,
  String? note,
) => _guard(() async {
  await db.rpc<dynamic>('cancel_order', params: {'p_order': orderId, 'p_reason': reason, 'p_note': note});
  changed.add(null);
});

Future<void> _setOrderStatus(SupabaseClient db, StreamController<void> changed, String orderId, OrderStatus status) =>
    _guard(() async {
      await db.rpc<dynamic>('set_order_status', params: {'p_order': orderId, 'p_status': status.name});
      changed.add(null);
    });

// ---- Row mapping (public for tests) ----

/// The admin panel. Reads go through the admin rules on each table; money, roles, cancels and
/// sign-offs through server functions that check the admin again.
class SupabaseAdminRepository implements AdminRepository {
  SupabaseAdminRepository(this._db, this._changed, this._catalogChanged);
  final SupabaseClient _db;
  final StreamController<void> _changed;
  final StreamController<void> _catalogChanged;

  Future<dynamic> _call(String fn, Map<String, dynamic> params) => _db.rpc<dynamic>(fn, params: params);

  Future<List<AdminUser>> _withWallets(List<Map<String, dynamic>> rows) async {
    if (rows.isEmpty) return const [];
    final wallets = await _db.from('wallet_balances').select().inFilter('user_id', [for (final r in rows) r['id']]);
    final byId = {for (final w in wallets) w['user_id'] as String: w};
    return [for (final r in rows) adminUserFromRow(r, byId[r['id']])];
  }

  @override
  Future<List<AdminUser>> findUsers(String query) => _guard(() async {
    // Characters that would change the PostgREST filter are dropped, not escaped.
    final q = query.trim().replaceAll(RegExp(r'[,()*%\\:"]'), '');
    var select = _db.from('profiles').select('id, email, full_name, mobile, user_type');
    if (q.isNotEmpty) select = select.or('full_name.ilike.*$q*,email.ilike.*$q*,mobile.ilike.*$q*');
    return _withWallets(await select.order('created_at', ascending: false).limit(50));
  });

  @override
  Future<AdminUserDetail> user(String id) => _guard(() async {
    final row = await _db.from('profiles').select('id, email, full_name, mobile, user_type').eq('id', id).maybeSingle();
    if (row == null) throw const ValidationFailure('This user does not exist.');
    final ledger = await _db
        .from('wallet_entries')
        .select()
        .eq('user_id', id)
        .order('created_at', ascending: false)
        .limit(20);
    final orders = await _db
        .from('orders')
        .select('*, order_items(*)')
        .eq('user_id', id)
        .order('created_at', ascending: false)
        .limit(20);
    return AdminUserDetail(
      user: (await _withWallets([row])).single,
      ledger: ledger.map(ledgerEntryFromRow).toList(),
      orders: orders.map(orderFromRow).toList(),
    );
  });

  @override
  Future<void> setUserType(String userId, UserType type) =>
      _guard(() => _call('admin_set_user_type', {'p_user': userId, 'p_type': type.name}));

  @override
  Future<int> cashTopUp({required String userId, required int amountFils, required String idempotencyKey}) =>
      _guard(() async {
        final r = await _call('admin_cash_top_up', {
          'p_user': userId,
          'p_amount_fils': amountFils,
          'p_idempotency_key': idempotencyKey,
        }) as Map<String, dynamic>;
        _changed.add(null);
        return (r['balance_fils'] as num?)?.toInt() ?? 0;
      });

  @override
  Future<int> adjustPoints({
    required String userId,
    required int points,
    required String reason,
    required String idempotencyKey,
  }) => _guard(() async {
    final r = await _call('admin_adjust_points', {
      'p_user': userId,
      'p_points': points,
      'p_reason': reason,
      'p_idempotency_key': idempotencyKey,
    }) as Map<String, dynamic>;
    _changed.add(null);
    return (r['points'] as num?)?.toInt() ?? 0;
  });

  @override
  Future<void> refund({
    required String userId,
    required int amountFils,
    required String reason,
    required String idempotencyKey,
  }) => _guard(() async {
    await _call('refund_wallet', {
      'p_user': userId,
      'p_amount_fils': amountFils,
      'p_reason': reason,
      'p_idempotency_key': idempotencyKey,
    });
    _changed.add(null);
  });

  @override
  Future<DayReport> dayReport(DateTime day) => _guard(
    () async => dayReportFromJson(await _call('admin_day_report', {'p_day': _date(day)}) as Map<String, dynamic>, day),
  );

  @override
  Future<RangeReport> rangeReport(DateTime from, DateTime to) => _guard(
    () async => rangeReportFromJson(
      await _call('admin_range_report', {'p_from': _date(from), 'p_to': _date(to)}) as Map<String, dynamic>,
      from,
      to,
    ),
  );

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Future<Shift> signOffShift(String shiftId, {String? note}) => _guard(
    () async => shiftFromJson(
      await _call('admin_sign_off_shift', {'p_shift': shiftId, 'p_note': note}) as Map<String, dynamic>,
    ),
  );

  @override
  Future<void> cancel(String orderId, {required String reason, String? note}) =>
      _cancelOrder(_db, _changed, orderId, reason, note);

  @override
  Future<List<AdminDish>> dishes() => _guard(() async {
    final rows = await _db.from('menu_items').select().order('sort_order');
    return [
      for (final r in rows)
        AdminDish(
          item: menuItemFromRow(r),
          active: r['active'] as bool? ?? true,
          soldOut: r['sold_out'] as bool? ?? false,
          sortOrder: (r['sort_order'] as num?)?.toInt() ?? 0,
        ),
    ];
  });

  @override
  Future<void> saveDish(AdminDish dish) => _guard(() async {
    final m = dish.item;
    await _db.from('menu_items').upsert({
      'id': m.id,
      'name': m.name.trim(),
      'price_fils': m.priceFils,
      'category': m.category.name,
      'description': m.description.trim(),
      'art': m.art,
      'photo': m.photo,
      'active': dish.active,
      'sold_out': dish.soldOut,
      'sort_order': dish.sortOrder,
    });
    _catalogChanged.add(null);
  });

  @override
  Future<List<AdminActivity>> activities() => _guard(() async {
    final rows = await _db
        .from('activities')
        .select(
          'id, name, kind, active, station, description, art, photo, wait_minutes, sort_order, '
          'activity_options(id, minutes, price_fils)',
        )
        .order('sort_order');
    return [
      for (final r in rows)
        AdminActivity(
          id: r['id'] as String,
          name: r['name'] as String,
          kind: ActivityKind.values.byName(r['kind'] as String),
          active: r['active'] as bool? ?? true,
          station: (r['station'] as String?) ?? '',
          description: (r['description'] as String?) ?? '',
          art: (r['art'] as String?) ?? '',
          photo: r['photo'] as String?,
          waitMinutes: (r['wait_minutes'] as num?)?.toInt() ?? 5,
          sortOrder: (r['sort_order'] as num?)?.toInt() ?? 0,
          options: [
            for (final o in (r['activity_options'] as List? ?? const []).cast<Map<String, dynamic>>())
              (
                id: (o['id'] as num).toInt(),
                minutes: (o['minutes'] as num?)?.toInt(),
                priceFils: (o['price_fils'] as num).toInt(),
              ),
          ]..sort((a, b) => (a.minutes ?? 0).compareTo(b.minutes ?? 0)),
        ),
    ];
  });

  // shortcut: the activity and its prices are separate writes, not one transaction; a failure part way
  // leaves earlier steps saved and the admin saves again. Upgrade to one Postgres function if it bites.
  @override
  Future<void> saveActivity(AdminActivity activity) => _guard(() async {
    checkActivity(activity);
    await _db.from('activities').upsert({
      'id': activity.id,
      'name': activity.name.trim(),
      'kind': activity.kind.name,
      'station': activity.station.trim(),
      'description': activity.description.trim(),
      'art': activity.art,
      'photo': activity.photo,
      'unit_name': activity.unitName,
      'unit_label': activity.unitLabel,
      'wait_minutes': activity.waitMinutes,
      'active': activity.active,
      'sort_order': activity.sortOrder,
    });
    // Removed prices go first, so a new price may reuse a removed length.
    final keep = [for (final o in activity.options) ?o.id];
    var gone = _db.from('activity_options').delete().eq('activity_id', activity.id);
    if (keep.isNotEmpty) gone = gone.not('id', 'in', '(${keep.join(',')})');
    await gone;
    for (final o in activity.options) {
      if (o.id case final id?) {
        _changedRows(await _db.from('activity_options').update({'price_fils': o.priceFils}).eq('id', id).select('id'));
      } else {
        await _db.from('activity_options').insert({
          'activity_id': activity.id,
          'minutes': o.minutes,
          'price_fils': o.priceFils,
        });
      }
    }
    _catalogChanged.add(null);
  });

  @override
  Future<bool> deleteActivity(String id) => _guard(() async {
    try {
      _changedRows(await _db.from('activities').delete().eq('id', id).select('id'));
      _catalogChanged.add(null);
      return true;
    } on PostgrestException catch (e) {
      // Tickets refer to it (orders.activity_id is on delete restrict): keep it, hidden.
      if (e.code != '23503') rethrow;
    }
    _changedRows(await _db.from('activities').update({'active': false}).eq('id', id).select('id'));
    _catalogChanged.add(null);
    return false;
  });

  @override
  Future<String> uploadPhoto({required List<int> bytes, required String fileName}) => _guard(() async {
    final type = checkAdminPhoto(fileName, bytes.length);
    final ext = fileName.split('.').last.toLowerCase();
    final path = '${DateTime.now().millisecondsSinceEpoch}-${Random.secure().nextInt(1 << 30)}.$ext';
    final storage = _db.storage.from('menu-photos');
    await storage.uploadBinary(path, Uint8List.fromList(bytes), fileOptions: FileOptions(contentType: type));
    return storage.getPublicUrl(path);
  });

  @override
  Future<List<AdminPromo>> promos() => _guard(() async {
    final rows = await _db.from('promos').select().order('sort_order');
    return [
      for (final r in rows)
        AdminPromo(
          id: (r['id'] as num).toInt(),
          promo: promoFromRow(r),
          active: r['active'] as bool? ?? true,
          sortOrder: (r['sort_order'] as num?)?.toInt() ?? 0,
        ),
    ];
  });

  @override
  Future<void> savePromo(AdminPromo promo) => _guard(() async {
    final p = promo.promo;
    final row = {
      'tag': p.tag.trim(),
      'title': p.title.trim(),
      'subtitle': p.subtitle.trim(),
      'cta': p.cta.trim(),
      'art': p.art,
      'photo': p.photo,
      'action': promoActionName(p.action),
      'target_id': p.targetId,
      'active': promo.active,
      'sort_order': promo.sortOrder,
    };
    _changedRows(
      promo.id == null
          ? await _db.from('promos').insert(row).select('id')
          : await _db.from('promos').update(row).eq('id', promo.id!).select('id'),
    );
    _catalogChanged.add(null);
  });

  @override
  Future<void> deletePromo(int id) => _guard(() async {
    _changedRows(await _db.from('promos').delete().eq('id', id).select('id'));
    _catalogChanged.add(null);
  });

  @override
  Future<List<AppSetting>> settings() => _guard(() async {
    final rows = await _db.from('settings').select().order('key');
    return [
      for (final r in rows)
        if (r['value'] is num)
          AppSetting(
            key: r['key'] as String,
            value: r['value'] as num,
            description: (r['description'] as String?) ?? '',
            sample: r['sample'] as bool? ?? true,
          ),
    ];
  });

  @override
  Future<void> saveSetting(String key, num value) => _guard(() async {
    // A saved value counts as decided by the business, so it is no longer a sample.
    final rows = await _db.from('settings').update({'value': value, 'sample': false}).eq('key', key).select('key');
    if (rows.isEmpty) throw const AuthFailure('You are not allowed to do this.');
  });
}

/// An admin write the rules turned away changes no row and raises no error; say so instead of "saved".
void _changedRows(List<Map<String, dynamic>> rows) {
  if (rows.isEmpty) throw const AuthFailure('You are not allowed to do this, or it was removed.');
}

String promoActionName(PromoAction a) => switch (a) {
  PromoAction.openItem => 'open_item',
  PromoAction.addDeal => 'add_deal',
  PromoAction.openRides => 'open_rides',
  PromoAction.openActivity => 'open_activity',
  PromoAction.notify => 'notify',
};

AdminUser adminUserFromRow(Map<String, dynamic> r, Map<String, dynamic>? wallet) => AdminUser(
  id: r['id'] as String,
  email: (r['email'] as String?) ?? '',
  fullName: (r['full_name'] as String?) ?? '',
  mobile: r['mobile'] as String?,
  userType: UserType.values.asNameMap()[r['user_type']] ?? UserType.guest,
  paidFils: (wallet?['paid_fils'] as num?)?.toInt() ?? 0,
  bonusFils: (wallet?['bonus_fils'] as num?)?.toInt() ?? 0,
  points: (wallet?['points'] as num?)?.toInt() ?? 0,
);

ReportMoneyLine _moneyLine(Map<String, dynamic> r) => ReportMoneyLine(
  id: '${r['id']}',
  at: DateTime.parse(r['created_at'] as String).toLocal(),
  kind: r['kind'] as String,
  amountFils: (r['amount_fils'] as num).toInt(),
  guest: (r['guest'] as String?) ?? '',
  guestEmail: r['guest_email'] as String?,
  by: r['by'] as String?,
  reference: r['reference'] as String?,
);

DayTotals dayTotalsFromJson(Map<String, dynamic>? t) {
  int n(String k) => (t?[k] as num?)?.toInt() ?? 0;
  return DayTotals(
    cardTopUpsFils: n('card_top_ups_fils'),
    cashTopUpsFils: n('cash_top_ups_fils'),
    walletSalesFils: n('wallet_sales_fils'),
    cashSalesFils: n('cash_sales_fils'),
    orderCount: n('order_count'),
    averageOrderFils: n('average_order_fils'),
    refundsFils: n('refunds_fils'),
    cancelledCount: n('cancelled_count'),
    cancelledFils: n('cancelled_fils'),
    pointsIssued: n('points_issued'),
    cashHandedBackFils: n('cash_handed_back_fils'),
  );
}

Map<OrderStatus, int> _liveFromJson(Map<String, dynamic>? live) => {
  for (final s in [OrderStatus.paid, OrderStatus.cooking, OrderStatus.ready]) s: (live?[s.name] as num?)?.toInt() ?? 0,
};

DayReport dayReportFromJson(Map<String, dynamic> r, DateTime day) {
  List<Map<String, dynamic>> list(String k) => (r[k] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>();
  return DayReport(
    day: day,
    totals: dayTotalsFromJson(r['totals'] as Map<String, dynamic>?),
    topUps: list('top_ups').map(_moneyLine).toList(),
    refunds: list('refunds').map(_moneyLine).toList(),
    orders: [
      for (final o in list('orders'))
        (
          order: orderFromRow({...o, 'guest_name': o['guest_name'] ?? o['guest']}),
          guestEmail: o['guest_email'] as String?,
          placedBy: o['placed_by_name'] as String?,
        ),
    ],
    shifts: list('shifts').map(shiftFromJson).toList(),
    waitingSignOff: (r['waiting_sign_off'] as num?)?.toInt() ?? 0,
    ordersTruncated: r['orders_truncated'] == true,
    live: _liveFromJson(r['live'] as Map<String, dynamic>?),
  );
}

RangeReport rangeReportFromJson(Map<String, dynamic> r, DateTime from, DateTime to) {
  List<Map<String, dynamic>> list(String k) => (r[k] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>();
  int n(Object? v) => (v as num?)?.toInt() ?? 0;
  List<RankedSales> ranked(String k, String count) => [
    for (final x in list(k))
      (label: (x['label'] ?? x['name'] ?? '') as String, salesFils: n(x['sales_fils']), count: n(x[count])),
  ];
  final methods = r['top_ups_by_method'] as Map<String, dynamic>? ?? const {};
  return RangeReport(
    from: from,
    to: to,
    bucket: ReportBucket.values.asNameMap()[r['bucket']] ?? ReportBucket.day,
    totals: dayTotalsFromJson(r['totals'] as Map<String, dynamic>?),
    previous: dayTotalsFromJson(r['previous'] as Map<String, dynamic>?),
    // Bucket times are Dubai wall-clock times without a zone, shown as they are.
    series: [
      for (final p in list('series'))
        TrendPoint(
          at: DateTime.parse(p['at'] as String),
          salesFils: n(p['sales_fils']),
          orders: n(p['orders']),
          topUpsFils: n(p['top_ups_fils']),
          previousSalesFils: n(p['previous_sales_fils']),
        ),
    ],
    topItems: ranked('top_items', 'quantity'),
    byArea: ranked('by_area', 'orders'),
    topUpsByMethod: {for (final e in methods.entries) e.key: n(e.value)},
    peakHours: [for (final h in r['peak_hours'] as List<dynamic>? ?? const []) n(h)],
    waitingSignOff: n(r['waiting_sign_off']),
    live: _liveFromJson(r['live'] as Map<String, dynamic>?),
    soFar: r['so_far'] == true,
  );
}

Shift shiftFromJson(Map<String, dynamic> r) => Shift(
  id: r['id'] as String,
  station: Station.values.asNameMap()[r['station']] ?? Station.cafe,
  openingFils: (r['opening_fils'] as num).toInt(),
  startedAt: DateTime.parse(r['started_at'] as String).toLocal(),
  endedAt: r['ended_at'] == null ? null : DateTime.parse(r['ended_at'] as String).toLocal(),
  status: ShiftStatus.values.asNameMap()[r['status']] ?? ShiftStatus.open,
  cashTopUpsFils: (r['cash_top_ups_fils'] as num?)?.toInt() ?? 0,
  cashTopUpCount: (r['cash_top_up_count'] as num?)?.toInt() ?? 0,
  cashOrdersFils: (r['cash_orders_fils'] as num?)?.toInt() ?? 0,
  cashOrderCount: (r['cash_order_count'] as num?)?.toInt() ?? 0,
  walletOrdersFils: (r['wallet_orders_fils'] as num?)?.toInt() ?? 0,
  orderCount: (r['order_count'] as num?)?.toInt() ?? 0,
  expectedFils: (r['expected_fils'] as num?)?.toInt(),
  countedFils: (r['counted_fils'] as num?)?.toInt(),
  staffName: r['staff_name'] as String?,
  signedOffAt: r['signed_off_at'] == null ? null : DateTime.parse(r['signed_off_at'] as String).toLocal(),
  signedOffByName: r['signed_off_by_name'] as String?,
  signOffNote: r['sign_off_note'] as String?,
);

GuestMatch guestMatchFromJson(Map<String, dynamic> r) => GuestMatch(
  id: r['id'] as String,
  fullName: (r['full_name'] as String?) ?? '',
  mobile: r['mobile'] as String?,
  email: r['email'] as String?,
  balanceFils: (r['balance_fils'] as num?)?.toInt(),
  points: (r['points'] as num?)?.toInt(),
);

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
  choices: [for (final c in (r['choices'] as List? ?? const [])) c as String],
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

class SupabaseNotificationRepository implements NotificationRepository {
  SupabaseNotificationRepository(this._db, this._changed);
  final SupabaseClient _db;
  final StreamController<void> _changed;

  @override
  Stream<List<AppNotification>> watch() => _poll(() async {
    final uid = _db.auth.currentUser?.id;
    if (uid == null) return const <AppNotification>[];
    final rows = await _db
        .from('notifications')
        .select('id, kind, title, body, data, read_at, created_at')
        .eq('user_id', uid)
        .order('created_at', ascending: false)
        .limit(50);
    return rows.map(notificationFromRow).toList();
  }, nudge: _changed.stream);

  @override
  Future<void> markAllRead() => _guard(() async {
    final uid = _db.auth.currentUser?.id;
    if (uid == null) return;
    await _db
        .from('notifications')
        .update({'read_at': DateTime.now().toUtc().toIso8601String()})
        .eq('user_id', uid)
        .isFilter('read_at', null);
    _changed.add(null);
  });

  @override
  Future<NotificationSettings> settings() => _guard(() async {
    final row = await _db
        .from('profiles')
        .select('notify_orders, notify_rides, notify_offers')
        .eq('id', _db.auth.currentUser!.id)
        .single();
    return settingsFromRow(row);
  });

  @override
  Future<NotificationSettings> saveSettings(NotificationSettings s) => _guard(() async {
    final row = await _db
        .from('profiles')
        .update({'notify_orders': s.orders, 'notify_rides': s.rides, 'notify_offers': s.offers})
        .eq('id', _db.auth.currentUser!.id)
        .select('notify_orders, notify_rides, notify_offers')
        .single();
    return settingsFromRow(row);
  });

  @override
  Future<void> registerDevice({required String token, required String platform, bool liveUpdates = false}) => _guard(
    () => _db.rpc<dynamic>(
      'register_push_token',
      params: {'p_token': token, 'p_platform': platform, if (liveUpdates) 'p_live': true},
    ),
  );

  @override
  Future<void> forgetDevice(String token) => _guard(() => _db.from('push_tokens').delete().eq('token', token));
}

AppNotification notificationFromRow(Map<String, dynamic> r) => AppNotification(
  id: '${r['id']}',
  kind: NotificationKind.values.asNameMap()[r['kind']] ?? NotificationKind.order,
  title: r['title'] as String,
  body: (r['body'] as String?) ?? '',
  createdAt: DateTime.parse(r['created_at'] as String).toLocal(),
  orderId: (r['data'] as Map?)?['order_id'] as String?,
  read: r['read_at'] != null,
);

NotificationSettings settingsFromRow(Map<String, dynamic> r) => NotificationSettings(
  orders: r['notify_orders'] as bool? ?? true,
  rides: r['notify_rides'] as bool? ?? true,
  offers: r['notify_offers'] as bool? ?? true,
);

/// What the app sends for an order: items and quantities only, never prices.
List<Map<String, dynamic>> orderLinesJson(List<OrderLine> lines) => [
  for (final l in lines) {'item_id': l.itemId, 'quantity': l.quantity, 'minutes': ?l.minutes, 'note': ?l.note},
];

Order orderFromRow(Map<String, dynamic> r) => Order(
  id: r['id'] as String,
  number: r['number'] as String,
  type: r['type'] == 'activity' ? OrderType.activity : OrderType.food,
  lines: [
    for (final i in (r['order_items'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>())
      OrderLine(
        itemId: i['item_id'] as String,
        name: i['name'] as String,
        unitPriceFils: (i['unit_price_fils'] as num).toInt(),
        quantity: (i['quantity'] as num).toInt(),
        art: (i['art'] as String?) ?? '',
        photo: i['photo'] as String?,
        unitName: i['unit_name'] as String?,
        minutes: (i['minutes'] as num?)?.toInt(),
        note: i['note'] as String?,
      ),
  ],
  status: OrderStatus.values.asNameMap()[r['status']] ?? OrderStatus.paid,
  placedAt: DateTime.parse(r['created_at'] as String).toLocal(),
  points: (r['points'] as num?)?.toInt() ?? 0,
  station: r['station'] as String?,
  queuePosition: (r['queue_position'] as num?)?.toInt() ?? 0,
  guestName: r['guest_name'] as String?,
  paidInCash: r['payment'] == 'cash',
  cancelReason: r['cancel_reason'] as String?,
  cancelNote: r['cancel_note'] as String?,
  atCounter: r['at_counter'] == true || (r['placed_by'] != null && r['placed_by'] != r['user_id']),
);

LedgerEntry ledgerEntryFromRow(Map<String, dynamic> r) {
  final kind = r['kind'] as String;
  final reference = (r['reference'] as String?) ?? '';
  final (title, detail, ledgerKind) = switch (kind) {
    'card_top_up' => ('Card top-up', 'Card', LedgerKind.card),
    'cash_top_up' => ('Cash top-up', 'At the counter', LedgerKind.cash),
    'test_top_up' => ('Test top-up', 'No card charged', LedgerKind.card),
    'bonus_credit' => ('Bonus credit', 'Expires after 30 days', LedgerKind.bonus),
    'bonus_expiry' => ('Bonus expired', 'Unused bonus credit', LedgerKind.bonus),
    'refund' => ('Refund', reference, LedgerKind.refund),
    'order_refund' => ('Order refund', reference, LedgerKind.refund),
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
        return InsufficientBalanceFailure((_details(error)?['missing_fils'] as num?)?.toInt() ?? 0);
      case 'WALLET_LIMIT_EXCEEDED':
        return const WalletLimitFailure();
      case 'SOLD_OUT':
        return SoldOutFailure((_details(error)?['name'] as String?) ?? 'This item');
      case 'NOT_FOUND':
        return ValidationFailure(error.hint ?? 'This item is no longer available.');
      case 'INVALID_STATUS':
        return ValidationFailure(error.hint ?? 'This order cannot move back.');
      case 'IDEMPOTENCY_CONFLICT':
        return const ValidationFailure('Something changed. Please check your order and try again.');
      case 'TEST_TOP_UPS_OFF':
        return NotAvailableYetFailure(error.hint ?? 'Adding money without a card is switched off.');
      case 'VALIDATION_FAILED':
        return ValidationFailure(error.hint ?? 'Please check the details and try again.');
      case 'FORBIDDEN':
        return const AuthFailure('You are not allowed to do this.');
      case 'NO_SHIFT':
        return const NoShiftFailure();
      case 'CASH_LIMIT_EXCEEDED':
        return CashLimitFailure((_details(error)?['max_fils'] as num?)?.toInt() ?? 0);
      case 'QR_EXPIRED':
        return const QrExpiredFailure();
      case 'RATE_LIMITED':
        return ValidationFailure(error.hint ?? 'Too many tries. Wait a minute and try again.');
      case 'SHIFT_CLOSED':
        return ValidationFailure(error.hint ?? 'This shift is closed. Ask an admin to cancel this cash order.');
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

/// The JSON detail of a server error, or null when it is missing or not JSON.
Map<String, dynamic>? _details(PostgrestException error) {
  final text = error.details;
  if (text is! String) return null;
  try {
    final value = jsonDecode(text);
    return value is Map<String, dynamic> ? value : null;
  } on FormatException {
    return null;
  }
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
Stream<T> _poll<T>(Future<T> Function() read, {Stream<void>? nudge, Duration every = _refreshEvery}) {
  Timer? timer;
  StreamSubscription<void>? nudged;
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
      timer = Timer.periodic(every, (_) => tick());
      nudged = nudge?.listen((_) => tick());
    },
    onCancel: () {
      timer?.cancel();
      nudged?.cancel();
    },
  );
  return controller.stream;
}
