import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/format/dates.dart';
import '../../../core/providers/providers.dart';
import '../../../core/widgets/catalog_image.dart';
import '../../../core/widgets/photo_stack.dart';
import '../../../core/widgets/page.dart';

/// Active orders and history with live status from the kitchen and ride stations.
class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  int _tab = 0;

  /// On Active: false shows the kitchen's orders (the default), true the ride and tour tickets.
  bool _rides = false;

  // Keeps the "ready in about N min" estimates on live orders current.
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
    final list = all.where((o) => _tab == 0 ? o.status.isActive : !o.status.isActive).toList();
    final food = list.where((o) => o.type == OrderType.food).toList();
    final rides = list.where((o) => o.type != OrderType.food).toList();

    return OasisPage(
      barTitle: 'Orders',
      maxWidth: OasisLayout.maxContent,
      children: [
        // The owner prefers this screen's original sans title over the serif used elsewhere.
        Semantics(header: true, child: Text('Order history', style: OasisText.h1)),
        const SizedBox(height: 16),
        SegmentedTabs(labels: const ['Active', 'History'], index: _tab, onChanged: (i) => setState(() => _tab = i)),
        const SizedBox(height: 16),
        if (async.isLoading && all.isEmpty)
          const SkeletonRows()
        else if (async.hasError && all.isEmpty)
          ErrorView(message: friendlyMessage(async.error!), onRetry: () => ref.invalidate(ordersProvider))
        else if (list.isEmpty)
          _empty(context, _tab == 0 ? 'Nothing in progress' : 'No past orders yet')
        else if (_tab == 1)
          for (var i = 0; i < list.length; i++) _HistoryRow(order: list[i], last: i == list.length - 1)
        else ...[
          Wrap(
            spacing: OasisSpace.sm,
            runSpacing: OasisSpace.sm,
            children: [
              OasisChip(
                label: 'Kitchen · ${food.length}',
                selected: !_rides,
                onTap: () => setState(() => _rides = false),
              ),
              OasisChip(
                label: 'Rides & tours · ${rides.length}',
                selected: _rides,
                onTap: () => setState(() => _rides = true),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if ((_rides ? rides : food).isEmpty)
            _empty(context, _rides ? 'No ride tickets in progress' : 'Nothing cooking')
          else
            for (final o in _rides ? rides : food)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: o.type == OrderType.food
                      ? _FoodOrderCard(key: ValueKey('${o.id}${o.status}'), order: o)
                      : _RideTicketCard(key: ValueKey('${o.id}${o.status}${o.queuePosition}'), order: o),
                ),
              ),
        ],
      ],
    );
  }

  Widget _empty(BuildContext context, String title) => EmptyState(
    scene: true,
    icon: Icons.receipt_long_outlined,
    title: title,
    message: 'Paid orders and ride tickets show up here.',
    actionLabel: 'Order something',
    onAction: () => context.go('/explore'),
  );
}

