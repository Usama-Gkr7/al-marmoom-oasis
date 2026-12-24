import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../../../core/providers/staff.dart';
import '../../../core/widgets/cancel_order_sheet.dart';
import '../../../core/widgets/page.dart';
import 'qr_scan_panel.dart';
import 'staff_widgets.dart';

/// Paid ride and henna tickets per activity, in line order. Call the next guest (ready), then
/// finish (served). A scanned ticket QR (the order id) jumps to that ticket.
class RidesScreen extends ConsumerStatefulWidget {
  const RidesScreen({super.key});

  @override
  ConsumerState<RidesScreen> createState() => _RidesScreenState();
}

class _RidesScreenState extends ConsumerState<RidesScreen> {
  String? _activity;
  final _busy = <String>{};

  Future<void> _move(Order o, OrderStatus to) async {
    setState(() => _busy.add(o.id));
    try {
      await ref.read(staffRepositoryProvider).setStatus(o.id, to);
    } on AppFailure catch (e) {
      if (mounted) showFailure(context, e);
    } finally {
      if (mounted) setState(() => _busy.remove(o.id));
    }
  }

  void _scanTicket(List<Order> orders) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheet) => Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.viewInsetsOf(sheet).bottom),
      child: QrScanPanel(
        hint: "Point the camera at the guest's ride ticket",
        onCode: (code) {
          final found = orders.where((o) => o.id == code && o.type == OrderType.activity).firstOrNull;
          Navigator.of(sheet).pop();
          if (found == null) {
            showFailure(context, const ValidationFailure('No paid ticket matches this code.'));
          } else {
            setState(() => _activity = found.lines.first.itemId);
            showOasisToast(context, title: 'Ticket #${found.number}', message: found.status.description);
          }
        },
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final acts = ref.watch(activitiesProvider).value ?? const <Activity>[];
    final orders = ref.watch(staffOrdersProvider);
    final all = orders.value ?? const <Order>[];
    // Until staff pick one, open the first activity with someone waiting.
    final selected =
        _activity ?? (acts.where((a) => stationQueue(all, a.id).isNotEmpty).firstOrNull ?? acts.firstOrNull)?.id;
    final queue = selected == null ? const <Order>[] : stationQueue(all, selected);
    return Scaffold(
      body: OasisPage(
        title: 'Ride & henna list',
        showBack: true,
        bottomPadding: 120,
        children: [
          Wrap(
            spacing: OasisSpace.sm,
            runSpacing: OasisSpace.sm,
            children: [
              for (final a in acts)
                OasisChip(label: a.name, selected: a.id == selected, onTap: () => setState(() => _activity = a.id)),
            ],
          ),
          const SizedBox(height: OasisSpace.lg),
          if (orders.hasError && !orders.hasValue)
            ErrorView(message: failureMessage(orders.error!), onRetry: () => ref.invalidate(staffOrdersProvider)),
          if (orders.hasValue && queue.isEmpty)
            const EmptyState(
              icon: Icons.event_seat_outlined,
              title: 'No one waiting',
              message: 'Paid tickets for this activity appear here in line order.',
            ),
          for (final (i, o) in queue.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: OasisSpace.sm),
              child: _TicketRow(
                order: o,
                place: i + 1,
                busy: _busy.contains(o.id),
                onAction: () => _move(o, o.status == OrderStatus.ready ? OrderStatus.served : OrderStatus.ready),
                onCancel: () => cancelOrderWithReason(
                  context,
                  o,
                  (reason, note) => ref.read(staffRepositoryProvider).cancel(o.id, reason: reason, note: note),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(OasisSpace.screen, OasisSpace.sm, OasisSpace.screen, OasisSpace.lg),
        child: OasisButton(
          label: 'Scan ride ticket',
          icon: Icons.qr_code_scanner_rounded,
          onPressed: () => _scanTicket(all),
        ),
      ),
    );
  }
}

class _TicketRow extends StatelessWidget {
  const _TicketRow({
    required this.order,
    required this.place,
    required this.busy,
    required this.onAction,
    required this.onCancel,
  });
  final VoidCallback onCancel;
  final Order order;
  final int place;
  final bool busy;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final riding = order.status == OrderStatus.ready;
    final line = order.lines.first;
    final unit = line.unitName ?? 'rider';
    final fg = riding ? OasisColors.onInk : OasisColors.ink;
    return Container(
      padding: const EdgeInsets.all(OasisSpace.md),
      decoration: BoxDecoration(
        color: riding ? OasisColors.black : OasisColors.surface,
        borderRadius: BorderRadius.circular(OasisRadius.card),
        border: Border.all(color: riding ? OasisColors.accent : OasisColors.line),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: riding ? OasisColors.accent : OasisColors.goldTint,
            child: Text('$place', style: OasisText.title.copyWith(fontSize: 14, color: OasisColors.black)),
          ),
          const SizedBox(width: OasisSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (riding) Text('Called', style: OasisText.caption.copyWith(color: OasisColors.onInk)),
                Text(
                  '#${order.number} · ${order.guestName ?? 'Guest'}',
                  style: OasisText.title.copyWith(fontSize: 15, color: fg),
                ),
                Text(
                  '${line.quantity} ${line.quantity == 1 ? unit : '${unit}s'}'
                  '${line.minutes == null ? '' : ' · ${line.minutes} min'}',
                  style: OasisText.caption.copyWith(color: riding ? OasisColors.onInkMuted : null),
                ),
              ],
            ),
          ),
          // Only a ticket not yet called can be cancelled (refunded at once).
          if (!riding) ...[
            OasisIconButton(icon: Icons.close_rounded, semanticLabel: 'Cancel ticket', onPressed: onCancel),
            const SizedBox(width: OasisSpace.sm),
          ],
          OasisButton(
            label: riding ? 'Finish' : 'Call',
            expand: false,
            style: riding ? OasisButtonStyle.gold : OasisButtonStyle.primary,
            loading: busy,
            onPressed: onAction,
          ),
        ],
      ),
    );
  }
}
