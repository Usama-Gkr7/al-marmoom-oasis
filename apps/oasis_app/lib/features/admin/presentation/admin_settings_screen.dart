import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/admin.dart';
import '../../../core/providers/providers.dart';
import '../../../core/providers/session.dart';
import '../../../core/widgets/page.dart';
import '../../staff/presentation/staff_widgets.dart';
import 'admin_widgets.dart';

/// The limits and timers the business changes without an app release, then this device's account.
class AdminSettingsScreen extends ConsumerWidget {
  const AdminSettingsScreen({super.key});

  /// Friendly names, in the order shown; any other setting follows with its own description.
  static const _labels = {
    'cash_top_up_manager_above_fils': 'Largest cash top-up by staff',
    'wallet_pin_above_fils': 'Wallet PIN above',
    'food_prep_minutes': 'Usual food prep time',
    'late_order_warning_minutes': 'Kitchen late warning after',
    'ride_skip_minutes': 'Ride skip after',
    'points_per_aed': 'Points per AED',
    'bonus_credit_expiry_days': 'Bonus credit expires after',
    'test_top_ups_enabled': 'Test top-ups (no card)',
    'wallet_max_balance_fils': 'Most a wallet can hold',
    'top_up_min_fils': 'Smallest top-up',
    'top_up_max_fils': 'Largest top-up',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(adminSettingsProvider);
    // VAT is set by law, not by the oasis.
    final list = [...?settings.value?.where((s) => s.key != 'vat_percent')]
      ..sort((a, b) => _order(a.key).compareTo(_order(b.key)));
    final email = ref.watch(sessionProvider.select((s) => s.profile?.email ?? ''));
    return OasisPage(
      children: [
        const StaffHeader(eyebrow: 'Limits and timers', title: 'Settings'),
        if (settings.isLoading && settings.value == null && !settings.hasError) const LoadingView(),
        if (settings.hasError)
          ErrorView(message: failureMessage(settings.error!), onRetry: () => ref.invalidate(adminSettingsProvider)),
        if (list.isNotEmpty)
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: OasisSpace.md, vertical: OasisSpace.xs),
            child: Column(
              children: [for (final s in list) _SettingRow(setting: s, label: _labels[s.key])],
            ),
          ),
        const SizedBox(height: OasisSpace.xl),
        Text('This device', style: OasisText.label),
        const SizedBox(height: OasisSpace.sm),
        Text('Signed in as $email', style: OasisText.body),
        const SizedBox(height: OasisSpace.md),
        SignOutButton(message: 'You are signed in as $email.'),
      ],
    );
  }

  static int _order(String key) {
    final i = _labels.keys.toList().indexOf(key);
    return i < 0 ? 999 : i;
  }
}

/// The value as the admin reads it: AED for money, minutes, days, on or off.
String settingValueLabel(AppSetting s) => switch (s.key) {
  _ when s.isMoney => Money.format(s.value.toInt()),
  'test_top_ups_enabled' => s.value == 0 ? 'Off' : 'On',
  final k when k.endsWith('_minutes') => '${s.value} min',
  final k when k.endsWith('_days') => '${s.value} days',
  _ => '${s.value}',
};

class _SettingRow extends ConsumerWidget {
  const _SettingRow({required this.setting, this.label});
  final AppSetting setting;
  final String? label;

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final s = setting;
    final name = label ?? s.description;
    num? value;
    if (s.key == 'test_top_ups_enabled') {
      final on = s.value != 0;
      final yes = await showOasisConfirm(
        context,
        title: on ? 'Turn test top-ups off?' : 'Turn test top-ups on?',
        message: on
            ? 'Guests can then add money with a card only.'
            : 'Anyone with the app can then add money without paying. Use it for testing only.',
        confirmLabel: on ? 'Turn off' : 'Turn on',
        cancelLabel: 'Keep it',
        icon: Icons.science_outlined,
      );
      if (!yes) return;
      value = on ? 0 : 1;
    } else if (s.isMoney) {
      final a = await showAmountSheet(context, title: name, message: s.description, confirmLabel: 'Save');
      value = a?.fils;
    } else {
      final a = await showAmountSheet(
        context,
        title: name,
        message: s.description,
        confirmLabel: 'Save',
        plainNumber: true,
      );
      value = a == null ? null : a.fils ~/ 100;
    }
    if (value == null || !context.mounted) return;
    if (await runAdminAction(
          context,
          () => ref.read(adminRepositoryProvider).saveSetting(s.key, value!),
          done: '$name saved',
        ) &&
        context.mounted) {
      ref.invalidate(adminSettingsProvider);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Pressable(
    onTap: () => _edit(context, ref),
    semanticLabel: 'Change ${label ?? setting.description}',
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: OasisSpace.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label ?? setting.key, style: OasisText.title.copyWith(fontSize: 15)),
                Text(
                  [
                    if (setting.description.isNotEmpty) setting.description,
                    if (setting.sample) 'Sample, not decided',
                  ].join(' · '),
                  style: OasisText.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: OasisSpace.sm),
          Text(settingValueLabel(setting), style: OasisText.title.copyWith(fontSize: 15)),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    ),
  );
}
