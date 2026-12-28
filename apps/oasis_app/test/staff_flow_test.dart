import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_app/app/app.dart';
import 'package:oasis_app/app/router.dart';
import 'package:oasis_app/core/providers/providers.dart';
import 'package:oasis_app/core/providers/session.dart';
import 'package:oasis_core/oasis_core.dart';

Future<void> _settle(WidgetTester t, [int ms = 1200]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('a guest made staff by an admin switches to the staff app live, and back', (t) async {
    t.view.physicalSize = const Size(390 * 3, 844 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final backend = StaticBackend(simulate: false, latency: Duration.zero);
    addTearDown(backend.dispose);
    final c = ProviderContainer(overrides: [staticBackendProvider.overrideWithValue(backend)]);
    addTearDown(c.dispose);

    await t.pumpWidget(UncontrolledProviderScope(container: c, child: const OasisApp()));
    final session = c.read(sessionProvider.notifier);
    await t.runAsync(() async {
      await session.sendCode('aisha@example.com');
      await session.verify(CatalogFixtures.demoCode);
      await session.createProfile(fullName: 'Aisha Khan');
    });
    await _settle(t, 3200);
    expect(find.text('Where are you working?'), findsNothing);

    // The admin panel changes the role; no sign-out needed.
    backend.changeRole(UserType.staff);
    await _settle(t);
    expect(find.text('Where are you working?'), findsOneWidget);

    await t.tap(find.text('Camel station'));
    await t.enterText(find.byType(TextField), '500');
    await t.tap(find.text('Start shift'));
    await _settle(t);
    expect(find.text('Counter orders this shift'), findsOneWidget);
    expect(find.text('Scan guest QR'), findsOneWidget);

    c.read(routerProvider).go('/staff/orders');
    await _settle(t);
    expect(find.text('#A211'), findsOneWidget);
    await t.tap(find.text('Hand over'));
    await _settle(t);
    expect(find.text('Order #A211 handed over'), findsOneWidget);

    // End the shift; Done goes back to Home, ready for the next shift.
    c.read(routerProvider).go('/staff/shift');
    await _settle(t);
    await t.scrollUntilVisible(
      find.text('Send to the admin to sign off'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await _settle(t, 400);
    await t.tap(find.text('Send to the admin to sign off'));
    await _settle(t);
    expect(find.text('Shift sent for sign-off'), findsOneWidget);
    await t.scrollUntilVisible(find.text('Done'), 300, scrollable: find.byType(Scrollable).last);
    await _settle(t, 400);
    await t.tap(find.text('Done'));
    await _settle(t);
    expect(find.text('Where are you working?'), findsOneWidget);

    backend.changeRole(UserType.guest);
    await _settle(t);
    expect(find.text('Scan guest QR'), findsNothing);
    expect(c.read(routerProvider).routerDelegate.currentConfiguration.uri.path, '/explore');
    expect(c.read(sessionProvider).profile?.userType, UserType.guest);
  });

  test('cash top-ups and walk-in orders need a shift and add up in the drawer', () async {
    final backend = StaticBackend(simulate: false, latency: Duration.zero);
    addTearDown(backend.dispose);
    final staff = backend.staff;
    expect(
      () => staff.cashTopUp(guestId: 'demo-khalid', amountFils: 10000, idempotencyKey: 'k1'),
      throwsA(isA<NoShiftFailure>()),
    );
    await staff.startShift(station: Station.cafe, openingFils: 50000);
    await staff.cashTopUp(guestId: 'demo-khalid', amountFils: 20000, idempotencyKey: 'k1');
    await staff.cashTopUp(guestId: 'demo-khalid', amountFils: 20000, idempotencyKey: 'k1');
    expect(
      () => staff.cashTopUp(guestId: 'demo-khalid', amountFils: 300000, idempotencyKey: 'k2'),
      throwsA(isA<CashLimitFailure>()),
    );
    final line = const OrderLine(itemId: 'karak', name: 'Karak', unitPriceFils: 1200, quantity: 2, art: '');
    await staff.cashOrder(guestName: 'Walk-in', lines: [line], idempotencyKey: 'k3');
    await staff.cashOrder(guestName: 'Walk-in', lines: [line], idempotencyKey: 'k3');
    final h = await staff.history(DateTime.now());
    expect(h.topUps.length, 1);
    expect(h.topUpsFils, 20000);
    expect(h.cashOrdersFils, 2400);
    expect(h.orders.single.order.guestName, 'Walk-in');
    final done = await staff.endShift(counts: {50000: 1, 20000: 1, 2000: 1});
    // Blind count: staff see what they counted, never the expected cash.
    expect(done.countedFils, 72000);
    expect(done.expectedFils, isNull);
    final report = await backend.admin.dayReport(DateTime.now());
    expect(report.shifts.first.expectedFils, 50000 + 20000 + 2400);
    expect(report.shifts.first.differenceFils, -400);

    // A second shift the same day at another station is kept apart from the first.
    await staff.startShift(station: Station.stables, openingFils: 0);
    await staff.cashTopUp(guestId: 'demo-khalid', amountFils: 5000, idempotencyKey: 'k4');
    final day = await staff.history(DateTime.now());
    expect(day.shifts.map((s) => s.station), [Station.cafe, Station.stables]);
    expect(day.topUpsFils, 25000);
    final second = day.forShift(day.shifts.last.id);
    expect(second.topUpsFils, 5000);
    expect(second.orders, isEmpty);
    expect(day.forShift(day.shifts.first.id).cashOrdersFils, 2400);
  });
}
