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
