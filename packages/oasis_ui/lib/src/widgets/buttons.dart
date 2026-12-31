import 'dart:ui' show lerpDouble;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'glass.dart';
import 'icons.dart';
import 'pressable.dart';

enum OasisButtonStyle { primary, ghost, gold }

/// Full-width brand button: black gradient (primary), glass (ghost) or royal gold.
///
/// While [loading] a full-width button draws in to a circle with a turning ring, so a wait on the
/// server reads as part of the action; with [done] the circle shows a tick. Reduced motion skips
/// the morph and shows the ring or tick in place.
class OasisButton extends StatelessWidget {
  const OasisButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = OasisButtonStyle.primary,
    this.icon,
    this.loading = false,
    this.done = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final OasisButtonStyle style;
  final IconData? icon;
  final bool loading;

  /// The action succeeded: shows a tick. The caller moves on shortly after.
  final bool done;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final fg = switch (style) {
      // Dark text on the night theme's matte-gold call to action.
      OasisButtonStyle.primary => OasisColors.onCta,
      OasisButtonStyle.ghost => OasisColors.ink,
      OasisButtonStyle.gold => OasisColors.onCta,
    };
    // The ring is royal gold on the black day button; elsewhere it takes the text colour.
    final ring = style == OasisButtonStyle.primary && !OasisColors.isDark ? OasisColors.goldMid : fg;
    final busy = loading || done;
    final enabled = onPressed != null && !busy;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final Widget status = done
        ? Icon(Icons.check_rounded, key: const ValueKey('done'), size: 22, color: ring)
        : SizedBox(
            key: const ValueKey('busy'),
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2.2, color: ring),
          );
    final labelRow = Row(
      key: const ValueKey('label'),
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[BrandIcon(icon, size: OasisSize.icon - 2, color: fg), const SizedBox(width: 8)],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: OasisText.bodyStrong.copyWith(color: fg),
          ),
        ),
      ],
    );
    final content = AnimatedSwitcher(
      duration: reduce ? Duration.zero : OasisMotion.press,
      transitionBuilder: (child, a) => FadeTransition(
        opacity: a,
        child: ScaleTransition(scale: Tween(begin: 0.6, end: 1.0).animate(a), child: child),
      ),
      child: busy ? status : labelRow,
    );
    final glass = switch (style) {
      OasisButtonStyle.primary => GlassStyle.primary,
      OasisButtonStyle.ghost => GlassStyle.ghost,
      OasisButtonStyle.gold => GlassStyle.gold,
    };
    Widget box(double t, double? width) => GlassBox(
      style: glass,
      radius: lerpDouble(OasisRadius.button, OasisSize.button / 2, t)!,
      height: OasisSize.button,
      width: width,
      padding: EdgeInsets.symmetric(horizontal: lerpDouble(18, 0, t)!),
      child: ExcludeSemantics(child: Center(child: content)),
    );
    final Widget body = expand
        ? LayoutBuilder(
            builder: (context, c) {
              if (!c.hasBoundedWidth) return box(0, null);
              return TweenAnimationBuilder<double>(
                tween: Tween(end: busy && !reduce ? 1 : 0),
                duration: OasisMotion.chip,
                curve: OasisMotion.spring,
                builder: (_, t, _) => Center(child: box(t, lerpDouble(c.maxWidth, OasisSize.button, t))),
              );
            },
          )
        : box(0, null);
    return Semantics(
      liveRegion: busy,
      child: Opacity(
        opacity: enabled || busy ? 1 : 0.45,
        child: Pressable(
          onTap: enabled ? onPressed : null,
          semanticLabel: done ? '$label, done' : (loading ? '$label, working' : label),
          scale: 0.95,
          child: body,
        ),
      ),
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

  /// How far in from the taps' outer edges the pill is drawn, so it looks as before.
  static const _stepInset = 10.0;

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
                // The pill is drawn 26 tall; the − and + taps sit on top of it, 44 by 44 each.
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      left: _stepInset,
                      right: _stepInset,
                      child: GlassBox(style: fill, radius: 10, height: 26),
                    ),
                    Row(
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
                  ],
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
    // The glyph is small; the tap area reaches past the pill's edges.
    child: SizedBox(
      width: OasisSize.tap,
      height: OasisSize.tap,
      child: Center(child: BrandIcon(icon, color: OasisColors.onInk, size: 16)),
    ),
  );
}
