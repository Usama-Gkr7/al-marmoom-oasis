import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/admin.dart';
import '../../../core/providers/providers.dart';
import '../../../core/providers/session.dart';
import '../../../core/widgets/ledger_row.dart';
import '../../../core/widgets/page.dart';
import '../../staff/presentation/staff_widgets.dart';
import 'admin_widgets.dart';

/// One user: their role, their wallet, cash above the staff limit, a refund, points, and recent activity.
class AdminUserScreen extends ConsumerWidget {
  const AdminUserScreen({super.key, required this.userId});
  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(adminUserProvider(userId));
    final d = detail.value;
    return OasisPage(
      title: d?.user.displayName ?? 'User',
      showBack: true,
      children: [
        if (detail.isLoading && d == null && !detail.hasError) const LoadingView(),
        if (detail.hasError && d == null)
          ErrorView(message: failureMessage(detail.error!), onRetry: () => ref.invalidate(adminUserProvider(userId))),
        if (d != null) ..._body(context, ref, d),
      ],
    );
  }

  List<Widget> _body(BuildContext context, WidgetRef ref, AdminUserDetail d) {
    final u = d.user;
    final me = ref.watch(sessionProvider.select((s) => s.profile?.id)) == u.id;
    final admin = ref.read(adminRepositoryProvider);
    void reload() {
      if (!context.mounted) return;
      ref.invalidate(adminUserProvider(userId));
      ref.invalidate(adminUsersProvider);
    }

    Future<void> setRole(UserType t) async {
      if (t == u.userType) return;
      final yes = await showOasisConfirm(
        context,
        title: 'Make ${u.displayName} ${roleLabel(t).toLowerCase()}?',
        message: 'Their app switches to the ${roleLabel(t).toLowerCase()} screens at once.',
        confirmLabel: 'Change the role',
        cancelLabel: 'Keep it',
        icon: Icons.badge_outlined,
      );
      if (!yes || !context.mounted) return;
      if (await runAdminAction(context, () => admin.setUserType(u.id, t), done: 'Now ${roleLabel(t).toLowerCase()}')) {
        reload();
      }
    }

    Future<void> addCash() async {
      final a = await showAmountSheet(
        context,
        title: 'Add cash',
        message: 'Cash ${u.displayName} handed to you. It goes into their wallet at once and they get a message.',
        confirmLabel: 'Add to the wallet',
        wholeDirhams: true,
      );
      if (a == null || !context.mounted) return;
      final what = 'cash:${u.id}:${a.fils}';
      if (await runAdminAction(
        context,
        () => admin.cashTopUp(userId: u.id, amountFils: a.fils, idempotencyKey: adminKey(what)),
        done: '${Money.format(a.fils)} added',
      )) {
        adminKeyDone(what);
        reload();
      }
    }

    Future<void> refund() async {
      final a = await showAmountSheet(
        context,
        title: 'Refund',
        message: 'Takes the guest\'s own money out of the wallet, to hand back. Bonus credit is never refunded.',
        confirmLabel: 'Refund',
        hold: true,
        askReason: true,
        maxFils: u.paidFils,
      );
      if (a == null || !context.mounted) return;
      final what = 'refund:${u.id}:${a.fils}';
      if (await runAdminAction(
        context,
        () => admin.refund(userId: u.id, amountFils: a.fils, reason: a.reason, idempotencyKey: adminKey(what)),
        done: '${Money.format(a.fils)} refunded',
      )) {
        adminKeyDone(what);
        reload();
      }
    }

    Future<void> changePoints({required bool add}) async {
      final a = await showAmountSheet(
        context,
        title: add ? 'Add points' : 'Remove points',
        message: add
            ? 'Points go to ${u.displayName} at once and count towards their tier. Every change is recorded.'
            : 'Takes points back from ${u.displayName}, for example ones added by mistake. Every change is recorded.',
        confirmLabel: add ? 'Add points' : 'Remove points',
        plainNumber: true,
        askReason: true,
        valueLabel: 'Points',
        reasonHint: add ? 'For example: welcome gift, sorry for the wait' : 'For example: added by mistake',
        maxFils: add ? 100000000 : u.points * 100,
      );
      if (a == null || !context.mounted) return;
      final points = (add ? 1 : -1) * (a.fils ~/ 100);
      final what = 'points:${u.id}:$points';
      if (await runAdminAction(
        context,
        () => admin.adjustPoints(userId: u.id, points: points, reason: a.reason, idempotencyKey: adminKey(what)),
        done: add ? '${Money.group(points)} points added' : '${Money.group(-points)} points removed',
      )) {
        adminKeyDone(what);
        reload();
      }
    }

    // Type the total you want (for example 500 for Gold, 1,500 for Platinum); the app sends the difference.
    Future<void> setPoints() async {
      final a = await showAmountSheet(
        context,
        title: 'Set points',
        message: '${u.displayName} has ${Money.group(u.points)} points. Enter the new total. Every change is recorded.',
        confirmLabel: 'Set points',
        plainNumber: true,
        askReason: true,
        valueLabel: 'New total',
        reasonHint: 'For example: correcting a mistake',
        maxFils: 100000000,
      );
      if (a == null || !context.mounted) return;
      final target = a.fils ~/ 100;
      final change = target - u.points;
      if (change == 0) return;
      final what = 'points:${u.id}:$change';
      if (await runAdminAction(
        context,
        () => admin.adjustPoints(userId: u.id, points: change, reason: a.reason, idempotencyKey: adminKey(what)),
        done: 'Now ${Money.group(target)} points',
      )) {
        adminKeyDone(what);
        reload();
      }
    }

    return [
      GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(u.email, style: OasisText.body),
            if (u.mobile case final m? when m.isNotEmpty) Text(m, style: OasisText.caption),
            const SizedBox(height: OasisSpace.md),
            Text('Role', style: OasisText.label),
            const SizedBox(height: OasisSpace.sm),
            Wrap(
              spacing: OasisSpace.sm,
              runSpacing: OasisSpace.sm,
              children: [
                // Your own role is shown, not offered: the last admin can never lock everyone out.
                for (final t in me ? [u.userType] : UserType.values)
                  OasisChip(label: roleLabel(t), selected: t == u.userType, onTap: () => setRole(t)),
              ],
            ),
            if (me) ...[
              const SizedBox(height: OasisSpace.sm),
              Text('You cannot change your own role. Ask another admin.', style: OasisText.caption),
            ],
          ],
        ),
      ),
      if (u.userType == UserType.guest) ...[
        const SizedBox(height: OasisSpace.md),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Wallet', style: OasisText.label),
              const SizedBox(height: OasisSpace.sm),
              InfoRow('Balance', Money.format(u.balanceFils), strong: true),
              InfoRow('Own money', Money.format(u.paidFils)),
              InfoRow('Bonus credit', Money.format(u.bonusFils)),
              InfoRow('Points', Money.group(u.points)),
              const SizedBox(height: OasisSpace.md),
              Row(
                children: [
                  Expanded(
                    child: OasisButton(label: 'Add cash', icon: Icons.payments_outlined, onPressed: addCash),
                  ),
                  const SizedBox(width: OasisSpace.sm),
                  Expanded(
                    child: OasisButton(
                      label: 'Refund',
                      style: OasisButtonStyle.ghost,
                      onPressed: u.paidFils > 0 ? refund : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: OasisSpace.sm),
              Row(
                children: [
                  Expanded(
                    child: OasisButton(
                      label: 'Add points',
                      icon: Icons.star_outline_rounded,
                      style: OasisButtonStyle.ghost,
                      onPressed: () => changePoints(add: true),
                    ),
                  ),
                  const SizedBox(width: OasisSpace.sm),
                  Expanded(
                    child: OasisButton(
                      label: 'Remove points',
                      style: OasisButtonStyle.ghost,
                      onPressed: u.points > 0 ? () => changePoints(add: false) : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: OasisSpace.sm),
              OasisButton(
                label: 'Set points',
                icon: Icons.edit_outlined,
                style: OasisButtonStyle.ghost,
                onPressed: setPoints,
              ),
            ],
          ),
        ),
      ],
      if (d.ledger.isNotEmpty) ...[
        const SizedBox(height: OasisSpace.lg),
        Text('Wallet history', style: OasisText.label),
        const SizedBox(height: OasisSpace.sm),
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: OasisSpace.md, vertical: OasisSpace.xs),
          child: Column(children: [for (final e in d.ledger) LedgerRow(entry: e)]),
        ),
      ],
      if (d.orders.isNotEmpty) ...[
        const SizedBox(height: OasisSpace.lg),
        Text('Recent orders', style: OasisText.label),
        const SizedBox(height: OasisSpace.sm),
        for (final o in d.orders)
          InfoRow(
            '#${o.number} · ${o.lines.map((l) => '${l.quantity}× ${l.name}').join(', ')}',
            '${Money.format(o.totalFils)} · ${o.status.label}',
          ),
      ],
    ];
  }
}
