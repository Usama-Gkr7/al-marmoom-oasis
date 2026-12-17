import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

/// Marks the cart bar's count badge so items can fly into it.
abstract final class CartBadgeKey {
  static final instance = GlobalKey(debugLabel: 'cart-badge');
}

/// Centre of [context]'s widget on screen, or null if it is not laid out.
Offset? globalCenterOf(BuildContext context) {
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.hasSize || !box.attached) return null;
  return box.localToGlobal(box.size.center(Offset.zero));
}

/// A gold coin, or the dish's own plate when [thumb] is given, arcs from [from] into the cart
/// badge (prototype `flyToCart`, 650 ms); a plate spins once on the way.
/// If the cart bar is not on screen yet, it waits a frame for it to appear.
void flyToCart(BuildContext context, Offset? from, {Widget? thumb}) {
  if (from == null || (MediaQuery.maybeDisableAnimationsOf(context) ?? false)) return;
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  HapticFeedback.lightImpact();
  void launch(int tries) {
    final badge = CartBadgeKey.instance.currentContext;
    final to = badge == null ? null : globalCenterOf(badge);
    if (to == null) {
      if (tries < 12) WidgetsBinding.instance.addPostFrameCallback((_) => launch(tries + 1));
      return;
    }
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _Flyer(from: from, to: to, thumb: thumb, onDone: () => entry.remove()),
    );
    overlay.insert(entry);
  }

  WidgetsBinding.instance.addPostFrameCallback((_) => launch(0));
}

class _Flyer extends StatefulWidget {
  const _Flyer({required this.from, required this.to, required this.onDone, this.thumb});
  final Offset from;
  final Offset to;
  final Widget? thumb;
  final VoidCallback onDone;

  @override
  State<_Flyer> createState() => _FlyerState();
}

class _FlyerState extends State<_Flyer> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 650))
    ..forward().whenComplete(widget.onDone);
  late final Animation<double> _t = CurvedAnimation(parent: _c, curve: const Cubic(0.45, 0, 0.2, 1));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _t,
        builder: (_, _) {
          final t = _t.value;
          final d = widget.to - widget.from;
          // Straight line plus an 80 px lift that peaks halfway, like the prototype's middle keyframe.
          final lift = -80 * 4 * t * (1 - t);
          final p = widget.from + d * t + Offset(0, lift);
          final scale = t < 0.5 ? 1 + 0.4 * t : 1.2 - 1.6 * (t - 0.5);
          final thumb = widget.thumb;
          if (thumb != null) {
            return Stack(
              children: [
                Positioned(
                  left: p.dx - 26,
                  top: p.dy - 26,
                  child: Opacity(
                    opacity: t < 0.6 ? 1 : 1 - (t - 0.6) / 0.4 * 0.7,
                    child: Transform.rotate(
                      angle: 2 * math.pi * t,
                      child: Transform.scale(
                        scale: scale,
                        child: Plate(size: 52, child: thumb),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }
          return Stack(
            children: [
              Positioned(
                left: p.dx - 11,
                top: p.dy - 11,
                child: Opacity(
                  opacity: t < 0.5 ? 1 : 1 - 0.8 * (t - 0.5),
                  child: Transform.scale(
                    scale: scale,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          center: Alignment(-0.4, -0.4),
                          colors: [Color(0xFFFFF3C4), Color(0xFFE2A73C)],
                        ),
                        boxShadow: [
                          BoxShadow(color: Color(0xB3FFFFFF), spreadRadius: 3),
                          BoxShadow(color: Color(0x40000000), offset: Offset(0, 6), blurRadius: 14),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
