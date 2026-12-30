import 'dart:async';

import '../domain/loyalty.dart';
import '../domain/money.dart';
import '../errors/app_failure.dart';
import '../fixtures/catalog_fixtures.dart';
import '../models/catalog.dart';
import '../models/notification.dart';
import '../models/order.dart';
import '../models/staff.dart';
import '../models/user.dart';
import '../models/wallet.dart';
import '../models/admin.dart';
import '../repositories/repositories.dart';

part 'static_admin.dart';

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

  /// My QR codes handed out, and whether staff used them.
  final Map<String, bool> _qrCodes = {};
  final _profiles = StreamController<UserProfile>.broadcast();
  UserProfile? _signedIn;
  int _nextOrderNo = 214;

  late final CatalogRepository catalog = _StaticCatalog(this);
  late final AuthRepository auth = _StaticAuth(this);
  late final WalletRepository wallet = _StaticWallet(this);
  late final OrderRepository orders = _StaticOrders(this);
  late final NotificationRepository notifications = _StaticNotifications(this);
  late final StaffRepository staff = _StaticStaff(this);
  late final KitchenRepository kitchen = _StaticKitchen(this);
  late final AdminRepository admin = _StaticAdmin(this);

  /// What the admin panel edits: dishes, ride prices, offers and settings.
  late List<AdminDish> _dishes = [for (final (i, m) in CatalogFixtures.menu.indexed) AdminDish(item: m, sortOrder: i)];
  late List<AdminActivity> _activities = [
    for (final (n, a) in CatalogFixtures.activities.indexed)
      AdminActivity(
        id: a.id,
        name: a.name,
        kind: a.kind,
        station: a.station,
        description: a.description,
        art: a.art,
        photo: a.photo,
        waitMinutes: a.waitMinutes,
        sortOrder: n,
        options: [
          for (final (i, o) in a.options.indexed) (id: a.id.hashCode + i, minutes: o.minutes, priceFils: o.priceFils),
        ],
      ),
  ];
  late List<AdminPromo> _promoList = [
    for (final (i, p) in CatalogFixtures.promos.indexed) AdminPromo(id: i + 1, promo: p, sortOrder: i),
  ];
  final Map<String, num> _settingValues = {
    'bonus_credit_expiry_days': 30,
    'cash_top_up_manager_above_fils': 200000,
    'food_prep_minutes': 15,
    'late_order_warning_minutes': 15,
    'points_per_aed': 1,
    'ride_skip_minutes': 10,
    'test_top_ups_enabled': 1,
    'wallet_max_balance_fils': 500000,
    'wallet_pin_above_fils': 20000,
  };
  final _catalogChanged = StreamController<void>.broadcast();

  num _setting(String key) => _settingValues[key] ?? 0;

  /// Demo and tests: what an admin changing the signed-in user's role looks like to the app.
  void changeRole(UserType type) {
    final p = _signedIn;
    if (p == null) return;
    _signedIn = p.copyWith(userType: type);
    _accounts[p.email] = _signedIn!;
    _profiles.add(_signedIn!);
  }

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
      // Only ever moves an order forward: never back from served or cancelled.
      _timers.add(
        Timer(delay, () => _update(orderId, (o) => o.status.index < status.index ? o.copyWith(status: status) : o)),
      );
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
      (_, OrderStatus.cancelled) => (
        o.type == OrderType.food ? NotificationKind.order : NotificationKind.ticket,
        '${o.type == OrderType.food ? 'Order' : 'Ticket'} ${o.number} cancelled',
        '${Money.format(o.totalFils)} is back in your wallet. Reason: ${o.cancelReason?.toLowerCase() ?? 'kitchen'}.',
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
    _profiles.close();
    _catalogChanged.close();
  }
}

class _StaticCatalog implements CatalogRepository {
  _StaticCatalog(this._b);
  final StaticBackend _b;

