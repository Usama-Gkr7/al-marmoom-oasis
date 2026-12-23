import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/format/dates.dart';
import '../../../core/providers/providers.dart';
import '../../../core/widgets/page.dart';
import '../../staff/presentation/staff_widgets.dart';
import 'kitchen_board_screen.dart';

/// Every food order placed on a day, served, cancelled or still going.
final kitchenHistoryProvider = FutureProvider.autoDispose.family<List<Order>, DateTime>((ref, day) {
  // Read again whenever any order changes (served, cancelled, new), so the list is always current.
  ref.watch(kitchenOrdersProvider);
  return ref.watch(kitchenRepositoryProvider).history(day);
});

/// The kitchen's order history: any day, searchable by order number or guest, with what happened
/// to each order (served, cancelled and why, or still in progress).
class KitchenHistoryScreen extends ConsumerStatefulWidget {
  const KitchenHistoryScreen({super.key});

  @override
  ConsumerState<KitchenHistoryScreen> createState() => _KitchenHistoryScreenState();
}

class _KitchenHistoryScreenState extends ConsumerState<KitchenHistoryScreen> {
  late DateTime _day = DateUtils.dateOnly(DateTime.now());
  String _query = '';
  int _filter = 0;
  final _search = TextEditingController();

  bool get _today => DateUtils.isSameDay(_day, DateTime.now());

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(kitchenHistoryProvider(_day));
    final all = history.value ?? const <Order>[];
    final served = all.where((o) => o.status == OrderStatus.served).length;
    final cancelled = all.where((o) => o.status == OrderStatus.cancelled).length;
    final shown = matchingOrders(all, _query).where((o) {
      return switch (_filter) {
        1 => o.status == OrderStatus.served,
        2 => o.status == OrderStatus.cancelled,
        _ => true,
      };
    }).toList();
    return OasisPage(
      maxWidth: OasisLayout.maxContent,
      children: [
        Text('Every order of the day', style: OasisText.caption),
        Semantics(header: true, child: Text('History', style: OasisText.heading)),
        const SizedBox(height: OasisSpace.md),
        Row(
          children: [
            OasisIconButton(
              icon: Icons.chevron_left_rounded,
              semanticLabel: 'Day before',
              onPressed: () => setState(() => _day = DateUtils.addDaysToDate(_day, -1)),
            ),
            Expanded(
              child: Text(
                _today ? 'Today' : '${_day.day}/${_day.month}/${_day.year}',
                textAlign: TextAlign.center,
                style: OasisText.title,
              ),
            ),
            if (_today)
              const SizedBox(width: 44)
            else
              OasisIconButton(
                icon: Icons.chevron_right_rounded,
                semanticLabel: 'Next day',
                onPressed: () => setState(() => _day = DateUtils.addDaysToDate(_day, 1)),
              ),
          ],
        ),
        const SizedBox(height: OasisSpace.md),
        OasisTextField(
          label: 'Find an order',
          showLabel: false,
          controller: _search,
          hint: 'Order number or guest name',
          icon: Icons.search_rounded,
          onChanged: (v) => setState(() => _query = v),
        ),
        const SizedBox(height: OasisSpace.md),
        SegmentedTabs(
          labels: ['All · ${all.length}', 'Served · $served', 'Cancelled · $cancelled'],
          index: _filter,
          onChanged: (i) => setState(() => _filter = i),
        ),
        const SizedBox(height: OasisSpace.md),
        if (history.isLoading && !history.hasValue) const LoadingView(),
        if (history.hasError && !history.hasValue)
          ErrorView(
            message: failureMessage(history.error!),
            onRetry: () => ref.invalidate(kitchenHistoryProvider(_day)),
          ),
        if (history.hasValue && shown.isEmpty)
          EmptyState(
            icon: Icons.receipt_long_outlined,
            title: _query.isEmpty ? 'No orders' : 'No order matches',
            message: _query.isEmpty ? 'Orders placed on this day show here.' : 'Try the order number, like A214.',
          ),
        for (final o in shown)
          Padding(
            padding: const EdgeInsets.only(bottom: OasisSpace.sm),
            child: GlassCard(
              padding: const EdgeInsets.all(OasisSpace.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 52,
                    child: Text(clockTime(o.placedAt), style: OasisText.title.copyWith(fontSize: 14)),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('#${o.number} · ${o.guestName ?? 'Guest'}', style: OasisText.title.copyWith(fontSize: 15)),
                        Text(
                          o.lines
                              .map((l) => '${l.quantity}× ${l.name}${l.note == null ? '' : ' (${l.note})'}')
                              .join(', '),
                          style: OasisText.caption,
                        ),
                        if (o.status == OrderStatus.cancelled)
                          Text(
                            'Cancelled: ${o.cancelReason ?? ''}${o.cancelNote == null ? '' : ' · ${o.cancelNote}'}',
                            style: OasisText.caption.copyWith(color: OasisColors.danger),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: OasisSpace.sm),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(Money.format(o.totalFils), style: OasisText.title.copyWith(fontSize: 14)),
                      const SizedBox(height: 4),
                      StatusPill(
                        label: o.status.label,
                        tone: switch (o.status) {
                          OrderStatus.cancelled => StatusTone.danger,
                          OrderStatus.served => StatusTone.success,
                          _ => StatusTone.warning,
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
