import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:oasis_core/oasis_core.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'app/demo_seed.dart';
import 'core/providers/session.dart';
import 'core/providers/theme_mode.dart';
import 'core/update/update_banner.dart';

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
  void run() => runApp(UncontrolledProviderScope(container: container, child: const OasisApp()));
  if (config.sentryDsn.isEmpty) return run();
  // Crashes and unexpected errors reach Sentry, so we hear about them from guests' phones. No names,
  // emails or screenshots are sent, and no performance tracing: errors only.
  await SentryFlutter.init((o) {
    o
      ..dsn = config.sentryDsn
      ..environment = config.environment.name
      ..release = buildId.isEmpty ? null : 'oasis_app@$buildId'
      ..sendDefaultPii = false
      ..tracesSampleRate = 0;
  }, appRunner: run);
}