  @override
  Future<List<MenuItem>> menu() async => [
    for (final d in _b._dishes)
      if (d.active) d.item,
  ];
  @override
  Future<List<Activity>> activities() async => [
    for (final a in [..._b._activities]..sort((x, y) => x.sortOrder.compareTo(y.sortOrder)))
      if (a.active && a.options.isNotEmpty)
        Activity(
          id: a.id,
          name: a.name,
          kind: a.kind,
          station: a.station,
          options: [for (final o in a.options) ActivityOption(minutes: o.minutes, priceFils: o.priceFils)],
          description: a.description,
          art: a.art,
          photo: a.photo,
          unitLabel: a.unitLabel,
          unitName: a.unitName,
          waitMinutes: a.waitMinutes,
        ),
  ];
  @override
  Future<List<Promo>> promos() async => [
    for (final p in [..._b._promoList]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)))
      if (p.active) p.promo,
  ];

  @override
  Stream<void> changes() => _b._catalogChanged.stream;

  @override
  Stream<RightNow> watchRightNow() async* {
    RightNow now() {
      final waiting = <String, int>{for (final a in _b._activities) a.id: 0};
      for (final o in _b._orderList.where((o) => o.type == OrderType.activity && o.status == OrderStatus.paid)) {
        final id = o.lines.first.itemId;
        waiting[id] = (waiting[id] ?? 0) + o.lines.fold(0, (s, l) => s + l.quantity);
      }
      return RightNow(
        kitchenMinutes: (_b._settingValues['food_prep_minutes'] ?? 15).toInt(),
        kitchenOpen: _b._orderList
            .where((o) => o.type == OrderType.food && (o.status == OrderStatus.paid || o.status == OrderStatus.cooking))
            .length,
        waiting: waiting,
      );
    }

    yield now();
    await for (final _ in _b._orders.stream) {
      yield now();
    }
  }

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
    if (code != CatalogFixtures.demoCode) {
      throw const ValidationFailure('That code is not right. Check the email and try again.');
    }
    return _b._signedIn = _b._accounts[email.trim().toLowerCase()];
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
    return _b._signedIn = profile;
  }

  @override
  Future<void> signOut() async {
    await _b._wait();
    _b._signedIn = null;
  }

  @override
  Future<UserProfile?> restore() async => null;

  @override
  Stream<UserProfile> watchProfile() => _b._profiles.stream;
}

class _StaticWallet implements WalletRepository {
  _StaticWallet(this._b);
  final StaticBackend _b;

  @override
  Stream<WalletSummary> watch() => _b._withCurrent(_b._summary, _b._wallet.stream);

  @override
  List<TopUpPackage> packages() => CatalogFixtures.packages;

  @override
  Future<MyQrCode> myQrCode() async {
    await _b._wait();
    final code = 'AMO:${DateTime.now().microsecondsSinceEpoch.toRadixString(16).padLeft(32, '0').toUpperCase()}';
    _b._qrCodes[code] = false;
    return (code: code, expiresAt: DateTime.now().add(const Duration(minutes: 2)));
  }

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
  Future<int> foodPrepMinutes() async => _b._setting('food_prep_minutes').toInt();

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
  Future<void> registerDevice({required String token, required String platform, bool liveUpdates = false}) async {}

  @override
  Future<void> forgetDevice(String token) async {}
}

/// Demo staff side: a shift in memory, a few sample guests and orders from other guests.
class _StaticStaff implements StaffRepository {
  _StaticStaff(this._b);
  final StaticBackend _b;

  Shift? _shift;
  int _topUps = 0, _topUpCount = 0, _cash = 0, _cashCount = 0, _walletFils = 0, _walletCount = 0;
  final _keys = <String, Object>{};

  /// Orders from other guests, so the staff screens have something to show.
  late final List<Order> _others = [
    _sample('A211', 'Khalid A.', OrderStatus.ready, 'burger', 'Al Marmoom Lamb Burger', 7900, 2, note: 'Hot'),
    _sample('A212', 'Fatima K.', OrderStatus.cooking, 'machboos', 'Chicken Machboos', 6500, 1, note: 'Medium'),
    _ticket('R213', 'Omar S.', 'camel', 'Camel ride · 20 min', 10000, 2, 0),
    _ticket('R216', 'Lina M.', 'henna', 'Henna painting', 5000, 1, 0),
  ];

  static Order _sample(
    String no,
    String name,
    OrderStatus s,
    String id,
    String item,
    int price,
    int qty, {
    String? note,
  }) => Order(
    id: 'S$no',
    number: no,
    type: OrderType.food,
    lines: [OrderLine(itemId: id, name: item, unitPriceFils: price, quantity: qty, art: id, photo: id, note: note)],
    status: s,
    placedAt: DateTime.now().subtract(const Duration(minutes: 9)),
    points: LoyaltyRules.pointsFor(price * qty),
    guestName: name,
  );

