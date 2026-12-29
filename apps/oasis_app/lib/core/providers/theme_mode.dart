import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The device's saved preferences, opened once in `main`. Null in tests and previews, where the
/// theme choice then lasts only for the session.
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

/// Day (light, the default), night (dark) or Oasis time. [ThemeMode.system] stands for Oasis time
/// here: the day theme by day and the night theme after sunset (see [oasisNightProvider]). The
/// choice is saved on the device.
class ThemeModeController extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';

  @override
  ThemeMode build() {
    final saved = ref.watch(sharedPreferencesProvider)?.getString(_key);
    return ThemeMode.values.firstWhere((m) => m.name == saved, orElse: () => ThemeMode.light);
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    final prefs = ref.read(sharedPreferencesProvider);
    if (prefs == null) return;
    try {
      await prefs.setString(_key, mode.name);
    } on Exception catch (e, s) {
      // The switch already happened; only remembering it failed, so report and carry on.
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: s, library: 'theme_mode'));
    }
  }

  /// The theme button: day, then night, then Oasis time, then day again.
  Future<void> cycle() => set(switch (state) {
    ThemeMode.light => ThemeMode.dark,
    ThemeMode.dark => ThemeMode.system,
    ThemeMode.system => ThemeMode.light,
  });
}

/// Whether the oasis sky is dark now (after sunset, before dawn), checked every minute.
final oasisNightProvider = StreamProvider<bool>((ref) async* {
  bool night() => OasisSky.at(DateTime.now().hour).isNight;
  yield night();
  yield* Stream.periodic(const Duration(minutes: 1), (_) => night()).distinct();
});

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(ThemeModeController.new);
