import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/format/dates.dart';
import '../../../core/providers/providers.dart';
import '../../../core/providers/session.dart';
import '../../../core/providers/staff.dart';
import '../../../core/widgets/page.dart';
import 'staff_widgets.dart';

/// Staff home: the start-shift form until a shift is open, then the shift card, live counts and
/// the four daily jobs.
class StaffHomeScreen extends ConsumerWidget {
  const StaffHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shift = ref.watch(currentShiftProvider);
    return shift.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (e, _) => Scaffold(
        body: ErrorView(message: failureMessage(e), onRetry: () => ref.invalidate(currentShiftProvider)),
      ),
      data: (s) => s == null ? const _StartShift() : _ShiftHome(shift: s),
    );
  }
}

class _ShiftHome extends ConsumerWidget {
  const _ShiftHome({required this.shift});
  final Shift shift;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(staffOrdersProvider).value ?? const <Order>[];
    final today = DateTime.now();
    final todays = orders.where((o) => DateUtils.isSameDay(o.placedAt, today)).length;
    final board = handOverBoard(orders);
    final waiting = orders.where((o) => o.type == OrderType.activity && o.status == OrderStatus.paid).length;
    return OasisPage(
      maxWidth: OasisLayout.maxContent,
      children: [
        StaffHeader(eyebrow: '${_weekday(today)} ${today.day} ${_month(today)}', title: shift.station.label),
        _ShiftCard(shift: shift),
        const SizedBox(height: OasisSpace.md),
        _Grid(
          children: [
            StatTile(label: 'Orders today', value: '$todays'),
            StatTile(label: 'Ready to hand over', value: '${board.ready.length}', highlight: board.ready.isNotEmpty),
            StatTile(label: 'Cash top-ups', value: '${shift.cashTopUpCount}'),
            StatTile(label: 'Waiting in queues', value: '$waiting'),
          ],
        ),
        const SizedBox(height: OasisSpace.md),
        GlassCard(
          onTap: () => context.push('/staff/history'),
          semanticLabel: 'My history',
          padding: const EdgeInsets.all(OasisSpace.md),
          child: Row(
            children: [
              const BrandIcon(Icons.history_rounded, color: OasisColors.gold),
              const SizedBox(width: OasisSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('My history', style: OasisText.title.copyWith(fontSize: 15)),
                    Text('Cash top-ups and counter orders, day by day', style: OasisText.caption),
                  ],
                ),
              ),
              BrandIcon(Icons.chevron_right_rounded, color: OasisColors.muted),
            ],
          ),
        ),
        const SizedBox(height: OasisSpace.md),
        _Grid(
          children: [
            ActionTile(
              icon: Icons.qr_code_scanner_rounded,
              label: 'Scan guest QR',
              dark: true,
              onTap: () => context.push('/staff/scan'),
            ),
            ActionTile(icon: Icons.payments_outlined, label: 'Cash top-up', onTap: () => context.go('/staff/cash')),
            ActionTile(
              icon: Icons.restaurant_rounded,
              label: 'Manual order',
              onTap: () => context.push('/staff/order'),
            ),
            ActionTile(
              icon: Icons.list_alt_rounded,
              label: 'Ride & henna list',
              onTap: () => context.push('/staff/rides'),
            ),
          ],
        ),
      ],
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final cols = c.maxWidth > 640 ? 4 : 2;
      final w = (c.maxWidth - OasisSpace.md * (cols - 1)) / cols;
      return Wrap(
        spacing: OasisSpace.md,
        runSpacing: OasisSpace.md,
        children: [for (final child in children) SizedBox(width: w, child: child)],
      );
    },
  );
}