  static Order _ticket(String no, String name, String id, String item, int price, int qty, int ahead) {
    final a = CatalogFixtures.activities.firstWhere((x) => x.id == id);
    return Order(
      id: 'S$no',
      number: no,
      type: OrderType.activity,
      lines: [
        OrderLine(
          itemId: id,
          name: item,
          unitPriceFils: price,
          quantity: qty,
          art: a.art,
          photo: a.photo,
          unitName: a.unitName,
        ),
      ],
      status: OrderStatus.paid,
      placedAt: DateTime.now().subtract(const Duration(minutes: 4)),
      points: LoyaltyRules.pointsFor(price * qty),
      station: a.station,
      queuePosition: ahead,
      guestName: name,
    );
  }

  List<Order> get _all => [..._b._orderList.map(_named), ..._others];

  Order _named(Order o) => o.guestName != null
      ? o
      : Order(
          id: o.id,
          number: o.number,
          type: o.type,
          lines: o.lines,
          status: o.status,
          placedAt: o.placedAt,
          points: o.points,
          station: o.station,
          queuePosition: o.queuePosition,
          guestName: _b._signedIn?.fullName,
          paidInCash: o.paidInCash,
          atCounter: o.atCounter,
          cancelReason: o.cancelReason,
          cancelNote: o.cancelNote,
        );

  List<GuestMatch> get _guests => [
    GuestMatch(
      id: 'demo-sara',
      fullName: _b._signedIn?.fullName ?? 'Sara Al Mansoori',
      mobile: '••• 4567',
      email: 'sara@example.com',
      balanceFils: _b._summary.balanceFils,
      points: _b._summary.points,
    ),
    const GuestMatch(
      id: 'demo-khalid',
      fullName: 'Khalid Al Ameri',
      mobile: '••• 6543',
      email: 'khalid@example.com',
      balanceFils: 12000,
      points: 420,
    ),
    const GuestMatch(id: 'demo-fatima', fullName: 'Fatima Khalifa', mobile: '••• 2233', balanceFils: 4500, points: 95),
  ];

  static const _demoEmails = {'demo-sara': 'sara@example.com', 'demo-khalid': 'khalid@example.com'};

  Shift _open() => _shift ?? (throw const NoShiftFailure());

  Shift _with({DateTime? endedAt, int? counted, ShiftStatus? status}) {
    final s = _open();
    return Shift(
      id: s.id,
      station: s.station,
      openingFils: s.openingFils,
      startedAt: s.startedAt,
      status: status ?? s.status,
      cashTopUpsFils: _topUps,
      cashTopUpCount: _topUpCount,
      cashOrdersFils: _cash,
      cashOrderCount: _cashCount,
      walletOrdersFils: _walletFils,
      orderCount: _cashCount + _walletCount,
      expectedFils: s.openingFils + _topUps + _cash,
      endedAt: endedAt,
      countedFils: counted,
      staffName: s.staffName,
    );
  }

  /// What staff see: the server keeps the expected cash for the admin (blind count).
  static Shift _blind(Shift s) => Shift(
    id: s.id,
    station: s.station,
    openingFils: s.openingFils,
    startedAt: s.startedAt,
    status: s.status,
    cashTopUpsFils: s.cashTopUpsFils,
    cashTopUpCount: s.cashTopUpCount,
    cashOrdersFils: s.cashOrdersFils,
    cashOrderCount: s.cashOrderCount,
    walletOrdersFils: s.walletOrdersFils,
    orderCount: s.orderCount,
    endedAt: s.endedAt,
    countedFils: s.countedFils,
    staffName: s.staffName,
    signedOffAt: s.signedOffAt,
    signedOffByName: s.signedOffByName,
    signOffNote: s.signOffNote,
  );

  @override
  Future<Shift?> currentShift() async => _shift == null ? null : _blind(_shift = _with());

  @override
  Future<Shift> startShift({required Station station, required int openingFils}) async {
    if (openingFils < 0) throw const ValidationFailure('Enter the opening cash.');
    await _b._wait();
    return _blind(
      _shift ??= Shift(
        id: 'SH${DateTime.now().millisecondsSinceEpoch}',
        station: station,
        openingFils: openingFils,
        startedAt: DateTime.now(),
        status: ShiftStatus.open,
        expectedFils: openingFils,
        staffName: _b._signedIn?.fullName,
      ),
    );
  }