/// A past order as one flat row: photos, what it was and when, then the total and the points.
class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.order, required this.last});
  final Order order;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final names = order.lines.map((l) => l.quantity > 1 ? '${l.name} ×${l.quantity}' : l.name).toList();
    final title = names.length > 1 ? '${names.first} +${names.length - 1} more' : names.first;
    final cancelled = order.status == OrderStatus.cancelled;
    return Pressable(
      onTap: () => context.push('/order/${order.id}'),
      semanticLabel: '$title, ${order.status.label}, ${Money.format(order.totalFils)}',
      scale: 0.98,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: last ? null : Border(bottom: BorderSide(color: OasisColors.line)),
        ),
        child: Row(
          children: [
            PhotoStack(lines: order.lines, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: OasisText.title),
                  const SizedBox(height: 2),
                  Text(
                    '${order.status.label} · ${dayAndTime(order.placedAt)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: OasisText.caption.copyWith(color: cancelled ? OasisColors.danger : null),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(Money.format(order.totalFils), style: OasisText.number.copyWith(fontSize: 14)),
                if (!cancelled) Text('+${order.points} pts', style: OasisText.caption),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A live food order as its own card: what was ordered and its number on top, then the live status
/// in plain words and Paid · Cooking · Ready with the current step pulsing.
class _FoodOrderCard extends ConsumerWidget {
  const _FoodOrderCard({super.key, required this.order});
  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ready = order.status == OrderStatus.ready;
    final prep = ref.watch(foodPrepMinutesProvider).value ?? 15;
    final now = DateTime.now();
    final left = OrderTiming.minutesLeft(order, now: now, prepMinutes: prep);
    final late = OrderTiming.isLate(order, now: now, prepMinutes: prep);
    final hint = switch (order.status) {
      OrderStatus.ready => 'Collect it at the café counter',
      _ when late => 'Taking a little longer than usual',
      OrderStatus.paid => 'Waiting for the kitchen · about $left min',
      OrderStatus.cooking => 'Being cooked · about $left min',
      final s => s.description,
    };
    final names = order.lines.map((l) => l.quantity > 1 ? '${l.name} ×${l.quantity}' : l.name).toList();
    return Pressable(
      onTap: () => context.push('/order/${order.id}'),
      semanticLabel: 'Order ${order.number}, ${names.join(', ')}. ${order.status.label}: $hint',
      scale: 0.98,
      child: GlassCard(
        padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
        radius: OasisRadius.hero,
        borderColor: ready ? OasisColors.gold : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                PhotoStack(lines: order.lines, size: 42),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        names.join(', '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: OasisText.title.copyWith(fontSize: 14),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '#${order.number} · ${clockTime(order.placedAt)} · ${Money.format(order.totalFils)}',
                        style: OasisText.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                PulseDot(color: _Steps.matteGold, ring: _Steps.matteGold.withValues(alpha: 0.5)),
                const SizedBox(width: 8),
                Text(order.status.label, style: OasisText.bodyStrong.copyWith(fontSize: 13.5, height: 1.2)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: OasisText.caption.copyWith(fontSize: 12.5, height: 1.2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _Steps(step: order.status.index),
          ],
        ),
      ),
    );
  }
}

/// Paid · Cooking · Ready as three bars with their names; done steps are matte gold, the current one
/// breathes, Ready is the full gold gradient.
class _Steps extends StatelessWidget {
  const _Steps({required this.step});
  final int step;

  static const _names = ['Paid', 'Cooking', 'Ready'];

  /// Flat matte gold for the steps done so far; a touch lighter at night.
  static Color get matteGold => OasisColors.isDark ? const Color(0xFFD4B06A) : const Color(0xFFC9A25A);

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < _names.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Bar(done: i < step, now: i == step, gold: i == 2 && step >= 2),
                  const SizedBox(height: 6),
                  Text(
                    _names[i],
                    style: OasisText.micro.copyWith(
                      color: i <= step ? OasisColors.ink : OasisColors.muted,
                      fontWeight: i == step ? FontWeight.w800 : FontWeight.w600,
                      letterSpacing: 0,
                    ),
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

class _Bar extends StatefulWidget {
  const _Bar({required this.done, required this.now, required this.gold});
  final bool done;
  final bool now;
  final bool gold;

  @override
  State<_Bar> createState() => _BarState();
}

class _BarState extends State<_Bar> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context);
    if (widget.now && !widget.gold && !still) {
      _pulse.repeat(reverse: true);
    } else {
      _pulse.value = 1;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lit = widget.done || widget.now;
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, _) => Container(
        height: 3,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(2),
          gradient: widget.gold ? OasisGradients.brandGold : null,
          color: widget.gold
              ? null
              : lit
              ? _Steps.matteGold.withValues(alpha: widget.now ? 0.35 + 0.65 * _pulse.value : 1)
              : OasisColors.line,
        ),
      ),
    );
  }
}

/// A live ride or henna ticket, drawn as a boarding pass: what was booked on the left; on the
/// torn-off stub, the place in line or "Your turn".
class _RideTicketCard extends StatelessWidget {
  const _RideTicketCard({super.key, required this.order});
  final Order order;

