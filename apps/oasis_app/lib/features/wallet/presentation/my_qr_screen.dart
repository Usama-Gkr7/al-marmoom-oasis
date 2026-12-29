import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screen_brightness/screen_brightness.dart';

import '../../../core/providers/providers.dart';
import '../../../core/providers/session.dart';
import '../../../core/widgets/member_tier_card.dart';
import '../../../core/widgets/page.dart';

/// My QR for staff at the counter: a code from the server that pays for one order and lasts two
/// minutes, so a charge proves the guest was there. A fresh code loads before the old one runs out.
///
/// It reads like a pass: the membership card glides in from Home, the screen turns up to full
/// brightness on a phone so scanners read the code, and the moment staff charge or top up the
/// wallet a receipt appears with a tick, a firm tap and the amount.
class MyQrScreen extends ConsumerStatefulWidget {
  const MyQrScreen({super.key});

  @override
  ConsumerState<MyQrScreen> createState() => _MyQrScreenState();
}

class _MyQrScreenState extends ConsumerState<MyQrScreen> {
  Timer? _timer;
  MyQrCode? _code;
  Object? _error;
  bool _loading = false;

  // Full brightness for scanners, phones only (browsers cannot set it); restored on the way out.
  static final _brightness =
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.android);

  @override
  void initState() {
    super.initState();
    unawaited(_load());
    if (_brightness) unawaited(ScreenBrightness.instance.setApplicationScreenBrightness(1).catchError((Object _) {}));
    ref.listenManual(walletProvider, (prev, next) {
      final was = prev?.value;
      final now = next.value;
      if (was == null || now == null || was.balanceFils == now.balanceFils) return;
      unawaited(_showReceipt(now.balanceFils - was.balanceFils, now.points - was.points));
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final code = _code;
      // Refresh 10 seconds early, so staff never scan a code that runs out mid-order.
      if (code != null && !_loading && _left(code) <= 10) unawaited(_load());
      if (mounted) setState(() {});
    });
  }

  int _left(MyQrCode c) => c.expiresAt.difference(DateTime.now()).inSeconds;

  Future<void> _load() async {
    _loading = true;
    try {
      final code = await ref.read(walletRepositoryProvider).myQrCode();
      if (!mounted) return;
      setState(() {
        _code = code;
        _error = null;
      });
    } on AppFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _code = null;
        _error = e;
      });
    } finally {
      _loading = false;
    }
  }

  Future<void> _showReceipt(int changeFils, int pointsEarned) {
    HapticFeedback.heavyImpact();
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close',
      barrierColor: const Color(0x99000000),
      transitionDuration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 380),
      pageBuilder: (context, _, _) => _Receipt(changeFils: changeFils, points: pointsEarned),
      transitionBuilder: (context, a, _, child) {
        final c = CurvedAnimation(parent: a, curve: OasisMotion.spring, reverseCurve: Curves.easeIn);
        return FadeTransition(
          opacity: a,
          child: ScaleTransition(scale: Tween(begin: 0.92, end: 1.0).animate(c), child: child),
        );
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (_brightness) unawaited(ScreenBrightness.instance.resetApplicationScreenBrightness().catchError((Object _) {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(sessionProvider).profile;
    final wallet = ref.watch(walletSummaryProvider);
    final code = _code;
    final error = _error;
    return OasisPage(
      title: 'My QR',
      showBack: true,
      bottomPadding: 40,
      children: [
        Hero(
          tag: MemberTierCard.heroTag,
          flightShuttleBuilder: memberCardFlight,
          child: MemberTierCard(
            name: profile?.fullName ?? 'Guest',
            points: wallet.points,
            balanceFils: wallet.balanceFils,
            tear: 1,
          ),
        ),
        const SizedBox(height: 22),
        Center(
          child: FlipIn(
            delay: const Duration(milliseconds: 260),
            child: _PulseRing(
              child: Container(
                width: 236,
                height: 236,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  // Always white with black modules: scanners read dark on light most reliably.
                  color: const Color(0xFFFFFFFF),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Semantics(
                  label: 'Your account QR code',
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (code == null)
                        SizedBox.expand(
                          child: error == null
                              ? const LoadingView()
                              : Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          error is ValidationFailure
                                              ? error.message
                                              : 'No connection. Check your internet.',
                                          textAlign: TextAlign.center,
                                          style: OasisText.caption.copyWith(color: const Color(0xFF555555)),
                                        ),
                                        const SizedBox(height: 6),
                                        // The panel is always white, so the link keeps dark ink in the dark theme too.
                                        Pressable(
                                          onTap: _load,
                                          semanticLabel: 'Try again',
                                          child: ConstrainedBox(
                                            constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
                                            child: Center(
                                              child: Text(
                                                'Try again',
                                                style: OasisText.label.copyWith(
                                                  color: const Color(0xFF111111),
                                                  decoration: TextDecoration.underline,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                        )
                      else
                        QrImageView(
                          data: code.code,
                          size: 206,
                          // High error correction: the logo in the middle hides some of the code.
                          errorCorrectionLevel: QrErrorCorrectLevel.H,
                          padding: EdgeInsets.zero,
                          eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Color(0xFF111111)),
                          dataModuleStyle: const QrDataModuleStyle(
                            dataModuleShape: QrDataModuleShape.square,
                            color: Color(0xFF111111),
                          ),
                        ),
                      if (code != null)
                        Container(
                          width: 54,
                          height: 54,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFF111111),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFFFFFFF), width: 4),
                          ),
                          child: const OasisLogoMark(size: 30),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PulseDot(color: OasisColors.accent, ring: const Color(0x66000000)),
              const SizedBox(width: 6),
              Text(
                code == null ? 'Getting your code' : 'New code in ${(_left(code) - 10).clamp(0, 120)}s',
                style: OasisText.micro.copyWith(color: OasisColors.accent),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Show this at the counter. Each code pays for one order.',
          textAlign: TextAlign.center,
          style: OasisText.caption.copyWith(fontSize: 14),
        ),
        const SizedBox(height: 18),
        const _Info(
          icon: Icons.payments_outlined,
          title: 'Cash top-up',
          body: 'Hand cash to staff. They type the amount, and you get a message straight away.',
        ),
        const SizedBox(height: 10),
        const _Info(
          icon: Icons.lock_outline_rounded,
          tint: Color(0x1FE9C98F),
          title: 'Manual order',
          body: 'Staff scan this code and add your items. You get a message for every charge.',
        ),
      ],
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.title, required this.body, this.tint = const Color(0x1F111111)});
  final IconData icon;
  final Color tint;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => GlassCard(
    radius: OasisRadius.row,
    padding: const EdgeInsets.all(13),
    child: Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(14)),
          child: BrandIcon(icon, color: OasisColors.ink),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: OasisText.title.copyWith(fontSize: 15)),
              Text(body, style: OasisText.caption.copyWith(fontSize: 12)),
            ],
          ),
        ),
      ],
    ),
  );
}

