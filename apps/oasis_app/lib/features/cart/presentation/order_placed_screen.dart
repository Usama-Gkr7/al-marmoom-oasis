import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../../../core/push/push_service.dart';
import '../../../core/widgets/page.dart';
import 'review_order_screen.dart';

/// Success screen with the points burst and one ticket per order.
class OrderPlacedScreen extends ConsumerStatefulWidget {
  const OrderPlacedScreen({super.key, required this.args});
  final OrderPlacedArgs args;

  @override
  ConsumerState<OrderPlacedScreen> createState() => _OrderPlacedScreenState();
}

class _OrderPlacedScreenState extends ConsumerState<OrderPlacedScreen> with SingleTickerProviderStateMixin {
  late final _burst = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..forward();
  late bool _offerAlerts = ref.read(pushServiceProvider).canAsk;

  @override
  void initState() {
    super.initState();
    HapticFeedback.mediumImpact();
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orders = widget.args.orders;
    final earned = orders.fold(0, (s, o) => s + o.points);
    final total = orders.fold(0, (s, o) => s + o.totalFils);
    final wallet = ref.watch(walletSummaryProvider);
    final tier = LoyaltyRules.tierFor(wallet.points);
    final next = tier.next;

    return OasisPage(
      bottomPadding: 40,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(color: OasisColors.success, shape: BoxShape.circle),
              child: const BrandIcon(Icons.check_rounded, size: 18, color: OasisColors.onInk),
            ),
            const SizedBox(width: 8),
            Text('Order placed · ${Money.format(total)} paid', style: OasisText.title.copyWith(fontSize: 15)),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(OasisRadius.hero),
          child: SizedBox(
            height: 260,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const DesertScene(cast: DesertSceneCast.flight, rise: false),
                Celebration(
                  delay: const Duration(milliseconds: 250),
                  child: AnimatedBuilder(
                    animation: _burst,
                    builder: (context, _) => CustomPaint(
                      painter: _BurstPainter(_burst.value),
                      child: Center(
                        child: Transform.scale(
                          scale: Curves.elasticOut.transform((_burst.value * 1.4).clamp(0, 1)) * 0.3 + 0.7,
                          child: Container(
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: OasisColors.surface,
                              boxShadow: OasisShadows.hero,
                              border: Border.all(color: OasisColors.goldMid, width: 3),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('You earned', style: OasisText.caption.copyWith(fontSize: 12)),
                                CountUpText(
                                  value: (earned * _burst.value).round(),
                                  format: (v) => '+$v',
                                  style: OasisText.display.copyWith(color: OasisColors.goldTextOnTint),
                                ),
                                Text('loyalty points', style: OasisText.caption.copyWith(fontSize: 12)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Points balance', style: OasisText.caption),
                  const Spacer(),
                  CountUpText(
                    value: wallet.points,
                    format: (v) => '$v pts',
                    style: OasisText.number.copyWith(fontSize: 15),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              GoldProgressBar(value: LoyaltyRules.tierProgress(wallet.points)),
              const SizedBox(height: 8),
              Text(
                '${next == null ? 'Top tier reached' : '${next.minPoints - wallet.points} pts to ${next.label} tier'} · wallet balance ${Money.format(wallet.balanceFils)}',
                style: OasisText.caption.copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
        for (final o in orders) ...[const SizedBox(height: 12), _Ticket(order: o)],
        if (_offerAlerts) ...[
          const SizedBox(height: 12),
          _AlertOffer(onAccepted: () => setState(() => _offerAlerts = false)),
        ],
        const SizedBox(height: 22),
        OasisButton(label: 'Track my order', onPressed: () => context.go('/orders')),
        const SizedBox(height: 10),
        OasisButton(label: 'Back to home', style: OasisButtonStyle.ghost, onPressed: () => context.go('/home')),
      ],
    );
  }
}

class _Ticket extends StatelessWidget {
  const _Ticket({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final ride = order.type == OrderType.activity;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(ride ? 'Ride ticket' : 'Order', style: OasisText.caption),
              const Spacer(),
              PointsBadge(points: order.points),
            ],
          ),
          Text('#${order.number}', style: OasisText.display.copyWith(fontSize: 32)),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: List.generate(
                30,
                (i) => Expanded(child: Container(height: 1.5, color: i.isEven ? OasisColors.line : Colors.transparent)),
              ),
            ),
          ),
          for (final l in order.lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Expanded(child: Text('${l.quantity}× ${l.name}', style: OasisText.body.copyWith(fontSize: 14))),
                  Text(Money.format(l.totalFils), style: OasisText.number.copyWith(fontSize: 14)),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Text(
            ride
                ? 'Go to ${order.station}. You’re #${order.queuePosition} in line.'
                : 'Collect at the counter when it shows Ready.',
            style: OasisText.caption.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final p = Paint()..shader = OasisGradients.gold.createShader(Rect.fromCircle(center: c, radius: 120));
    final fly = Curves.easeOutCubic.transform(t);
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      final r = 70 + 50 * fly;
      p.color = OasisColors.goldMid.withValues(alpha: 1 - t * 0.7);
      canvas.drawCircle(c + Offset(math.cos(a) * r, math.sin(a) * r), 6 * (1 - t * 0.5), p);
    }
    canvas.drawCircle(
      c,
      75 + 30 * fly,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = OasisColors.goldMid.withValues(alpha: (1 - t) * 0.6),
    );
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t;
}

/// "Tell me when it's ready": asks for notification permission from the guest's own tap.
class _AlertOffer extends ConsumerStatefulWidget {
  const _AlertOffer({required this.onAccepted});
  final VoidCallback onAccepted;

  @override
  ConsumerState<_AlertOffer> createState() => _AlertOfferState();
}

class _AlertOfferState extends ConsumerState<_AlertOffer> {
  bool _busy = false;

  Future<void> _ask() async {
    setState(() => _busy = true);
    final on = await ref.read(pushServiceProvider).askOnce();
    if (!mounted) return;
    setState(() => _busy = false);
    widget.onAccepted();
    showOasisToast(
      context,
      title: on ? "We'll tell you when it's ready" : 'Notifications are off',
      message: on ? null : 'You can turn them on in your browser or phone settings.',
      icon: on ? Icons.notifications_active_outlined : Icons.notifications_off_outlined,
    );
  }

  @override
  Widget build(BuildContext context) => GoldTintCard(
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        BrandIcon(Icons.notifications_active_outlined, color: OasisColors.goldTextOnTint),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Get an alert when it's ready", style: OasisText.title.copyWith(fontSize: 14)),
              Text('No need to wait at the counter.', style: OasisText.caption.copyWith(fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 110,
          child: OasisButton(label: 'Turn on', loading: _busy, onPressed: _ask, expand: false),
        ),
      ],
    ),
  );
}
