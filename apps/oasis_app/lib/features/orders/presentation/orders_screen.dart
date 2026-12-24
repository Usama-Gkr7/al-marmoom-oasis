import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/format/dates.dart';
import '../../../core/providers/providers.dart';
import '../../../core/widgets/catalog_image.dart';
import '../../../core/widgets/page.dart';
import '../../../core/widgets/points_strip.dart';

/// Active orders and history with live status from the kitchen and ride stations.
class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(ordersProvider);
    final all = async.value ?? const <Order>[];
    final list = all.where((o) => _tab == 0 ? o.status.isActive : !o.status.isActive).toList();
    // Cancelled orders gave their points back, so they do not count here.
    final kept = all.where((o) => o.status != OrderStatus.cancelled).toList();
    final earned = kept.fold(0, (s, o) => s + o.points);

    return OasisPage(
      maxWidth: OasisLayout.maxContent,
      children: [
        // The owner prefers this screen's original sans title over the serif used elsewhere.
        Semantics(header: true, child: Text('Order history', style: OasisText.h1)),
        const SizedBox(height: 4),
        Text('Live updates from the kitchen and ride stations.', style: OasisText.caption.copyWith(fontSize: 14)),
        if (all.isNotEmpty) ...[
          const SizedBox(height: 14),
          PointsStrip(
            title: Text('$earned pts earned'),
            subtitle: 'from ${kept.length} order${kept.length == 1 ? '' : 's'} · every order earns points',
            trailing: OasisLink(label: 'Rewards', onPressed: () => context.push('/rewards')),
          ),
        ],
        const SizedBox(height: 16),
        SegmentedTabs(labels: const ['Active', 'History'], index: _tab, onChanged: (i) => setState(() => _tab = i)),
        const SizedBox(height: 16),
        if (async.isLoading && all.isEmpty)
          const LoadingView()
        else if (async.hasError && all.isEmpty)
          ErrorView(message: friendlyMessage(async.error!), onRetry: () => ref.invalidate(ordersProvider))
        else if (list.isEmpty)
          EmptyState(
            scene: true,
            icon: Icons.receipt_long_outlined,
            title: _tab == 0 ? 'Nothing in progress' : 'No past orders yet',
            message: 'Paid orders and ride tickets show up here.',
            actionLabel: 'Order something',
            onAction: () => context.go('/explore'),
          )
        else
          for (final o in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: o.type == OrderType.food
                    ? _FoodOrderCard(key: ValueKey('${o.id}${o.status}'), order: o)
                    : _RideTicketCard(key: ValueKey('${o.id}${o.status}${o.queuePosition}'), order: o),
              ),
            ),
      ],
    );
  }
}

