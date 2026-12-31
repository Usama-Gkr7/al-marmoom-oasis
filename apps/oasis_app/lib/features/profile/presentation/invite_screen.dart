import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/session.dart';
import '../../../core/widgets/oasis_photo.dart';
import '../../../core/widgets/page.dart';

import 'package:url_launcher/url_launcher.dart';

/// Referral: personal code, share link and how it works (Stage 2 feature, shown in the prototype).
class InviteScreen extends ConsumerWidget {
  const InviteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final code = ref.watch(sessionProvider).profile?.referralCode ?? 'GUEST10';
    final link = 'almarmoom.ae/invite/$code';
    final message =
        'Join me at Al Marmoom Oasis! Sign up with my code $code and get AED 20 on your first top-up: https://$link';

    Future<void> copy(String text, String what) async {
      await Clipboard.setData(ClipboardData(text: text));
      if (context.mounted) showOasisToast(context, title: '$what copied', message: text);
    }

    return OasisPage(
      title: 'Invite friends',
      showBack: true,
      bottomPadding: 40,
      children: [
        GlassBox(
          style: const GlassStyle(shadows: [CssShadow(Color(0x99785014), dy: 20, blur: 40, spread: -20)]),
          radius: OasisRadius.hero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(OasisRadius.hero),
            child: Sheen(
              period: const Duration(milliseconds: 4500),
              opacity: 0.2,
              color: const Color(0xFFFFE2A0),
              child: Container(
                // Grows with the text (it wraps to three lines, more with larger text sizes).
                constraints: const BoxConstraints(minHeight: 177),
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0.7, -0.7),
                    radius: 1.4,
                    colors: [Color(0xFF7A5520), Color(0xFF2E1F0B), Color(0xFF140D05)],
                    stops: [0, 0.45, 1],
                  ),
                ),
                child: Stack(
                  children: [
                    const Positioned.fill(child: OasisPhoto(OasisPhoto.dusk, alignment: Alignment(0, 0.25))),
                    const Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xF0140D05), Color(0x99140D05), Color(0x00140D05)],
                            stops: [0, 0.5, 0.9],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: SizedBox(
                        width: 172,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0x24FFFFFF),
                                borderRadius: BorderRadius.circular(OasisRadius.pill),
                                border: Border.all(color: const Color(0x80F3D892)),
                              ),
                              child: Text(
                                'Referral',
                                style: OasisText.micro.copyWith(color: const Color(0xFFF3D892), letterSpacing: 0.22),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Give AED 20, receive 200 points',
                              style: OasisText.heading.copyWith(fontSize: 22, color: const Color(0xFFF3D892)),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'For every friend who joins with your code and places their first order.',
                              style: OasisText.caption.copyWith(color: const Color(0xFFDCC595), fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        CustomPaint(
          painter: const _DashedBorder(color: Color(0x99C58A2A), radius: 20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: OasisColors.surface.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your code',
                        style: OasisText.micro.copyWith(color: OasisColors.goldTextOnTint, letterSpacing: 0),
                      ),
                      Text(code, style: OasisText.number.copyWith(fontSize: 24, letterSpacing: 1.44, height: 1.5)),
                    ],
                  ),
                ),
                Pressable(
                  onTap: () => copy(code, 'Code'),
                  scale: 0.95,
                  child: Container(
                    height: OasisSize.tap,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(color: OasisColors.black, borderRadius: BorderRadius.circular(13)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const OasisIcon(OasisIcons.check, size: 16, color: OasisColors.onInk),
                        const SizedBox(width: 6),
                        Text(
                          'Copy code',
                          style: OasisText.label.copyWith(color: OasisColors.onInk, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 0, 4, 0),
          height: OasisSize.tap,
          decoration: BoxDecoration(
            color: OasisColors.glassFill,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: OasisColors.line),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  link,
                  overflow: TextOverflow.ellipsis,
                  style: OasisText.label.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              OasisTextAction(label: 'Copy link', onPressed: () => copy('https://$link', 'Link')),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OasisButton(
                label: 'WhatsApp',
                icon: Icons.mail_outline_rounded,
                onPressed: () => launchUrl(
                  Uri.parse('https://wa.me/?text=${Uri.encodeComponent(message)}'),
                  mode: LaunchMode.externalApplication,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OasisButton(
                label: 'Copy message',
                style: OasisButtonStyle.ghost,
                onPressed: () => copy(message, 'Message'),
              ),
            ),
          ],
        ),
        const SectionHeader(title: 'How it works'),
        for (final (n, a, b) in const [
          ('1', 'Share your link or code', 'Send it on WhatsApp, or let friends scan it at the oasis.'),
          ('2', 'Friend signs up with your code', 'They enter it at sign-up, or it’s filled in from your link.'),
          (
            '3',
            'You both get rewarded',
            'They get AED 20 on their first top-up of AED 100+. You get 200 points after their first order.',
          ),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GlassCard(
              radius: 16,
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: OasisColors.black, borderRadius: BorderRadius.circular(10)),
                    child: Text(n, style: OasisText.label.copyWith(color: OasisColors.onInk)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a, style: OasisText.title.copyWith(fontSize: 14)),
                        Text(b, style: OasisText.caption.copyWith(fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        SectionHeader(
          title: 'My invites',
          action: Text('0 rewarded · 0 waiting', style: OasisText.caption.copyWith(fontSize: 12)),
        ),
        const Row(
          children: [
            Expanded(
              child: _Kpi(value: '0', label: 'Friends joined'),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _Kpi(value: '0', label: 'Points earned', highlight: true),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text('No invites yet. Share your code to get started.', style: OasisText.caption),
        const SizedBox(height: 14),
        Text(
          'Rewards are given after the friend’s first order. Up to 10 rewarded invites a month. Bonus credit can only be spent at the oasis, can’t be withdrawn as cash, and expires after 30 days.',
          style: OasisText.caption.copyWith(fontSize: 11),
        ),
      ],
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({required this.value, required this.label, this.highlight = false});
  final String value;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      style: highlight ? GlassStyle.goldTint : GlassStyle.card,
      radius: 18,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: OasisText.number.copyWith(fontSize: 24)),
          Text(label, style: OasisText.caption.copyWith(fontSize: 12)),
        ],
      ),
    );
  }
}

/// 2 px dashed gold edge around the referral code.
class _DashedBorder extends CustomPainter {
  const _DashedBorder({required this.color, required this.radius});
  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(1), Radius.circular(radius)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 10) {
        canvas.drawPath(m.extractPath(d, d + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}
