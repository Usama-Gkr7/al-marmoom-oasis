import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'glass.dart';
import 'icons.dart';
import 'motion.dart';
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
    Widget box = GlassBox(
      style: glass,
      radius: OasisRadius.button,
      height: OasisSize.button,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: ExcludeSemantics(child: content),
    );
    // No moving shine on the night theme's matte button: calm, not glossy.
    if (style == OasisButtonStyle.primary && enabled && !OasisColors.isDark) {
      box = Sheen(
        period: const Duration(milliseconds: 3200),
        travelFraction: 0.6,
        opacity: 0.28,
        borderRadius: BorderRadius.circular(OasisRadius.button),
        child: box,
      );
    }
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
            width: 28,
            height: 28,
            child: BrandIcon(Icons.add_rounded, color: OasisColors.onInk, size: 18),
          ),
        ),
      ),
    );
  }
}
