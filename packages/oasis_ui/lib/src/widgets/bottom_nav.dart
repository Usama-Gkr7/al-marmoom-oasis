import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'icons.dart';
import 'motion.dart';
import 'glass.dart';

class OasisNavItem {
  const OasisNavItem({required this.icon, required this.label, this.badge = 0});
  final IconData icon;
  final String label;
  final int badge;
}

/// The dock: a floating capsule of frosted liquid glass with icons only (the labels stay for
/// screen readers). A clear glass lens glides under the active icon.
class OasisBottomNav extends StatelessWidget {
  const OasisBottomNav({super.key, required this.items, required this.index, required this.onTap});

  final List<OasisNavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  static const _height = OasisSize.nav;
  static const _radius = OasisSize.nav / 2;

  @override
  Widget build(BuildContext context) {
    final n = items.length;
    return Padding(
      padding: EdgeInsets.fromLTRB(28, 0, 28, MediaQuery.paddingOf(context).bottom + 10),
      child: GlassBox(
        style: GlassStyle.dock,
        radius: _radius,
        height: _height,
        padding: const EdgeInsets.all(5),
        child: Stack(
          children: [
            AnimatedAlign(
              duration: const Duration(milliseconds: 550),
              curve: OasisMotion.spring,
              alignment: Alignment(n == 1 ? 0 : -1 + 2 * index / (n - 1), 0),
              child: FractionallySizedBox(
                widthFactor: 1 / n,
                heightFactor: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GlassBox(style: GlassStyle.lens, radius: _radius - 5),
                ),
              ),
            ),
            Row(
              children: [
                for (var i = 0; i < n; i++)
                  Expanded(
                    child: _DockButton(
                      item: items[i],
                      selected: i == index,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onTap(i);
                      },
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DockButton extends StatelessWidget {
  const _DockButton({required this.item, required this.selected, required this.onTap});

  final OasisNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? OasisColors.accent : OasisColors.dockIdle;
    return Semantics(
      selected: selected,
      button: true,
      label: item.badge > 0 ? '${item.label}, ${item.badge} active' : item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ExcludeSemantics(
          child: Center(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                PopOnChange(
                  trigger: selected,
                  scale: selected ? 1.08 : 1,
                  duration: const Duration(milliseconds: 500),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: BrandIcon(item.icon, key: ValueKey(selected), size: OasisSize.navIcon, color: color),
                  ),
                ),
                if (item.badge > 0)
                  Positioned(
                    right: -9,
                    top: -6,
                    child: PopOnChange(
                      trigger: item.badge,
                      scale: 1.4,
                      duration: const Duration(milliseconds: 400),
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 18),
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: OasisColors.badge,
                          borderRadius: BorderRadius.circular(OasisRadius.pill),
                          border: Border.all(color: OasisColors.surface, width: 1.5),
                        ),
                        child: Text(
                          '${item.badge}',
                          textAlign: TextAlign.center,
                          style: OasisText.micro.copyWith(color: OasisColors.onBadge, fontSize: 10),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
