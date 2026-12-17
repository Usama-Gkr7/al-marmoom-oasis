import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/demo_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final container = ProviderContainer();
  if (const bool.fromEnvironment('DEMO_SEED')) await seedDemo(container);
  runApp(UncontrolledProviderScope(container: container, child: const OasisApp()));
}