/// The black shift card: when it started, the opening float and the cash that should be in the drawer.
class _ShiftCard extends StatelessWidget {
  const _ShiftCard({required this.shift});
  final Shift shift;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(OasisSpace.xl),
    decoration: BoxDecoration(
      gradient: OasisGradients.black,
      borderRadius: BorderRadius.circular(OasisRadius.hero),
      border: Border.all(color: OasisColors.gold),
      boxShadow: OasisShadows.hero,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Shift since ${clockTime(shift.startedAt)}',
                style: OasisText.caption.copyWith(color: OasisColors.onInkMuted),
              ),
            ),
            Text(
              'Opening ${Money.format(shift.openingFils)}',
              style: OasisText.caption.copyWith(color: OasisColors.onInkMuted),
            ),
          ],
        ),
        const SizedBox(height: OasisSpace.md),
        // Blind count: staff never see the expected drawer total; the admin compares it at sign-off.
        Text('Counter orders this shift', style: OasisText.caption.copyWith(color: OasisColors.onInkMuted)),
        Text('${shift.orderCount}', style: OasisText.display.copyWith(color: OasisColors.onInk, fontSize: 34)),
        const SizedBox(height: OasisSpace.sm),
        Text(
          '${shift.cashTopUpCount} cash ${shift.cashTopUpCount == 1 ? 'top-up' : 'top-ups'}'
          ' · ${shift.cashOrderCount} cash ${shift.cashOrderCount == 1 ? 'order' : 'orders'}',
          style: OasisText.caption.copyWith(color: OasisColors.goldLight),
        ),
      ],
    ),
  );
}

/// Pick the station and count the opening cash; every cash top-up and order then belongs to this shift.
class _StartShift extends ConsumerStatefulWidget {
  const _StartShift();

  @override
  ConsumerState<_StartShift> createState() => _StartShiftState();
}

class _StartShiftState extends ConsumerState<_StartShift> {
  Station _station = Station.cafe;
  final _cash = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _cash.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final aed = int.tryParse(_cash.text.trim());
    if (aed == null) {
      showFailure(context, const ValidationFailure('Enter the opening cash in dirhams, 0 if the drawer is empty.'));
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(staffRepositoryProvider).startShift(station: _station, openingFils: Money.aed(aed));
      ref.invalidate(currentShiftProvider);
    } on AppFailure catch (e) {
      if (mounted) showFailure(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = ref.watch(sessionProvider.select((s) => s.profile?.firstName ?? ''));
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good morning' : (hour < 17 ? 'Good afternoon' : 'Good evening');
    return OasisPage(
      children: [
        const Align(alignment: Alignment.centerLeft, child: OasisLogoMark(size: 34)),
        const SizedBox(height: OasisSpace.lg),
        Text('$greeting, $name', style: OasisText.h1),
        const SizedBox(height: 4),
        Text('Start your shift to take cash and orders', style: OasisText.caption.copyWith(fontSize: 14)),
        const SizedBox(height: OasisSpace.xxl),
        Text('Where are you working?', style: OasisText.label),
        const SizedBox(height: OasisSpace.sm),
        _Grid(
          children: [
            for (final s in Station.values)
              Semantics(
                selected: s == _station,
                child: GlassCard(
                  onTap: () => setState(() => _station = s),
                  semanticLabel: s.label,
                  borderColor: s == _station ? OasisColors.gold : null,
                  padding: const EdgeInsets.all(OasisSpace.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BrandIcon(stationIcon(s), color: OasisColors.gold),
                      const SizedBox(height: OasisSpace.md),
                      Text(s.label, style: OasisText.title.copyWith(fontSize: 15)),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: OasisSpace.xl),
        OasisTextField(
          label: 'Opening cash in drawer',
          controller: _cash,
          prefixText: 'AED ',
          hint: '500',
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(5)],
          onSubmitted: (_) => _start(),
        ),
        const SizedBox(height: OasisSpace.sm),
        Text('Count the notes and coins before you start', style: OasisText.caption),
        const SizedBox(height: OasisSpace.xxl),
        OasisButton(label: 'Start shift', icon: Icons.arrow_forward_rounded, loading: _busy, onPressed: _start),
      ],
    );
  }
}

IconData stationIcon(Station s) => switch (s) {
  Station.cafe => Icons.restaurant_rounded,
  Station.camel => Icons.landscape_outlined,
  Station.stables => Icons.pets_rounded,
  Station.henna => Icons.back_hand_outlined,
};

const _weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
String _weekday(DateTime d) => _weekdays[d.weekday - 1];
String _month(DateTime d) => _months[d.month - 1];
