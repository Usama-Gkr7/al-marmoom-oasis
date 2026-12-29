import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_app/app/app.dart';
import 'package:oasis_app/app/demo_seed.dart';
import 'package:oasis_app/app/router.dart';
import 'package:oasis_app/core/providers/providers.dart';
import 'package:oasis_app/core/providers/theme_mode.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _settle(WidgetTester t, [int ms = 1500]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  test('the theme choice is saved and read back on the next launch', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final first = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
    addTearDown(first.dispose);
    expect(first.read(themeModeProvider), ThemeMode.light, reason: "light is the default");

    await first.read(themeModeProvider.notifier).cycle();
    expect(first.read(themeModeProvider), ThemeMode.dark);
    await first.read(themeModeProvider.notifier).cycle();
    expect(first.read(themeModeProvider), ThemeMode.system, reason: 'Oasis time');

    final next = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
    addTearDown(next.dispose);
    expect(next.read(themeModeProvider), ThemeMode.system);
    await next.read(themeModeProvider.notifier).cycle();
    expect(next.read(themeModeProvider), ThemeMode.light);
  });

  test('the oasis sky follows the hour; only evening counts as night', () {
    expect(OasisSky.at(5), OasisSky.evening);
    expect(OasisSky.at(6), OasisSky.dawn);
    expect(OasisSky.at(12), OasisSky.day);
    expect(OasisSky.at(17), OasisSky.sunset);
    expect(OasisSky.at(19), OasisSky.evening);
    expect(OasisSky.at(23).isNight, isTrue);
    expect(OasisSky.at(10).isNight, isFalse);
  });

  testWidgets('the moon button on Profile switches the whole app to dark and back', (t) async {
    t.view.physicalSize = const Size(390, 844) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final backend = StaticBackend(simulate: false, latency: Duration.zero);
    addTearDown(backend.dispose);
    final container = ProviderContainer(overrides: [staticBackendProvider.overrideWithValue(backend)]);
    addTearDown(container.dispose);
    await t.runAsync(() => seedDemo(container));
    await t.pumpWidget(UncontrolledProviderScope(container: container, child: const OasisApp()));
    await _settle(t, 3500);
    expect(OasisColors.isDark, isFalse);

    container.read(routerProvider).go('/profile');
    await _settle(t);
    await t.tap(find.bySemanticsLabel('Switch to dark theme'));
    await _settle(t);
    expect(OasisColors.isDark, isTrue);
    expect(OasisColors.ink, isNot(OasisColors.black));
    // Still on Profile, now with the sun to switch back.
    expect(find.text('Rewards & levels'), findsOneWidget);

    // Then Oasis time, then back to day.
    await t.tap(find.bySemanticsLabel('Switch to oasis time'));
    await _settle(t);
    await t.tap(find.bySemanticsLabel('Switch to light theme'));
    await _settle(t);
    expect(OasisColors.isDark, isFalse);
  });
}
