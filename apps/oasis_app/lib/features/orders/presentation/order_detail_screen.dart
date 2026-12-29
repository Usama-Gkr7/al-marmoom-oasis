import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/format/dates.dart';
import '../../../core/providers/providers.dart';
import '../../../core/widgets/catalog_image.dart';
import '../../../core/widgets/page.dart';

/// One order in full: a food order's progress, estimate, items and payment, or a ride ticket
/// to show the handler. Follows the order live.
class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(ordersProvider);
    final order = async.value?.where((o) => o.id == orderId).firstOrNull;
    if (order == null) {
      return OasisPage(
        title: 'Order',
        showBack: true,
        children: [
          if (async.isLoading)
            const SkeletonRows(count: 3)
          else if (async.hasError)
            ErrorView(message: friendlyMessage(async.error!), onRetry: () => ref.invalidate(ordersProvider))
          else
            EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Order not found',
              message: 'It may belong to another account.',
              actionLabel: 'See my orders',
              onAction: () => context.go('/orders'),
            ),
        ],
      );
    }
    return order.type == OrderType.food ? _FoodOrderDetail(order: order) : _RideTicket(order: order);
  }
}

class _FoodOrderDetail extends ConsumerWidget {
  const _FoodOrderDetail({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subtotal = order.totalFils;
    return OasisPage(
      title: 'Order #${order.number}',
      showBack: true,
      bottomPadding: 40,
      children: [
        _StatusCard(order: order),
        const SizedBox(height: 12),
        GlassCard(
          child: Column(
            children: [
              _Row('Order number', '#${order.number}'),
              _Row('Placed', dayAndTime(order.placedAt)),
              const _Row('Collect at', 'Café counter'),
              const _Row('Paid from', 'Wallet'),
            ],
          ),
        ),
        const SectionHeader(title: 'Items'),
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            children: [
              for (final (i, l) in order.lines.indexed) ...[
                if (i > 0) Divider(height: 1, color: OasisColors.line),
                _ItemRow(line: l),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        GlassCard(
          child: Column(
            children: [
              _Row('Subtotal', Money.format(subtotal)),
              _Row('Includes VAT (5%)', Money.format(Money.vatIncluded(subtotal))),
              Divider(height: 20, color: OasisColors.line),
              _Row('Total', Money.format(subtotal), strong: true),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(child: Text('Points earned', style: OasisText.caption)),
                  PointsBadge(points: order.points),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Where the order is now: the estimate while it is prepared, then "ready" or "served", with
/// the gold horizon line across the four steps. Ticks every 30 seconds while counting down.
class _StatusCard extends ConsumerStatefulWidget {
  const _StatusCard({required this.order});
  final Order order;

  @override
  ConsumerState<_StatusCard> createState() => _StatusCardState();
}

class _StatusCardState extends ConsumerState<_StatusCard> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted && widget.order.status.isActive) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final prep = ref.watch(foodPrepMinutesProvider).value ?? 15;
    final left = OrderTiming.minutesLeft(order, now: DateTime.now(), prepMinutes: prep);
    final (String caption, String headline, String note) = switch (order.status) {
      OrderStatus.ready => ('Your order is', 'Ready', 'Collect it at the café counter and show #${order.number}'),
      OrderStatus.served => ('Your order was', 'Served', 'Enjoy your meal'),
      OrderStatus.cancelled => (
        'This order was',
        'Cancelled',
        '${Money.format(order.totalFils)} is back in your wallet · ${order.cancelReason ?? ''}',
      ),
      _ when OrderTiming.isLate(order, now: DateTime.now(), prepMinutes: prep) => (
        'Your order is',
        order.status.label,
        'Taking a little longer than usual · we will tell you when it is ready',
      ),
      _ => (
        'Estimated ready in',
        '$left min',
        'About ${clockTime(DateTime.now().add(Duration(minutes: left ?? 0)))} · an estimate from usual kitchen times',
      ),
    };
    return GlassCard(
      borderColor: order.status == OrderStatus.ready ? OasisColors.accent : null,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      child: Column(
        children: [
          Text(caption, style: OasisText.caption),
          const SizedBox(height: 2),
          Semantics(
            liveRegion: true,
            child: Text(headline, style: OasisText.display.copyWith(fontSize: 46, letterSpacing: -1.5)),
          ),
          const SizedBox(height: 4),
          Text(note, textAlign: TextAlign.center, style: OasisText.caption.copyWith(fontSize: 12)),
          const SizedBox(height: 16),
          HorizonLine(value: OrderTiming.progress(order.status), track: OasisColors.line),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final s in OrderStatus.steps)
                Text(
                  s.label,
                  style: OasisText.micro.copyWith(
                    color: s == order.status
                        ? OasisColors.goldTextOnTint
                        : s.index < order.status.index
                        ? OasisColors.ink
                        : OasisColors.muted,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.line});
  final OrderLine line;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(OasisRadius.small),
            child: SizedBox(
              width: 44,
              height: 44,
              child: CatalogImage(art: line.art, photo: line.photo),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${line.quantity}× ${line.name}', style: OasisText.title.copyWith(fontSize: 14)),
                if (line.note != null) Text(line.note!, style: OasisText.caption.copyWith(fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(Money.format(line.totalFils), style: OasisText.number.copyWith(fontSize: 14)),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.strong = false});
  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(child: Text(label, style: strong ? OasisText.title : OasisText.caption.copyWith(fontSize: 14))),
        Text(value, style: OasisText.number.copyWith(fontSize: strong ? 18 : 14)),
      ],
    ),
  );
}

/// A ride, tour or henna ticket, styled like a boarding pass, with a code for the handler.
class _RideTicket extends StatelessWidget {
  const _RideTicket({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final line = order.lines.first;
    final unit = line.unitName ?? 'rider';
    final done = !order.status.isActive;
    final queue = order.status == OrderStatus.cancelled
        ? 'Cancelled'
        : done
        ? 'Done'
        : order.queuePosition == 0
        ? 'Your turn'
        : '${order.queuePosition} ahead';
    const paper = Color(0xFFF8F4EC);
    return OasisPage(
      title: 'Your ticket',
      showBack: true,
      bottomPadding: 40,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(OasisRadius.hero),
          child: ColoredBox(
            color: paper,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 170,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CatalogImage(art: line.art, photo: line.photo),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x00000000), Color(0xB3000000)],
                            stops: [0.3, 1],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 18,
                        right: 18,
                        bottom: 14,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(line.name, style: OasisText.heading.copyWith(color: OasisColors.onInk, fontSize: 28)),
                            Text(
                              '${line.quantity} $unit${line.quantity > 1 ? 's' : ''} · ${dayAndTime(order.placedAt)}',
                              style: OasisText.caption.copyWith(color: OasisColors.onInkMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
                  child: Row(
                    children: [
                      _TicketField('Ticket', '#${order.number}', flex: 3),
                      _TicketField('Station', order.station ?? '—', flex: 5),
                      _TicketField('Queue', queue, flex: 3),
                    ],
                  ),
                ),
                const _Perforation(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
                  child: Row(
                    children: [
                      Semantics(
                        label: 'Ticket code for the handler',
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(OasisRadius.small),
                          ),
                          child: QrImageView(
                            // The order id: unguessable, and the station looks the ticket up by it.
                            data: order.id,
                            size: 112,
                            padding: EdgeInsets.zero,
                            eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Color(0xFF111111)),
                            dataModuleStyle: const QrDataModuleStyle(
                              dataModuleShape: QrDataModuleShape.square,
                              color: Color(0xFF111111),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Show this to the handler',
                              style: OasisText.caption.copyWith(color: const Color(0xFF666666)),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              done
                                  ? 'Ride finished'
                                  : order.queuePosition == 0
                                  ? 'Go to ${order.station ?? 'the station'} now'
                                  : 'About ${order.queuePosition * 4} min wait',
                              style: OasisText.title.copyWith(color: const Color(0xFF111111)),
                            ),
                            const SizedBox(height: 10),
                            HorizonLine(
                              value: done ? 1 : (1 - order.queuePosition * 0.2).clamp(0.1, 1),
                              // The ticket is always light, so its line stays graphite in both themes.
                              colors: const [Color(0x8C1C1C1E), Color(0xFF1C1C1E)],
                              track: const Color(0x1A000000),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        GlassCard(
          child: Column(
            children: [
              _Row('Paid', Money.format(order.totalFils)),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(child: Text('Points earned', style: OasisText.caption)),
                  PointsBadge(points: order.points),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TicketField extends StatelessWidget {
  const _TicketField(this.label, this.value, {required this.flex});
  final String label;
  final String value;
  final int flex;

  @override
  Widget build(BuildContext context) => Expanded(
    flex: flex,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: OasisText.caption.copyWith(fontSize: 12, color: const Color(0xFF666666))),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: OasisText.number.copyWith(fontSize: 16, color: const Color(0xFF111111)),
        ),
      ],
    ),
  );
}

/// The torn-off line of a ticket: two half-circle notches and a dashed rule between them.
class _Perforation extends StatelessWidget {
  const _Perforation();

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: 20, child: CustomPaint(painter: _PerforationPainter(OasisColors.background)));
}

class _PerforationPainter extends CustomPainter {
  const _PerforationPainter(this.page);
  final Color page;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final notch = Paint()..color = page;
    canvas.drawCircle(Offset(0, y), 10, notch);
    canvas.drawCircle(Offset(size.width, y), 10, notch);
    final dash = Paint()
      ..color = const Color(0x33000000)
      ..strokeWidth = 1.5;
    for (var x = 18.0; x < size.width - 18; x += 10) {
      canvas.drawLine(Offset(x, y), Offset(x + 5, y), dash);
    }
  }

  @override
  bool shouldRepaint(_PerforationPainter old) => old.page != page;
}
