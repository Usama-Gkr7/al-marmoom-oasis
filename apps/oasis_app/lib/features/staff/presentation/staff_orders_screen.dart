import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../../../core/providers/staff.dart';
import '../../../core/widgets/cancel_order_sheet.dart';
import '../../../core/widgets/page.dart';
import 'staff_widgets.dart';

/// Live food orders from the kitchen: ready ones first, one tap hands an order over and marks it served.
class StaffOrdersScreen extends ConsumerStatefulWidget {
  const StaffOrdersScreen({super.key});

  @override
  ConsumerState<StaffOrdersScreen> createState() => _StaffOrdersScreenState();
}

class _StaffOrdersScreenState extends ConsumerState<StaffOrdersScreen> {
  int _tab = 0;
  final _busy = <String>{};

  Future<void> _handOver(Order o) async {
    setState(() => _busy.add(o.id));
    try {
      await ref.read(staffRepositoryProvider).setStatus(o.id, OrderStatus.served);
      if (mounted) showOasisToast(context, title: 'Order #${o.number} handed over');
    } on AppFailure catch (e) {
      if (mounted) showFailure(context, e);
    } finally {
      if (mounted) setState(() => _busy.remove(o.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(staffOrdersProvider);
    final board = handOverBoard(orders.value ?? const []);
    final shown = [board.ready, board.kitchen, board.served][_tab];
    return OasisPage(
      maxWidth: OasisLayout.maxContent,
      children: [
        const StaffHeader(eyebrow: 'Live from the kitchen', title: 'Orders'),
        Align(
          alignment: Alignment.centerRight,
          child: OasisTextAction(
            label: 'My counter orders',
            onPressed: () => context.push('/staff/history?tab=orders'),
          ),
        ),
        SegmentedTabs(
          labels: [
            'Ready · ${board.ready.length}',
            'Kitchen · ${board.kitchen.length}',
            'Served · ${board.served.length}',
          ],
          index: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
        const SizedBox(height: OasisSpace.lg),
        if (orders.isLoading && !orders.hasValue) const LoadingView(),
        if (orders.hasError && !orders.hasValue)
          ErrorView(message: failureMessage(orders.error!), onRetry: () => ref.invalidate(staffOrdersProvider)),
        if (orders.hasValue && shown.isEmpty)
          EmptyState(
            icon: Icons.receipt_long_outlined,
            title: ['Nothing to hand over', 'The kitchen is clear', 'Nothing served yet today'][_tab],
            message: 'New orders appear here the moment they change.',
          ),
        for (final o in shown)
          Padding(
            padding: const EdgeInsets.only(bottom: OasisSpace.md),
            child: _OrderCard(
              order: o,
              busy: _busy.contains(o.id),
              onHandOver: o.status == OrderStatus.ready ? () => _handOver(o) : null,
              // Counter staff cancel only before cooking starts; after that the kitchen decides.
              onCancel: o.status == OrderStatus.paid
                  ? () => cancelOrderWithReason(
                      context,
                      o,
                      (reason, note) => ref.read(staffRepositoryProvider).cancel(o.id, reason: reason, note: note),
                    )
                  : null,
            ),
          ),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.busy, this.onHandOver, this.onCancel});
  final VoidCallback? onCancel;
  final Order order;
  final bool busy;
  final VoidCallback? onHandOver;

  @override
  Widget build(BuildContext context) {
    final mins = DateTime.now().difference(order.placedAt).inMinutes;
    return GlassCard(
      borderColor: onHandOver != null ? OasisColors.accent : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('#${order.number}', style: OasisText.heading.copyWith(fontSize: 24))),
              StatusPill(
                label: '${order.paidInCash ? 'Counter · cash' : 'Wallet'} · ${mins < 1 ? 'now' : '$mins min ago'}',
                tone: onHandOver != null ? StatusTone.warning : StatusTone.neutral,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(order.guestName ?? 'Guest', style: OasisText.title.copyWith(fontSize: 15)),
          Text(
            order.lines.map((l) => '${l.quantity}× ${l.name}${l.note == null ? '' : ' · ${l.note}'}').join(', '),
            style: OasisText.caption,
          ),
          if (onHandOver != null) ...[
            const SizedBox(height: OasisSpace.md),
            OasisButton(label: 'Hand over', icon: Icons.check_rounded, loading: busy, onPressed: onHandOver),
          ] else ...[
            const SizedBox(height: OasisSpace.sm),
            Row(
              children: [
                Expanded(child: Text(order.status.description, style: OasisText.caption)),
                if (onCancel != null) OasisTextAction(label: 'Cancel order', onPressed: onCancel!),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
