import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_app/app/app.dart';
import 'package:oasis_app/app/demo_seed.dart';
import 'package:oasis_app/core/providers/providers.dart';
import 'package:oasis_app/features/orbit/presentation/orbit_parts.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

Future<void> _settle(WidgetTester t, [int ms = 1500]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _pumpSignedIn(WidgetTester t, Size size) async {
  t.view.physicalSize = size * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  final backend = StaticBackend(simulate: false, latency: Duration.zero);
  addTearDown(backend.dispose);
  final container = ProviderContainer(
    overrides: [staticBackendProvider.overrideWithValue(backend), orbitDesignProvider.overrideWithValue(false)],
  );
  addTearDown(container.dispose);
  await t.runAsync(() => seedDemo(container));
  await t.pumpWidget(UncontrolledProviderScope(container: container, child: const OasisApp()));
  await _settle(t, 3500);
}

void main() {
  testWidgets('the app opens on Explore; Profile leads with the card, two actions and a short list', (t) async {
    await _pumpSignedIn(t, const Size(390, 844));
    // Three tabs, Explore first.
    expect(find.text('Search dishes and rides'), findsOneWidget);
    expect(find.descendant(of: find.byType(OasisBottomNav), matching: find.bySemanticsLabel('Home')), findsNothing);

    await t.tap(find.descendant(of: find.byType(OasisBottomNav), matching: find.bySemanticsLabel('Profile')));
    await _settle(t);
    expect(find.byType(OasisPass), findsOneWidget);
    expect(find.text('Top up'), findsOneWidget);
    expect(find.text('My QR'), findsOneWidget);
    expect(find.text('Rewards & levels'), findsOneWidget);

    // Account and alerts live in Settings, not on Profile.
    expect(find.text('Delete account'), findsNothing);
    await t.scrollUntilVisible(find.text('Settings'), 300, scrollable: find.byType(Scrollable).first);
    await t.tap(find.text('Settings'));
    await _settle(t);
    await t.scrollUntilVisible(find.text('Delete account'), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('Delete account'), findsOneWidget);
    await _settle(t);
  });

  testWidgets('phones get the bottom nav; a dish photo flies into its sheet, which swipes away', (t) async {
    await _pumpSignedIn(t, const Size(390, 844));
    expect(find.byType(OasisBottomNav), findsOneWidget);
    expect(find.byType(OasisSideNav), findsNothing);

    await t.tap(find.descendant(of: find.byType(OasisBottomNav), matching: find.bySemanticsLabel('Explore')));
    await _settle(t);
    final visit = find.byWidgetPredicate((w) => w is Hero && w.tag == 'grid/visit');
    await t.ensureVisible(visit);
    await _settle(t);
    // Tap the photo itself; the cart bar floats over the card's name on a phone.
    await t.tap(visit);
    await t.pump();
    await t.pump(const Duration(milliseconds: 120));
    // Mid-flight the photo travels in the overlay between the grid and the sheet.
    expect(find.byWidgetPredicate((w) => w is Hero && w.tag == 'grid/visit'), findsNWidgets(2));
    await _settle(t);
    final add = find.textContaining('Add to order ·');
    expect(add, findsOneWidget);

    // Mains suggest drinks and bites to complete the meal; drag the sheet down from there.
    expect(find.text('Complete the meal'), findsOneWidget);
    await t.drag(find.text('Complete the meal'), const Offset(0, 300));
    await _settle(t);
    expect(find.textContaining('Add to order ·'), findsNothing);
  });

  testWidgets('tablets get the side menu, open on Explore and show a centred item card', (t) async {
    await _pumpSignedIn(t, const Size(1180, 820));
    expect(find.byType(OasisSideNav), findsOneWidget);
    expect(find.byType(OasisBottomNav), findsNothing);
    expect(find.text('Search dishes and rides'), findsOneWidget);

    await t.ensureVisible(find.text('Pizza Margherita').first);
    await _settle(t);
    await t.tap(find.text('Pizza Margherita').first);
    await _settle(t);
    // On big screens the detail opens as a card in the middle, not a bottom sheet.
    final add = find.textContaining('Add to order ·');
    expect(add, findsOneWidget);
    final card = t.getRect(find.ancestor(of: add, matching: find.byType(GlassBox)).last);
    expect(card.width, lessThanOrEqualTo(OasisLayout.dialog));
    expect(card.center.dx, closeTo(590, 2));

    // Adding turns the button into a gold "Added" for a beat, then the card closes.
    await t.ensureVisible(add);
    await _settle(t);
    await t.tap(add);
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('Added to order'), findsOneWidget);
    await _settle(t);
    expect(find.textContaining('Add to order ·'), findsNothing);
  });
}