  @override
  Future<Shift> endShift({required Map<int, int> counts}) async {
    await _b._wait();
    final counted = counts.entries.fold(0, (sum, e) => sum + e.key * e.value);
    final done = _with(endedAt: DateTime.now(), counted: counted, status: ShiftStatus.submitted);
    _pastShifts.add(done);
    _shift = null;
    _topUps = _topUpCount = _cash = _cashCount = _walletFils = _walletCount = 0;
    return _blind(done);
  }

  @override
  Future<List<GuestMatch>> findGuests(String query) async {
    _open();
    final q = query.trim().toLowerCase();
    if (q.length < 3) throw const ValidationFailure('Type at least 3 letters or digits.');
    final digits = q.replaceAll(RegExp(r'\D'), '');
    return [
      for (final g in _guests)
        if (g.fullName.toLowerCase().split(' ').any((w) => w.startsWith(q)) ||
            _demoEmails[g.id] == q ||
            (digits.length >= 7 && digits.endsWith(g.mobile!.substring(4))))
          GuestMatch(id: g.id, fullName: g.fullName, mobile: g.mobile, email: g.email),
    ];
  }

  @override
  Future<GuestMatch> scanGuest(String qrCode) async {
    _open();
    await _b._wait();
    if (!qrCode.startsWith('AMO:')) throw const ValidationFailure('This is not an Al Marmoom QR code.');
    if (_b._qrCodes[qrCode] == true) throw const QrExpiredFailure();
    // Demo: a code from the guest screen belongs to the signed-in guest; any other to a sample guest.
    return _b._qrCodes.containsKey(qrCode) ? _guests.first : _guests[1];
  }

  @override
  Future<int> cashTopUp({required String guestId, required int amountFils, required String idempotencyKey}) async {
    _open();
    if (_keys[idempotencyKey] case final int balance) return balance;
    if (amountFils < 100 || amountFils % 100 != 0) throw const ValidationFailure('Enter the cash in whole dirhams.');
    final limit = _b._setting('cash_top_up_manager_above_fils').toInt();
    if (amountFils > limit) throw CashLimitFailure(limit);
    await _b._wait();
    _topUps += amountFils;
    _topUpCount++;
    final guest = _guests.firstWhere((g) => g.id == guestId);
    _history.add(
      CashTopUpRecord(
        id: idempotencyKey,
        at: DateTime.now(),
        amountFils: amountFils,
        guestName: guest.fullName,
        guestEmail: guest.email,
        shiftId: _shift!.id,
      ),
    );
    if (guestId == 'demo-sara') _b._credit(amountFils, 'Cash top-up', 'At the counter', LedgerKind.cash);
    final balance = _guests.firstWhere((g) => g.id == guestId).balanceFils! + (guestId == 'demo-sara' ? 0 : amountFils);
    _keys[idempotencyKey] = balance;
    return balance;
  }

  @override
  Future<List<Order>> orderForGuest({
    required String qrCode,
    required List<OrderLine> lines,
    required String idempotencyKey,
  }) async {
    _open();
    if (_keys[idempotencyKey] case final List<Order> made) return made;
    if (_b._qrCodes[qrCode] == true) throw const QrExpiredFailure();
    final made = await _b.orders.placeOrder(lines: lines, idempotencyKey: idempotencyKey);
    if (_b._qrCodes.containsKey(qrCode)) _b._qrCodes[qrCode] = true;
    _walletFils += made.fold(0, (sum, o) => sum + o.totalFils);
    _walletCount += made.length;
    for (final o in made) {
      _taken.add((order: _named(o), guestEmail: 'sara@example.com', shiftId: _shift!.id));
    }
    _keys[idempotencyKey] = made;
    return made;
  }

  @override
  Future<List<Order>> cashOrder({
    required String guestName,
    required List<OrderLine> lines,
    required String idempotencyKey,
  }) async {
    _open();
    if (_keys[idempotencyKey] case final List<Order> made) return made;
    if (guestName.trim().isEmpty) throw const ValidationFailure("Enter the guest's name.");
    if (lines.isEmpty) throw const ValidationFailure('Your order is empty.');
    await _b._wait();
    final total = lines.fold(0, (s, l) => s + l.totalFils);
    final order = Order(
      id: 'C${DateTime.now().microsecondsSinceEpoch}',
      number: 'A${_b._nextOrderNo++}',
      type: OrderType.food,
      lines: lines,
      status: OrderStatus.paid,
      placedAt: DateTime.now(),
      points: 0,
      guestName: guestName.trim(),
      paidInCash: true,
      atCounter: true,
    );
    _cash += total;
    _cashCount++;
    _taken.add((order: order, guestEmail: null, shiftId: _shift!.id));
    _others.insert(0, order);
    _b._orders.add(_b._orderList);
    _keys[idempotencyKey] = [order];
    return [order];
  }

