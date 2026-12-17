import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

import 'router.dart';

class OasisApp extends ConsumerWidget {
  const OasisApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Al Marmoom Oasis',
      debugShowCheckedModeBanner: false,
      theme: OasisTheme.light(),
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => OasisBackdrop(child: child ?? const SizedBox.shrink()),
    );
  }
}
