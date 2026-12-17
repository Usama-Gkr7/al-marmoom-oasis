import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'icons.dart';
import 'motion.dart';
import 'premium.dart';

class OasisNavItem {
  const OasisNavItem({required this.icon, required this.label, this.badge = 0});
  final IconData icon;
  final String label;
  final int badge;
}

/// The champagne dock: a floating solid champagne capsule with a gold-foil edge. A pearl-white pill
/// springs to the active tab, whose icon turns bronze and shows its label and a gold dot.
class OasisBottomNav extends StatelessWidget {
  const OasisBottomNav({super.key, required this.items, required this.index, required this.onTap});

  final List<OasisNavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  static const _height = 72.0;
  static const _radius = 30.0;

  @override
  Widget build(BuildContext context) {
    final n = items.length;
    return Padding(
      padding: EdgeInsets.fromLTRB(14, 0, 14, MediaQuery.paddingOf(context).bottom + 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_radius),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [OasisColors.champagneSolid, OasisColors.champagneDeep],
          ),
          boxShadow: const [
            BoxShadow(color: Color(0x667A4E0E), offset: Offset(0, 14), blurRadius: 30, spreadRadius: -12),
          ],
        ),
        child: SizedBox(
          height: _height,
          child: Stack(
            children: [
              // The white pill under the active tab, springing from tab to tab.
              AnimatedAlign(
                duration: const Duration(milliseconds: 550),
                curve: OasisMotion.spring,
                alignment: Alignment(n == 1 ? 0 : -1 + 2 * index / (n - 1), 0),
                child: FractionallySizedBox(
                  widthFactor: 1 / n,
                  heightFactor: 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [OasisColors.surface, OasisColors.champagneLight],
                        ),
                        borderRadius: BorderRadius.circular(_radius - 7),
                        boxShadow: const [BoxShadow(color: Color(0x2E7A4E0E), offset: Offset(0, 4), blurRadius: 10)],
                      ),
                    ),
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
              const Positioned.fill(child: FoilEdge(radius: _radius)),
            ],
          ),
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
    final color = selected ? OasisColors.bronze : OasisColors.dockIdle;
    return Semantics(
      selected: selected,
      button: true,
      label: item.badge > 0 ? '${item.label}, ${item.badge} active' : item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ExcludeSemantics(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  PopOnChange(
                    trigger: selected,
                    scale: selected ? 1.2 : 1,
                    duration: const Duration(milliseconds: 500),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: BrandIcon(item.icon, key: ValueKey(selected), size: 23, color: color),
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
                            color: OasisColors.coral,
                            borderRadius: BorderRadius.circular(OasisRadius.pill),
                            border: Border.all(color: OasisColors.champagneSolid, width: 1.5),
                          ),
                          child: Text(
                            '${item.badge}',
                            textAlign: TextAlign.center,
                            style: OasisText.micro.copyWith(color: OasisColors.onInk, fontSize: 10),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              ClipRect(
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 350),
                  curve: OasisMotion.ease,
                  child: selected
                      ? Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Column(
                            children: [
                              Text(
                                item.label,
                                maxLines: 1,
                                softWrap: false,
                                overflow: TextOverflow.fade,
                                style: OasisText.micro.copyWith(color: OasisColors.bronze, fontSize: 11),
                              ),
                              const SizedBox(height: 3),
                              Container(
                                width: 5,
                                height: 5,
                                decoration: const BoxDecoration(shape: BoxShape.circle, gradient: OasisGradients.gold),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
