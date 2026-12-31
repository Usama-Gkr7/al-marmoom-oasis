import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

/// One wallet history row.
class LedgerRow extends StatelessWidget {
  const LedgerRow({super.key, required this.entry});
  final LedgerEntry entry;

  @override
  Widget build(BuildContext context) {
    final incoming = entry.amountFils > 0;
    final icon = switch (entry.kind) {
      LedgerKind.card => Icons.credit_card_rounded,
      LedgerKind.cash => Icons.payments_outlined,
      LedgerKind.bonus => Icons.card_giftcard_rounded,
      LedgerKind.order => Icons.receipt_long_rounded,
      LedgerKind.refund => Icons.account_balance_wallet_outlined,
    };
    final t = TimeOfDay.fromDateTime(entry.at);
    // One screen-reader item per line, not the whole history as one.
    return Semantics(
      container: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: GlassCard(
          radius: OasisRadius.row,
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              PorcelainTile(icon: icon),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entry.title, style: OasisText.title.copyWith(fontSize: 14)),
                    Text(
                      '${entry.detail} · ${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}',
                      style: OasisText.caption.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              Text(
                '${incoming ? '+' : '−'}${Money.format(entry.amountFils.abs())}',
                style: OasisText.number.copyWith(fontSize: 15, color: incoming ? OasisColors.success : OasisColors.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
