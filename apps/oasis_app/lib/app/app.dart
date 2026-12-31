import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../core/providers/art_style.dart';
import '../core/providers/theme_mode.dart';
import '../core/update/update_banner.dart';
import 'router.dart';

class OasisApp extends ConsumerWidget {
  const OasisApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Al Marmoom Oasis',
      debugShowCheckedModeBanner: false,
      theme: OasisTheme.light(),
      darkTheme: OasisTheme.dark(),
      themeMode: switch (ref.watch(themeModeProvider)) {
        ThemeMode.system => (ref.watch(oasisNightProvider).value ?? false) ? ThemeMode.dark : ThemeMode.light,
        final mode => mode,
      },
      // The screens rebuild in the new palette at once; _ThemeFade smooths the change instead.
      themeAnimationDuration: Duration.zero,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) {
        final brightness = Theme.of(context).brightness;
        // Role colours follow the theme showing now. The screens are rebuilt from scratch when it
        // changes (the router keeps the page stack), so every widget picks up the new palette.
        OasisColors.useBrightness(brightness);
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: brightness == Brightness.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
          child: UpdateBanner(
            child: _ThemeFade(
              brightness: brightness,
              child: KeyedSubtree(
                key: ValueKey(brightness),
                child: OasisArtScope(
                  style: ref.watch(artStyleProvider),
                  child: OasisBackdrop(child: child ?? const SizedBox.shrink()),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// When the theme changes, the old background fades away over the new screens.
class _ThemeFade extends StatefulWidget {
  const _ThemeFade({required this.brightness, required this.child});
  final Brightness brightness;
  final Widget child;

  @override
  State<_ThemeFade> createState() => _ThemeFadeState();
}

class _ThemeFadeState extends State<_ThemeFade> with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
    value: 1,
  );
  Color _from = Colors.transparent;

  @override
  void didUpdateWidget(_ThemeFade old) {
    super.didUpdateWidget(old);
    if (old.brightness != widget.brightness) {
      // The pages keep their state across the change (the router reuses them), so widgets that never
      // rebuild on their own, such as const ones and pinned headers, would keep the old palette.
      // Redraw everything once, after this frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        void redraw(Element e) {
          e.markNeedsBuild();
          e.renderObject?.markNeedsLayout();
          e.visitChildren(redraw);
        }

        (context as Element).visitChildren(redraw);
      });
    }
    if (old.brightness != widget.brightness && !MediaQuery.disableAnimationsOf(context)) {
      _from = old.brightness == Brightness.dark ? OasisColors.backgroundDark : OasisColors.backgroundLight;
      _fade.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        IgnorePointer(
          child: AnimatedBuilder(
            animation: _fade,
            builder: (_, _) => _fade.value >= 1
                ? const SizedBox.shrink()
                : ColoredBox(color: _from.withValues(alpha: 1 - Curves.easeOut.transform(_fade.value))),
          ),
        ),
      ],
    );
  }
}
