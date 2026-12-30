part of 'static_backend.dart';

/// Photo files the admin panel accepts, and the largest size (the server bucket says the same).
const adminPhotoTypes = {'jpg': 'image/jpeg', 'jpeg': 'image/jpeg', 'png': 'image/png', 'webp': 'image/webp'};
const adminPhotoMaxBytes = 2 * 1024 * 1024;

/// The content type for a photo file name, or a [ValidationFailure] for a type or size the server refuses.
String checkAdminPhoto(String fileName, int bytes) {
  final type = adminPhotoTypes[fileName.split('.').last.toLowerCase()];
  if (type == null) throw const ValidationFailure('Use a JPEG, PNG or WebP photo.');
  if (bytes > adminPhotoMaxBytes) throw const ValidationFailure('This photo is over 2 MB. Pick a smaller one.');
  return type;
}

/// Demo admin panel over the same in-memory state the guest, staff and kitchen screens use.
/// The rules the database enforces on a ride, tour or henna session, checked before saving.
void checkActivity(AdminActivity a) {
  if (!RegExp(r'^[a-z0-9-]{1,40}$').hasMatch(a.id)) throw const ValidationFailure('This ride needs a short id.');
  final name = a.name.trim();
  if (name.isEmpty || name.length > 80) throw const ValidationFailure('Give it a name (up to 80 letters).');
  if (a.description.trim().length > 400) throw const ValidationFailure('Keep the description under 400 letters.');
  if (a.options.isEmpty) throw const ValidationFailure('Add at least one price.');
  if (a.options.any((o) => o.priceFils < 0)) throw const ValidationFailure('Enter a price of 0 or more.');
  if (a.options.any((o) => o.minutes != null && o.minutes! <= 0)) {
    throw const ValidationFailure('Minutes must be more than 0.');
  }
  if (a.options.map((o) => o.minutes).toSet().length != a.options.length) {
    throw const ValidationFailure('Each price needs a different length.');
  }
}

class _StaticAdmin implements AdminRepository {
  _StaticAdmin(this._b);
  final StaticBackend _b;

  _StaticStaff get _staff => _b.staff as _StaticStaff;
  final _keys = <String>{};
  final _refunds = <ReportMoneyLine>[];
  final _adminCash = <ReportMoneyLine>[];

  late final Map<String, AdminUser> _users = {
    'demo-khalid': const AdminUser(
      id: 'demo-khalid',
      email: 'khalid@example.com',
      fullName: 'Khalid Al Ameri',
      userType: UserType.guest,
      mobile: '+971 50 987 6543',
      paidFils: 12000,
      points: 420,
    ),
    'demo-fatima': const AdminUser(
      id: 'demo-fatima',
      email: 'fatima@example.com',
      fullName: 'Fatima Khalifa',
      userType: UserType.guest,
      mobile: '+971 55 111 2233',
      paidFils: 4500,
      points: 95,
    ),
    'demo-noura': const AdminUser(
      id: 'demo-noura',
      email: 'noura@example.com',
      fullName: 'Noura Saeed',
      userType: UserType.staff,
    ),
    'demo-chef': const AdminUser(
      id: 'demo-chef',
      email: 'chef@example.com',
      fullName: 'Ali Hassan',
      userType: UserType.kitchen,
    ),
  };

  AdminUser? get _me => switch (_b._signedIn) {
    final p? => AdminUser(
      id: p.id,
      email: p.email,
      fullName: p.fullName,
      userType: p.userType,
      mobile: p.mobile,
      paidFils: _b._summary.balanceFils,
      points: _b._summary.points,
    ),
    null => null,
  };

  List<AdminUser> get _all => [?_me, ..._users.values];

  @override
  Future<List<AdminUser>> findUsers(String query) async {
    await _b._wait();
    final q = query.trim().toLowerCase();
    return [
      for (final u in _all)
        if (q.isEmpty ||
            u.fullName.toLowerCase().contains(q) ||
            u.email.toLowerCase().contains(q) ||
            (u.mobile ?? '').replaceAll(' ', '').contains(q.replaceAll(' ', '')))
          u,
    ];
  }

