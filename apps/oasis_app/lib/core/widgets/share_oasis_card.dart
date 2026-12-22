import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

/// The referral invitation shown on Home and Profile; opens the invite screen.
class ShareOasisCard extends StatelessWidget {
  const ShareOasisCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: () => context.push('/invite'),
      semanticLabel: 'Invite friends',
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(gradient: OasisGradients.black, borderRadius: BorderRadius.circular(14)),
            child: const BrandIcon(Icons.card_giftcard_rounded, color: OasisColors.goldLight, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Share the oasis', style: OasisText.title.copyWith(fontSize: 15)),
                Text(
                  '200 points for you, AED 20 for each friend who joins',
                  style: OasisText.caption.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          BrandIcon(Icons.chevron_right_rounded, color: OasisColors.muted),
        ],
      ),
    );
  }
}
