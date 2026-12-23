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

/// Scan the guest's My QR: shows who it is and their wallet, then add cash or take an order.
/// One guest per scan; after cash is added the camera opens again for the next guest.
class ScanGuestScreen extends ConsumerStatefulWidget {
  const ScanGuestScreen({super.key});

  @override
  ConsumerState<ScanGuestScreen> createState() => _ScanGuestScreenState();
}

class _ScanGuestScreenState extends ConsumerState<ScanGuestScreen> {
  ScannedGuest? _found;
  bool _busy = false;

  Future<void> _scan(String code) async {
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

  void _again() => setState(() => _found = null);

  Future<void> _addCash(GuestMatch guest) async {
    await context.push('/staff/top-up', extra: guest);
    if (mounted) _again();
  }

  @override
  Widget build(BuildContext context) {
    final found = _found;
    return OasisPage(
      title: 'Find the guest',
      showBack: true,
      onBack: () => context.canPop() ? context.pop() : context.go('/staff'),
      children: [
        QrScanPanel(
          onCode: _scan,
          active: found == null && !_busy,
          hint: "Point the camera at the guest's My QR",
          idle: found == null
              ? const LoadingView()
              : Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const BrandIcon(Icons.verified_rounded, color: OasisColors.goldLight, size: 40),
                      const SizedBox(height: OasisSpace.sm),
                      Text('Guest found', style: OasisText.title.copyWith(color: OasisColors.onInk)),
                    ],
                  ),
                ),
        ),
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
                  onPressed: () => _addCash(found.guest),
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
          const SizedBox(height: OasisSpace.sm),
          OasisTextAction(label: 'Scan another guest', onPressed: _again),
        ],
      ],
    );
  }
}
