import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'bottom_nav.dart';
import 'glass.dart';
import 'icons.dart';
import 'motion.dart';

/// Side menu for tablets and desktop (prototype web mode): brand name on top, then the same
/// items as the bottom nav, with the black liquid pill sliding between them.
class OasisSideNav extends StatelessWidget {
  const OasisSideNav({super.key, required this.items, required this.index, required this.onTap});

  final List<OasisNavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  static const _item = 52.0;
  static const _gap = 6.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: OasisLayout.sideNav,
      decoration: BoxDecoration(
        color: OasisColors.isDark ? const Color(0x99121317) : const Color(0x8CFFFFFF),
        border: Border(right: BorderSide(color: OasisColors.line)),
      ),
      child: SafeArea(
        right: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 24, 14, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 0, 24),
                child: Semantics(
                  header: true,
                  child: Text('Al Marmoom', style: OasisText.h2.copyWith(fontSize: 18, fontWeight: FontWeight.w800)),
                ),
              ),
              SizedBox(
                height: items.length * (_item + _gap),
                child: Stack(
                  children: [
                    AnimatedPositioned(
                      duration: OasisMotion.pill,
                      curve: OasisMotion.spring,
                      left: 0,
                      right: 0,
                      top: index * (_item + _gap),
                      height: _item,
                      child: PopOnChange(
                        trigger: index,
                        scale: 1.04,
                        duration: const Duration(milliseconds: 500),
                        child: GlassBox(style: GlassStyle.navPill, radius: 14),
                      ),
                    ),
                    for (var i = 0; i < items.length; i++)
                      Positioned(
                        left: 0,
                        right: 0,
                        top: i * (_item + _gap),
                        height: _item,
                        child: _SideItem(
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SideItem extends StatelessWidget {
  const _SideItem({required this.item, required this.selected, required this.onTap});

  final OasisNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? OasisColors.onInk : const Color(0xFF6B665D);
    return Semantics(
      selected: selected,
      button: true,
      label: item.badge > 0 ? '${item.label}, ${item.badge} active' : item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                PopOnChange(
                  trigger: selected,
                  scale: selected ? 1.25 : 1,
                  rotate: selected ? -6 : 0,
                  duration: const Duration(milliseconds: 500),
                  child: BrandIcon(item.icon, size: 22, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 250),
                    style: OasisText.label.copyWith(fontSize: 14, color: color),
                    child: Text(item.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
                if (item.badge > 0)
                  PopOnChange(
                    trigger: item.badge,
                    scale: 1.4,
                    duration: const Duration(milliseconds: 400),
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 18),
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: OasisColors.badge,
                        borderRadius: BorderRadius.circular(OasisRadius.pill),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Text(
                        '${item.badge}',
                        textAlign: TextAlign.center,
                        style: OasisText.micro.copyWith(color: OasisColors.onBadge, fontSize: 10),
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
