import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'glass.dart';
import 'icons.dart';
import 'motion.dart';

class OasisNavItem {
  const OasisNavItem({required this.icon, required this.label, this.badge = 0});
  final IconData icon;
  final String label;
  final int badge;
}

/// Floating frosted bottom nav from the prototype. The active tab grows to show its label and a
/// black liquid pill slides under it, squashing and stretching on the way (`.liq` + `liq`).
class OasisBottomNav extends StatefulWidget {
  const OasisBottomNav({super.key, required this.items, required this.index, required this.onTap});

  final List<OasisNavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  State<OasisBottomNav> createState() => _OasisBottomNavState();
}

class _OasisBottomNavState extends State<OasisBottomNav> with SingleTickerProviderStateMixin {
  static const _button = 56.0;
  static const _pad = 11.0;
  static const _iconGap = 30.0; // 22 px icon + 8 px gap
  static const _inset = 13.0;

  late final AnimationController _stretch = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  );

  @override
  void didUpdateWidget(OasisBottomNav old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index && !(MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
      _stretch.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _stretch.dispose();
    super.dispose();
  }

  double _activeWidth(BuildContext context) {
    final tp = TextPainter(
      text: TextSpan(text: widget.items[widget.index].label, style: OasisText.label),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    return _inset * 2 + _iconGap + tp.width;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(12, 0, 12, MediaQuery.paddingOf(context).bottom + 8),
      child: GlassBox(
        style: GlassStyle.frosted,
        radius: OasisRadius.nav,
        height: 70,
        child: LayoutBuilder(
          builder: (context, c) {
            final n = widget.items.length;
            final active = _activeWidth(context);
            final widths = [for (var i = 0; i < n; i++) i == widget.index ? active : _button];
            final gap = (c.maxWidth - _pad * 2 - widths.fold(0.0, (a, b) => a + b)) / (n - 1);
            final lefts = <double>[];
            var x = _pad;
            for (final w in widths) {
              lefts.add(x);
              x += w + gap;
            }
            const top = 7.0;
            return Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 550),
                  curve: OasisMotion.spring,
                  left: lefts[widget.index],
                  width: active,
                  top: top,
                  height: _button,
                  child: AnimatedBuilder(
                    animation: _stretch,
                    builder: (_, child) {
                      final v = _stretch.value;
                      final k = v < 0.4
                          ? Curves.easeOut.transform(v / 0.4)
                          : 1 - Curves.easeInOut.transform((v - 0.4) / 0.6);
                      return Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.diagonal3Values(1 + 0.08 * k, 1 - 0.18 * k, 1),
                        child: child,
                      );
                    },
                    child: const _LiquidPill(),
                  ),
                ),
                for (var i = 0; i < n; i++)
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 550),
                    curve: OasisMotion.spring,
                    left: lefts[i],
                    width: widths[i],
                    top: top,
                    height: _button,
                    child: _NavButton(
                      item: widget.items[i],
                      selected: i == widget.index,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        widget.onTap(i);
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _LiquidPill extends StatelessWidget {
  const _LiquidPill();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const GlassBox(style: GlassStyle.navPill, radius: 18),
        // Glossy top highlight (`.liq::after`).
        Positioned(
          left: 8,
          right: 8,
          top: 1,
          height: _OasisBottomNavState._button * 0.45,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16), bottom: Radius.elliptical(40, 12)),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.white.withValues(alpha: 0.28), Colors.white.withValues(alpha: 0)],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.selected, required this.onTap});

  final OasisNavItem item;
  final bool selected;
  final VoidCallback onTap;

  static const _idle = Color(0xFF7D786F);

  @override
  Widget build(BuildContext context) {
    final color = selected ? OasisColors.onInk : _idle;
    return Semantics(
      selected: selected,
      button: true,
      label: item.badge > 0 ? '${item.label}, ${item.badge} active' : item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  PopOnChange(
                    trigger: selected,
                    scale: selected ? 1.25 : 1,
                    rotate: selected ? -6 : 0,
                    duration: const Duration(milliseconds: 500),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: BrandIcon(item.icon, key: ValueKey(selected), size: 22, color: color),
                    ),
                  ),
                  if (item.badge > 0)
                    Positioned(
                      right: -8,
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
                            border: Border.all(color: Colors.white, width: 1.5),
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
                  duration: const Duration(milliseconds: 400),
                  curve: OasisMotion.ease,
                  child: selected
                      ? Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Text(
                            item.label,
                            maxLines: 1,
                            softWrap: false,
                            style: OasisText.label.copyWith(color: OasisColors.onInk),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
