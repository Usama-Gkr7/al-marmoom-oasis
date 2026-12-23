import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/admin.dart';
import '../../../core/widgets/page.dart';
import '../../staff/presentation/staff_widgets.dart';

/// The ranges the admin can pick; Custom opens a calendar.
enum AnalyticsRange {
  today('Today', 'yesterday'),
  yesterday('Yesterday', 'the day before'),
  week('Last 7 days', 'the 7 days before'),
  month('Last 30 days', 'the 30 days before'),
  year('Last 12 months', 'the year before'),
  custom('Custom', 'the period before');

  const AnalyticsRange(this.label, this.before);
  final String label;

  /// What the change is compared with, for example "vs yesterday".
  final String before;

  /// The first and last day of the range, ending today (custom uses the dates picked).
  ({DateTime from, DateTime to}) days(DateTime now) => switch (this) {
    AnalyticsRange.today || AnalyticsRange.custom => (from: now, to: now),
    AnalyticsRange.yesterday => (from: DateUtils.addDaysToDate(now, -1), to: DateUtils.addDaysToDate(now, -1)),
    AnalyticsRange.week => (from: DateUtils.addDaysToDate(now, -6), to: now),
    AnalyticsRange.month => (from: DateUtils.addDaysToDate(now, -29), to: now),
    AnalyticsRange.year => (from: DateUtils.addDaysToDate(now, -364), to: now),
  };
}

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
String _d(DateTime d) => '${d.day} ${_months[d.month - 1]}';
String _two(int n) => n.toString().padLeft(2, '0');
String _capital(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// The range written out: "Wed 23 Dec 2026", "17 Dec – 23 Dec 2026".
String rangeLabel(DateTime from, DateTime to) => DateUtils.isSameDay(from, to)
    ? '${_days[from.weekday - 1]} ${_d(from)} ${from.year}'
    : '${_d(from)}${from.year == to.year ? '' : ' ${from.year}'} – ${_d(to)} ${to.year}';

/// Sales, orders and top-ups for any range of days, compared with the period before, with the trend,
/// the best sellers, sales by area, top-ups by method and the busiest hours.
class AdminOverviewScreen extends ConsumerStatefulWidget {
  const AdminOverviewScreen({super.key});

  @override
  ConsumerState<AdminOverviewScreen> createState() => _AdminOverviewScreenState();
}

class _AdminOverviewScreenState extends ConsumerState<AdminOverviewScreen> {
  AnalyticsRange _range = AnalyticsRange.today;
  DateTimeRange? _custom;
  bool _table = false;

  /// The last report shown, kept on screen (faded) while a new range loads.
  RangeReport? _last;

  DateTime get _today => DateUtils.dateOnly(DateTime.now());

  /// What the change is measured against; today is compared with yesterday up to this time.
  String _vs(RangeReport r) => r.soFar && _range == AnalyticsRange.today ? 'this time yesterday' : _range.before;

  ({DateTime from, DateTime to}) get _days => switch ((_range, _custom)) {
    (AnalyticsRange.custom, final c?) => (from: DateUtils.dateOnly(c.start), to: DateUtils.dateOnly(c.end)),
    _ => _range.days(_today),
  };

  Future<void> _pick(AnalyticsRange r) async {
    if (r != AnalyticsRange.custom) return setState(() => _range = r);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2026),
      lastDate: _today,
      initialDateRange: _custom ?? DateTimeRange(start: DateUtils.addDaysToDate(_today, -6), end: _today),
      helpText: 'Pick the days to show',
      saveText: 'Show',
    );
    if (picked == null || !mounted) return;
    if (picked.end.difference(picked.start).inDays >= 400) {
      showOasisToast(context, title: 'Pick up to 400 days', icon: Icons.info_outline_rounded);
      return;
    }
    setState(() {
      _custom = picked;
      _range = AnalyticsRange.custom;
    });
  }

  @override
  Widget build(BuildContext context) {
    final days = _days;
    final report = ref.watch(adminRangeReportProvider(days));
    if (report.value case final fresh?) _last = fresh;
    final r = report.value ?? _last;
    final waiting = report.value == null;
    // Columns follow the room the content really has: a tablet in portrait has a side rail and
    // much less width than its screen suggests.
    final screen = MediaQuery.sizeOf(context).width;
    final content = math.min(
      OasisLayout.maxContent,
      screen - (OasisLayout.isWide(context) ? OasisLayout.sideNav + 2 * OasisLayout.widePadH : 2 * OasisSpace.screen),
    );
    final twoUp = content >= 900;
    final perRow = twoUp ? 5 : (content >= 560 ? 3 : 2);
    return OasisPage(
      maxWidth: OasisLayout.maxContent,
      children: [
        const StaffHeader(eyebrow: 'How the oasis is doing', title: 'Overview'),
        _RangePicker(selected: _range, onPick: _pick),
        const SizedBox(height: OasisSpace.sm),
        Text(rangeLabel(days.from, days.to), style: OasisText.caption),
        const SizedBox(height: OasisSpace.lg),
        if (r == null && report.hasError)
          ErrorView(
            message: failureMessage(report.error!),
            onRetry: () => ref.invalidate(adminRangeReportProvider(days)),
          )
        else if (r == null)
          const LoadingView(),
        if (r != null && waiting && report.hasError)
          Padding(
            padding: const EdgeInsets.only(bottom: OasisSpace.md),
            child: ErrorView(
              message: failureMessage(report.error!),
              onRetry: () => ref.invalidate(adminRangeReportProvider(days)),
            ),
          ),
        if (r != null)
          // A new range keeps the last charts in place, faded, until its numbers arrive; a quiet
          // refresh (a new order, the minute poll) keeps the numbers and does not fade.
          AnimatedOpacity(
            opacity: waiting ? 0.45 : 1,
            duration: OasisMotion.press,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (r.waitingSignOff > 0) ...[
                  _SignOffBanner(count: r.waitingSignOff),
                  const SizedBox(height: OasisSpace.md),
                ],
                EntryRise(
                  child: _SalesCard(
                    report: r,
                    before: _vs(r),
                    table: _table,
                    onTable: (v) => setState(() => _table = v),
                  ),
                ),
                const SizedBox(height: OasisSpace.md),
                _Kpis(report: r, before: _vs(r), perRow: perRow),
                const SizedBox(height: OasisSpace.md),
                if (twoUp)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _TopItems(report: r)),
                      const SizedBox(width: OasisSpace.md),
                      Expanded(child: _Areas(report: r)),
                    ],
                  )
                else ...[
                  _TopItems(report: r),
                  const SizedBox(height: OasisSpace.md),
                  _Areas(report: r),
                ],
                const SizedBox(height: OasisSpace.md),
                _Hours(report: r),
                const SizedBox(height: OasisSpace.lg),
                Text('Live now', style: OasisText.label),
                const SizedBox(height: OasisSpace.sm),
                Row(
                  children: [
                    for (final (i, (label, s)) in [
                      ('New', OrderStatus.paid),
                      ('Cooking', OrderStatus.cooking),
                      ('Ready', OrderStatus.ready),
                    ].indexed) ...[
                      if (i > 0) const SizedBox(width: OasisSpace.sm),
                      Expanded(
                        child: StatTile(label: label, value: '${r.live[s] ?? 0}'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _RangePicker extends StatelessWidget {
  const _RangePicker({required this.selected, required this.onPick});
  final AnalyticsRange selected;
  final ValueChanged<AnalyticsRange> onPick;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final r in AnalyticsRange.values)
          Padding(
            padding: const EdgeInsets.only(right: OasisSpace.sm),
            child: OasisChip(label: r.label, selected: r == selected, onTap: () => onPick(r)),
          ),
      ],
    ),
  );
}

class _SignOffBanner extends StatelessWidget {
  const _SignOffBanner({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) => GlassCard(
    onTap: () => context.go('/admin/money'),
    semanticLabel: 'Shifts waiting for sign-off',
    child: Row(
      children: [
        const Icon(Icons.fact_check_outlined, color: OasisColors.gold),
        const SizedBox(width: OasisSpace.md),
        Expanded(
          child: Text(
            '$count ${count == 1 ? 'shift is' : 'shifts are'} waiting for your sign-off',
            style: OasisText.title.copyWith(fontSize: 15),
          ),
        ),
        const Icon(Icons.chevron_right_rounded),
      ],
    ),
  );
}

/// "↑ 12% vs yesterday": an arrow and words, so the change never depends on colour alone.
class _Change extends StatelessWidget {
  const _Change({required this.now, required this.before, required this.vs, this.upIsGood = true});
  final int now;
  final int before;
  final String vs;
  final bool upIsGood;

  @override
  Widget build(BuildContext context) {
    final share = changeShare(now, before);
    if (share == null) {
      return Text(now == 0 ? 'Nothing yet' : 'New · none $vs', style: OasisText.caption.copyWith(fontSize: 12));
    }
    final pct = (share * 100).abs();
    final flat = pct < 0.5;
    final good = (share > 0) == upIsGood;
    final color = flat ? OasisColors.muted : (good ? OasisColors.success : OasisColors.danger);
    final amount = pct >= 10 ? '${pct.round()}%' : '${pct.toStringAsFixed(1)}%';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          flat ? Icons.remove_rounded : (share > 0 ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded),
          size: 14,
          color: color,
        ),
        const SizedBox(width: 2),
        Flexible(
          child: Text(
            flat ? 'Same as $vs' : '$amount vs $vs',
            style: OasisText.caption.copyWith(fontSize: 12, color: color, fontWeight: FontWeight.w600),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child, this.trailing});
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => GlassCard(
    padding: const EdgeInsets.all(OasisSpace.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: OasisText.label)),
            ?trailing,
          ],
        ),
        const SizedBox(height: OasisSpace.md),
        child,
      ],
    ),
  );
}

