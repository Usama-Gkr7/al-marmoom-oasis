import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// A rounded photo that flies to the matching [tag] on the next screen (shared-element transition):
/// a dish photo in the grid grows into the photo at the top of its detail card, corners and all.
/// With no [tag] it is just the rounded photo.
class PhotoHero extends StatelessWidget {
  const PhotoHero({super.key, required this.tag, required this.radius, required this.child, this.turns = 0});

  final Object? tag;
  final double radius;
  final Widget child;

  /// Whole turns the photo spins on its way (a round plate rolling into the detail card).
  final int turns;

  @override
  Widget build(BuildContext context) {
    final clip = _RoundedPhoto(radius: radius, turns: turns, child: child);
    if (tag == null) return clip;
    return Hero(tag: tag!, flightShuttleBuilder: _shuttle, child: clip);
  }

  static Widget _shuttle(
    BuildContext _,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromContext,
    BuildContext toContext,
  ) {
    final from = (fromContext.widget as Hero).child as _RoundedPhoto;
    final to = (toContext.widget as Hero).child as _RoundedPhoto;
    // The route animation runs 0 → 1 when opening and 1 → 0 when closing, so name the two ends
    // by screen (small card, large detail) rather than by flight direction.
    final push = direction == HeroFlightDirection.push;
    final small = push ? from : to;
    final large = push ? to : from;
    return AnimatedBuilder(
      animation: animation,
      builder: (_, _) => Transform.rotate(
        angle: 2 * math.pi * small.turns * animation.value,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(lerpDouble(small.radius, large.radius, animation.value)!),
          child: large.child,
        ),
      ),
    );
  }
}

class _RoundedPhoto extends StatelessWidget {
  const _RoundedPhoto({required this.radius, required this.child, this.turns = 0});
  final double radius;
  final int turns;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(borderRadius: BorderRadius.circular(radius), child: child);
}
