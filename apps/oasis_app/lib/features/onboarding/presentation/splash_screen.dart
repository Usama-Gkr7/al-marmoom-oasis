import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/session.dart';
import '../../../core/widgets/oasis_photo.dart';

/// Royal splash: the oasis at dusk fades up behind black, the logo and واحة المرموم rise in,
/// the gold horizon line draws itself beneath them, then the app routes on.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2800))..forward();

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s != AnimationStatus.completed || !mounted) return;
      final session = ref.read(sessionProvider);
      context.go(
        session.signedIn
            ? '/home'
            : session.onboarded
            ? '/sign-in'
            : '/onboarding',
      );
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Animation<double> _seg(double a, double b) => CurvedAnimation(
    parent: _c,
    curve: Interval(a, b, curve: OasisMotion.ease),
  );

  @override
  Widget build(BuildContext context) {
    final line = _seg(0.45, 0.95);
    return Scaffold(
      backgroundColor: OasisColors.panel,
      body: Stack(
        fit: StackFit.expand,
        children: [
          FadeTransition(
            opacity: Tween(begin: 0.0, end: 0.55).animate(_seg(0, 0.45)),
            child: const OasisPhoto(OasisPhoto.dusk, alignment: Alignment(0, 0.35)),
          ),
          // Night falls from the top so the logo always sits on calm dark sky.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xF20B0A09), Color(0x990B0A09), Color(0x330B0A09)],
                stops: [0, 0.55, 1],
              ),
            ),
          ),
          Align(
            alignment: const Alignment(0, -0.2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FadeTransition(
                  opacity: _seg(0.15, 0.5),
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0, 0.08), end: Offset.zero).animate(_seg(0.15, 0.6)),
                    child: const OasisLockup(markSize: 84, onDark: true),
                  ),
                ),
                const SizedBox(height: 20),
                FadeTransition(
                  opacity: _seg(0.45, 0.6),
                  child: SizedBox(
                    width: 200,
                    child: AnimatedBuilder(
                      animation: line,
                      builder: (context, _) =>
                          HorizonLine(value: line.value, track: OasisColors.onInkLine, animate: false),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
