import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_app/app/app.dart';
import 'package:oasis_app/app/demo_seed.dart';
import 'package:oasis_app/app/router.dart';
import 'package:oasis_app/core/providers/cart.dart';
import 'package:oasis_app/core/providers/providers.dart';
import 'package:oasis_app/core/providers/theme_mode.dart';
import 'package:oasis_app/features/orbit/presentation/orbit_explore_screen.dart';
import 'package:oasis_app/features/orbit/presentation/orbit_orders_screen.dart';
import 'package:oasis_app/features/orbit/presentation/orbit_parts.dart';
import 'package:oasis_app/features/orbit/presentation/orbit_profile_screen.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

Future<void> _settle(WidgetTester t, [int ms = 1500]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<ProviderContainer> _pump(WidgetTester t) async {
  t.view.physicalSize = const Size(390, 844) * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  final backend = StaticBackend(simulate: false, latency: Duration.zero);
  addTearDown(backend.dispose);
  final c = ProviderContainer(overrides: [staticBackendProvider.overrideWithValue(backend)]);
  addTearDown(c.dispose);
  await t.runAsync(() => seedDemo(c));
  await t.pumpWidget(UncontrolledProviderScope(container: c, child: const OasisApp()));
  await _settle(t, 3500);
  return c;
}

Finder _tab(String label) =>
    find.descendant(of: find.byType(OasisBottomNav), matching: find.bySemanticsLabel(RegExp('^$label')));

void main() {
  test('the Orbit design is on in this build', () => expect(orbitDesign, isTrue));

  test('a food order goes round the ring: received, cooking with time, full when ready', () {
    final placed = DateTime(2026, 12, 30, 12);
    Order o(OrderStatus s) =>
        Order(id: 'o', number: 'A1', type: OrderType.food, lines: const [], status: s, placedAt: placed, points: 0);
    expect(orbitOrderProgress(o(OrderStatus.paid), now: placed, prepMinutes: 15), lessThan(0.5));
    final early = orbitOrderProgress(o(OrderStatus.cooking), now: placed, prepMinutes: 15);
    final later = orbitOrderProgress(
      o(OrderStatus.cooking),
      now: placed.add(const Duration(minutes: 10)),
      prepMinutes: 15,
    );
    expect(early, 0.5);
    expect(later, greaterThan(early));
    expect(later, lessThan(1));
    expect(orbitOrderProgress(o(OrderStatus.ready), now: placed, prepMinutes: 15), 1);
  });

  testWidgets('Explore turns the wheel to the next dish and adds it to the order', (t) async {
    final c = await _pump(t);
    expect(find.byType(OrbitExploreScreen), findsOneWidget);
    final mains = (await t.runAsync(() => c.read(menuProvider.future)))!
        .where((m) => m.category == MenuCategory.mains)
        .toList();
    expect(find.textContaining('1 OF ${mains.length}'), findsOneWidget);

    await t.timedDrag(find.byType(OrbitTrack), const Offset(-120, 0), const Duration(milliseconds: 400));
    await _settle(t);
    expect(find.textContaining('2 OF ${mains.length}'), findsOneWidget);
    final shown = mains.firstWhere((m) => find.text(m.name).evaluate().isNotEmpty);

    final before = c.read(cartProvider).lines.length;
    final simple = shown.choices.isEmpty;
    await t.tap(find.text('Add to order'));
    await _settle(t);
    if (simple) {
      expect(c.read(cartProvider).lines.any((l) => l.itemId == shown.id), isTrue);
      expect(c.read(cartProvider).lines.length, greaterThanOrEqualTo(before));
    }

    // The list button still reaches the full Heritage grid.
    c.read(routerProvider).go('/explore/list');
    await _settle(t);
    expect(find.text('Search dishes and rides'), findsOneWidget);
  });

  testWidgets('Orders and Profile use the ring, and switch themes without breaking', (t) async {
    final c = await _pump(t);
    await t.tap(_tab('Orders'));
    await _settle(t);
    expect(find.byType(OrbitOrdersScreen), findsOneWidget);
    expect(find.byType(OrbitRing), findsWidgets);

    await t.tap(_tab('Profile'));
    await _settle(t);
    expect(find.byType(OrbitProfileScreen), findsOneWidget);
    expect(find.textContaining('points to your next reward'), findsOneWidget);
    expect(find.text('Top up'), findsOneWidget);
    expect(find.text('My QR'), findsOneWidget);

    c.read(themeModeProvider.notifier).cycle();
    await _settle(t);
    expect(find.byType(OrbitProfileScreen), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
