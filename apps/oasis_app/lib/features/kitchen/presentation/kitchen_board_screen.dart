import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/format/dates.dart';
import '../../../core/providers/providers.dart';
import '../../../core/sound/chime.dart';
import '../../../core/widgets/cancel_order_sheet.dart';
import '../../../core/widgets/page.dart';
import '../../staff/presentation/staff_widgets.dart';

/// Every order in progress plus today's served ones, live, for the kitchen.
final kitchenOrdersProvider = StreamProvider<List<Order>>((ref) => ref.watch(kitchenRepositoryProvider).watchOrders());

/// The kitchen board: New, Cooking and Ready columns (tabs on a phone), oldest on top, with how long
/// each order has waited, late ones in red, notes from the guest, and a chime for new orders.
class KitchenBoardScreen extends ConsumerStatefulWidget {
  const KitchenBoardScreen({super.key});

  @override
  ConsumerState<KitchenBoardScreen> createState() => _KitchenBoardScreenState();
}

class _KitchenBoardScreenState extends ConsumerState<KitchenBoardScreen> {
  int _tab = 0;
  bool _sound = false;
  Set<String>? _seen;
  final _busy = <String>{};
  final _search = TextEditingController();
  String _query = '';
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    // Waiting times and late warnings move on by themselves.
    _tick = Timer.periodic(const Duration(seconds: 30), (_) => setState(() {}));
    ref.listenManual(kitchenOrdersProvider, (_, next) {
      final fresh = kitchenBoard(next.value ?? const []).fresh;
      final seen = _seen;
      _seen = {...?seen, for (final o in fresh) o.id};
      if (seen != null && _sound && fresh.any((o) => !seen.contains(o.id))) unawaited(playChime());
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _tick?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _toggleSound() async {
    setState(() => _sound = !_sound);
    // Playing once from this tap lets the browser play the next chimes by themselves.
    if (_sound) await playChime();
  }

  Future<void> _move(Order o, OrderStatus to) async {
    setState(() => _busy.add(o.id));
    try {
      await ref.read(kitchenRepositoryProvider).setStatus(o.id, to);
    } on AppFailure catch (e) {
      if (mounted) showFailure(context, e);
    } finally {
      if (mounted) setState(() => _busy.remove(o.id));
    }
  }

  Future<void> _cancel(Order o) => cancelOrderWithReason(
    context,
    o,
    (reason, note) => ref.read(kitchenRepositoryProvider).cancel(o.id, reason: reason, note: note),
  );

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(kitchenOrdersProvider);
    final prep = ref.watch(foodPrepMinutesProvider).value ?? 15;
    final board = kitchenBoard(matchingOrders(orders.value ?? const [], _query));
    final now = DateTime.now();
    final late = [...board.fresh, ...board.cooking].where((o) => isLate(o, prep, now)).length;
    final columns = [
      ('New', board.fresh, 'No new orders'),
      ('Cooking', board.cooking, 'Nothing cooking'),
      ('Ready', board.ready, 'Nothing waiting for hand-over'),
    ];
    Widget column(int i) => _Column(
      title: columns[i].$1,
      orders: columns[i].$2,
      empty: columns[i].$3,
      prepMinutes: prep,
      now: now,
      busy: _busy,
      onMove: _move,
      onCancel: _cancel,
    );

    final header = Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Live orders', style: OasisText.caption),
              Semantics(header: true, child: Text('Kitchen', style: OasisText.heading)),
            ],
          ),
        ),
        if (late > 0) ...[
          StatusPill(label: '$late late', tone: StatusTone.danger),
          const SizedBox(width: OasisSpace.sm),
        ],
        OasisIconButton(
          icon: _sound ? Icons.volume_up_rounded : Icons.volume_off_rounded,
          semanticLabel: _sound ? 'Turn sound off' : 'Turn sound on for new orders',
          onPressed: _toggleSound,
        ),
      ],
    );

    final search = OasisTextField(
      label: 'Find an order',
      showLabel: false,
      controller: _search,
      hint: 'Order number or guest name',
      icon: Icons.search_rounded,
      onChanged: (v) => setState(() => _query = v),
    );

    if (orders.isLoading && !orders.hasValue) return const Scaffold(body: LoadingView());
    if (orders.hasError && !orders.hasValue) {
      return Scaffold(
        body: ErrorView(message: failureMessage(orders.error!), onRetry: () => ref.invalidate(kitchenOrdersProvider)),
      );
    }

    // Tablet and desktop: three columns side by side.
    if (MediaQuery.sizeOf(context).width >= 900) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(OasisSpace.xl, OasisSpace.lg, OasisSpace.xl, 0),
            child: Column(
              children: [
                header,
                const SizedBox(height: OasisSpace.md),
                SizedBox(width: 420, child: search),
                const SizedBox(height: OasisSpace.lg),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < 3; i++) ...[
                        if (i > 0) const SizedBox(width: OasisSpace.lg),
                        Expanded(
                          child: SingleChildScrollView(padding: const EdgeInsets.only(bottom: 120), child: column(i)),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return OasisPage(
      children: [
        header,
        const SizedBox(height: OasisSpace.md),
        search,
        const SizedBox(height: OasisSpace.md),
        SegmentedTabs(
          labels: [for (final c in columns) '${c.$1} · ${c.$2.length}'],
          index: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
        const SizedBox(height: OasisSpace.md),
        column(_tab),
      ],
    );
  }
}

class _Column extends StatelessWidget {
  const _Column({
    required this.title,
    required this.orders,
    required this.empty,
    required this.prepMinutes,
    required this.now,
    required this.busy,
    required this.onMove,
    required this.onCancel,
  });

  final Future<void> Function(Order) onCancel;
  final String title;
  final List<Order> orders;
  final String empty;
  final int prepMinutes;
  final DateTime now;
  final Set<String> busy;
  final Future<void> Function(Order, OrderStatus) onMove;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (MediaQuery.sizeOf(context).width >= 900)
        Padding(
          padding: const EdgeInsets.only(bottom: OasisSpace.md),
          child: Text('$title · ${orders.length}', style: OasisText.title),
        ),
      if (orders.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: OasisSpace.xl),
          child: Text(empty, style: OasisText.caption, textAlign: TextAlign.center),
        ),
      for (final o in orders)
        Padding(
          padding: const EdgeInsets.only(bottom: OasisSpace.md),
          child: _Ticket(
            order: o,
            late: isLate(o, prepMinutes, now),
            minutes: now.difference(o.placedAt).inMinutes,
            busy: busy.contains(o.id),
            onMove: onMove,
            onCancel: onCancel,
          ),
        ),
    ],
  );
}

