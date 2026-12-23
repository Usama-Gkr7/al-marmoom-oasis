import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'buttons.dart';
import 'icons.dart';
import 'pressable.dart';

/// Asks before an action that is hard to undo (log out, delete account). The safe choice is the
/// black button; the action is the quieter one under it, in red when [destructive].
/// Returns true only when the action was chosen.
Future<bool> showOasisConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Stay',
  IconData icon = Icons.logout_rounded,
  bool destructive = false,
}) async {
  final yes = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: cancelLabel,
    barrierColor: const Color(0x8C111111),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (c, _, _) => _ConfirmDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      icon: icon,
      destructive: destructive,
    ),
    transitionBuilder: (c, a, _, child) {
      final t = CurvedAnimation(parent: a, curve: OasisMotion.spring);
      return FadeTransition(
        opacity: t,
        child: ScaleTransition(scale: Tween(begin: 0.96, end: 1.0).animate(t), child: child),
      );
    },
  );
  return yes ?? false;
}

class _ConfirmDialog extends StatelessWidget {
  const _ConfirmDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.icon,
    required this.destructive,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final IconData icon;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final actionColor = destructive ? OasisColors.danger : OasisColors.ink;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(OasisSpace.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Material(
            type: MaterialType.transparency,
            child: Semantics(
              scopesRoute: true,
              namesRoute: true,
              explicitChildNodes: true,
              label: title,
              child: Container(
                padding: const EdgeInsets.fromLTRB(OasisSpace.xl, OasisSpace.xl, OasisSpace.xl, OasisSpace.lg),
                decoration: BoxDecoration(
                  color: OasisColors.surface,
                  borderRadius: BorderRadius.circular(OasisRadius.hero),
                  border: Border.all(color: OasisColors.line),
                  boxShadow: OasisShadows.hero,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: destructive ? OasisColors.dangerTint : OasisColors.black,
                        shape: BoxShape.circle,
                        border: destructive ? null : Border.all(color: OasisColors.gold),
                      ),
                      child: BrandIcon(icon, color: destructive ? OasisColors.danger : OasisColors.goldLight),
                    ),
                    const SizedBox(height: OasisSpace.lg),
                    Text(title, style: OasisText.heading.copyWith(fontSize: 22), textAlign: TextAlign.center),
                    const SizedBox(height: OasisSpace.sm),
                    Text(message, style: OasisText.body, textAlign: TextAlign.center),
                    const SizedBox(height: OasisSpace.xl),
                    OasisButton(label: cancelLabel, onPressed: () => Navigator.of(context).pop(false)),
                    const SizedBox(height: OasisSpace.sm),
                    Pressable(
                      onTap: () => Navigator.of(context).pop(true),
                      semanticLabel: confirmLabel,
                      child: Container(
                        height: 48,
                        alignment: Alignment.center,
                        child: Text(confirmLabel, style: OasisText.title.copyWith(fontSize: 15, color: actionColor)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
