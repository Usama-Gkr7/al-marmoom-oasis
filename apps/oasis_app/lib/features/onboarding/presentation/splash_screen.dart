import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/session.dart';

/// Animated splash: the desert scene comes to life, the logo appears, then the app routes on.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..forward();

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s != AnimationStatus.completed || !mounted) return;
      final session = ref.read(sessionProvider);
      context.go(
        session.signedIn
            ? '/explore'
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

  Animation<double> _seg(double a, double b, [Curve curve = OasisMotion.ease]) => CurvedAnimation(
    parent: _c,
    curve: Interval(a, b, curve: curve),
  );

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      backgroundColor: const Color(0xFFFBF3E6),
      body: Stack(
        children: [
          // Sun rises, dunes slide up, the caravan walks in and the falcon glides over.
          const Positioned.fill(child: DesertScene()),
          Align(
            alignment: const Alignment(0, -0.74),
            child: FadeTransition(
              opacity: _seg(0.3, 0.6),
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.15),
                  end: Offset.zero,
                ).animate(_seg(0.3, 0.7, OasisMotion.spring)),
                child: const OasisLockup(markSize: 92, tagline: 'Wallet · Rides · Dining'),
              ),
            ),
          ),
          Positioned(
            left: size.width / 2 - 50,
            bottom: MediaQuery.paddingOf(context).bottom + 48,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: SizedBox(
                width: 100,
                height: 4,
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (context, _) => LinearProgressIndicator(
                    value: _c.value,
                    backgroundColor: const Color(0x33FFFFFF),
                    color: OasisColors.ink,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