  @override
  Future<AdminUserDetail> user(String id) async {
    await _b._wait();
    final u = _all.where((x) => x.id == id).firstOrNull ?? (throw const ValidationFailure('This user does not exist.'));
    final mine = u.id == _b._signedIn?.id;
    return AdminUserDetail(
      user: u,
      ledger: mine ? _b._summary.ledger : const [],
      orders: mine ? _b._orderList : const [],
    );
  }

  @override
  Future<void> setUserType(String userId, UserType type) async {
    if (userId == _b._signedIn?.id) {
      throw const ValidationFailure('You cannot change your own role. Ask another admin.');
    }
    await _b._wait();
    final u = _users[userId] ?? (throw const ValidationFailure('This user does not exist.'));
    _users[userId] = u.withType(type);
  }

  @override
  Future<int> cashTopUp({required String userId, required int amountFils, required String idempotencyKey}) async {
    if (amountFils < 100 || amountFils % 100 != 0) throw const ValidationFailure('Enter the cash in whole dirhams.');
    final u = _all.where((x) => x.id == userId).firstOrNull;
    if (u == null || u.userType != UserType.guest) throw const ValidationFailure('This guest does not exist.');
    if (!_keys.add(idempotencyKey)) return u.balanceFils;
    if (u.balanceFils + amountFils > _b._setting('wallet_max_balance_fils')) throw const WalletLimitFailure();
    await _b._wait();
    _adminCash.add(
      ReportMoneyLine(
        id: idempotencyKey,
        at: DateTime.now(),
        kind: 'cash_top_up',
        amountFils: amountFils,
        guest: u.displayName,
        guestEmail: u.email,
        by: _b._signedIn?.fullName,
        reference: 'Cash added by Al Marmoom',
      ),
    );
    if (userId == _b._signedIn?.id) {
      _b._credit(amountFils, 'Cash top-up', 'Added by Al Marmoom', LedgerKind.cash);
      return _b._summary.balanceFils;
    }
    final updated = AdminUser(
      id: u.id,
      email: u.email,
      fullName: u.fullName,
      userType: u.userType,
      mobile: u.mobile,
      paidFils: u.paidFils + amountFils,
      bonusFils: u.bonusFils,
      points: u.points,
    );
    _users[userId] = updated;
    return updated.balanceFils;
  }

  @override
  Future<int> adjustPoints({
    required String userId,
    required int points,
    required String reason,
    required String idempotencyKey,
  }) async {
    final why = reason.trim();
    if (points == 0 || points.abs() > 1000000 || why.length < 2 || why.length > 150) {
      throw const ValidationFailure('Enter the points and say why (up to 150 characters).');
    }
    final u =
        _all.where((x) => x.id == userId && x.userType == UserType.guest).firstOrNull ??
        (throw const ValidationFailure('This guest does not exist.'));
    if (u.points + points < 0) throw ValidationFailure('This guest has only ${u.points} points to remove.');
    if (!_keys.add(idempotencyKey)) return u.points;
    await _b._wait();
    final total = u.points + points;
    if (userId == _b._signedIn?.id) {
      final s = _b._summary;
      _b._emitWallet(WalletSummary(balanceFils: s.balanceFils, points: total, ledger: s.ledger));
    } else {
      _users[userId] = AdminUser(
        id: u.id,
        email: u.email,
        fullName: u.fullName,
        userType: u.userType,
        mobile: u.mobile,
        paidFils: u.paidFils,
        bonusFils: u.bonusFils,
        points: total,
      );
    }
    return total;
  }

  @override
  Future<void> refund({
    required String userId,
    required int amountFils,
    required String reason,
    required String idempotencyKey,
  }) async {
    if (amountFils <= 0 || reason.trim().isEmpty || reason.trim().length > 200) {
      throw const ValidationFailure('A refund needs an amount and a reason (up to 200 characters).');
    }
    final u =
        _all.where((x) => x.id == userId).firstOrNull ?? (throw const ValidationFailure('This user does not exist.'));
    if (amountFils > u.paidFils) throw InsufficientBalanceFailure(amountFils - u.paidFils);
    if (!_keys.add(idempotencyKey)) return;
    await _b._wait();
    _refunds.add(
      ReportMoneyLine(
        id: idempotencyKey,
        at: DateTime.now(),
        kind: 'refund',
        amountFils: amountFils,
        guest: u.displayName,
        guestEmail: u.email,
        by: _b._signedIn?.fullName,
        reference: reason.trim(),
      ),
    );
    if (userId == _b._signedIn?.id) {
      _b._credit(-amountFils, 'Refund', reason.trim(), LedgerKind.refund);
    } else {
      _users[userId] = AdminUser(
        id: u.id,
        email: u.email,
        fullName: u.fullName,
        userType: u.userType,
        mobile: u.mobile,
        paidFils: u.paidFils - amountFils,
        bonusFils: u.bonusFils,
        points: u.points,
      );
    }
  }

