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
    };
    final t = TimeOfDay.fromDateTime(entry.at);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        radius: OasisRadius.row,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: incoming ? OasisColors.ink.withValues(alpha: 0.07) : OasisColors.goldTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: BrandIcon(icon, size: 21, color: incoming ? OasisColors.ink : OasisColors.goldTextOnTint),
            ),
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
    );
  }
}
