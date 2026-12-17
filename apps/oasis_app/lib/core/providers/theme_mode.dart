import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The device's saved preferences, opened once in `main`. Null in tests and previews, where the
/// theme choice then lasts only for the session.
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

/// Light, dark or the phone's own setting (the default). The choice is saved on the device.
class ThemeModeController extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';

  @override
  ThemeMode build() {
    final saved = ref.watch(sharedPreferencesProvider)?.getString(_key);
    return ThemeMode.values.firstWhere((m) => m.name == saved, orElse: () => ThemeMode.system);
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

  /// Flips to the other theme from the one [showing] now (the sun/moon button).
  Future<void> toggle(Brightness showing) => set(showing == Brightness.dark ? ThemeMode.light : ThemeMode.dark);
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(ThemeModeController.new);