class _SalesCard extends StatelessWidget {
  const _SalesCard({required this.report, required this.before, required this.table, required this.onTable});
  final RangeReport report;
  final String before;
  final bool table;
  final ValueChanged<bool> onTable;

  String _label(DateTime t) => switch (report.bucket) {
    ReportBucket.hour => '${_two(t.hour)}:00',
    ReportBucket.day => _d(t),
    ReportBucket.month => "${_months[t.month - 1]} '${_two(t.year % 100)}",
  };

  String _title(DateTime t) => switch (report.bucket) {
    ReportBucket.hour => '${_two(t.hour)}:00 – ${_two((t.hour + 1) % 24)}:00',
    ReportBucket.day => '${_days[t.weekday - 1]} ${_d(t)}',
    ReportBucket.month => '${_months[t.month - 1]} ${t.year}',
  };

  @override
  Widget build(BuildContext context) {
    final t = report.totals, p = report.previous;
    final sales = t.walletSalesFils + t.cashSalesFils;
    final points = report.series;
    return _Card(
      title: 'Sales',
      trailing: OasisTextAction(label: table ? 'Show the chart' : 'Show as a table', onPressed: () => onTable(!table)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CountUpText(value: sales, format: Money.format, style: OasisText.display.copyWith(fontSize: 38)),
          const SizedBox(height: 2),
          Wrap(
            spacing: OasisSpace.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _Change(now: sales, before: p.walletSalesFils + p.cashSalesFils, vs: before),
              Text(
                'Wallet ${Money.format(t.walletSalesFils)} · Cash ${Money.format(t.cashSalesFils)}',
                style: OasisText.caption.copyWith(fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: OasisSpace.lg),
          if (table)
            _TrendTable(points: points, title: _title)
          else ...[
            TrendChart(
              // A running period's line stops now instead of falling to zero for the hours ahead.
              values: [
                for (final x in points)
                  if (!report.soFar || !x.at.isAfter(DateTime.now())) x.salesFils,
              ],
              previous: [for (final x in points) x.previousSalesFils],
              labels: [for (final x in points) _label(x.at)],
              tooltipTitles: [for (final x in points) _title(x.at)],
              // The axis keeps to short whole numbers; the readout and the table are exact.
              format: (v) => Money.format(v.round()),
              axisFormat: _axis,
              seriesName: 'Sales',
              previousName: _capital(before),
            ),
            const SizedBox(height: OasisSpace.sm),
            _Legend(before: before),
          ],
        ],
      ),
    );
  }

  static String _axis(num fils) {
    final aed = fils / 100;
    if (aed >= 1000) return '${(aed / 1000).toStringAsFixed(aed >= 10000 || aed % 1000 == 0 ? 0 : 1)}k';
    return '${aed.round()}';
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.before});
  final String before;

