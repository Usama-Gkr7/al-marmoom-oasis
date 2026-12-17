import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/demo_seed.dart';
import 'core/providers/theme_mode.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
  if (const bool.fromEnvironment('DEMO_SEED')) await seedDemo(container);
  runApp(UncontrolledProviderScope(container: container, child: const OasisApp()));
}