  static const _stub = 96.0;
  static const _goldText = Color(0xFFF3D892);
  static const _soft = Color(0xFFB9B5AC);

  @override
  Widget build(BuildContext context) {
    final line = order.lines.first;
    final yourTurn = order.queuePosition == 0;
    final unit = line.unitName ?? 'rider';
    final people = '${line.quantity} $unit${line.quantity > 1 ? 's' : ''}';
    final fill = OasisColors.isDark ? const Color(0xFF24212B) : const Color(0xFF111111);
    final status = yourTurn
        ? 'Your turn. Go to ${order.station ?? 'the station'} now'
        : '${order.queuePosition} in line, about ${order.queuePosition * 4} minutes';
    return Pressable(
      onTap: () => context.push('/order/${order.id}'),
      semanticLabel: 'Ticket ${order.number}, ${line.name}. $status',
      scale: 0.98,
      child: Padding(
        padding: EdgeInsets.zero,
        child: ClipPath(
          clipper: _TicketClipper(_stub),
          child: ColoredBox(
            color: fill,
            child: SizedBox(
              height: 96,
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                      child: Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0x66E2B65C), width: 1.5),
                            ),
                            padding: const EdgeInsets.all(2),
                            child: ClipOval(
                              child: CatalogImage(art: line.art, photo: line.photo),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '#${order.number}',
                                  style: OasisText.heading.copyWith(fontSize: 17, color: Colors.white, height: 1),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  line.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: OasisText.title.copyWith(color: Colors.white, fontSize: 13.5),
                                ),
                                Text(
                                  '${order.station ?? ''} · $people · +${order.points} pts',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: OasisText.caption.copyWith(color: _soft),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  CustomPaint(painter: _Tear(), child: const SizedBox(width: 1, height: 96)),
                  SizedBox(
                    width: _stub - 1,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (yourTurn) ...[
                          Text(
                            'Your turn',
                            style: OasisText.heading.copyWith(fontSize: 16, color: _goldText, height: 1.1),
                          ),
                          const SizedBox(height: 4),
                          const _LiveLabel('Go now'),
                        ] else ...[
                          Text(
                            '${order.queuePosition}',
                            style: OasisText.heading.copyWith(fontSize: 26, color: _goldText, height: 1),
                          ),
                          const SizedBox(height: 2),
                          const _LiveLabel('in line'),
                          Text('~${order.queuePosition * 4} min', style: OasisText.caption.copyWith(color: _soft)),
                        ],
                      ],
                    ),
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

/// A small pulsing gold dot and a word, the stub's sign that the ticket is live.
class _LiveLabel extends StatelessWidget {
  const _LiveLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const PulseDot(color: _RideTicketCard._goldText, ring: Color(0x99F3D892), size: 6),
      const SizedBox(width: 6),
      Text(text, style: OasisText.caption.copyWith(color: Colors.white)),
    ],
  );
}

/// Rounded ticket with a half-circle bitten out of the top and bottom where the stub tears off.
class _TicketClipper extends CustomClipper<Path> {
  const _TicketClipper(this.stub);
  final double stub;

  @override
  Path getClip(Size size) {
    final x = size.width - stub;
    const r = 8.0;
    final ticket = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(OasisRadius.hero)));
    final bites = Path()
      ..addOval(Rect.fromCircle(center: Offset(x, 0), radius: r))
      ..addOval(Rect.fromCircle(center: Offset(x, size.height), radius: r));
    return Path.combine(PathOperation.difference, ticket, bites);
  }

  @override
  bool shouldReclip(_TicketClipper old) => old.stub != stub;
}

/// The dashed gold tear line between ticket and stub.
class _Tear extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x80E2B65C)
      ..strokeWidth = 1;
    for (var y = 12.0; y < size.height - 12; y += 7) {
      canvas.drawLine(Offset(0, y), Offset(0, y + 3.5), paint);
    }
  }

  @override
  bool shouldRepaint(_Tear old) => false;
}