  @override
  Widget build(BuildContext context) {
    Widget key(Color c, String text, {bool dashed = false}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 16,
          child: dashed
              ? Row(
                  children: [
                    for (var i = 0; i < 3; i++) ...[
                      Container(width: 4, height: 2, color: c),
                      if (i < 2) const SizedBox(width: 2),
                    ],
                  ],
                )
              : Container(
                  height: 3,
                  decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2)),
                ),
        ),
        const SizedBox(width: 6),
        Text(text, style: OasisText.caption.copyWith(fontSize: 12)),
      ],
    );
    return Wrap(
      spacing: OasisSpace.lg,
      children: [key(OasisColors.gold, 'This period'), key(OasisColors.muted, _capital(before), dashed: true)],
    );
  }
}

class _TrendTable extends StatelessWidget {
  const _TrendTable({required this.points, required this.title});
  final List<TrendPoint> points;
  final String Function(DateTime) title;

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (final p in points)
        if (p.salesFils > 0 || p.orders > 0 || p.previousSalesFils > 0) p,
    ];
    if (rows.isEmpty) return Text('No sales in this range', style: OasisText.caption);
    Widget cell(String s, {bool head = false, TextAlign align = TextAlign.right}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Text(
        s,
        textAlign: align,
        style: (head ? OasisText.caption : OasisText.body).copyWith(
          fontSize: 13,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
    return Table(
      columnWidths: const {0: FlexColumnWidth(2)},
      children: [
        TableRow(
          children: [
            cell('When', head: true, align: TextAlign.left),
            cell('Sales', head: true),
            cell('Orders', head: true),
            cell('Before', head: true),
          ],
        ),
        for (final p in rows)
          TableRow(
            children: [
              cell(title(p.at), align: TextAlign.left),
              cell(Money.format(p.salesFils)),
              cell('${p.orders}'),
              cell(Money.format(p.previousSalesFils)),
            ],
          ),
      ],
    );
  }
}

class _Kpis extends StatelessWidget {
  const _Kpis({required this.report, required this.before, required this.perRow});
  final RangeReport report;
  final String before;
  final int perRow;

  @override
  Widget build(BuildContext context) {
    final t = report.totals, p = report.previous;
    final tiles = [
      _Kpi(label: 'Orders', value: t.orderCount, format: Money.group, before: p.orderCount, vs: before),
      _Kpi(
        label: 'Average order',
        value: t.averageOrderFils,
        format: Money.format,
        before: p.averageOrderFils,
        vs: before,
      ),
      _Kpi(
        label: 'Top-ups',
        value: t.cardTopUpsFils + t.cashTopUpsFils,
        format: Money.format,
        before: p.cardTopUpsFils + p.cashTopUpsFils,
        vs: before,
      ),
      _Kpi(label: 'Points issued', value: t.pointsIssued, format: Money.group, before: p.pointsIssued, vs: before),
      _Kpi(
        label: 'Refunds',
        value: t.refundsFils,
        format: Money.format,
        before: p.refundsFils,
        vs: before,
        upIsGood: false,
        note: t.cancelledCount == 0 ? null : '${t.cancelledCount} cancelled',
      ),
    ];
    return Column(
      children: [
        for (var i = 0; i < tiles.length; i += perRow)
          Padding(
            padding: const EdgeInsets.only(bottom: OasisSpace.sm),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // A last tile on its own takes the whole row.
                  for (var j = i; j < i + perRow && j < tiles.length; j++) ...[
                    if (j > i) const SizedBox(width: OasisSpace.sm),
                    Expanded(child: tiles[j]),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({
    required this.label,
    required this.value,
    required this.format,
    required this.before,
    required this.vs,
    this.upIsGood = true,
    this.note,
  });
  final String label;
  final int value;
  final String Function(int) format;
  final int before;
  final String vs;
  final bool upIsGood;
  final String? note;

  @override
  Widget build(BuildContext context) => GlassCard(
    padding: const EdgeInsets.all(OasisSpace.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: OasisText.caption),
        const SizedBox(height: 4),
        CountUpText(value: value, format: format, style: OasisText.number.copyWith(fontSize: 22)),
        const SizedBox(height: 4),
        _Change(now: value, before: before, vs: vs, upIsGood: upIsGood),
        if (note case final n?) Text(n, style: OasisText.caption.copyWith(fontSize: 12)),
      ],
    ),
  );
}

class _TopItems extends StatelessWidget {
  const _TopItems({required this.report});
  final RangeReport report;

  @override
  Widget build(BuildContext context) => _Card(
    title: 'Best sellers',
    child: RankedBars(
      empty: 'No sales in this range',
      bars: [
        for (final i in report.topItems)
          (label: i.label, value: Money.format(i.salesFils), amount: i.salesFils, detail: '${i.count} sold'),
      ],
    ),
  );
}

class _Areas extends StatelessWidget {
  const _Areas({required this.report});
  final RangeReport report;

  @override
  Widget build(BuildContext context) {
    final m = report.topUpsByMethod;
    final methods = [
      ('Card', m['card'] ?? 0),
      ('Cash at the counter', m['cash'] ?? 0),
      ('Test (no card)', m['test'] ?? 0),
    ].where((x) => x.$2 > 0).toList()..sort((a, b) => b.$2.compareTo(a.$2));
    return _Card(
      title: 'Sales by area',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RankedBars(
            empty: 'No sales in this range',
            bars: [
              for (final a in report.byArea)
                (
                  label: a.label,
                  value: Money.format(a.salesFils),
                  amount: a.salesFils,
                  detail: '${a.count} ${a.count == 1 ? 'order' : 'orders'}',
                ),
            ],
          ),
          const SizedBox(height: OasisSpace.lg),
          Text('Top-ups by method', style: OasisText.label),
          const SizedBox(height: OasisSpace.xs),
          RankedBars(
            empty: 'No top-ups in this range',
            bars: [for (final (l, v) in methods) (label: l, value: Money.format(v), amount: v, detail: null)],
          ),
        ],
      ),
    );
  }
}

class _Hours extends StatelessWidget {
  const _Hours({required this.report});
  final RangeReport report;

  @override
  Widget build(BuildContext context) {
    final h = report.peakHours.length == 24 ? report.peakHours : List.filled(24, 0);
    return _Card(
      title: 'Busiest hours',
      child: ColumnBars(
        values: h,
        labels: [for (var i = 0; i < 24; i++) _two(i)],
        describe: (i) => '${_two(i)}:00 – ${_two((i + 1) % 24)}:00 · ${h[i]} ${h[i] == 1 ? 'order' : 'orders'}',
      ),
    );
  }
}
