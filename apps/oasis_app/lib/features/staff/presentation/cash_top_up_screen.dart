import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../../../core/providers/staff.dart';
import '../../../core/widgets/page.dart';
import 'staff_widgets.dart';

/// Enter the cash the guest handed over, with big keys or a quick amount. The server adds it to
/// their wallet, records who took it and refuses amounts over the limit (an admin adds those).
class CashTopUpScreen extends ConsumerStatefulWidget {
  const CashTopUpScreen({super.key, required this.guest});
  final GuestMatch guest;

  @override
  ConsumerState<CashTopUpScreen> createState() => _CashTopUpScreenState();
}

class _CashTopUpScreenState extends ConsumerState<CashTopUpScreen> {
  String _amount = '';
  bool _busy = false;
  ({int fils, int balance})? _done;
  // One key per amount typed, so a retry after a dropped connection never adds the cash twice.
  String _key = newIdempotencyKey();
  bool _tick = false;

  void _press(String key) => setState(() {
    final next = keypadPress(_amount, key);
    if (next != _amount) _key = newIdempotencyKey();
    _amount = next;
  });

  void _quick(int aed) => setState(() {
    _amount = '$aed';
    _key = newIdempotencyKey();
  });

  Future<void> _confirm() async {
    final fils = Money.aed(int.parse(_amount));
    setState(() => _busy = true);
    try {
      final balance = await ref
          .read(staffRepositoryProvider)
          .cashTopUp(guestId: widget.guest.id, amountFils: fils, idempotencyKey: _key);
      ref.invalidate(currentShiftProvider);
      if (!mounted) return;
      unawaited(HapticFeedback.mediumImpact());
      setState(() => _tick = true);
      await Future<void>.delayed(OasisMotion.doneBeat);
      if (!mounted) return;
      setState(() => _done = (fils: fils, balance: balance));
    } on AppFailure catch (e) {
      if (mounted) showFailure(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final done = _done;
    if (done != null) return _Added(guest: widget.guest, fils: done.fils, balance: done.balance);
    final fils = _amount.isEmpty ? 0 : Money.aed(int.parse(_amount));
    return OasisPage(
      title: 'Add cash',
      showBack: true,
      children: [
        GuestCard(guest: widget.guest),
        const SizedBox(height: OasisSpace.xl),
        Center(child: Text('Cash received', style: OasisText.caption)),
        Center(
          child: Semantics(
            liveRegion: true,
            child: Text(Money.format(fils), style: OasisText.display.copyWith(fontSize: 44)),
          ),
        ),
        if (widget.guest.balanceFils != null && fils > 0)
          Center(
            child: Text('New balance ${Money.format(widget.guest.balanceFils! + fils)}', style: OasisText.caption),
          ),
        const SizedBox(height: OasisSpace.lg),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: OasisSpace.sm,
          children: [
            for (final aed in const [100, 200, 300, 500])
              OasisChip(label: '$aed', selected: _amount == '$aed', onTap: () => _quick(aed)),
          ],
        ),
        const SizedBox(height: OasisSpace.lg),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
          ['', '0', '<'],
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: OasisSpace.sm),
            child: Row(
              children: [
                for (final k in row)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: OasisSpace.xs),
                      child: k.isEmpty ? const SizedBox(height: 56) : _Key(label: k, onTap: () => _press(k)),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: OasisSpace.md),
        OasisButton(
          label: fils == 0 ? 'Enter the amount' : 'Confirm ${Money.format(fils)} cash',
          loading: _busy,
          done: _tick,
          onPressed: fils == 0 ? null : _confirm,
        ),
        const SizedBox(height: OasisSpace.sm),
        Center(child: Text('Over AED 2,000 is added by an admin (sample limit)', style: OasisText.caption)),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    semanticLabel: label == '<' ? 'Delete' : label,
    child: Container(
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: OasisColors.surface,
        borderRadius: BorderRadius.circular(OasisRadius.button),
        border: Border.all(color: OasisColors.line),
      ),
      child: label == '<'
          ? BrandIcon(Icons.backspace_outlined, color: OasisColors.ink)
          : Text(label, style: OasisText.number.copyWith(fontSize: 24)),
    ),
  );
}

/// The confirmation after cash is added: the amount, who it went to and their new balance.
class _Added extends StatelessWidget {
  const _Added({required this.guest, required this.fils, required this.balance});
  final GuestMatch guest;
  final int fils;
  final int balance;

  @override
  Widget build(BuildContext context) => OasisPage(
    children: [
      const SizedBox(height: OasisSpace.xxl),
      Center(
        child: Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: OasisColors.black,
            shape: BoxShape.circle,
            border: Border.all(color: OasisColors.accent, width: 2),
          ),
          child: const BrandIcon(Icons.check_rounded, color: OasisColors.onInk, size: 44),
        ),
      ),
      const SizedBox(height: OasisSpace.xl),
      Semantics(
        liveRegion: true,
        child: Column(
          children: [
            Text('${Money.format(fils)} added', style: OasisText.h1, textAlign: TextAlign.center),
            const SizedBox(height: OasisSpace.sm),
            Text("to ${guest.fullName}'s wallet", style: OasisText.body, textAlign: TextAlign.center),
          ],
        ),
      ),
      const SizedBox(height: OasisSpace.xl),
      GlassCard(
        child: Row(
          children: [
            Expanded(child: Text('New balance', style: OasisText.caption.copyWith(fontSize: 14))),
            Text(Money.format(balance), style: OasisText.title),
          ],
        ),
      ),
      const SizedBox(height: OasisSpace.sm),
      Text('The guest gets a message on their phone too.', style: OasisText.caption, textAlign: TextAlign.center),
      const SizedBox(height: OasisSpace.xxl),
      OasisButton(label: 'Done', onPressed: () => context.canPop() ? context.pop() : context.go('/staff')),
    ],
  );
}
