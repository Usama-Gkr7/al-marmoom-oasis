import 'package:material_ui/material_ui.dart';

/// Lays [children] out in as many equal columns as fit, each at least [minItemWidth] wide
/// (one column on phones). Rows keep their natural height, unlike a fixed-height grid.
class AdaptiveColumns extends StatelessWidget {
  const AdaptiveColumns({
    super.key,
    required this.children,
    this.minItemWidth = 300,
    this.maxColumns = 3,
    this.gap = 12,
  });

  final List<Widget> children;
  final double minItemWidth;
  final int maxColumns;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final n = ((c.maxWidth + gap) / (minItemWidth + gap)).floor().clamp(1, maxColumns);
        if (n == 1) return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i += n)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var j = 0; j < n; j++) ...[
                      if (j > 0) SizedBox(width: gap),
                      Expanded(child: i + j < children.length ? children[i + j] : const SizedBox.shrink()),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
