import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

/// Asks why an order cannot be made: one reason from its list (food, ride or henna) and an optional short note. Says what
/// happens to the money before staff confirm. Returns null when they keep the order.
Future<({String reason, String? note})?> showCancelOrderSheet(BuildContext context, Order order) =>
    showModalBottomSheet<({String reason, String? note})>(
      context: context,
      // Above the tab bar, not inside the tab.
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: OasisColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(OasisRadius.hero))),
      builder: (_) => _CancelSheet(order: order),
    );

/// The whole cancel step for a staff or kitchen screen: ask, call [cancel], then confirm or explain.
Future<void> cancelOrderWithReason(
  BuildContext context,
  Order order,
  Future<void> Function(String reason, String? note) cancel,
) async {
  final answer = await showCancelOrderSheet(context, order);
  if (answer == null || !context.mounted) return;
  try {
    await cancel(answer.reason, answer.note);
    if (!context.mounted) return;
    showOasisToast(
      context,
      title: '#${order.number} cancelled',
      message: order.paidInCash ? 'Hand ${Money.format(order.totalFils)} back to the guest' : 'Refunded to the wallet',
    );
  } on AppFailure catch (e) {
    if (!context.mounted) return;
    showOasisToast(context, title: 'Not cancelled', message: e.message, icon: Icons.error_outline_rounded);
  }
}

class _CancelSheet extends StatefulWidget {
  const _CancelSheet({required this.order});
  final Order order;

  @override
  State<_CancelSheet> createState() => _CancelSheetState();
}

class _CancelSheetState extends State<_CancelSheet> {
  String? _reason;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.order;
    final food = o.type == OrderType.food;
    final money = o.paidInCash
        ? 'Hand ${Money.format(o.totalFils)} cash back to the guest. It comes off the drawer total.'
        : '${Money.format(o.totalFils)} goes back to ${o.guestName ?? 'the guest'}\'s wallet at once, '
              'and they get a message.';
    return Padding(
      padding: EdgeInsets.fromLTRB(
        OasisSpace.xl,
        OasisSpace.xl,
        OasisSpace.xl,
        OasisSpace.xl + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Cancel #${o.number}?', style: OasisText.heading.copyWith(fontSize: 22)),
          const SizedBox(height: OasisSpace.xs),
          Text(o.lines.map((l) => '${l.quantity}× ${l.name}').join(', '), style: OasisText.caption),
          const SizedBox(height: OasisSpace.lg),
          Text(food ? 'Why can it not be made?' : 'Why is it cancelled?', style: OasisText.label),
          const SizedBox(height: OasisSpace.sm),
          Wrap(
            spacing: OasisSpace.sm,
            runSpacing: OasisSpace.sm,
            children: [
              for (final r in cancelReasonsFor(o))
                OasisChip(label: r, selected: r == _reason, onTap: () => setState(() => _reason = r)),
            ],
          ),
          const SizedBox(height: OasisSpace.md),
          OasisTextField(
            label: 'Note (optional)',
            controller: _note,
            hint: food ? 'For example: lamb finished' : 'For example: horses resting in the heat',
            inputFormatters: [LengthLimitingTextInputFormatter(120)],
          ),
          const SizedBox(height: OasisSpace.md),
          GoldTintCard(
            padding: const EdgeInsets.all(OasisSpace.md),
            child: Text(money, style: OasisText.body),
          ),
          const SizedBox(height: OasisSpace.lg),
          OasisButton(label: 'Keep the order', onPressed: () => Navigator.of(context).pop()),
          const SizedBox(height: OasisSpace.sm),
          Center(
            child: Pressable(
              onTap: _reason == null
                  ? null
                  : () =>
                        Navigator.of(context)
                            .pop((reason: _reason!, note: _note.text.trim().isEmpty ? null : _note.text.trim())),
              semanticLabel: 'Cancel the order',
              child: SizedBox(
                height: 48,
                child: Center(
                  child: Text(
                    _reason == null ? 'Pick a reason to cancel' : 'Cancel the order',
                    style: OasisText.title.copyWith(
                      fontSize: 15,
                      color: _reason == null ? OasisColors.muted : OasisColors.danger,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
