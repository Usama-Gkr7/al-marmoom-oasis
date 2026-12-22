import 'dart:async';

import '../domain/loyalty.dart';
import '../domain/money.dart';
import '../errors/app_failure.dart';
import '../fixtures/catalog_fixtures.dart';
import '../models/catalog.dart';
import '../models/notification.dart';
import '../models/order.dart';
import '../models/user.dart';
import '../models/wallet.dart';
import '../repositories/repositories.dart';

/// In-memory stand-in for the backend while the app runs on static data.
///
/// shortcut: state lives in memory and resets on restart; replaced by Supabase repositories in Part C.
class StaticBackend {
  StaticBackend({this.simulate = true, this.latency = const Duration(milliseconds: 350)});

  /// When true, orders move through their statuses on timers, like the real kitchen.
  final bool simulate;
  final Duration latency;

  final _wallet = StreamController<WalletSummary>.broadcast();
  final _orders = StreamController<List<Order>>.broadcast();
  final _soldOut = StreamController<Set<String>>.broadcast();
  final _notes = StreamController<List<AppNotification>>.broadcast();
  List<AppNotification> _noteList = [];
  NotificationSettings _settings = const NotificationSettings();
  final _timers = <Timer>[];
  final _seenKeys = <String, Object>{};

  WalletSummary _summary = WalletSummary.empty;
  List<Order> _orderList = [];
  final Set<String> _soldOutIds = {'mashakik'};
  final Map<String, UserProfile> _accounts = {};
  int _nextOrderNo = 214;

  late final CatalogRepository catalog = _StaticCatalog(this);
  late final AuthRepository auth = _StaticAuth(this);
  late final WalletRepository wallet = _StaticWallet(this);
  late final OrderRepository orders = _StaticOrders(this);
  late final NotificationRepository notifications = _StaticNotifications(this);

  Future<void> _wait() => Future<void>.delayed(latency);

  Stream<T> _withCurrent<T>(T current, Stream<T> updates) async* {
    yield current;
    yield* updates;
  }

  void _emitWallet(WalletSummary s) {
    _summary = s;
    _wallet.add(s);
  }

  void _emitOrders(List<Order> list) {
    _orderList = list;
    _orders.add(list);
  }

  void _credit(int fils, String title, String detail, LedgerKind kind) {
    final entry = LedgerEntry(
      id: 'L${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      detail: detail,
      amountFils: fils,
      kind: kind,
      at: DateTime.now(),
    );
    _emitWallet(
      WalletSummary(
        balanceFils: _summary.balanceFils + fils,
        points: _summary.points + (kind == LedgerKind.order ? LoyaltyRules.pointsFor(-fils) : 0),
        ledger: [entry, ..._summary.ledger],
      ),
    );
  }

  void _progress(String orderId) {
    if (!simulate) return;
    for (final (delay, status) in [
      (const Duration(seconds: 6), OrderStatus.cooking),
      (const Duration(seconds: 16), OrderStatus.ready),
      (const Duration(seconds: 40), OrderStatus.served),
    ]) {
      _timers.add(Timer(delay, () => _update(orderId, (o) => o.copyWith(status: status))));
    }
  }

  void _progressQueue(String orderId) {
    if (!simulate) return;
    _timers.add(
      Timer.periodic(const Duration(seconds: 5), (t) {
        final o = _orderList.where((x) => x.id == orderId).firstOrNull;
        if (o == null || !o.status.isActive) return t.cancel();
        if (o.queuePosition > 0) {
          _update(orderId, (x) => x.copyWith(queuePosition: x.queuePosition - 1, status: OrderStatus.paid));
        } else if (o.status == OrderStatus.paid) {
          _update(orderId, (x) => x.copyWith(status: OrderStatus.ready));
        } else {
          _update(orderId, (x) => x.copyWith(status: OrderStatus.served));
          t.cancel();
        }
      }),
    );
  }

