import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'buttons.dart';
import 'desert_scene.dart';
import 'icons.dart';

/// Shown when a list has nothing yet.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.picture,
    this.scene = false,
  });

  /// A photo shown in a rounded frame instead of the icon tile.
  final Widget? picture;

  /// The painted desert scene (sun, dunes and palms) instead of the icon tile.
  final bool scene;
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 8),
      child: Column(
        // Only as tall as its content, so a parent can centre it on an empty screen.
        mainAxisSize: MainAxisSize.min,
        children: [
          if (scene)
            ClipRRect(
              borderRadius: BorderRadius.circular(OasisRadius.card),
              child: const SizedBox(height: 150, child: DesertScene(cast: DesertSceneCast.quiet, rise: false)),
            )
          else if (picture != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(OasisRadius.card),
              child: SizedBox(height: 150, width: double.infinity, child: picture),
            )
          else
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(gradient: OasisGradients.goldTint, borderRadius: BorderRadius.circular(24)),
              child: BrandIcon(icon, size: 34, color: OasisColors.accent),
            ),
          const SizedBox(height: 16),
          Text(title, style: OasisText.h2, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(message, style: OasisText.caption, textAlign: TextAlign.center),
          if (actionLabel != null) ...[
            const SizedBox(height: 18),
            OasisButton(label: actionLabel!, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}

/// Friendly error with a retry button. Never shows raw error text.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.wifi_off_rounded,
      title: 'Something went wrong',
      message: message,
      actionLabel: onRetry == null ? null : 'Try again',
      onAction: onRetry,
    );
  }
}

/// Centered spinner in brand ink.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(40),
      child: Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(strokeWidth: 2.6, color: OasisColors.ink),
        ),
      ),
    );
  }
}

/// The shape of content while it loads: matte blocks where the photos and text will be, breathing
/// softly so the screen feels alive, then replaced by the real thing without a jump. Still when the
/// phone asks for less motion. Read by screen readers as "Loading".
class _Skeleton extends StatefulWidget {
  const _Skeleton({required this.child});
  final Widget child;

  @override
  State<_Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<_Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loading',
    child: ExcludeSemantics(
      child: FadeTransition(
        opacity: Tween(begin: 0.55, end: 1.0).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
        child: widget.child,
      ),
    ),
  );
}

/// One matte placeholder block.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, this.height = 12, this.radius = 6});
  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: OasisColors.ink.withValues(alpha: OasisColors.isDark ? 0.08 : 0.06),
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

/// Loading rows for lists of orders, notifications and wallet lines: a thumbnail and two lines.
class SkeletonRows extends StatelessWidget {
  const SkeletonRows({super.key, this.count = 4});
  final int count;

  @override
  Widget build(BuildContext context) => _Skeleton(
    child: Column(
      children: [
        for (var i = 0; i < count; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(OasisRadius.row),
                border: Border.all(color: OasisColors.line),
              ),
              child: Row(
                children: [
                  const SkeletonBox(width: 48, height: 48, radius: 12),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Lengths vary a little, so the rows do not read as a pattern.
                        FractionallySizedBox(widthFactor: i.isEven ? 0.55 : 0.4, child: const SkeletonBox(height: 13)),
                        const SizedBox(height: 8),
                        FractionallySizedBox(widthFactor: i.isEven ? 0.35 : 0.5, child: const SkeletonBox(height: 10)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const SkeletonBox(width: 44, height: 12),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

/// Loading cards in a grid, like the menu: a photo and two lines each.
class SkeletonGrid extends StatelessWidget {
  const SkeletonGrid({super.key, this.count = 4, this.columns = 2, this.itemHeight = 252});
  final int count;
  final int columns;

  /// The real card's height, so the grid does not move when the menu arrives.
  final double itemHeight;

  @override
  Widget build(BuildContext context) => _Skeleton(
    child: GridView(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisExtent: itemHeight,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (var i = 0; i < count; i++)
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SkeletonBox(width: double.infinity, height: double.infinity, radius: 18),
              ),
              SizedBox(height: 10),
              FractionallySizedBox(widthFactor: 0.7, child: SkeletonBox(height: 13)),
              SizedBox(height: 6),
              FractionallySizedBox(widthFactor: 0.35, child: SkeletonBox(height: 11)),
            ],
          ),
      ],
    ),
  );
}

/// Loading cards side by side, like the dish carousel on Home.
class SkeletonCarousel extends StatelessWidget {
  const SkeletonCarousel({super.key, this.height = 136});
  final double height;

  @override
  Widget build(BuildContext context) => _Skeleton(
    child: SizedBox(
      height: height,
      child: Row(
        children: [
          Expanded(flex: 5, child: SkeletonBox(height: height, radius: 24)),
          const SizedBox(width: 12),
          Expanded(flex: 2, child: SkeletonBox(height: height * 0.88, radius: 24)),
        ],
      ),
    ),
  );
}

/// Section title with an optional action on the right.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 32, bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Semantics(header: true, child: Text(title, style: OasisText.heading)),
          ),
          ?action,
        ],
      ),
    );
  }
}

/// Hands a skeleton over to the real content with a short fade and a 4 px rise, instead of a jump.
/// Wrap the whole loading / error / data switch: only a change of kind (skeleton to list) animates;
/// later updates to the same list do not. Reduced motion swaps at once.
class SkeletonHandoff extends StatelessWidget {
  const SkeletonHandoff({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 320),
    switchInCurve: OasisMotion.ease,
    switchOutCurve: Curves.easeOut,
    layoutBuilder: (current, previous) => Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
    transitionBuilder: (child, a) => FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.015), end: Offset.zero).animate(a),
        child: child,
      ),
    ),
    child: child,
  );
}
