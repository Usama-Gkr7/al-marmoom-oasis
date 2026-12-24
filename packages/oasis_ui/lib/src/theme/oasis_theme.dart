import 'package:material_ui/material_ui.dart';

import 'tokens.dart';
import 'typography.dart';

/// The app theme built only from brand tokens.
abstract final class OasisTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    // The role colours read below follow this brightness.
    OasisColors.useBrightness(brightness);
    final scheme = ColorScheme.fromSeed(
      seedColor: OasisColors.black,
      brightness: brightness,
      primary: OasisColors.black,
      onPrimary: OasisColors.onInk,
      secondary: OasisColors.accent,
      onSecondary: OasisColors.onAccent,
      surface: OasisColors.background,
      onSurface: OasisColors.ink,
      error: OasisColors.danger,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: Colors.transparent,
      fontFamily: OasisText.family,
      package: 'oasis_ui',
      textTheme: TextTheme(
        displaySmall: OasisText.display,
        headlineMedium: OasisText.h1,
        titleLarge: OasisText.h2,
        titleMedium: OasisText.title,
        bodyLarge: OasisText.body,
        bodyMedium: OasisText.body,
        labelLarge: OasisText.label,
        bodySmall: OasisText.caption,
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      dividerColor: OasisColors.line,
      iconTheme: IconThemeData(color: OasisColors.ink, size: 22),
      // Accent track (graphite by day, ivory at night) when on; warm grey when off.
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? OasisColors.onAccent : Colors.white,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? OasisColors.accent : OasisColors.switchOff,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Colors.transparent, elevation: 0),
      textSelectionTheme: TextSelectionThemeData(cursorColor: OasisColors.ink, selectionColor: OasisColors.goldTint),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: OasisPageTransitions(),
          TargetPlatform.iOS: OasisPageTransitions(),
          TargetPlatform.macOS: OasisPageTransitions(),
          TargetPlatform.windows: OasisPageTransitions(),
          TargetPlatform.linux: OasisPageTransitions(),
        },
      ),
    );
  }
}

/// Prototype screen change (`inR` / `inL`): the new screen fades in from 40 px to the side and
/// 98% scale over 0.5 s; going back plays it in reverse. On iOS a swipe from the left edge goes back.
class OasisPageTransitions extends PageTransitionsBuilder {
  const OasisPageTransitions();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 500);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final a = CurvedAnimation(parent: animation, curve: OasisMotion.ease, reverseCurve: OasisMotion.ease.flipped);
    final out = CurvedAnimation(parent: secondaryAnimation, curve: OasisMotion.ease);
    final page = route.isFirst || !route.popGestureEnabled || Theme.of(context).platform != TargetPlatform.iOS
        ? child
        : _EdgeSwipeBack(route: route, child: child);
    // Fades are composited (no full repaint per frame); the page itself is cached in a repaint boundary.
    return FadeTransition(
      opacity: a,
      child: FadeTransition(
        opacity: Tween(begin: 1.0, end: 0.4).animate(out),
        child: AnimatedBuilder(
          animation: Listenable.merge([a, out]),
          child: RepaintBoundary(child: page),
          builder: (context, child) {
            final inT = 1 - a.value;
            final outT = out.value;
            return Transform.translate(
              offset: Offset(40 * inT - 40 * outT, 0),
              child: Transform.scale(scale: 1 - 0.02 * inT - 0.02 * outT, child: child),
            );
          },
        ),
      ),
    );
  }
}

/// Swipe right from the left edge to go back, as iOS users expect.
class _EdgeSwipeBack extends StatefulWidget {
  const _EdgeSwipeBack({required this.route, required this.child});
  final PageRoute<dynamic> route;
  final Widget child;

  @override
  State<_EdgeSwipeBack> createState() => _EdgeSwipeBackState();
}

class _EdgeSwipeBackState extends State<_EdgeSwipeBack> {
  double _dx = 0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: 20,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragStart: (_) => _dx = 0,
            onHorizontalDragUpdate: (d) => _dx += d.delta.dx,
            onHorizontalDragEnd: (d) {
              if (_dx > 60 || (d.primaryVelocity ?? 0) > 500) Navigator.of(context).maybePop();
            },
          ),
        ),
      ],
    );
  }
}
