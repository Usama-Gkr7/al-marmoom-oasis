import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/admin.dart';
import '../../../core/providers/providers.dart';
import '../../../core/widgets/cancel_order_sheet.dart';
import '../../../core/format/dates.dart';
import '../../../core/widgets/day_stepper.dart';
import '../../../core/widgets/page.dart';
import '../../staff/presentation/staff_widgets.dart';
import 'admin_widgets.dart';

/// One day of money for finance: totals, shifts to sign off, top-ups, orders and refunds.
class AdminMoneyScreen extends ConsumerStatefulWidget {
  const AdminMoneyScreen({super.key});

  @override
  ConsumerState<AdminMoneyScreen> createState() => _AdminMoneyScreenState();
}

class _AdminMoneyScreenState extends ConsumerState<AdminMoneyScreen> {
  late DateTime _day = DateUtils.dateOnly(DateTime.now());
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final report = ref.watch(adminDayReportProvider(_day));
    final r = report.value;
    return OasisPage(
      maxWidth: OasisLayout.maxContent,
      children: [
        const StaffHeader(eyebrow: 'Top-ups, sales and shifts', title: 'Money'),
        Row(
          children: [
            Expanded(
              child: DayStepper(day: _day, onChanged: (d) => setState(() => _day = d)),
            ),
            OasisIconButton(
              icon: Icons.refresh_rounded,
              semanticLabel: 'Refresh',
              onPressed: () => ref.invalidate(adminDayReportProvider(_day)),
            ),
          ],
        ),
        const SizedBox(height: OasisSpace.md),
        if (report.hasError && r == null)
          ErrorView(message: failureMessage(report.error!), onRetry: () => ref.invalidate(adminDayReportProvider(_day)))
        else if (r == null)
          const LoadingView(),
        if (r != null) ...[
          _Totals(totals: r.totals),
          const SizedBox(height: OasisSpace.lg),
          SegmentedTabs(
            labels: [
              'Shifts · ${r.shifts.length}',
              'Top-ups · ${r.topUps.length}',
              'Orders · ${r.orders.length}',
              'Refunds · ${r.refunds.length}',
            ],
            index: _tab,
            onChanged: (i) => setState(() => _tab = i),
          ),
          const SizedBox(height: OasisSpace.md),
          ...switch (_tab) {
            0 => _shifts(r),
            1 => _lines(r.topUps, 'No top-ups this day'),
            2 => _orders(r),
            _ => _lines(r.refunds, 'No refunds this day'),
          },
        ],
      ],
    );
  }

  List<Widget> _shifts(DayReport r) => r.shifts.isEmpty
      ? [
          const EmptyState(
            icon: Icons.schedule_rounded,
            title: 'No shifts',
            message: 'No one started a shift this day.',
          ),
        ]
      : [
          // Keyed, so a half-typed note stays with its own shift when another one is signed off.
          Column(
            children: [
              for (final s in r.shifts)
                Padding(
                  key: ValueKey(s.id),
                  padding: const EdgeInsets.only(bottom: OasisSpace.sm),
                  child: _ShiftCard(
                    shift: s,
                    day: _day,
                    onSignedOff: () => ref.invalidate(adminDayReportProvider(_day)),
                  ),
                ),
            ],
          ),
        ];

  List<Widget> _lines(List<ReportMoneyLine> lines, String empty) => lines.isEmpty
      ? [EmptyState(icon: Icons.receipt_long_outlined, title: empty, message: 'Pick another day with the arrows.')]
      : [
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: OasisSpace.md, vertical: OasisSpace.sm),
            child: Column(
              children: [
                for (final l in lines)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.guest, style: OasisText.title.copyWith(fontSize: 15)),
                              Text(
                                [
                                  clockTime(l.at),
                                  l.kindLabel,
                                  if (l.by case final by?) 'by $by',
                                  ?l.guestEmail,
                                ].join(' · '),
                                style: OasisText.caption,
                              ),
                              if (l.reference case final ref? when ref.isNotEmpty && l.kind == 'refund')
                                Text(ref, style: OasisText.caption),
                            ],
                          ),
                        ),
                        Text(Money.format(l.amountFils), style: OasisText.title.copyWith(fontSize: 15)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ];

  List<Widget> _orders(DayReport r) => r.orders.isEmpty
      ? [
          const EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No orders',
            message: 'Pick another day with the arrows.',
          ),
        ]
      : [
          for (final o in r.orders)
            Padding(
              padding: const EdgeInsets.only(bottom: OasisSpace.sm),
              child: GlassCard(
                padding: const EdgeInsets.all(OasisSpace.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '#${o.order.number} · ${o.order.guestName ?? 'Guest'}',
                            style: OasisText.title.copyWith(fontSize: 15),
                          ),
                        ),
                        Text(Money.format(o.order.totalFils), style: OasisText.title.copyWith(fontSize: 15)),
                      ],
                    ),
                    Text(
                      [
                        clockTime(o.order.placedAt),
                        o.order.paidInCash ? 'Cash' : 'Wallet',
                        o.order.status.label,
                        if (o.placedBy case final by?) 'taken by $by',
                      ].join(' · '),
                      style: OasisText.caption,
                    ),
                    Text(o.order.lines.map((l) => '${l.quantity}× ${l.name}').join(', '), style: OasisText.caption),
                    if (o.order.cancelReason case final reason?)
                      Text(
                        'Cancelled: $reason${o.order.cancelNote == null ? '' : ' · ${o.order.cancelNote}'}',
                        style: OasisText.caption.copyWith(color: OasisColors.danger),
                      ),
                    if (o.order.status == OrderStatus.paid || o.order.status == OrderStatus.cooking)
                      Align(
                        alignment: Alignment.centerRight,
                        child: OasisTextAction(
                          label: 'Cancel order',
                          onPressed: () => cancelOrderWithReason(context, o.order, (reason, note) async {
                            await ref.read(adminRepositoryProvider).cancel(o.order.id, reason: reason, note: note);
                            if (mounted) ref.invalidate(adminDayReportProvider(_day));
                          }),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ];
}

