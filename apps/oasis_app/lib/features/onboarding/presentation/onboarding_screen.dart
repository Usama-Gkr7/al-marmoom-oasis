import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/session.dart';

class _Slide {
  const _Slide(this.title, this.body, this.art);
  final String title;
  final String body;
  final Widget art;
}

/// Three-screen welcome tour.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pages = PageController();
  int _index = 0;

  static const _slides = [
    _Slide(
      'One wallet for the whole oasis',
      'Top up once by card or cash, then pay for food and rides anywhere on site.',
      _WalletArt(),
    ),
    _Slide(
      'Tap, pay, enjoy',
      'Pick dishes or rides and place your order. Your wallet pays, and it goes straight to the kitchen or the ride station.',
      _OrderArt(),
    ),
    _Slide(
      'Earn points every visit',
      'Every wallet payment adds loyalty points. Rewards and offers are on the way.',
      _PointsArt(),
    ),
  ];

  void _finish() {
    ref.read(sessionProvider.notifier).finishOnboarding();
    context.go('/sign-in');
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final last = _index == _slides.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: OasisLayout.narrow),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: OasisSpace.screen, vertical: 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      const OasisArabicName(text: 'المرموم'),
                      const Spacer(),
                      OasisLink(label: 'Skip', onPressed: _finish),
                    ],
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pages,
                      itemCount: _slides.length,
                      onPageChanged: (i) => setState(() => _index = i),
                      itemBuilder: (context, i) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: Center(child: _slides[i].art)),
                          Text(_slides[i].title, style: OasisText.h1),
                          const SizedBox(height: 10),
                          Text(_slides[i].body, style: OasisText.body.copyWith(color: OasisColors.muted)),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < _slides.length; i++)
                        AnimatedContainer(
                          duration: OasisMotion.chip,
                          curve: OasisMotion.spring,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: i == _index ? 26 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            gradient: i == _index ? OasisGradients.black : null,
                            color: i == _index ? null : OasisColors.ink.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  OasisButton(
                    label: last ? 'Get started' : 'Next',
                    onPressed: last
                        ? _finish
                        : () => _pages.nextPage(duration: OasisMotion.sheet, curve: OasisMotion.ease),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 280,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Spin(
            period: const Duration(seconds: 12),
            child: Container(
              width: 260,
              height: 260,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  colors: [Color(0x66FF8A6B), Color(0x55F6DC98), Color(0x33BEAAFF), Color(0x66FF8A6B)],
                ),
              ),
              foregroundDecoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [OasisColors.background.withValues(alpha: 0), OasisColors.background],
                  stops: const [0.2, 1],
                ),
              ),
            ),
          ),
          Spin(
            period: const Duration(seconds: 30),
            reverse: true,
            child: CustomPaint(size: const Size(230, 230), painter: _DashedRing()),
          ),
          Bob(child: child),
        ],
      ),
    );
  }
}

class _WalletArt extends StatelessWidget {
  const _WalletArt();

  @override
  Widget build(BuildContext context) {
    return _Orb(
      child: Transform.rotate(
        angle: -0.08,
        child: Container(
          width: 200,
          height: 126,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: OasisGradients.wallet,
            borderRadius: BorderRadius.circular(22),
            boxShadow: OasisShadows.hero,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const OasisLogoMark(size: 22, onDark: true),
                  const Spacer(),
                  Text(
                    'Oasis wallet',
                    style: OasisText.micro.copyWith(color: OasisColors.onInk.withValues(alpha: 0.7)),
                  ),
                ],
              ),
              const Spacer(),
              GoldText('AED 250', style: OasisText.display.copyWith(fontSize: 28)),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderArt extends StatelessWidget {
  const _OrderArt();

  @override
  Widget build(BuildContext context) {
    return _Orb(
      child: Container(
        width: 140,
        height: 210,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: OasisColors.surface,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: OasisColors.ink, width: 3),
          boxShadow: OasisShadows.hero,
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                'assets/images/burger.webp',
                height: 92,
                width: double.infinity,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: 8,
              width: 90,
              decoration: BoxDecoration(color: OasisColors.surfaceAlt, borderRadius: BorderRadius.circular(4)),
            ),
            const SizedBox(height: 6),
            Container(
              height: 8,
              width: 60,
              decoration: BoxDecoration(color: OasisColors.surfaceAlt, borderRadius: BorderRadius.circular(4)),
            ),
            const Spacer(),
            Container(
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(gradient: OasisGradients.black, borderRadius: BorderRadius.circular(10)),
              child: Text('Place order', style: OasisText.micro.copyWith(color: OasisColors.onInk)),
            ),
          ],
        ),
      ),
    );
  }
}

class _PointsArt extends StatelessWidget {
  const _PointsArt();

  @override
  Widget build(BuildContext context) {
    return _Orb(
      child: Container(
        width: 150,
        height: 150,
        decoration: BoxDecoration(shape: BoxShape.circle, gradient: OasisGradients.gold, boxShadow: OasisShadows.hero),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            BrandIcon(Icons.star_rounded, color: OasisColors.onAccent, size: 44),
            Text('+79 points', style: OasisText.h2.copyWith(color: OasisColors.onAccent)),
          ],
        ),
      ),
    );
  }
}

/// Dashed gold ring around the onboarding art.
class _DashedRing extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = OasisColors.accent.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    const dashes = 48;
    for (var i = 0; i < dashes; i++) {
      final a = i * 2 * 3.14159265 / dashes;
      canvas.drawArc(Offset.zero & size, a, 2 * 3.14159265 / dashes * 0.5, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedRing old) => false;
}
