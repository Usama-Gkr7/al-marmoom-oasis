import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'bottom_nav.dart';
import 'glass.dart';
import 'icons.dart';
import 'motion.dart';

/// Side menu for tablets and desktop (prototype web mode): brand name on top, then the same
/// items as the bottom nav, with the liquid pill sliding between them. An ivory panel with
/// soft gold sparkles in both themes, so it reads like a lit majlis beside the night content.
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
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFDF8), Color(0xFFF6F0E4)],
        ),
        border: Border(right: BorderSide(color: Color(0x66D9A94E))),
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: _Sparkles()),
          _content(),
        ],
      ),
    );
  }

  Widget _content() {
    return SafeArea(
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
                child: Text(
                  'Al Marmoom',
                  style: OasisText.h2.copyWith(fontSize: 18, fontWeight: FontWeight.w800, color: OasisColors.black),
                ),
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

/// Soft gold four-point sparkles scattered over the side menu; each twinkles once on its own
/// beat as the menu appears, then rests at a gentle glow (still with reduced motion).
class _Sparkles extends StatefulWidget {
  const _Sparkles();

  @override
  State<_Sparkles> createState() => _SparklesState();
}

class _SparklesState extends State<_Sparkles> with SingleTickerProviderStateMixin, AmbientLoop {
  @override
  Duration get loopDuration => const Duration(seconds: 6);

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(child: CustomPaint(painter: _SparklePainter(loop))),
  );
}

class _SparklePainter extends CustomPainter {
  _SparklePainter(this.t) : super(repaint: t);
  final Animation<double> t;

  // (x, y, size, beat): fixed positions so the menu looks the same every time.
  static final _stars = () {
    final r = math.Random(7);
    return [for (var i = 0; i < 18; i++) (r.nextDouble(), r.nextDouble(), 3.0 + r.nextDouble() * 4.5, r.nextDouble())];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    for (final (x, y, s, beat) in _stars) {
      // A twinkle rises and falls around this star's beat, then settles at a soft glow.
      final d = (t.value - beat * 0.8).abs();
      final glow = 0.45 + 0.55 * math.max(0, 1 - d * 6);
      final c = Offset(x * size.width, y * size.height);
      final r = s * (0.8 + 0.4 * glow);
      final paint = Paint()..color = OasisColors.goldMid.withValues(alpha: 0.85 * glow);
      canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy - r)
          ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
          ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
          ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
          ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SparklePainter old) => false;
}