class _Totals extends StatelessWidget {
  const _Totals({required this.totals});
  final DayTotals totals;

  @override
  Widget build(BuildContext context) => GlassCard(
    child: Column(
      children: [
        InfoRow('Card and test top-ups', Money.format(totals.cardTopUpsFils)),
        InfoRow('Cash top-ups', Money.format(totals.cashTopUpsFils)),
        const Divider(height: 20),
        InfoRow('Wallet sales', Money.format(totals.walletSalesFils)),
        InfoRow('Cash sales', Money.format(totals.cashSalesFils)),
        InfoRow('Orders', '${totals.orderCount} · average ${Money.format(totals.averageOrderFils)}'),
        const Divider(height: 20),
        InfoRow('Refunds', Money.format(totals.refundsFils)),
        if (totals.cashHandedBackFils > 0)
          InfoRow('Cash handed back by an admin', Money.format(totals.cashHandedBackFils)),
        InfoRow('Cancelled', '${totals.cancelledCount} · ${Money.format(totals.cancelledFils)}'),
        InfoRow('Points issued', Money.group(totals.pointsIssued)),
      ],
    ),
  );
}

/// A shift with its drawer count: expected, counted and the difference, and the sign-off.
class _ShiftCard extends ConsumerStatefulWidget {
  const _ShiftCard({required this.shift, required this.day, required this.onSignedOff});
  final Shift shift;

  /// The day on screen; an older shift waiting for sign-off shows its own date.
  final DateTime day;
  final VoidCallback onSignedOff;

  @override
  ConsumerState<_ShiftCard> createState() => _ShiftCardState();
}

class _ShiftCardState extends ConsumerState<_ShiftCard> {
  final _note = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _signOff() async {
    setState(() => _busy = true);
    final note = _note.text.trim();
    final ok = await runAdminAction(
      context,
      () => ref.read(adminRepositoryProvider).signOffShift(widget.shift.id, note: note.isEmpty ? null : note),
      done: 'Shift signed off',
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) widget.onSignedOff();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.shift;
    final diff = s.differenceFils;
    final status = switch (s.status) {
      ShiftStatus.open => ('On shift now', StatusTone.warning),
      ShiftStatus.submitted => ('Waiting for sign-off', StatusTone.danger),
      ShiftStatus.approved => ('Signed off', StatusTone.success),
    };
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${s.staffName ?? 'Staff'} · ${s.station.label}',
                  style: OasisText.title.copyWith(fontSize: 16),
                ),
              ),
              StatusPill(label: status.$1, tone: status.$2),
            ],
          ),
          Text(
            '${DateUtils.isSameDay(s.startedAt, widget.day) ? '' : '${dayLabel(s.startedAt)} · '}'
            '${clockTime(s.startedAt)} – ${s.endedAt == null ? 'now' : clockTime(s.endedAt!)}'
            ' · ${s.orderCount} counter ${s.orderCount == 1 ? 'order' : 'orders'}',
            style: OasisText.caption,
          ),
          const SizedBox(height: OasisSpace.sm),
          InfoRow('Opening float', Money.format(s.openingFils)),
          InfoRow('Cash top-ups (${s.cashTopUpCount})', Money.format(s.cashTopUpsFils)),
          InfoRow('Cash orders (${s.cashOrderCount})', Money.format(s.cashOrdersFils)),
          InfoRow('Wallet orders', Money.format(s.walletOrdersFils)),
          const Divider(height: 20),
          InfoRow('Expected in drawer', s.expectedFils == null ? '–' : Money.format(s.expectedFils!)),
          InfoRow('Counted', s.countedFils == null ? 'Not counted yet' : Money.format(s.countedFils!)),
          if (diff != null)
            InfoRow(
              'Difference',
              diff == 0 ? 'Exact' : '${diff < 0 ? 'Short' : 'Over'} ${Money.format(diff.abs())}',
              strong: true,
              color: diff < 0 ? OasisColors.danger : null,
            ),
          if (s.status == ShiftStatus.approved) ...[
            const SizedBox(height: OasisSpace.sm),
            Text(
              'Signed off by ${s.signedOffByName ?? 'an admin'}'
              '${s.signedOffAt == null ? '' : ' at ${clockTime(s.signedOffAt!)}'}'
              '${s.signOffNote == null ? '' : ' · ${s.signOffNote}'}',
              style: OasisText.caption,
            ),
          ],
          if (s.status == ShiftStatus.submitted) ...[
            const SizedBox(height: OasisSpace.md),
            OasisTextField(
              label: 'Note (optional)',
              controller: _note,
              hint: diff != null && diff != 0 ? 'Why the drawer is short or over' : 'For the records',
              inputFormatters: [LengthLimitingTextInputFormatter(200)],
            ),
            const SizedBox(height: OasisSpace.md),
            OasisButton(label: 'Sign off the shift', loading: _busy, onPressed: _signOff),
          ],
        ],
      ),
    );
  }
}
