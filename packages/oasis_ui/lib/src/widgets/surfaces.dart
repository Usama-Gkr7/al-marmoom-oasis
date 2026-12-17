import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import 'glass.dart';
import 'pressable.dart';

/// Liquid-glass card: frosted fill, bright edge and soft shadow. No blur, for speed in lists.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(OasisSpace.lg),
    this.radius = OasisRadius.card,
    this.onTap,
    this.borderColor,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? borderColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final card = GlassBox(
      style: borderColor == null ? GlassStyle.card : GlassStyle.card.copyWith(border: borderColor),
      radius: radius,
      padding: padding,
      child: child,
    );
    return onTap == null ? card : Pressable(onTap: onTap, semanticLabel: semanticLabel, scale: 0.97, child: card);
  }
}

/// Real frosted blur for floating layers only (bottom nav, sheets, toasts).
class FrostedGlass extends StatelessWidget {
  const FrostedGlass({
    super.key,
    required this.child,
    this.radius = OasisRadius.nav,
    this.padding = EdgeInsets.zero,
    this.style,
  });

  final Widget child;
  final GlassStyle? style;
  final double radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) =>
      GlassBox(style: style ?? GlassStyle.frosted, radius: radius, padding: padding, child: child);
}

/// Soft gold card used for points and invites.
class GoldTintCard extends StatelessWidget {
  const GoldTintCard({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(14)});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final box = GlassBox(style: GlassStyle.goldTint, radius: 20, padding: padding, child: child);
    return onTap == null ? box : Pressable(onTap: onTap, scale: 0.97, child: box);
  }
}
