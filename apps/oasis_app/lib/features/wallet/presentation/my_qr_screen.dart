import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/providers/providers.dart';
import '../../../core/providers/session.dart';
import '../../../core/widgets/page.dart';

/// Rotating account QR for cash top-ups and staff manual orders. Works without data.
class MyQrScreen extends ConsumerStatefulWidget {
  const MyQrScreen({super.key});

  @override
  ConsumerState<MyQrScreen> createState() => _MyQrScreenState();
}

class _MyQrScreenState extends ConsumerState<MyQrScreen> {
  Timer? _timer;
  int _seconds = 60;
  int _rotation = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {
        if (--_seconds == 0) {
          _seconds = 60;
          _rotation++;
        }
      }),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(sessionProvider).profile;
    final wallet = ref.watch(walletSummaryProvider);
    // shortcut: static token; Part B signs a short-lived token on the server.
    final token = 'AMO:${profile?.id ?? 'guest'}:$_rotation';
    return OasisPage(
      title: 'My account QR',
      showBack: true,
      bottomPadding: 40,
      children: [
        Text(
          'Show this to counter staff to add cash or place an order for you. It works without mobile data.',
          textAlign: TextAlign.center,
          style: OasisText.caption.copyWith(fontSize: 14),
        ),
        const SizedBox(height: 18),
        Center(
          child: GlassBox(
            style: GlassStyle.ghost.copyWith(border: const Color(0x00000000)),
            radius: 28,
            width: 250,
            height: 250,
            child: Container(
              margin: const EdgeInsets.all(4),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFB8862F), width: 4),
              ),
              child: Semantics(
                label: 'Your account QR code',
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    QrImageView(
                      data: token,
                      size: 206,
                      padding: EdgeInsets.zero,
                      eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: OasisColors.ink),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: OasisColors.ink,
                      ),
                    ),
                    Container(
                      width: 54,
                      height: 54,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFF111111),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFF6F1E6), width: 4),
                      ),
                      child: const OasisLogoMark(size: 30),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PulseDot(color: OasisColors.gold, ring: Color(0xB3B8862F)),
              const SizedBox(width: 6),
              Text('Refreshes in ${_seconds}s', style: OasisText.micro.copyWith(color: OasisColors.gold)),
            ],
          ),
        ),
        const SizedBox(height: 18),
        GlassCard(
          child: Column(
            children: [
              _row('Name', profile?.fullName ?? 'Guest'),
              _row('Email', profile?.email ?? '—'),
              _row('Balance', Money.format(wallet.balanceFils)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const _Info(
          icon: Icons.payments_outlined,
          title: 'Cash top-up',
          body: 'Hand cash to staff. They type the amount, and you get a message straight away.',
        ),
        const SizedBox(height: 10),
        const _Info(
          icon: Icons.lock_outline_rounded,
          tint: Color(0x1FE9C98F),
          title: 'Manual order',
          body: 'Staff add your items. Confirm on their tablet, with your wallet PIN for large amounts.',
        ),
      ],
    );
  }

  Widget _row(String a, String b) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Text(a, style: OasisText.caption.copyWith(fontSize: 14)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(b, textAlign: TextAlign.right, style: OasisText.title.copyWith(fontSize: 14)),
        ),
      ],
    ),
  );
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.title, required this.body, this.tint = const Color(0x1F111111)});
  final IconData icon;
  final Color tint;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => GlassCard(
    radius: OasisRadius.row,
    padding: const EdgeInsets.all(13),
    child: Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(14)),
          child: BrandIcon(icon, color: OasisColors.ink),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: OasisText.title.copyWith(fontSize: 15)),
              Text(body, style: OasisText.caption.copyWith(fontSize: 12)),
            ],
          ),
        ),
      ],
    ),
  );
}