  @override
  Future<DayReport> dayReport(DateTime day) async {
    await _b._wait();
    bool same(DateTime d) => d.year == day.year && d.month == day.month && d.day == day.day;
    final orders = [
      for (final o in _staff._all)
        if (same(o.placedAt)) o,
    ]..sort((a, b) => b.placedAt.compareTo(a.placedAt));
    final kept = orders.where((o) => o.status != OrderStatus.cancelled);
    final cancelled = orders.where((o) => o.status == OrderStatus.cancelled);
    final topUps = [
      for (final t in _staff._history)
        if (same(t.at))
          ReportMoneyLine(
            id: t.id,
            at: t.at,
            kind: 'cash_top_up',
            amountFils: t.amountFils,
            guest: t.guestName,
            guestEmail: t.guestEmail,
            by: _b._signedIn?.fullName,
          ),
      for (final t in _adminCash)
        if (same(t.at)) t,
    ]..sort((a, b) => b.at.compareTo(a.at));
    final refunds = [
      for (final r in _refunds)
        if (same(r.at)) r,
    ];
    final sales = kept.fold(0, (s, o) => s + o.totalFils);
    final shifts = [
      for (final s in [..._staff._pastShifts, if (_staff._shift != null) _staff._with()])
        if (same(s.startedAt)) s,
    ];
    return DayReport(
      day: day,
      totals: DayTotals(
        cashTopUpsFils: topUps.fold(0, (s, t) => s + t.amountFils),
        walletSalesFils: kept.where((o) => !o.paidInCash).fold(0, (s, o) => s + o.totalFils),
        cashSalesFils: kept.where((o) => o.paidInCash).fold(0, (s, o) => s + o.totalFils),
        orderCount: kept.length,
        averageOrderFils: kept.isEmpty ? 0 : (sales / kept.length).round(),
        refundsFils: refunds.fold(0, (s, r) => s + r.amountFils),
        cancelledCount: cancelled.length,
        cancelledFils: cancelled.fold(0, (s, o) => s + o.totalFils),
        pointsIssued: kept.where((o) => !o.paidInCash).fold(0, (s, o) => s + o.points),
      ),
      topUps: topUps,
      refunds: refunds,
      orders: [for (final o in orders) (order: o, guestEmail: null, placedBy: o.atCounter ? 'Counter' : null)],
      shifts: shifts,
      waitingSignOff: _staff._pastShifts.where((s) => s.status == ShiftStatus.submitted).length,
      live: {
        for (final st in [OrderStatus.paid, OrderStatus.cooking, OrderStatus.ready])
          st: _staff._all.where((o) => o.status == st).length,
      },
    );
  }