  void _update(String id, Order Function(Order) change) {
    final before = _orderList.where((o) => o.id == id).firstOrNull;
    _emitOrders([for (final o in _orderList) o.id == id ? change(o) : o]);
    final after = _orderList.where((o) => o.id == id).firstOrNull;
    if (before != null && after != null && before.status != after.status) _notifyStatus(after);
  }

  /// The same messages the server writes when an order moves on.
  void _notifyStatus(Order o) {
    final (kind, title, body) = switch ((o.type, o.status)) {
      (OrderType.food, OrderStatus.cooking) => (
        NotificationKind.order,
        "We're preparing ${o.number}",
        "We'll tell you when it's ready.",
      ),
      (OrderType.food, OrderStatus.ready) => (
        NotificationKind.order,
        'Your order ${o.number} is ready',
        'Collect it at the counter.',
      ),
      (OrderType.activity, OrderStatus.ready) => (
        NotificationKind.ticket,
        'Ticket ${o.number} is ready',
        'Please go to ${o.station ?? 'the activity desk'}.',
      ),
      _ => (null, '', ''),
    };
    if (kind == null) return;
    _noteList = [
      AppNotification(
        id: 'N${DateTime.now().microsecondsSinceEpoch}',
        kind: kind,
        title: title,
        body: body,
        createdAt: DateTime.now(),
        orderId: o.id,
      ),
      ..._noteList,
    ];
    _notes.add(_noteList);
  }

  /// Stops timers and closes streams.
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    _wallet.close();
    _orders.close();
    _soldOut.close();
    _notes.close();
  }
}

class _StaticCatalog implements CatalogRepository {
  _StaticCatalog(this._b);
  final StaticBackend _b;

  @override
  Future<List<MenuItem>> menu() async => CatalogFixtures.menu;
  @override
  Future<List<Activity>> activities() async => CatalogFixtures.activities;
  @override
  Future<List<Promo>> promos() async => CatalogFixtures.promos;
  @override
  Future<List<ComingSoon>> comingSoon() async => CatalogFixtures.comingSoon;
  @override
  Stream<Set<String>> soldOut() => _b._withCurrent(Set.of(_b._soldOutIds), _b._soldOut.stream);
}

class _StaticAuth implements AuthRepository {
  _StaticAuth(this._b);
  final StaticBackend _b;

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  Future<void> sendCode(String email) async {
    if (!_email.hasMatch(email.trim())) throw const ValidationFailure('Enter a valid email address.');
    await _b._wait();
  }

  @override
  Future<UserProfile?> verifyCode(String email, String code) async {
    await _b._wait();
    if (code != CatalogFixtures.demoCode)
      throw const ValidationFailure('That code is not right. Check the email and try again.');
    return _b._accounts[email.trim().toLowerCase()];
  }

  @override
  Future<UserProfile> createProfile({
    required String email,
    required String fullName,
    String? mobile,
    String? referralCode,
  }) async {
    if (fullName.trim().length < 2) throw const ValidationFailure('Please enter your full name.');
    await _b._wait();
    final first = fullName.trim().split(' ').first.toUpperCase().replaceAll(RegExp('[^A-Z]'), '');
    final profile = UserProfile(
      id: 'U${DateTime.now().millisecondsSinceEpoch}',
      email: email.trim().toLowerCase(),
      fullName: fullName.trim(),
      mobile: mobile,
      referralCode:
          '${first.isEmpty ? 'GUEST' : first.substring(0, first.length.clamp(0, 6))}${DateTime.now().millisecond % 89 + 10}',
    );
    _b._accounts[profile.email] = profile;
    return profile;
  }

  @override
  Future<void> signOut() => _b._wait();

  @override
  Future<UserProfile?> restore() async => null;
}

class _StaticWallet implements WalletRepository {
  _StaticWallet(this._b);
  final StaticBackend _b;

  @override
  Stream<WalletSummary> watch() => _b._withCurrent(_b._summary, _b._wallet.stream);

  @override
  List<TopUpPackage> packages() => CatalogFixtures.packages;

