import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/format/dates.dart';
import '../../../core/providers/providers.dart';
import 'orbit_parts.dart';

/// How far round the ring a food order is: received at the top, cooking halfway, full when ready.
double orbitOrderProgress(Order o, {required DateTime now, required int prepMinutes}) => switch (o.status) {
  OrderStatus.paid => 0.08,
  OrderStatus.cooking => () {
    final passed = now.difference(o.placedAt).inSeconds / (prepMinutes * 60);
    return 0.5 + 0.42 * passed.clamp(0.0, 1.0);
  }(),
  OrderStatus.ready || OrderStatus.served => 1,
  OrderStatus.cancelled => 0,
};

/// Orders, Orbit design: the live food order is its dish inside a ring that fills as the kitchen
/// works; ride and henna tickets get a small ring with their place in line; then the history.
class OrbitOrdersScreen extends ConsumerStatefulWidget {
  const OrbitOrdersScreen({super.key});

  @override
  ConsumerState<OrbitOrdersScreen> createState() => _OrbitOrdersScreenState();
}

class _OrbitOrdersScreenState extends ConsumerState<OrbitOrdersScreen> {
  int _tab = 0;

  // Keeps "ready in N min" and the ring current.
  late final Timer _tick = Timer.periodic(const Duration(seconds: 30), (_) {
    if (mounted && _tab == 0) setState(() {});
  });