  @override
  Future<RangeReport> rangeReport(DateTime from, DateTime to) async {
    final days = to.difference(from).inDays + 1;
    if (days < 1 || days > 400) throw const ValidationFailure('Pick a range of up to 400 days.');
    final day = await dayReport(DateTime.now());
    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day + 1);
    final kept = [
      for (final o in _staff._all)
        if (o.status != OrderStatus.cancelled && !o.placedAt.isBefore(start) && o.placedAt.isBefore(end)) o,
    ];
    final bucket = days == 1 ? ReportBucket.hour : (days <= 62 ? ReportBucket.day : ReportBucket.month);
    DateTime key(DateTime t) => switch (bucket) {
      ReportBucket.hour => DateTime(t.year, t.month, t.day, t.hour),
      ReportBucket.day => DateTime(t.year, t.month, t.day),
      ReportBucket.month => DateTime(t.year, t.month),
    };
    final points = <TrendPoint>[];
    for (var t = key(start); t.isBefore(end);) {
      final here = kept.where((o) => key(o.placedAt) == t);
      points.add(TrendPoint(at: t, salesFils: here.fold(0, (s, o) => s + o.totalFils), orders: here.length));
      t = switch (bucket) {
        ReportBucket.hour => DateTime(t.year, t.month, t.day, t.hour + 1),
        ReportBucket.day => DateTime(t.year, t.month, t.day + 1),
        ReportBucket.month => DateTime(t.year, t.month + 1),
      };
    }
    final items = <String, (int, int)>{};
    final areas = <String, (int, int)>{};
    for (final o in kept) {
      for (final l in o.lines) {
        final (sales, qty) = items[l.name] ?? (0, 0);
        items[l.name] = (sales + l.totalFils, qty + l.quantity);
      }
      final area = o.type == OrderType.food ? 'Food and drinks' : (o.station ?? 'Activities');
      final (sales, n) = areas[area] ?? (0, 0);
      areas[area] = (sales + o.totalFils, n + 1);
    }
    List<RankedSales> ranked(Map<String, (int, int)> m) =>
        [for (final e in m.entries) (label: e.key, salesFils: e.value.$1, count: e.value.$2)]
          ..sort((a, b) => b.salesFils.compareTo(a.salesFils));
    final sales = kept.fold(0, (s, o) => s + o.totalFils);
    return RangeReport(
      from: from,
      to: to,
      bucket: bucket,
      totals: DayTotals(
        cashTopUpsFils: day.totals.cashTopUpsFils,
        walletSalesFils: kept.where((o) => !o.paidInCash).fold(0, (s, o) => s + o.totalFils),
        cashSalesFils: kept.where((o) => o.paidInCash).fold(0, (s, o) => s + o.totalFils),
        orderCount: kept.length,
        averageOrderFils: kept.isEmpty ? 0 : (sales / kept.length).round(),
        pointsIssued: kept.where((o) => !o.paidInCash).fold(0, (s, o) => s + o.points),
      ),
      series: points,
      topItems: ranked(items).take(8).toList(),
      byArea: ranked(areas),
      topUpsByMethod: {'card': 0, 'test': 0, 'cash': day.totals.cashTopUpsFils},
      peakHours: [for (var h = 0; h < 24; h++) kept.where((o) => o.placedAt.hour == h).length],
      waitingSignOff: day.waitingSignOff,
      live: day.live,
    );
  }

  @override
  Future<Shift> signOffShift(String shiftId, {String? note}) async {
    if ((note ?? '').trim().length > 200) throw const ValidationFailure('Keep the note under 200 characters.');
    final i = _staff._pastShifts.indexWhere((s) => s.id == shiftId);
    if (i < 0) {
      throw ValidationFailure(
        _staff._shift?.id == shiftId ? 'This shift is still open. Staff end it first.' : 'This shift does not exist.',
      );
    }
    final s = _staff._pastShifts[i];
    if (s.status == ShiftStatus.approved) throw const ValidationFailure('This shift is already signed off.');
    await _b._wait();
    final done = Shift(
      id: s.id,
      station: s.station,
      openingFils: s.openingFils,
      startedAt: s.startedAt,
      status: ShiftStatus.approved,
      cashTopUpsFils: s.cashTopUpsFils,
      cashTopUpCount: s.cashTopUpCount,
      cashOrdersFils: s.cashOrdersFils,
      cashOrderCount: s.cashOrderCount,
      walletOrdersFils: s.walletOrdersFils,
      orderCount: s.orderCount,
      expectedFils: s.expectedFils,
      endedAt: s.endedAt,
      countedFils: s.countedFils,
      staffName: s.staffName,
      signedOffAt: DateTime.now(),
      signedOffByName: _b._signedIn?.fullName,
      signOffNote: (note ?? '').trim().isEmpty ? null : note!.trim(),
    );
    _staff._pastShifts[i] = done;
    return done;
  }

  @override
  Future<void> cancel(String orderId, {required String reason, String? note}) =>
      _staff.cancel(orderId, reason: reason, note: note);

  @override
  Future<List<AdminDish>> dishes() async => [..._b._dishes];

  @override
  Future<void> saveDish(AdminDish dish) async {
    final m = dish.item;
    if (m.name.trim().isEmpty || m.name.length > 80) throw const ValidationFailure('Give the dish a name.');
    if (m.priceFils < 0) throw const ValidationFailure('Enter a price of 0 or more.');
    if (!RegExp(r'^[a-z0-9-]{1,40}$').hasMatch(m.id)) throw const ValidationFailure('This dish needs a short id.');
    await _b._wait();
    final i = _b._dishes.indexWhere((d) => d.item.id == m.id);
    _b._dishes = i < 0 ? [..._b._dishes, dish] : [for (final d in _b._dishes) d.item.id == m.id ? dish : d];
    dish.soldOut ? _b._soldOutIds.add(m.id) : _b._soldOutIds.remove(m.id);
    _b._soldOut.add(Set.of(_b._soldOutIds));
    _b._catalogChanged.add(null);
  }

  @override
  Future<List<AdminActivity>> activities() async => [..._b._activities];

  @override
  Future<void> saveActivity(AdminActivity activity) async {
    checkActivity(activity);
    await _b._wait();
    var n = 1;
    final saved = AdminActivity(
      id: activity.id,
      name: activity.name.trim(),
      kind: activity.kind,
      station: activity.station.trim(),
      description: activity.description.trim(),
      art: activity.art,
      photo: activity.photo,
      waitMinutes: activity.waitMinutes,
      sortOrder: activity.sortOrder,
      active: activity.active,
      options: [
        for (final o in activity.options)
          (id: o.id ?? activity.id.hashCode + 100 + n++, minutes: o.minutes, priceFils: o.priceFils),
      ],
    );
    final i = _b._activities.indexWhere((a) => a.id == activity.id);
    _b._activities = i < 0
        ? [..._b._activities, saved]
        : [for (final a in _b._activities) a.id == activity.id ? saved : a];
    _b._catalogChanged.add(null);
  }

  @override
  Future<bool> deleteActivity(String id) async {
    await _b._wait();
    final sold = _b._orderList.any((o) => o.lines.any((l) => l.itemId == id));
    _b._activities = [
      for (final a in _b._activities)
        if (a.id != id) a else if (sold) a.copyWith(active: false),
    ];
    _b._catalogChanged.add(null);
    return !sold;
  }

  @override
  Future<String> uploadPhoto({required List<int> bytes, required String fileName}) async {
    checkAdminPhoto(fileName, bytes.length);
    await _b._wait();
    // shortcut: the demo keeps no files; the live app stores them in Supabase Storage.
    return 'https://example.invalid/menu-photos/$fileName';
  }

  @override
  Future<List<AdminPromo>> promos() async => [..._b._promoList]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  @override
  Future<void> savePromo(AdminPromo promo) async {
    if (promo.promo.title.trim().isEmpty || promo.promo.title.length > 80) {
      throw const ValidationFailure('Give the offer a title (up to 80 characters).');
    }
    await _b._wait();
    final id = promo.id ?? (_b._promoList.map((p) => p.id ?? 0).fold(0, (a, b) => a > b ? a : b) + 1);
    final saved = AdminPromo(id: id, promo: promo.promo, active: promo.active, sortOrder: promo.sortOrder);
    _b._promoList = promo.id == null
        ? [..._b._promoList, saved]
        : [for (final p in _b._promoList) p.id == id ? saved : p];
    _b._catalogChanged.add(null);
  }

  @override
  Future<void> deletePromo(int id) async {
    await _b._wait();
    _b._promoList = [
      for (final p in _b._promoList)
        if (p.id != id) p,
    ];
    _b._catalogChanged.add(null);
  }

  @override
  Future<List<AppSetting>> settings() async => [
    for (final e in _b._settingValues.entries) AppSetting(key: e.key, value: e.value),
  ];

  @override
  Future<void> saveSetting(String key, num value) async {
    if (value < 0) throw const ValidationFailure('Enter a number of 0 or more.');
    if (!_b._settingValues.containsKey(key)) throw const ValidationFailure('This setting does not exist.');
    await _b._wait();
    _b._settingValues[key] = value;
  }
}
