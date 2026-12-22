import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../../../core/providers/staff.dart';
import '../../../core/widgets/page.dart';
import 'qr_scan_panel.dart';
import 'staff_widgets.dart';

/// Scan the guest's My QR: shows who it is and their wallet, then take an order or add cash.
/// The code is good for one order and a couple of minutes, which proves the guest is here.
class ScanGuestScreen extends ConsumerStatefulWidget {
  const ScanGuestScreen({super.key});

  @override
  ConsumerState<ScanGuestScreen> createState() => _ScanGuestScreenState();
}

class _ScanGuestScreenState extends ConsumerState<ScanGuestScreen> {
  ScannedGuest? _found;
  bool _busy = false;

  Future<void> _scan(String code) async {
    if (code == _found?.code) return;
    setState(() => _busy = true);
    try {
      final guest = await ref.read(staffRepositoryProvider).scanGuest(code);
      if (mounted) setState(() => _found = (code: code, guest: guest));
    } on AppFailure catch (e) {
      if (mounted) showFailure(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final found = _found;
    return OasisPage(
      title: 'Find the guest',
      showBack: true,
      onBack: () => context.canPop() ? context.pop() : context.go('/staff'),
      children: [
        QrScanPanel(onCode: _scan, busy: _busy, hint: "Point the camera at the guest's My QR"),
        const SizedBox(height: OasisSpace.lg),
        if (found == null)
          Text(
            'No app or phone? Add cash by name from the Cash tab, or take a cash order.',
            style: OasisText.caption,
            textAlign: TextAlign.center,
          )
        else ...[
          GuestCard(guest: found.guest),
          const SizedBox(height: OasisSpace.md),
          Row(
            children: [
              Expanded(
                child: OasisButton(
                  label: 'Add cash',
                  icon: Icons.payments_outlined,
                  onPressed: () => context.push('/staff/top-up', extra: found.guest),
                ),
              ),
              const SizedBox(width: OasisSpace.md),
              Expanded(
                child: OasisButton(
                  label: 'Order',
                  icon: Icons.restaurant_rounded,
                  style: OasisButtonStyle.ghost,
                  onPressed: () => context.pushReplacement('/staff/order', extra: found),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