  @override
  Future<WalletSummary> topUp({
    required int amountFils,
    required PaymentMethod method,
    required String idempotencyKey,
  }) async {
    if (amountFils < Money.aed(50) || amountFils > Money.aed(5000)) {
      throw const ValidationFailure('Top up from AED 50 to AED 5,000.');
    }
    final seen = _b._seenKeys[idempotencyKey];
    if (seen is WalletSummary) return seen;
    await Future<void>.delayed(_b.latency * 4);
    _b._credit(
      amountFils,
      method == PaymentMethod.cash ? 'Cash top-up' : 'Card top-up',
      method.label,
      method == PaymentMethod.cash ? LedgerKind.cash : LedgerKind.card,
    );
    _b._seenKeys[idempotencyKey] = _b._summary;
    return _b._summary;
  }
}

class _StaticOrders implements OrderRepository {
  _StaticOrders(this._b);
  final StaticBackend _b;

  @override
  Stream<List<Order>> watch() => _b._withCurrent(_b._orderList, _b._orders.stream);

  @override
  Future<int> foodPrepMinutes() async => 15;

  @override
  Future<List<Order>> placeOrder({required List<OrderLine> lines, required String idempotencyKey}) async {
    if (lines.isEmpty) throw const ValidationFailure('Your order is empty.');
    final seen = _b._seenKeys[idempotencyKey];
    if (seen is List<Order>) return seen;
    for (final l in lines) {
      if (_b._soldOutIds.contains(l.itemId)) throw SoldOutFailure(l.name);
    }
    final total = lines.fold(0, (s, l) => s + l.totalFils);
    if (total > _b._summary.balanceFils) throw InsufficientBalanceFailure(total - _b._summary.balanceFils);
    await _b._wait();

    final activityIds = {for (final a in CatalogFixtures.activities) a.id: a};
    final food = lines.where((l) => !activityIds.containsKey(l.itemId)).toList();
    final rides = lines.where((l) => activityIds.containsKey(l.itemId)).toList();
    final now = DateTime.now();
    final made = <Order>[
      if (food.isNotEmpty)
        Order(
          id: 'O${now.microsecondsSinceEpoch}',
          number: 'A${_b._nextOrderNo++}',
          type: OrderType.food,
          lines: food,
          status: OrderStatus.paid,
          placedAt: now,
          points: LoyaltyRules.pointsFor(food.fold(0, (s, l) => s + l.totalFils)),
        ),
      for (final r in rides)
        Order(
          id: 'R${now.microsecondsSinceEpoch}${r.itemId}',
          number: 'R${_b._nextOrderNo++}',
          type: OrderType.activity,
          lines: [r],
          status: OrderStatus.paid,
          placedAt: now,
          points: LoyaltyRules.pointsFor(r.totalFils),
          station: activityIds[r.itemId]!.station,
          queuePosition: (activityIds[r.itemId]!.waitMinutes / 4).ceil(),
        ),
    ];
    _b._credit(
      -total,
      'Order ${made.map((o) => '#${o.number}').join(', ')}',
      '${lines.length} item${lines.length > 1 ? 's' : ''}',
      LedgerKind.order,
    );
    _b._emitOrders([...made, ..._b._orderList]);
    for (final o in made) {
      o.type == OrderType.food ? _b._progress(o.id) : _b._progressQueue(o.id);
    }
    _b._seenKeys[idempotencyKey] = made;
    return made;
  }
}

class _StaticNotifications implements NotificationRepository {
  _StaticNotifications(this._b);
  final StaticBackend _b;

  @override
  Stream<List<AppNotification>> watch() => _b._withCurrent(_b._noteList, _b._notes.stream);

  @override
  Future<void> markAllRead() async {
    _b._noteList = [for (final n in _b._noteList) n.markRead()];
    _b._notes.add(_b._noteList);
  }

  @override
  Future<NotificationSettings> settings() async => _b._settings;

  @override
  Future<NotificationSettings> saveSettings(NotificationSettings settings) async {
    await _b._wait();
    return _b._settings = settings;
  }

  @override
  Future<void> registerDevice({required String token, required String platform}) async {}

  @override
  Future<void> forgetDevice(String token) async {}
}
