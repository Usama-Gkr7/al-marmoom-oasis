import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

/// Gold strip highlighting points: "+79 loyalty points" or the member summary.
class PointsStrip extends StatelessWidget {
  const PointsStrip({super.key, required this.title, required this.subtitle, this.trailing, this.onTap});

  final Widget title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = GlowBorder(
      radius: 20,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CoinSpin(
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: const RadialGradient(
                    center: Alignment(-0.4, -0.4),
                    radius: 0.9,
                    colors: [Color(0xFFFFE7A8), Color(0xFFE3A73A)],
                    stops: [0, 0.7],
                  ),
                  boxShadow: const [
                    BoxShadow(color: Color(0xE6E3A73A), offset: Offset(0, 8), blurRadius: 18, spreadRadius: -8),
                  ],
                ),
                child: const BrandIcon(Icons.star_rounded, color: OasisColors.onInk, size: 22),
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
      ),
    );
    return onTap == null ? card : Pressable(onTap: onTap, scale: 0.97, child: card);
  }
}
