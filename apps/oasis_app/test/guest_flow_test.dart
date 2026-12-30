import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_app/app/app.dart';
import 'package:oasis_app/core/providers/providers.dart';
import 'package:oasis_app/features/orbit/presentation/orbit_parts.dart';
import 'package:oasis_core/oasis_core.dart';

Future<void> _settle(WidgetTester t, [int ms = 1200]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('new guest signs up, browses Explore, and cannot order with an empty wallet', (t) async {
    t.view.physicalSize = const Size(390 * 3, 844 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final backend = StaticBackend(simulate: false, latency: Duration.zero);
    addTearDown(backend.dispose);

    await t.pumpWidget(
      ProviderScope(
        overrides: [staticBackendProvider.overrideWithValue(backend), orbitDesignProvider.overrideWithValue(false)],
        child: const OasisApp(),
      ),
    );
    await _settle(t, 3200);
    expect(find.text('One wallet for the whole oasis'), findsOneWidget);

    await t.tap(find.text('Skip'));
    await _settle(t);
    expect(find.text('Sign in or sign up'), findsOneWidget);

    await t.enterText(find.byType(TextField), 'not-an-email');
    await t.tap(find.text('Send code'));
    await _settle(t);
    expect(find.text('Enter a valid email address.'), findsOneWidget);

    await t.enterText(find.byType(TextField), 'test@example.com');
    await t.tap(find.text('Send code'));
    await _settle(t);
    expect(find.text('Enter your code'), findsOneWidget);

    await t.tap(find.text('Use demo code'));
    await _settle(t);
    expect(find.text('Tell us about you'), findsOneWidget);

    await t.enterText(find.byType(TextField).first, 'Test Guest');
    await t.tap(find.text('Create my wallet'));
    await _settle(t);
    expect(find.text('Marhaba, Test'), findsOneWidget);

    await t.tap(find.text('Explore first'));
    await _settle(t);
    expect(find.text('Explore'), findsWidgets);
    expect(find.text('The Visit Meal'), findsOneWidget);

    // To the middle of the screen: the top edge sits under the frosted title bar once scrolled.
    await Scrollable.ensureVisible(t.element(find.bySemanticsLabel('Add The Visit Meal')), alignment: 0.5);
    await _settle(t);
    await t.tap(find.bySemanticsLabel('Add The Visit Meal'));
    await t.pump(const Duration(milliseconds: 50));
    await t.pump(const Duration(milliseconds: 200));
    // The dish's plate flies from the card into the cart bar.
    expect(find.byWidgetPredicate((w) => w.runtimeType.toString() == '_Flyer'), findsOneWidget);
    await _settle(t);
    expect(find.byWidgetPredicate((w) => w.runtimeType.toString() == '_Flyer'), findsNothing);
    expect(find.text('Review order'), findsOneWidget);

    await t.tap(find.text('Review order'));
    await _settle(t);
    expect(find.text('AED 100 more needed'), findsOneWidget);
    await t.scrollUntilVisible(find.text('Top up to place order'), 300, scrollable: find.byType(Scrollable).last);
    expect(find.text('Top up to place order'), findsOneWidget);
    expect((await backend.wallet.watch().first).balanceFils, 0);
  });
}