  final _history = <CashTopUpRecord>[];
  final _taken = <CounterOrderRecord>[];
  final _pastShifts = <Shift>[];

  @override
  Future<StaffHistory> history(DateTime day) async {
    bool same(DateTime d) => d.year == day.year && d.month == day.month && d.day == day.day;
    return StaffHistory(
      day: day,
      shifts: [
        for (final s in [..._pastShifts, if (_shift != null) _with()])
          if (same(s.startedAt)) _blind(s),
      ],
      topUps: [
        for (final t in _history.reversed)
          if (same(t.at)) t,
      ],
      orders: [
        for (final o in _taken.reversed)
          if (same(o.order.placedAt)) o,
      ],
    );
  }

  @override
  Stream<List<Order>> watchOrders() => _b._withCurrent(_all, _b._orders.stream.map((_) => _all));

  @override
  Future<void> cancel(String orderId, {required String reason, String? note}) async {
    await _b._wait();
    Order cancelled(Order o) {
      if (!cancelReasonsFor(o).contains(reason)) throw const ValidationFailure('Pick a reason.');
      if (o.status != OrderStatus.paid && o.status != OrderStatus.cooking) {
        throw const ValidationFailure('Only an order that is not ready yet can be cancelled.');
      }
      return Order(
        id: o.id,
        number: o.number,
        type: o.type,
        lines: o.lines,
        status: OrderStatus.cancelled,
        placedAt: o.placedAt,
        points: o.points,
        station: o.station,
        guestName: o.guestName,
        paidInCash: o.paidInCash,
        atCounter: o.atCounter,
        cancelReason: reason,
        cancelNote: note,
      );
    }

    final i = _others.indexWhere((o) => o.id == orderId);
    if (i >= 0) {
      _others[i] = cancelled(_others[i]);
      _b._orders.add(_b._orderList);
      return;
    }
    final mine = _b._orderList.where((o) => o.id == orderId).firstOrNull;
    if (mine == null) return;
    final done = cancelled(mine);
    _b._update(orderId, (_) => done);
    _b._credit(mine.totalFils, 'Order ${mine.number} cancelled', reason, LedgerKind.refund);
  }

  /// Demo: every food order today, from the guest and from others.
  List<Order> get todaysFood => [
    for (final o in _all)
      if (o.type == OrderType.food) o,
  ];

  @override
  Future<void> setStatus(String orderId, OrderStatus status) async {
    await _b._wait();
    final i = _others.indexWhere((o) => o.id == orderId);
    if (i >= 0) {
      _others[i] = _others[i].copyWith(status: status);
      _b._orders.add(_b._orderList);
    } else {
      _b._update(orderId, (o) => o.copyWith(status: status));
    }
  }
}

/// Demo kitchen: the same live orders the staff see, and the shared sold-out set.
class _StaticKitchen implements KitchenRepository {
  _StaticKitchen(this._b);
  final StaticBackend _b;

  @override
  Stream<List<Order>> watchOrders() => _b.staff.watchOrders();

  @override
  Future<void> setStatus(String orderId, OrderStatus status) => _b.staff.setStatus(orderId, status);

  @override
  Future<void> cancel(String orderId, {required String reason, String? note}) =>
      (_b.staff as _StaticStaff).cancel(orderId, reason: reason, note: note);

  @override
  Future<List<Order>> history(DateTime day) async {
    bool same(DateTime d) => d.year == day.year && d.month == day.month && d.day == day.day;
    return [
      for (final o in (_b.staff as _StaticStaff).todaysFood)
        if (same(o.placedAt)) o,
    ]..sort((a, b) => b.placedAt.compareTo(a.placedAt));
  }

  @override
  Future<void> setSoldOut(String itemId, {required bool soldOut}) async {
    await _b._wait();
    soldOut ? _b._soldOutIds.add(itemId) : _b._soldOutIds.remove(itemId);
    _b._soldOut.add(Set.of(_b._soldOutIds));
  }
}
