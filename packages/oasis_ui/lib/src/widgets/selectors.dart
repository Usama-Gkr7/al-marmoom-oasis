import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'glass.dart';
import 'icons.dart';
import 'motion.dart';
import 'pressable.dart';

/// Filter chip: glass when off, black gradient when on.
class OasisChip extends StatelessWidget {
  const OasisChip({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: Pressable(
        onTap: onTap,
        semanticLabel: label,
        child: PopOnChange(
          trigger: selected,
          duration: const Duration(milliseconds: 450),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: GlassBox(
              key: ValueKey(selected),
              style: selected ? GlassStyle.ink : GlassStyle.card,
              radius: OasisRadius.pill,
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              child: Text(
                label,
                style: OasisText.label.copyWith(color: selected ? OasisColors.onInk : OasisColors.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Segmented tabs with a black pill that slides to the selected tab.
class SegmentedTabs extends StatelessWidget {
  const SegmentedTabs({super.key, required this.labels, required this.index, required this.onChanged});

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      style: GlassStyle.frostedFlat,
      radius: 16,
      height: 54,
      padding: const EdgeInsets.all(4),
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth / labels.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: OasisMotion.pill,
                curve: OasisMotion.spring,
                left: w * index,
                top: 0,
                bottom: 0,
                width: w,
                child: GlassBox(style: GlassStyle.tabPill, radius: 12),
              ),
              Row(
                children: [
                  for (var i = 0; i < labels.length; i++)
                    Expanded(
                      child: Semantics(
                        selected: i == index,
                        button: true,
                        label: labels[i],
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onChanged(i),
                          child: Center(
                            child: AnimatedDefaultTextStyle(
                              duration: OasisMotion.chip,
                              style: OasisText.label.copyWith(
                                color: i == index
                                    // Dark label on the night theme's ivory pill.
                                    ? (OasisColors.isDark ? OasisColors.onAccent : OasisColors.ink)
                                    : OasisColors.muted,
                              ),
                              child: ExcludeSemantics(child: Text(labels[i])),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// − quantity + control.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 20,
    this.unit = 'item',
    this.compact = false,
  });

  /// Small 32 px buttons for list rows (review order).
  final bool compact;

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final String unit;

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData icon, int delta, String label) {
      final enabled = (value + delta) >= min && (value + delta) <= max;
      return Opacity(
        opacity: enabled ? 1 : 0.35,
        child: Pressable(
          onTap: enabled ? () => onChanged(value + delta) : null,
          semanticLabel: label,
          scale: 0.85,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: GlassBox(
                style: GlassStyle.card,
                radius: compact ? 10 : 14,
                width: compact ? 32 : 44,
                height: compact ? 32 : 44,
                child: BrandIcon(icon, size: compact ? 16 : 20),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        btn(Icons.remove_rounded, -1, 'Fewer'),
        SizedBox(
          width: compact ? 14 : 36,
          child: Semantics(
            liveRegion: true,
            label: '$value ${value == 1 ? unit : '${unit}s'}',
            child: ExcludeSemantics(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 450),
                switchInCurve: OasisMotion.spring,
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(a),
                    child: child,
                  ),
                ),
                child: Text(
                  '$value',
                  key: ValueKey(value),
                  textAlign: TextAlign.center,
                  style: OasisText.title.copyWith(fontSize: compact ? 14 : 18),
                ),
              ),
            ),
          ),
        ),
        btn(Icons.add_rounded, 1, 'More'),
      ],
    );
  }
}
