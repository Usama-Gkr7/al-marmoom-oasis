import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:oasis_core/oasis_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'app/demo_seed.dart';
import 'core/providers/session.dart';
import 'core/providers/theme_mode.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final config = AppConfig.fromEnvironment();
  if (!config.useStaticData) {
    await Supabase.initialize(url: config.supabaseUrl, publishableKey: config.supabasePublishableKey);
  }
  final container = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
  if (!config.useStaticData) await container.read(sessionProvider.notifier).restore();
  if (const bool.fromEnvironment('DEMO_SEED')) await seedDemo(container);
  runApp(UncontrolledProviderScope(container: container, child: const OasisApp()));
}
