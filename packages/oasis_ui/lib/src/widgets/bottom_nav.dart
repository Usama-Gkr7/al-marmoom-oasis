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

/// The dock: a floating solid white capsule with a gold-foil edge. A solid black pill glides
/// to the active tab, whose icon turns bronze and shows its label and a bronze dot.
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
          color: OasisColors.surface,
          boxShadow: const [
            BoxShadow(color: Color(0x38000000), offset: Offset(0, 14), blurRadius: 30, spreadRadius: -12),
          ],
        ),
        child: SizedBox(
          height: _height,
          child: Stack(
            children: [
              // The black pill under the active tab, gliding from tab to tab.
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
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          // Indigo at night, so the pill reads against the navy dock.
                          colors: OasisColors.isDark
                              ? const [Color(0xFF262840), Color(0xFF17182A)]
                              : const [Color(0xFF2A2724), Color(0xFF0E0D0C)],
                        ),
                        border: OasisColors.isDark ? Border.all(color: const Color(0x66E9C489), width: 0.8) : null,
                        borderRadius: BorderRadius.circular(_radius - 7),
                        boxShadow: const [BoxShadow(color: Color(0x40000000), offset: Offset(0, 4), blurRadius: 10)],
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
    final color = selected ? OasisColors.goldLight : OasisColors.dockIdle;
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
                    scale: selected ? 1.08 : 1,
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
                                style: OasisText.micro.copyWith(color: OasisColors.goldLight, fontSize: 11),
                              ),
                              const SizedBox(height: 3),
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(shape: BoxShape.circle, color: OasisColors.goldLight),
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
