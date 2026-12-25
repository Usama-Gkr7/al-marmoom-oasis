import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

/// The wallet on Profile: what the guest can spend, with the two things they do at a counter, and a line to their rewards.
class WalletHero extends StatelessWidget {
  const WalletHero({
    super.key,
    required this.balanceFils,
    required this.points,
    required this.tier,
    required this.onTopUp,
    required this.onQr,
    required this.onTier,
  });

  final int balanceFils;
  final int points;
  final LoyaltyTier tier;
  final VoidCallback onTopUp;
  final VoidCallback onQr;
  final VoidCallback onTier;

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      style: GlassStyle.frosted,
      radius: 24,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Wallet balance', style: OasisText.caption),
          const SizedBox(height: 4),
          Semantics(
            label: 'Wallet balance ${Money.format(balanceFils)}',
            excludeSemantics: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('AED ', style: OasisText.title.copyWith(color: OasisColors.muted)),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: CountUpText(
                      value: balanceFils,
                      format: (v) => Money.format(v).replaceFirst('AED ', ''),
                      style: OasisText.display.copyWith(fontSize: 44, height: 1.1),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OasisButton(label: 'Top up', icon: Icons.add_rounded, onPressed: onTopUp),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OasisButton(
                  label: 'My QR',
                  icon: Icons.qr_code_2_rounded,
                  style: OasisButtonStyle.ghost,
                  onPressed: onQr,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Pressable(
            onTap: onTier,
            semanticLabel: '${tier.label} member, $points points. open rewards',
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  OasisIcon(OasisIcons.star, size: 16, color: OasisColors.accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('${tier.label} member · $points points', style: OasisText.label.copyWith(fontSize: 13)),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 20, color: OasisColors.muted),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
