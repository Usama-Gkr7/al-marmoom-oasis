import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'icons.dart';
import 'motion.dart';
import 'glass.dart';

class OasisNavItem {
  const OasisNavItem({required this.icon, required this.label, this.badge = 0, this.progress, this.ready = false});
  final IconData icon;
  final String label;
  final int badge;

  /// A thin ring around the icon that fills to this (0 to 1), e.g. a live order's progress.
  final double? progress;

  /// The ring is full and pulses gently: the thing it tracks is ready.
  final bool ready;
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
      label: [item.label, if (item.badge > 0) '${item.badge} active', if (item.ready) 'an order is ready'].join(', '),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ExcludeSemantics(
          child: Center(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (item.progress != null)
                  Positioned.fill(
                    child: OverflowBox(
                      maxWidth: _ProgressRing.size,
                      maxHeight: _ProgressRing.size,
                      child: _ProgressRing(value: item.progress!, ready: item.ready, color: OasisColors.accent),
                    ),
                  ),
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

/// A thin ring that fills as a live order moves on, and breathes once it is ready.
class _ProgressRing extends StatefulWidget {
  const _ProgressRing({required this.value, required this.ready, required this.color});
  final double value;
  final bool ready;
  final Color color;

  static const size = 32.0;

  @override
  State<_ProgressRing> createState() => _ProgressRingState();
}

class _ProgressRingState extends State<_ProgressRing> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_ProgressRing old) {
    super.didUpdateWidget(old);
    _sync();
  }

  // Pulses only while ready, and never when the phone asks for less motion.
  void _sync() {
    final on = widget.ready && !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    if (on && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!on && _pulse.isAnimating) {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: widget.value.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 900),
      curve: OasisMotion.spring,
      builder: (_, v, _) => AnimatedBuilder(
        animation: _pulse,
        builder: (_, _) => CustomPaint(
          size: const Size.square(_ProgressRing.size),
          painter: _RingPainter(value: v, pulse: _pulse.value, color: widget.color),
        ),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.value, required this.pulse, required this.color});
  final double value;
  final double pulse;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 1.5;
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color.withValues(alpha: 0.12),
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * value,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
    if (pulse > 0) {
      canvas.drawCircle(
        c,
        r + 2 + pulse * 3,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = color.withValues(alpha: 0.35 * (1 - pulse)),
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value || old.pulse != pulse || old.color != color;
}
