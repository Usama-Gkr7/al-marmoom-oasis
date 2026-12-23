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

/// Count the drawer note by note. The server adds it up, compares it with the expected cash and
/// keeps the difference for an admin to review in the admin panel.
class EndShiftScreen extends ConsumerStatefulWidget {
  const EndShiftScreen({super.key});

  @override
  ConsumerState<EndShiftScreen> createState() => _EndShiftScreenState();
}

class _EndShiftScreenState extends ConsumerState<EndShiftScreen> {
  final Map<int, int> _counts = {};
  bool _busy = false;
  Shift? _done;

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      final done = await ref.read(staffRepositoryProvider).endShift(counts: Map.of(_counts));
      if (mounted) setState(() => _done = done);
    } on AppFailure catch (e) {
      if (mounted) showFailure(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final done = _done;
    if (done != null) {
      return _Submitted(
        shift: done,
        onNext: () {
          // Back to a clean Shift tab for the next shift, and Home offers to start one.
          setState(() {
            _done = null;
            _counts.clear();
          });
          ref.invalidate(currentShiftProvider);
          context.go('/staff');
        },
      );
    }
    final shift = ref.watch(currentShiftProvider);
    return shift.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (e, _) => Scaffold(
        body: ErrorView(message: failureMessage(e), onRetry: () => ref.invalidate(currentShiftProvider)),
      ),
      data: (s) => s == null
          ? Scaffold(
              body: SafeArea(
                child: Center(
                  child: Padding(
                    // Bottom space for the nav bar, so it sits in the middle of what is visible.
                    padding: const EdgeInsets.fromLTRB(OasisSpace.screen, 0, OasisSpace.screen, 96),
                    child: EmptyState(
                      icon: Icons.schedule_rounded,
                      title: 'No shift open',
                      message: 'Start a shift on Home to take cash and orders.',
                      actionLabel: 'Start a shift',
                      onAction: () => context.go('/staff'),
                    ),
                  ),
                ),
              ),
            )
          : _count(s),
    );
  }

  Widget _count(Shift s) {
    final name = ref.watch(sessionProvider.select((x) => x.profile?.firstName ?? ''));
    final counted = drawerTotal(_counts);
    return OasisPage(
      children: [
        const StaffHeader(eyebrow: 'Count the drawer', title: 'End shift'),
        Text('${s.station.label} · since ${clockTime(s.startedAt)} · $name', style: OasisText.caption),
        const SizedBox(height: OasisSpace.md),
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: OasisSpace.lg, vertical: OasisSpace.sm),
          child: Column(
            children: [
              for (final d in drawerDenominations)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          d >= 500 ? '${Money.format(d)} notes' : '${Money.format(d)} coins',
                          style: OasisText.body,
                        ),
                      ),
                      QuantityStepper(
                        value: _counts[d] ?? 0,
                        min: 0,
                        max: 10000,
                        compact: true,
                        unit: 'piece',
                        onChanged: (v) => setState(() => v == 0 ? _counts.remove(d) : _counts[d] = v),
                      ),
                      SizedBox(
                        width: 84,
                        child: Text(
                          Money.format(d * (_counts[d] ?? 0)),
                          textAlign: TextAlign.right,
                          style: OasisText.title.copyWith(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: OasisSpace.md),
        _Counted(counted: counted),
        const SizedBox(height: OasisSpace.xl),
        OasisButton(label: 'Send to the admin to sign off', loading: _busy, onPressed: _submit),
      ],
    );
  }
}

/// Blind count: staff see only what they counted; the admin compares it with the expected cash.
class _Counted extends StatelessWidget {
  const _Counted({required this.counted});
  final int counted;

  @override
  Widget build(BuildContext context) => GlassCard(
    child: Row(
      children: [
        Expanded(child: Text('Counted', style: OasisText.title)),
        Text(Money.format(counted), style: OasisText.title.copyWith(fontSize: 16)),
      ],
    ),
  );
}

class _Submitted extends StatelessWidget {
  const _Submitted({required this.shift, required this.onNext});
  final Shift shift;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => OasisPage(
    children: [
      const SizedBox(height: OasisSpace.xxl),
      EmptyState(
        icon: Icons.verified_outlined,
        title: 'Shift sent for sign-off',
        message:
            '${shift.station.label} · ${clockTime(shift.startedAt)}–${clockTime(shift.endedAt ?? DateTime.now())}. '
            'An admin reviews the count in the admin panel.',
      ),
      _Counted(counted: shift.countedFils ?? 0),
      const SizedBox(height: OasisSpace.xl),
      OasisButton(label: 'Done', onPressed: onNext),
    ],
  );
}
