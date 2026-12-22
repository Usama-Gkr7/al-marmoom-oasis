import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/session.dart';
import '../../../core/providers/staff.dart';
import '../../../core/widgets/page.dart';
import 'staff_widgets.dart';

/// Who is signed in on this device, and signing out (a shared tablet at the counter).
class StaffAccountScreen extends ConsumerWidget {
  const StaffAccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(sessionProvider).profile;
    final shift = ref.watch(currentShiftProvider).value;
    return OasisPage(
      children: [
        const StaffHeader(eyebrow: 'This device', title: 'Account'),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(profile?.fullName ?? '', style: OasisText.title),
              Text(profile?.email ?? '', style: OasisText.caption),
              const SizedBox(height: OasisSpace.sm),
              Text(
                shift == null ? 'No shift open' : 'On shift at ${shift.station.label}',
                style: OasisText.caption.copyWith(fontSize: 14),
              ),
            ],
          ),
        ),
        const SizedBox(height: OasisSpace.md),
        if (shift != null)
          Text('Signing out keeps your shift open. End it on the Shift tab when you finish.', style: OasisText.caption),
        const SizedBox(height: OasisSpace.xl),
        OasisButton(
          label: 'Sign out',
          icon: Icons.logout_rounded,
          style: OasisButtonStyle.ghost,
          onPressed: () async {
            try {
              await ref.read(sessionProvider.notifier).signOut();
              if (context.mounted) context.go('/sign-in');
            } on AppFailure catch (e) {
              if (context.mounted) showFailure(context, e);
            }
          },
        ),
      ],
    );
  }
}
