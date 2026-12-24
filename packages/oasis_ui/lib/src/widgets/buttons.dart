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
      // Dark text on the night theme's ivory button.
      OasisButtonStyle.primary => OasisColors.isDark ? OasisColors.black : OasisColors.onInk,
      OasisButtonStyle.ghost => OasisColors.ink,
      OasisButtonStyle.gold => OasisColors.isDark ? const Color(0xFFD9C08A) : OasisColors.goldLight,
    };
    final enabled = onPressed != null && !loading;
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.4, color: fg))
        else ...[
          if (icon != null) ...[BrandIcon(icon, size: 20, color: fg), const SizedBox(width: 8)],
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
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ExcludeSemantics(child: content),
    );
    // No moving shine on the night theme's ivory button: calm, not flashy.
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
        constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            style: OasisText.label.copyWith(
              decoration: TextDecoration.underline,
              decorationColor: OasisColors.gold,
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
        constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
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
    this.size = 44,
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
      child: GlassBox(
        style: GlassStyle.frostedFlat,
        radius: 14,
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            BrandIcon(icon, size: 21),
            if (badge)
              Positioned(
                top: 10,
                right: 11,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: OasisColors.badge, shape: BoxShape.circle),
                ),
              ),
          ],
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
        width: 44,
        height: 44,
        child: Center(
          child: GlassBox(
            // Gold-rimmed with a gold plus at night, so it stands out on the dark cards.
            style: OasisColors.isDark
                ? const GlassStyle(
                    fill: CssLinear(135, [Color(0xFF151515), Color(0xFF0A0A0A)]),
                    border: Color(0x99C9A96A),
                  )
                : const GlassStyle(fill: CssLinear(135, [Color(0xFF3A3A3A), Color(0xFF111111)])),
            radius: 11,
            width: 32,
            height: 32,
            child: BrandIcon(
              Icons.add_rounded,
              color: OasisColors.isDark ? const Color(0xFFD9C08A) : OasisColors.onInk,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}
