import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_app/app/app.dart';
import 'package:oasis_app/app/router.dart';
import 'package:oasis_app/core/providers/providers.dart';
import 'package:oasis_app/core/providers/session.dart';
import 'package:oasis_app/core/providers/staff.dart';
import 'package:oasis_app/features/admin/presentation/admin_edit_screens.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

Future<void> _settle(WidgetTester t, [int ms = 1500]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

/// Signs in on the static backend, then makes the account an admin.
Future<(StaticBackend, ProviderContainer)> _admin(WidgetTester t, {Size size = const Size(1280, 900)}) async {
  t.view.physicalSize = size * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  final backend = StaticBackend(simulate: false, latency: Duration.zero);
  addTearDown(backend.dispose);
  final c = ProviderContainer(overrides: [staticBackendProvider.overrideWithValue(backend)]);
  addTearDown(c.dispose);
  await t.pumpWidget(UncontrolledProviderScope(container: c, child: const OasisApp()));
  await t.runAsync(() async {
    final session = c.read(sessionProvider.notifier);
    await session.sendCode('boss@example.com');
    await session.verify(CatalogFixtures.demoCode);
    await session.createProfile(fullName: 'Boss Admin');
  });
  await _settle(t, 3200);
  backend.changeRole(UserType.admin);
  await _settle(t);
  return (backend, c);
}

/// The error [f] fails with, or null when it succeeds.
Future<Object?> _error(Future<Object?> f) async {
  try {
    await f;
    return null;
  } on Object catch (e) {
    return e;
  }
}

String _path(ProviderContainer c) => c.read(routerProvider).routerDelegate.currentConfiguration.uri.path;

void main() {
  testWidgets('an admin lands on the panel, makes a guest staff and cannot change their own role', (t) async {
    final (backend, c) = await _admin(t);
    expect(_path(c), '/admin');
    expect(find.text('Overview'), findsWidgets);
    expect(find.text('Best sellers'), findsOneWidget);
    // A week compares with the week before and shows its dates.
    await t.tap(find.text('Last 7 days'));
    await _settle(t);
    expect(find.textContaining(' – '), findsWidgets);
    final week = await t.runAsync(
      () => backend.admin.rangeReport(
        DateUtils.addDaysToDate(DateUtils.dateOnly(DateTime.now()), -6),
        DateUtils.dateOnly(DateTime.now()),
      ),
    );
    expect(week!.series.length, 7);
    expect(week.bucket, ReportBucket.day);

    c.read(routerProvider).go('/admin/users');
    await _settle(t);
    expect(find.text('Khalid Al Ameri'), findsOneWidget);
    await t.tap(find.text('Khalid Al Ameri'));
    await _settle(t);
    await t.tap(find.text('Staff').last);
    await _settle(t);
    await t.tap(find.text('Change the role'));
    await _settle(t);
    expect((await t.runAsync(() => backend.admin.findUsers('khalid')))!.single.userType, UserType.staff);

    // Their own page shows the role but offers no other.
    c.read(routerProvider).push('/admin/users/${c.read(sessionProvider).profile!.id}');
    await _settle(t);
    expect(find.textContaining('cannot change your own role'), findsOneWidget);
    expect(find.text('Kitchen'), findsNothing);
    final refused = await t.runAsync(
      () => _error(backend.admin.setUserType(c.read(sessionProvider).profile!.id, UserType.guest)),
    );
    expect(refused, isA<ValidationFailure>());
  });

  testWidgets('an admin adds points to a guest with a reason, and cannot take more than they have', (t) async {
    final (backend, c) = await _admin(t);
    c.read(routerProvider).push('/admin/users/demo-khalid');
    await _settle(t);
    await t.tap(find.text('Add points'));
    await _settle(t);
    await t.enterText(find.byType(TextField).first, '80');
    await t.enterText(find.byType(TextField).last, 'Welcome gift');
    await t.tap(find.text('Add points').last);
    await _settle(t);
    expect((await t.runAsync(() => backend.admin.findUsers('khalid')))!.single.points, 500);

    // Set a total directly: 1,500 for Platinum.
    await t.tap(find.text('Set points'));
    await _settle(t);
    await t.enterText(find.byType(TextField).first, '1500');
    await t.enterText(find.byType(TextField).last, 'Testing the Platinum card');
    await t.tap(find.text('Set points').last);
    await _settle(t);
    expect((await t.runAsync(() => backend.admin.findUsers('khalid')))!.single.points, 1500);

    final tooMany = await t.runAsync(
      () => _error(
        backend.admin.adjustPoints(userId: 'demo-khalid', points: -1501, reason: 'Oops', idempotencyKey: 'k-1501'),
      ),
    );
    expect(tooMany, isA<ValidationFailure>());
    final noReason = await t.runAsync(
      () => _error(backend.admin.adjustPoints(userId: 'demo-khalid', points: 5, reason: ' ', idempotencyKey: 'k-5')),
    );
    expect(noReason, isA<ValidationFailure>());
  });

  testWidgets('a price change and a hidden dish reach the guest menu at once', (t) async {
    final (backend, c) = await _admin(t);
    c.read(routerProvider).go('/admin/menu');
    await _settle(t);
    await t.tap(find.text('Al Marmoom Lamb Burger'));
    await _settle(t);
    await t.enterText(find.widgetWithText(TextField, '79'), '81.50');
    await t.tap(find.text('Save'));
    await _settle(t);
    expect((await t.runAsync(() => backend.catalog.menu()))!.firstWhere((m) => m.id == 'burger').priceFils, 8150);

    final row = find.ancestor(of: find.text('Chicken Machboos'), matching: find.byType(Row)).at(1);
    await t.tap(find.descendant(of: row, matching: find.byType(Switch)).first);
    await _settle(t);
    final menu = await t.runAsync(() => c.read(menuProvider.future));
    expect(menu!.any((m) => m.id == 'machboos'), isFalse);
  });

  testWidgets('an admin adds a henna session with a fixed price and guests can book it', (t) async {
    final (backend, c) = await _admin(t);
    c.read(routerProvider).go('/admin/menu');
    await _settle(t);
    await t.tap(find.text('Rides & henna'));
    await _settle(t);
    await t.tap(find.text('Add a ride or henna'));
    await _settle(t);
    await t.tap(find.text('Henna'));
    await t.pump();
    Future<void> type(String label, String text) async {
      final field = find.descendant(
        of: find.widgetWithText(OasisTextField, label).last,
        matching: find.byType(TextField),
      );
      await t.ensureVisible(field);
      await t.enterText(field, text);
    }

    await type('Name', 'Bridal henna');
    await type('Where guests go', 'Henna corner');
    await type('Price', '150');
    await t.ensureVisible(find.text('Add it'));
    await t.tap(find.text('Add it'));
    await _settle(t);
    final acts = await t.runAsync(() => c.read(activitiesProvider.future));
    final bridal = acts!.firstWhere((a) => a.name == 'Bridal henna');
    expect(bridal.fromPriceFils, 15000);
    expect(bridal.unitName, 'hand');
    expect(_path(c), '/admin/menu');
    expect((await t.runAsync(() => backend.admin.activities()))!.last.name, 'Bridal henna');
  });

  testWidgets('the Bookable switch stops a ride at once, with no Save to press', (t) async {
    final (_, c) = await _admin(t);
    c.read(routerProvider).go('/admin/menu');
    await _settle(t);
    await t.tap(find.text('Rides & henna'));
    await _settle(t);
    final card = find.ancestor(of: find.text('Camel ride'), matching: find.byType(GlassCard));
    final toggle = find.descendant(of: card, matching: find.byType(Switch));
    await t.ensureVisible(toggle);
    await t.pump();
    await t.tap(toggle);
    await _settle(t);
    final acts = await t.runAsync(() => c.read(activitiesProvider.future));
    expect(acts!.any((a) => a.id == 'camel'), isFalse);
    expect(find.textContaining('Stopped: guests cannot book it'), findsOneWidget);
  });

  test('a photo of the wrong type or over 2 MB is refused with a clear message', () async {
    final backend = StaticBackend(simulate: false, latency: Duration.zero);
    addTearDown(backend.dispose);
    expect(
      () => backend.admin.uploadPhoto(bytes: const [1, 2, 3], fileName: 'menu.gif'),
      throwsA(isA<ValidationFailure>().having((e) => e.message, 'message', contains('JPEG, PNG or WebP'))),
    );
    expect(
      () => backend.admin.uploadPhoto(bytes: List.filled(2 * 1024 * 1024 + 1, 0), fileName: 'big.jpg'),
      throwsA(isA<ValidationFailure>().having((e) => e.message, 'message', contains('over 2 MB'))),
    );
    expect(await backend.admin.uploadPhoto(bytes: const [1], fileName: 'ok.webp'), startsWith('https://'));
  });

  test('new dish ids are short, unique and what the server accepts', () {
    expect(dishIdFor('Lamb Ouzi', {}), 'lamb-ouzi');
    expect(dishIdFor('Lamb Ouzi', {'lamb-ouzi'}), 'lamb-ouzi-2');
    expect(dishIdFor('!!!', {}), 'dish');
    expect(RegExp(r'^[a-z0-9-]{1,40}$').hasMatch(dishIdFor('A' * 80, {})), isTrue);
  });

  testWidgets('an admin signs off a counted shift once and it turns read-only', (t) async {
    final (backend, c) = await _admin(t);
    // A shift worked and counted by staff (the demo keeps one staff drawer).
    await t.runAsync(() async {
      await backend.staff.startShift(station: Station.cafe, openingFils: 10000);
      await backend.staff.endShift(counts: {10000: 1});
    });
    c.read(routerProvider).go('/admin/money');
    await _settle(t);
    await t.tap(find.bySemanticsLabel('Refresh'));
    await _settle(t);
    expect(find.text('Waiting for sign-off'), findsOneWidget);
    await t.ensureVisible(find.text('Sign off the shift'));
    await _settle(t, 500);
    await t.tap(find.text('Sign off the shift'));
    await _settle(t);
    expect(find.text('Signed off'), findsOneWidget);
    expect(find.text('Sign off the shift'), findsNothing);
    final shift = (await t.runAsync(() => backend.admin.dayReport(DateTime.now())))!.shifts.single;
    final again = await t.runAsync(() => _error(backend.admin.signOffShift(shift.id)));
    expect(again, isA<ValidationFailure>());
  });

  testWidgets('raising the cash limit to AED 3,000 lets staff add AED 2,500', (t) async {
    final (backend, c) = await _admin(t);
    c.read(routerProvider).go('/admin/settings');
    await _settle(t);
    await t.tap(find.text('Largest cash top-up by staff'));
    await _settle(t);
    await t.enterText(find.byType(TextField).first, '3000');
    await t.tap(find.text('Save'));
    await _settle(t);
    expect(find.text('AED 3,000'), findsOneWidget);
    await t.runAsync(() async {
      await backend.staff.startShift(station: Station.cafe, openingFils: 0);
      expect(
        await backend.staff.cashTopUp(guestId: 'demo-khalid', amountFils: 250000, idempotencyKey: 'k-2500'),
        greaterThan(0),
      );
    });
  });

  testWidgets('turning an offer off takes it out of the guest carousel', (t) async {
    final (backend, c) = await _admin(t);
    final first = CatalogFixtures.promos.first;
    c.read(routerProvider).go('/admin/menu');
    await _settle(t);
    await t.tap(find.text('Offers'));
    await _settle(t);
    final row = find.ancestor(of: find.text(first.title), matching: find.byType(Row)).first;
    await t.tap(find.descendant(of: row, matching: find.byType(Switch)));
    await _settle(t);
    final promos = await t.runAsync(() => c.read(promosProvider.future));
    expect(promos!.any((p) => p.title == first.title), isFalse);
  });

  testWidgets('staff count the drawer blind: no expected cash on the end-of-shift screen', (t) async {
    final (backend, c) = await _admin(t);
    backend.changeRole(UserType.staff);
    await _settle(t);
    await t.runAsync(() => backend.staff.startShift(station: Station.cafe, openingFils: 10000));
    c.invalidate(currentShiftProvider);
    c.read(routerProvider).go('/staff/shift');
    await _settle(t);
    expect(find.text('Expected in drawer'), findsNothing);
    expect(find.text('Counted'), findsOneWidget);
  });

  for (final width in [320.0, 760.0]) {
    testWidgets('overview and money fit a ${width.round()} px wide screen', (t) async {
      // Signed in at a normal size; the guest Home before the role change is not under test here.
      final (_, c) = await _admin(t, size: const Size(400, 900));
      t.view.physicalSize = Size(width, 900) * 2;
      await _settle(t, 2500);
      expect(find.text('Best sellers'), findsOneWidget);
      c.read(routerProvider).go('/admin/money');
      await _settle(t, 2500);
      expect(find.text('Wallet sales'), findsOneWidget);
      // An overflow would have failed the test with a layout error.
    });
  }
}
