import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/admin.dart';
import '../../../core/widgets/page.dart';
import '../../staff/presentation/staff_widgets.dart';

/// Today at a glance: sales, top-ups, orders, points, live orders and shifts waiting for sign-off.
class AdminOverviewScreen extends ConsumerWidget {
  const AdminOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = DateUtils.dateOnly(DateTime.now());
    final report = ref.watch(adminDayReportProvider(today));
    final r = report.value;
    return OasisPage(
      maxWidth: OasisLayout.maxContent,
      children: [
        const StaffHeader(eyebrow: 'Today at the oasis', title: 'Overview'),
        if (report.isLoading && r == null) const LoadingView(),
        if (report.hasError && r == null)
          ErrorView(
            message: failureMessage(report.error!),
            onRetry: () => ref.invalidate(adminDayReportProvider(today)),
          ),
        if (r != null) ...[
          if (r.waitingSignOff > 0) ...[
            GlassCard(
              onTap: () => context.go('/admin/money'),
              semanticLabel: 'Shifts waiting for sign-off',
              child: Row(
                children: [
                  const Icon(Icons.fact_check_outlined, color: OasisColors.gold),
                  const SizedBox(width: OasisSpace.md),
                  Expanded(
                    child: Text(
                      '${r.waitingSignOff} ${r.waitingSignOff == 1 ? 'shift is' : 'shifts are'} waiting for your sign-off',
                      style: OasisText.title.copyWith(fontSize: 15),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
            const SizedBox(height: OasisSpace.md),
          ],
          _Grid(
            children: [
              StatTile(label: 'Wallet sales', value: Money.format(r.totals.walletSalesFils), highlight: true),
              StatTile(label: 'Cash sales', value: Money.format(r.totals.cashSalesFils)),
              StatTile(label: 'Top-ups', value: Money.format(r.totals.cardTopUpsFils + r.totals.cashTopUpsFils)),
              StatTile(label: 'Orders', value: Money.group(r.totals.orderCount)),
              StatTile(label: 'Average order', value: Money.format(r.totals.averageOrderFils)),
              StatTile(label: 'Points issued', value: Money.group(r.totals.pointsIssued)),
            ],
          ),
          const SizedBox(height: OasisSpace.lg),
          Text('Live now', style: OasisText.label),
          const SizedBox(height: OasisSpace.sm),
          _Grid(
            children: [
              StatTile(label: 'New', value: '${r.live[OrderStatus.paid] ?? 0}'),
              StatTile(label: 'Cooking', value: '${r.live[OrderStatus.cooking] ?? 0}'),
              StatTile(label: 'Ready', value: '${r.live[OrderStatus.ready] ?? 0}'),
            ],
          ),
          if (r.totals.cancelledCount > 0 || r.totals.refundsFils > 0) ...[
            const SizedBox(height: OasisSpace.lg),
            Text(
              '${r.totals.cancelledCount} cancelled (${Money.format(r.totals.cancelledFils)}) · '
              '${Money.format(r.totals.refundsFils)} refunded',
              style: OasisText.caption,
            ),
          ],
        ],
      ],
    );
  }
}

/// Stat tiles in rows of three on wide screens and two on phones.
class _Grid extends StatelessWidget {
  const _Grid({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final perRow = OasisLayout.isWide(context) ? 3 : 2;
    return Column(
      children: [
        for (var i = 0; i < children.length; i += perRow)
          Padding(
            padding: const EdgeInsets.only(bottom: OasisSpace.sm),
            child: Row(
              children: [
                for (var j = i; j < i + perRow; j++) ...[
                  if (j > i) const SizedBox(width: OasisSpace.sm),
                  Expanded(child: j < children.length ? children[j] : const SizedBox()),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