class _FoodOrderCard extends StatelessWidget {
  const _FoodOrderCard({super.key, required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final step = order.status.index;
    return GlassCard(
      onTap: () => context.push('/order/${order.id}'),
      semanticLabel: 'Order ${order.number} details',
      borderColor: order.status == OrderStatus.ready
          ? OasisColors.accent.withValues(alpha: OasisColors.isDark ? 0.45 : 1)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _PhotoStack(lines: order.lines),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '#${order.number}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: OasisText.h2.copyWith(fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${clockTime(order.placedAt)} · ${Money.format(order.totalFils)}',
                      style: OasisText.caption.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Points above status, so the photos keep their room on a phone.
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // A cancelled order's points were taken back, so it shows none.
                  if (order.status != OrderStatus.cancelled) ...[
                    PointsBadge(points: order.points),
                    const SizedBox(height: 6),
                  ],
                  if (order.status.isActive)
                    const LiveBadge()
                  else
                    Text(
                      order.status.label,
                      style: OasisText.caption.copyWith(
                        color: order.status == OrderStatus.cancelled ? OasisColors.danger : null,
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (order.status == OrderStatus.cancelled)
            Text(
              '${Money.format(order.totalFils)} back in your wallet · ${order.cancelReason ?? 'Cancelled'}',
              style: OasisText.caption.copyWith(color: OasisColors.ink),
            )
          else
            Semantics(
              label: 'Status: ${order.status.label}',
              child: ExcludeSemantics(
                child: Row(
                  children: [
                    for (final s in OrderStatus.steps) ...[
                      if (s.index > 0)
                        Expanded(
                          child: Container(
                            height: 3,
                            margin: const EdgeInsets.only(bottom: 22),
                            decoration: BoxDecoration(
                              gradient: s.index <= step ? OasisGradients.gold : null,
                              color: s.index <= step ? null : OasisColors.line,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      _StepDot(
                        label: s.label,
                        done: s.index < step || order.status == OrderStatus.served,
                        now: s.index == step && order.status.isActive,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          const SizedBox(height: 10),
          Text(order.lines.map((l) => '${l.quantity}× ${l.name}').join(' · '), style: OasisText.caption),
          if (order.status == OrderStatus.ready) ...[
            const SizedBox(height: 12),
            GoldTintCard(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  BrandIcon(Icons.notifications_active_outlined, color: OasisColors.goldTextOnTint),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('Ready! Collect it at the counter.', style: OasisText.title.copyWith(fontSize: 14)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The photos of what was ordered, fanned like cards: one per dish (a dish ordered twice shows
/// once), up to three, then a "+N" tile. Decorative: the names are in the card's text.
class _PhotoStack extends StatelessWidget {
  const _PhotoStack({required this.lines, this.size = 52});
  final List<OrderLine> lines;
  final double size;

  static const _max = 3;

  @override
  Widget build(BuildContext context) {
    final dishes = {for (final l in lines) l.itemId: l}.values.toList();
    final shown = dishes.length > _max ? dishes.take(_max - 1).toList() : dishes;
    final extra = dishes.length - shown.length;
    final overlap = size * 0.27;
    final tiles = <Widget>[
      for (final l in shown) CatalogImage(art: l.art, photo: l.photo),
      if (extra > 0)
        ColoredBox(
          color: OasisColors.surfaceAlt,
          child: Center(
            child: Text('+$extra', style: OasisText.label.copyWith(color: OasisColors.bronze)),
          ),
        ),
    ];
    return ExcludeSemantics(
      child: SizedBox(
        width: size + (tiles.length - 1) * (size - overlap),
        height: size,
        child: Stack(
          children: [
            // Later tiles go underneath, so the first dish sits on top.
            for (var i = tiles.length - 1; i >= 0; i--)
              Positioned(
                left: i * (size - overlap),
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(size * 0.27),
                    border: Border.all(color: OasisColors.surface, width: 2),
                    boxShadow: const [BoxShadow(color: Color(0x40000000), offset: Offset(0, 4), blurRadius: 10)],
                  ),
                  child: ClipRRect(borderRadius: BorderRadius.circular(size * 0.27 - 2), child: tiles[i]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({required this.label, required this.done, required this.now});
  final String label;
  final bool done;
  final bool now;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedContainer(
          duration: OasisMotion.chip,
          curve: OasisMotion.spring,
          width: now ? 26 : 22,
          height: now ? 26 : 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: done
                ? OasisGradients.black
                : now
                ? OasisGradients.gold
                : null,
            color: done || now ? null : OasisColors.surfaceAlt,
          ),
          child: done ? const BrandIcon(Icons.check_rounded, size: 14, color: OasisColors.onInk) : null,
        ),
        const SizedBox(height: 6),
        Text(label, style: OasisText.micro.copyWith(color: done || now ? OasisColors.ink : OasisColors.muted)),
      ],
    );
  }
}

class _RideTicketCard extends StatelessWidget {
  const _RideTicketCard({super.key, required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final line = order.lines.first;
    final done = !order.status.isActive;
    final yourTurn = order.queuePosition == 0 && !done;
    final unit = line.unitName ?? 'rider';
    return GlassCard(
      onTap: () => context.push('/order/${order.id}'),
      semanticLabel: 'Ticket ${order.number}',
      borderColor: yourTurn ? OasisColors.accent : null,
      child: Row(
        children: [
          SizedBox(
            width: 104,
            height: 104,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: done || yourTurn ? 1 : math.max(0.08, 1 - order.queuePosition * 0.2)),
              duration: const Duration(milliseconds: 900),
              curve: OasisMotion.ease,
              builder: (context, v, _) => CustomPaint(
                painter: _QueueRing(v, yourTurn || done),
                child: Center(
                  child: done
                      ? Text('Done', style: OasisText.h2)
                      : yourTurn
                      ? Text('Your\nturn', textAlign: TextAlign.center, style: OasisText.h2.copyWith(height: 1.1))
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('${order.queuePosition}', style: OasisText.display),
                            Text('in line', style: OasisText.caption.copyWith(fontSize: 12)),
                          ],
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _PhotoStack(lines: order.lines, size: 36),
                    const SizedBox(width: 10),
                    Expanded(child: Text(line.name, style: OasisText.title.copyWith(fontSize: 16))),
                  ],
                ),
                const SizedBox(height: 6),
                if (order.status != OrderStatus.cancelled) ...[
                  PointsBadge(points: order.points),
                  const SizedBox(height: 6),
                ],
                Text(
                  '#${order.number} · ${line.quantity} $unit${line.quantity > 1 ? 's' : ''}',
                  style: OasisText.caption.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const BrandIcon(Icons.place_outlined, size: 15),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(order.station ?? '', style: OasisText.caption.copyWith(color: OasisColors.ink)),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const BrandIcon(Icons.schedule_rounded, size: 15),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        order.status == OrderStatus.cancelled
                            ? 'Cancelled · refunded'
                            : done
                            ? 'Finished'
                            : yourTurn
                            ? 'Go to the station now'
                            : '~${order.queuePosition * 4} min wait',
                        style: OasisText.caption.copyWith(color: OasisColors.ink),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QueueRing extends CustomPainter {
  _QueueRing(this.v, this.complete);
  final double v;
  final bool complete;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (Offset.zero & size).deflate(6);
    canvas.drawArc(
      r,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..color = OasisColors.surfaceAlt,
    );
    canvas.drawArc(
      r,
      -math.pi / 2,
      math.pi * 2 * v,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..shader = (complete ? OasisGradients.black : OasisGradients.gold).createShader(r),
    );
  }

  @override
  bool shouldRepaint(_QueueRing old) => old.v != v || old.complete != complete;
}