class _Ticket extends StatelessWidget {
  const _Ticket({
    required this.order,
    required this.late,
    required this.minutes,
    required this.busy,
    required this.onMove,
    required this.onCancel,
  });
  final Future<void> Function(Order) onCancel;
  final Order order;
  final bool late;
  final int minutes;
  final bool busy;
  final Future<void> Function(Order, OrderStatus) onMove;

  @override
  Widget build(BuildContext context) {
    final (label, next) = switch (order.status) {
      OrderStatus.paid => ('Start cooking', OrderStatus.cooking),
      OrderStatus.cooking => ('Mark ready', OrderStatus.ready),
      _ => ('Served', OrderStatus.served),
    };
    return GlassCard(
      borderColor: late ? OasisColors.danger : (order.status == OrderStatus.ready ? OasisColors.accent : null),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('#${order.number}', style: OasisText.heading.copyWith(fontSize: 24))),
              Text(
                minutes < 1 ? 'now' : '$minutes min',
                style: OasisText.title.copyWith(fontSize: 15, color: late ? OasisColors.danger : null),
              ),
            ],
          ),
          Row(
            children: [
              Flexible(
                child: Text(
                  order.guestName ?? 'Guest',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: OasisText.caption.copyWith(fontSize: 14),
                ),
              ),
              const SizedBox(width: OasisSpace.sm),
              StatusPill(label: order.atCounter ? 'Counter' : 'App', tone: StatusTone.neutral),
              if (late) ...[
                const SizedBox(width: OasisSpace.xs),
                const StatusPill(label: 'Late', tone: StatusTone.danger),
              ],
            ],
          ),
          const SizedBox(height: OasisSpace.md),
          for (final l in order.lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 36, child: Text('${l.quantity}×', style: OasisText.title.copyWith(fontSize: 17))),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.name, style: OasisText.title.copyWith(fontSize: 17)),
                        // The guest's choice (a spice level): black on a gold tint, readable at a glance.
                        if (l.note != null)
                          Container(
                            margin: const EdgeInsets.only(top: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: OasisColors.goldTint,
                              borderRadius: BorderRadius.circular(OasisRadius.small),
                            ),
                            child: Text(l.note!, style: OasisText.title.copyWith(fontSize: 14)),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: OasisSpace.sm),
          Text('Placed ${clockTime(order.placedAt)}', style: OasisText.caption),
          const SizedBox(height: OasisSpace.md),
          OasisButton(
            label: label,
            style: order.status == OrderStatus.ready ? OasisButtonStyle.ghost : OasisButtonStyle.primary,
            loading: busy,
            onPressed: () => onMove(order, next),
          ),
          if (order.status != OrderStatus.ready)
            Center(
              child: OasisTextAction(label: "Can't make it", onPressed: () => onCancel(order)),
            ),
        ],
      ),
    );
  }
}
