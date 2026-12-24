import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

/// Strip highlighting points: "+79 loyalty points" or the member summary.
class PointsStrip extends StatelessWidget {
  const PointsStrip({super.key, required this.title, required this.subtitle, this.trailing, this.onTap});

  final Widget title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          CoinSpin(
            child: Container(
              width: 42,
              height: 42,
              // A quiet matte tile with an ivory star at night; the accent tile by day.
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: OasisColors.isDark ? null : OasisGradients.gold,
                color: OasisColors.isDark ? OasisColors.surfaceAlt : null,
                border: OasisColors.isDark ? Border.all(color: OasisColors.line) : null,
                boxShadow: OasisColors.isDark
                    ? null
                    : const [
                        BoxShadow(color: Color(0x40000000), offset: Offset(0, 8), blurRadius: 18, spreadRadius: -8),
                      ],
              ),
              child: BrandIcon(
                Icons.star_rounded,
                color: OasisColors.isDark ? OasisColors.ink : OasisColors.onAccent,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DefaultTextStyle(style: OasisText.title.copyWith(fontSize: 15), child: title),
                const SizedBox(height: 2),
                Text(subtitle, style: OasisText.caption.copyWith(fontSize: 12)),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
    // Night: a plain matte card, no moving glow on the border.
    final card = OasisColors.isDark
        ? GlassBox(style: GlassStyle.card, radius: 20, child: content)
        : GlowBorder(radius: 20, child: content);
    return onTap == null ? card : Pressable(onTap: onTap, scale: 0.97, child: card);
  }
}
