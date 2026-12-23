import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/session.dart';
import '../../../core/providers/staff.dart';
import '../../../core/widgets/page.dart';
import 'staff_widgets.dart';

/// Who is signed in on this device, and signing out (a shared tablet at the counter or in the
/// kitchen). The kitchen has no shifts, so it leaves them out.
class StaffAccountScreen extends ConsumerWidget {
  const StaffAccountScreen({super.key, this.withShift = true});
  final bool withShift;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(sessionProvider).profile;
    final shift = withShift ? ref.watch(currentShiftProvider).value : null;
    return OasisPage(
      children: [
        const StaffHeader(eyebrow: 'This device', title: 'Account'),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(profile?.fullName ?? '', style: OasisText.title),
              const SizedBox(height: OasisSpace.sm),
              Text('Signed in with', style: OasisText.caption),
              Text(profile?.email ?? '', style: OasisText.body),
              if (withShift) ...[
                const SizedBox(height: OasisSpace.sm),
                Text(
                  shift == null ? 'No shift open' : 'On shift at ${shift.station.label}',
                  style: OasisText.caption.copyWith(fontSize: 14),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: OasisSpace.md),
        if (shift != null)
          Text('Signing out keeps your shift open. End it on the Shift tab when you finish.', style: OasisText.caption),
        const SizedBox(height: OasisSpace.xl),
        SignOutButton(
          message: shift == null
              ? 'You are signed in as ${profile?.email ?? ''}.'
              : 'Your shift at ${shift.station.label} stays open. End it on the Shift tab when you finish.',
        ),
      ],
    );
  }
}