  @override
  void initState() {
    super.initState();
    _tick;
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(ordersProvider);
    final all = async.value ?? const <Order>[];
    final active = all.where((o) => o.status.isActive).toList();
    final history = all.where((o) => !o.status.isActive).toList()..sort((a, b) => b.placedAt.compareTo(a.placedAt));
    final food = active.where((o) => o.type == OrderType.food).toList()
      ..sort((a, b) => b.placedAt.compareTo(a.placedAt));
    final hero = food.firstOrNull;
    final rest = [...food.skip(1), ...active.where((o) => o.type == OrderType.activity)];
    final top = MediaQuery.paddingOf(context).top;
    final bottom = math.max(120.0, MediaQuery.paddingOf(context).bottom + 24);

    return Scaffold(
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: EdgeInsets.fromLTRB(OasisSpace.screen, top + 14, OasisSpace.screen, bottom),
            children: [
              Semantics(header: true, child: Text('Orders', style: OasisText.h1)),
              const SizedBox(height: 6),
              SegmentedTabs(
                labels: const ['Active', 'History'],
                index: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
              const SizedBox(height: 18),
              SkeletonHandoff(
                child: switch ((async.isLoading && all.isEmpty, async.hasError && all.isEmpty)) {
                  (true, _) => const SkeletonRows(),
                  (_, true) => ErrorView(
                    message: friendlyMessage(async.error!),
                    onRetry: () => ref.invalidate(ordersProvider),
                  ),
                  _ when _tab == 0 && active.isEmpty => EmptyState(
                    scene: true,
                    icon: Icons.receipt_long_outlined,
                    title: 'Nothing in progress',
                    message: 'Your dishes and ride tickets show here, live.',
                    actionLabel: 'Explore',
                    onAction: () => context.go('/explore'),
                  ),
                  _ when _tab == 1 && history.isEmpty => const EmptyState(
                    scene: true,
                    icon: Icons.receipt_long_outlined,
                    title: 'No past orders yet',
                    message: 'Finished orders and tickets are kept here.',
                  ),
                  _ when _tab == 0 => Column(
                    children: [
                      if (hero != null) _HeroOrder(order: hero),
                      for (final o in rest) ...[const SizedBox(height: 12), _RingCard(order: o)],
                    ],
                  ),
                  _ => Column(children: [for (final o in history) _HistoryRow(order: o)]),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _names(Order o) => o.lines.map((l) => '${l.quantity} × ${l.name}').join(', ');

/// The newest food order: its dish inside the progress ring, the step and the time left.
class _HeroOrder extends ConsumerWidget {
  const _HeroOrder({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prep = ref.watch(foodPrepMinutesProvider).value ?? 15;
    final now = DateTime.now();
    final left = OrderTiming.minutesLeft(order, now: now, prepMinutes: prep);
    final late = OrderTiming.isLate(order, now: now, prepMinutes: prep);
    final line = order.lines.first;
    final title = switch (order.status) {
      OrderStatus.ready => 'Ready to collect',
      _ when late => 'Taking a little longer',
      _ => 'Ready in ${left ?? prep} min',
    };
    final step = switch (order.status) {
      OrderStatus.paid => 'Received',
      OrderStatus.cooking => 'Cooking',
      OrderStatus.ready => 'Ready',
      final s => s.label,
    };
    return Pressable(
      onTap: () => context.push('/order/${order.id}'),
      semanticLabel: 'Order ${order.number}, ${_names(order)}. $step. $title',
      scale: 0.98,
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              const OrbitGlow(size: 300),
              OrbitRing(
                size: 248,
                value: orbitOrderProgress(order, now: now, prepMinutes: prep),
                steps: const [0, 0.5, 1],
                child: OrbitPlate(art: line.art, photo: line.photo, size: 184),
              ),
            ],
          ),
          const SizedBox(height: 8),
          OrbitEyebrow(
            'Order #${order.number} · $step',
            color: order.status == OrderStatus.ready ? OasisColors.ink : null,
          ),
          const SizedBox(height: 6),
          Text(title, textAlign: TextAlign.center, style: OasisText.h1.copyWith(fontSize: 36)),
          const SizedBox(height: 4),
          Text(
            order.status == OrderStatus.ready
                ? 'Show #${order.number} at the café counter'
                : '${_names(order)} · Café counter',
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: OasisText.body.copyWith(color: OasisColors.inkSoft, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

/// Another live order or a ticket: a small ring with the place in line (or minutes left).
class _RingCard extends ConsumerWidget {
  const _RingCard({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prep = ref.watch(foodPrepMinutesProvider).value ?? 15;
    final now = DateTime.now();
    final line = order.lines.first;
    final ticket = order.type == OrderType.activity;
    final ready = order.status == OrderStatus.ready;
    final (centre, value, eyebrow, detail) = ticket
        ? (
            ready || order.queuePosition == 0 ? '' : '${order.queuePosition}',
            ready || order.queuePosition == 0 ? 1.0 : (0.85 - 0.15 * order.queuePosition).clamp(0.3, 0.85),
            'Ticket #${order.number} · ${ready || order.queuePosition == 0 ? 'your turn' : 'in line'}',
            ready || order.queuePosition == 0
                ? 'Go to ${order.station ?? 'the station'} now'
                : '${order.queuePosition} ahead · ${order.station ?? ''}',
          )
        : (
            ready ? '' : '${OrderTiming.minutesLeft(order, now: now, prepMinutes: prep) ?? prep}',
            orbitOrderProgress(order, now: now, prepMinutes: prep),
            'Order #${order.number} · ${order.status.label}',
            ready ? 'Ready at the café counter' : 'Minutes left',
          );
    return Pressable(
      onTap: () => context.push('/order/${order.id}'),
      semanticLabel: '$eyebrow, ${line.name}. $detail',
      scale: 0.98,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        decoration: BoxDecoration(
          color: OasisColors.surface,
          borderRadius: BorderRadius.circular(OasisRadius.hero),
          border: Border.all(color: OasisColors.line),
        ),
        child: Row(
          children: [
            OrbitRing(
              size: 62,
              value: value,
              stroke: 2.5,
              child: centre.isEmpty
                  ? BrandIcon(Icons.check_rounded, size: 24, color: OrbitColors.ring)
                  : Text(centre, style: OasisText.h1.copyWith(fontSize: 22)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    eyebrow.toUpperCase(),
                    style: OasisText.caption.copyWith(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.4),
                  ),
                  Text(
                    line.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: OasisText.title.copyWith(fontSize: 16),
                  ),
                  Text(detail, style: OasisText.caption.copyWith(color: OasisColors.inkSoft)),
                ],
              ),
            ),
            BrandIcon(Icons.chevron_right_rounded, size: OasisSize.icon, color: OasisColors.muted),
          ],
        ),
      ),
    );
  }
}

/// A finished or cancelled order: round photo, what it was, when, and the total.
class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final line = order.lines.first;
    final total = order.lines.fold<int>(0, (s, l) => s + l.totalFils);
    final cancelled = order.status == OrderStatus.cancelled;
    return Pressable(
      onTap: () => context.push('/order/${order.id}'),
      semanticLabel: '${_names(order)}, ${dayAndTime(order.placedAt)}, ${Money.format(total)}',
      scale: 0.99,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: OasisColors.line)),
        ),
        child: Row(
          children: [
            OrbitPlate(art: line.art, photo: line.photo, size: 44, dim: cancelled),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _names(order),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: OasisText.title.copyWith(fontSize: 14),
                  ),
                  Text(
                    '#${order.number} · ${cancelled ? 'Cancelled' : dayAndTime(order.placedAt)}',
                    style: OasisText.caption.copyWith(color: cancelled ? OasisColors.danger : null),
                  ),
                ],
              ),
            ),
            Text(Money.format(total), style: OasisText.title.copyWith(fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
