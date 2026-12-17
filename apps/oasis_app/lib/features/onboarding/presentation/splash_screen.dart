import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/session.dart';

/// Animated splash: sun rises, dunes slide in, logo appears, then routes on.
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
          AnimatedBuilder(
            animation: _c,
            builder: (context, _) => Positioned(
              left: size.width / 2 - 90,
              top: size.height * (0.62 - 0.12 * _seg(0, 0.5).value),
              child: Container(
                width: 180,
                height: 180,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Color(0xFFFFD9A0), Color(0xFFF4A36B), Color(0x00F4A36B)],
                    stops: [0, 0.6, 1],
                  ),
                ),
              ),
            ),
          ),
          for (final (i, color, height) in [
            (0, const Color(0xFFF1D9AE), 0.42),
            (1, const Color(0xFFE9C48F), 0.33),
            (2, const Color(0xFFDCAE72), 0.24),
          ])
            AnimatedBuilder(
              animation: _c,
              builder: (context, _) => Positioned(
                left: 0,
                right: 0,
                bottom: -size.height * 0.2 * (1 - _seg(0.05 * i, 0.45 + 0.05 * i).value),
                height: size.height * height,
                child: CustomPaint(painter: _DunePainter(color, i)),
              ),
            ),
          Align(
            alignment: const Alignment(0, -0.28),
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

class _DunePainter extends CustomPainter {
  _DunePainter(this.color, this.seed);
  final Color color;
  final int seed;

  @override
  void paint(Canvas canvas, Size s) {
    final p = Path()
      ..moveTo(0, s.height * 0.25)
      ..quadraticBezierTo(s.width * (0.25 + seed * 0.05), -s.height * 0.05, s.width * 0.5, s.height * 0.2)
      ..quadraticBezierTo(s.width * 0.78, s.height * 0.4, s.width, s.height * 0.12)
      ..lineTo(s.width, s.height)
      ..lineTo(0, s.height)
      ..close();
    canvas.drawPath(p, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_DunePainter old) => false;
}