/// A soft ring that breathes around the code, so the screen reads as "ready to scan".
class _PulseRing extends StatefulWidget {
  const _PulseRing({required this.child});
  final Widget child;

  @override
  State<_PulseRing> createState() => _PulseRingState();
}

class _PulseRingState extends State<_PulseRing> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (context, child) {
      final t = Curves.easeOut.transform(_c.value);
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(38),
          border: Border.all(color: OasisColors.ink.withValues(alpha: 0.10), width: 1),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: Transform.scale(
                  scale: 1 + t * 0.12,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: OasisColors.ink.withValues(alpha: 0.28 * (1 - t)), width: 2),
                    ),
                  ),
                ),
              ),
            ),
            child!,
          ],
        ),
      );
    },
  );
}

/// The receipt after staff charge or top up the wallet: a tick that draws itself, the amount
/// and the points earned. Closes on tap, or by itself after a few seconds.
class _Receipt extends StatefulWidget {
  const _Receipt({required this.changeFils, required this.points});

  /// Negative for a charge, positive for a top-up or refund.
  final int changeFils;
  final int points;

  @override
  State<_Receipt> createState() => _ReceiptState();
}

class _ReceiptState extends State<_Receipt> with SingleTickerProviderStateMixin {
  late final AnimationController _tick = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  Timer? _close;

  @override
  void initState() {
    super.initState();
    _close = Timer(const Duration(seconds: 5), () {
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _tick.value = 1;
    } else if (_tick.value == 0) {
      _tick.forward();
    }
  }

  @override
  void dispose() {
    _close?.cancel();
    _tick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final paid = widget.changeFils < 0;
    final amount = widget.changeFils.abs();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: GlassBox(
          style: GlassStyle.sheet,
          radius: 28,
          padding: const EdgeInsets.fromLTRB(28, 30, 28, 22),
          child: DefaultTextStyle(
            style: OasisText.body,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 72,
                  height: 72,
                  child: AnimatedBuilder(
                    animation: _tick,
                    builder: (context, _) => CustomPaint(painter: _TickPainter(_tick.value, OasisColors.ink)),
                  ),
                ),
                const SizedBox(height: 16),
                Text(paid ? 'Paid' : 'Added to your wallet', style: OasisText.caption.copyWith(fontSize: 14)),
                const SizedBox(height: 4),
                CountUpText(
                  value: amount,
                  format: Money.format,
                  style: OasisText.display.copyWith(fontSize: 40, height: 1.15),
                ),
                if (widget.points > 0) ...[
                  const SizedBox(height: 6),
                  Text('+${Money.group(widget.points)} points', style: OasisText.label.copyWith(fontSize: 14)),
                ],
                const SizedBox(height: 20),
                OasisButton(label: 'Done', onPressed: () => Navigator.of(context).maybePop()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A circle that closes, then a check mark drawn in one stroke.
class _TickPainter extends CustomPainter {
  _TickPainter(this.t, this.color);
  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final r = size.width / 2 - 2;
    final c = size.center(Offset.zero);
    final ring = (t / 0.55).clamp(0.0, 1.0);
    canvas.drawArc(Rect.fromCircle(center: c, radius: r), -math.pi / 2, 2 * math.pi * ring, false, p);
    final check = ((t - 0.45) / 0.55).clamp(0.0, 1.0);
    if (check == 0) return;
    final path = Path()
      ..moveTo(size.width * 0.30, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.66)
      ..lineTo(size.width * 0.71, size.height * 0.38);
    for (final m in path.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * check), p);
    }
  }

  @override
  bool shouldRepaint(_TickPainter old) => old.t != t || old.color != color;
}
