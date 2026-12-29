import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'glass.dart';
import 'icons.dart';
import 'pressable.dart';

enum OasisButtonStyle { primary, ghost, gold }

/// Full-width brand button: black gradient (primary), glass (ghost) or royal gold.
class OasisButton extends StatelessWidget {
  const OasisButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = OasisButtonStyle.primary,
    this.icon,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final OasisButtonStyle style;
  final IconData? icon;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final fg = switch (style) {
      // Dark text on the night theme's matte-gold call to action.
      OasisButtonStyle.primary => OasisColors.onCta,
      OasisButtonStyle.ghost => OasisColors.ink,
      OasisButtonStyle.gold => OasisColors.onCta,
    };
    final enabled = onPressed != null && !loading;
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: fg))
        else ...[
          if (icon != null) ...[BrandIcon(icon, size: OasisSize.icon - 2, color: fg), const SizedBox(width: 8)],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: OasisText.bodyStrong.copyWith(color: fg),
            ),
          ),
        ],
      ],
    );
    final glass = switch (style) {
      OasisButtonStyle.primary => GlassStyle.primary,
      OasisButtonStyle.ghost => GlassStyle.ghost,
      OasisButtonStyle.gold => GlassStyle.gold,
    };
    final box = GlassBox(
      style: glass,
      radius: OasisRadius.button,
      height: OasisSize.button,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: ExcludeSemantics(child: content),
    );
    return Opacity(
      opacity: enabled || loading ? 1 : 0.45,
      child: Pressable(onTap: enabled ? onPressed : null, semanticLabel: label, scale: 0.95, child: box),
    );
  }
}

/// Text-only action in brand ink, for "See all", "Skip" and similar.
class OasisLink extends StatelessWidget {
  const OasisLink({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onPressed,
      semanticLabel: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: OasisSize.tap, minWidth: OasisSize.tap),
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            style: OasisText.label.copyWith(
              decoration: TextDecoration.underline,
              decorationColor: OasisColors.accent,
              decorationThickness: 2,
            ),
          ),
        ),
      ),
    );
  }
}

/// Plain bold text action, as on the prototype's banners ("Top up", "Rewards").
class OasisTextAction extends StatelessWidget {
  const OasisTextAction({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onPressed,
      semanticLabel: label,
      scale: 0.95,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: OasisSize.tap, minWidth: OasisSize.tap),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Center(widthFactor: 1, child: Text(label, style: OasisText.label)),
        ),
      ),
    );
  }
}

/// Square glass icon button (back, bell, theme).
class OasisIconButton extends StatelessWidget {
  const OasisIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.badge = false,
    this.size = OasisSize.iconButton,
  });

  final double size;
  final IconData icon;
  final VoidCallback onPressed;
  final String semanticLabel;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onPressed,
      semanticLabel: semanticLabel,
      scale: 0.95,
      // The glass is drawn at [size]; the tap area around it stays 44.
      child: SizedBox.square(
        dimension: size < OasisSize.tap ? OasisSize.tap : size,
        child: Center(
          child: GlassBox(
            style: GlassStyle.frostedFlat,
            radius: size * 0.32,
            width: size,
            height: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                BrandIcon(icon, size: size * 0.5),
                if (badge)
                  Positioned(
                    top: size * 0.22,
                    right: size * 0.24,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: OasisColors.badge, shape: BoxShape.circle),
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

/// Small black add button used on item cards.
class AddButton extends StatelessWidget {
  const AddButton({super.key, required this.onPressed, required this.semanticLabel});

  final VoidCallback? onPressed;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onPressed,
      semanticLabel: semanticLabel,
      scale: 0.85,
      child: SizedBox(
        width: OasisSize.tap,
        height: OasisSize.tap,
        child: Center(
          child: GlassBox(
            // A soft light rim at night, so it stands out on the dark cards.
            style: OasisColors.isDark
                ? const GlassStyle(
                    fill: CssLinear(135, [Color(0xFF151515), Color(0xFF0A0A0A)]),
                    border: Color(0x40FFFFFF),
                  )
                : const GlassStyle(fill: CssLinear(135, [Color(0xFF3A3A3A), Color(0xFF111111)])),
            radius: 10,
            width: 26,
            height: 26,
            child: BrandIcon(Icons.add_rounded, color: OasisColors.onInk, size: 16),
          ),
        ),
      ),
    );
  }
}

/// The dish card's "+": once something is added it opens, in place, into a small − count +
/// stepper, so a second portion (or one less) is a tap away. Every target stays 44 by 44.
class AddStepper extends StatelessWidget {
  const AddStepper({
    super.key,
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
    required this.name,
  });

  final int quantity;

  /// Null when the dish cannot be added (sold out).
  final VoidCallback? onAdd;
  final VoidCallback onRemove;

  /// The dish, for screen readers ("Add The Visit Meal").
  final String name;

  @override
  Widget build(BuildContext context) {
    final fill = OasisColors.isDark
        ? const GlassStyle(fill: CssLinear(135, [Color(0xFF151515), Color(0xFF0A0A0A)]), border: Color(0x40FFFFFF))
        : const GlassStyle(fill: CssLinear(135, [Color(0xFF3A3A3A), Color(0xFF111111)]));
    return AnimatedSize(
      duration: const Duration(milliseconds: 320),
      curve: OasisMotion.spring,
      alignment: Alignment.centerRight,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (child, a) => FadeTransition(
          opacity: a,
          child: ScaleTransition(scale: Tween(begin: 0.8, end: 1.0).animate(a), child: child),
        ),
        child: quantity == 0
            ? AddButton(key: const ValueKey('add'), onPressed: onAdd, semanticLabel: 'Add $name')
            : SizedBox(
                key: const ValueKey('stepper'),
                height: OasisSize.tap,
                child: Center(
                  child: GlassBox(
                    style: fill,
                    radius: 10,
                    height: 26,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _StepTap(icon: Icons.remove_rounded, label: 'One less $name', onTap: onRemove),
                        Semantics(
                          liveRegion: true,
                          label: '$quantity in your order',
                          child: ExcludeSemantics(
                            child: SizedBox(
                              width: 20,
                              child: Text(
                                '$quantity',
                                textAlign: TextAlign.center,
                                style: OasisText.number.copyWith(color: OasisColors.onInk, fontSize: 12.5),
                              ),
                            ),
                          ),
                        ),
                        _StepTap(icon: Icons.add_rounded, label: 'One more $name', onTap: onAdd),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _StepTap extends StatelessWidget {
  const _StepTap({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap == null
        ? null
        : () {
            HapticFeedback.selectionClick();
            onTap!();
          },
    semanticLabel: label,
    scale: 0.85,
    // The glyph is small; the tap area reaches out to 44 tall over the pill's edge.
    child: SizedBox(
      width: 30,
      height: OasisSize.tap,
      child: Center(child: BrandIcon(icon, color: OasisColors.onInk, size: 16)),
    ),
  );
}
