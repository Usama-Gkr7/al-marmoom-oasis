import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/format/dates.dart';
import '../../../core/providers/providers.dart';
import '../../../core/widgets/page.dart';
import 'staff_widgets.dart';

/// What this staff member took on one day, newest first, with the day's totals.
final staffHistoryProvider = FutureProvider.autoDispose.family<StaffHistory, DateTime>(
  (ref, day) => ref.watch(staffRepositoryProvider).history(day),
);

/// Cash top-ups and counter orders the staff member took, day by day: time, guest, amount.
class StaffHistoryScreen extends ConsumerStatefulWidget {
  const StaffHistoryScreen({super.key, this.ordersFirst = false});
  final bool ordersFirst;

  @override
  ConsumerState<StaffHistoryScreen> createState() => _StaffHistoryScreenState();
}

class _StaffHistoryScreenState extends ConsumerState<StaffHistoryScreen> {
  late DateTime _day = DateUtils.dateOnly(DateTime.now());
  late int _tab = widget.ordersFirst ? 1 : 0;

  bool get _today => DateUtils.isSameDay(_day, DateTime.now());

  void _move(int days) => setState(() => _day = DateUtils.addDaysToDate(_day, days));

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(staffHistoryProvider(_day));
    final h = history.value;
    return OasisPage(
      title: 'My history',
      showBack: true,
      children: [
        Row(
          children: [
            OasisIconButton(icon: Icons.chevron_left_rounded, semanticLabel: 'Day before', onPressed: () => _move(-1)),
            Expanded(
              child: Text(_today ? 'Today' : _dayLabel(_day), textAlign: TextAlign.center, style: OasisText.title),
            ),
            if (_today)
              const SizedBox(width: 44)
            else
              OasisIconButton(icon: Icons.chevron_right_rounded, semanticLabel: 'Next day', onPressed: () => _move(1)),
          ],
        ),
        const SizedBox(height: OasisSpace.md),
        if (h != null) _Totals(history: h),
        const SizedBox(height: OasisSpace.md),
        SegmentedTabs(
          labels: ['Cash top-ups · ${h?.topUps.length ?? 0}', 'Counter orders · ${h?.orders.length ?? 0}'],
          index: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
        const SizedBox(height: OasisSpace.md),
        if (history.isLoading && h == null) const LoadingView(),
        if (history.hasError && h == null)
          ErrorView(message: failureMessage(history.error!), onRetry: () => ref.invalidate(staffHistoryProvider(_day))),
        if (h != null && _tab == 0 && h.topUps.isEmpty)
          const EmptyState(
            icon: Icons.payments_outlined,
            title: 'No cash top-ups',
            message: 'Cash you add shows here.',
          ),
        if (h != null && _tab == 1 && h.orders.isEmpty)
          const EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No counter orders',
            message: 'Orders you take for guests show here.',
          ),
        if (h != null && _tab == 0)
          for (final t in h.topUps)
            _Row(time: t.at, name: t.guestName, email: t.guestEmail, amount: t.amountFils, detail: 'Cash top-up'),
        if (h != null && _tab == 1)
          for (final o in h.orders)
            _Row(
              time: o.order.placedAt,
              name: o.order.guestName ?? 'Guest',
              email: o.guestEmail,
              amount: o.order.totalFils,
              detail:
                  '#${o.order.number} · ${o.order.paidInCash ? 'Cash' : 'Wallet'} · '
                  '${o.order.lines.map((l) => '${l.quantity}× ${l.name}').join(', ')}',
            ),
      ],
    );
  }
}

class _Totals extends StatelessWidget {
  const _Totals({required this.history});
  final StaffHistory history;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(OasisSpace.lg),
    decoration: BoxDecoration(
      gradient: OasisGradients.black,
      borderRadius: BorderRadius.circular(OasisRadius.card),
      border: Border.all(color: OasisColors.gold),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Cash you took', style: OasisText.caption.copyWith(color: OasisColors.onInkMuted)),
        Text(
          Money.format(history.topUpsFils + history.cashOrdersFils),
          style: OasisText.display.copyWith(color: OasisColors.onInk, fontSize: 30),
        ),
        const SizedBox(height: OasisSpace.sm),
        Text(
          'Top-ups ${Money.format(history.topUpsFils)} · Cash orders ${Money.format(history.cashOrdersFils)}'
          ' · Wallet orders ${Money.format(history.walletOrdersFils)}',
          style: OasisText.caption.copyWith(color: OasisColors.goldLight),
        ),
      ],
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({required this.time, required this.name, required this.amount, required this.detail, this.email});
  final DateTime time;
  final String name;
  final String? email;
  final int amount;
  final String detail;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: OasisSpace.sm),
    child: GlassCard(
      padding: const EdgeInsets.all(OasisSpace.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 52, child: Text(clockTime(time), style: OasisText.title.copyWith(fontSize: 14))),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: OasisText.title.copyWith(fontSize: 15)),
                if (email != null) Text(email!, maxLines: 1, overflow: TextOverflow.ellipsis, style: OasisText.caption),
                Text(detail, maxLines: 2, overflow: TextOverflow.ellipsis, style: OasisText.caption),
              ],
            ),
          ),
          const SizedBox(width: OasisSpace.sm),
          Text(Money.format(amount), style: OasisText.title.copyWith(fontSize: 15)),
        ],
      ),
    ),
  );
}

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
String _dayLabel(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';
