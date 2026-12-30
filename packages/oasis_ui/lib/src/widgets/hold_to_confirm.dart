import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';

/// A button the person holds until it fills, for staff and admin actions that move money or
/// cannot be undone (a refund, a cancel with refund, removing a ride). Letting go early empties it
/// again and nothing happens. With a screen reader or switch access on it is an ordinary button,
/// since holding is hard there.
class HoldToConfirm extends StatefulWidget {
  const HoldToConfirm({
    super.key,
    required this.label,
    required this.onConfirmed,
    this.hint = 'Hold to confirm',
    this.destructive = true,
    this.holdFor = const Duration(milliseconds: 1200),
  });

  /// What it does, for example "Refund AED 50".
  final String label;

  /// Null shows the button greyed out.
  final VoidCallback? onConfirmed;

  /// The small line under the label while idle.
  final String hint;
  final bool destructive;
  final Duration holdFor;

  @override
  State<HoldToConfirm> createState() => _HoldToConfirmState();
}

class _HoldToConfirmState extends State<HoldToConfirm> with SingleTickerProviderStateMixin {
  late final _fill = AnimationController(vsync: this, duration: widget.holdFor)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) _confirm();
    });
  bool _fired = false;
  Timer? _reset;

  @override
  void dispose() {
    _reset?.cancel();
    _fill.dispose();
    super.dispose();
  }

  void _confirm() {
    if (_fired || widget.onConfirmed == null) return;
    _fired = true;
    unawaited(HapticFeedback.heavyImpact());
    widget.onConfirmed!();
    // Still here a moment later (the action refused, say a missing reason): ready to hold again.
    _reset = Timer(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      _fired = false;
      _fill.value = 0;
    });
  }

  void _start() {
    if (widget.onConfirmed == null || _fired) return;
    unawaited(HapticFeedback.selectionClick());
    _fill.forward();
  }

  void _stop() {
    if (_fired) return;
    // Empties quicker than it fills, so a slip is clearly undone.
    _fill.animateBack(0, duration: const Duration(milliseconds: 250));
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onConfirmed != null;
    final tone = widget.destructive ? OasisColors.danger : OasisColors.ink;
    final tint = widget.destructive ? OasisColors.dangerTint : OasisColors.goldTint;
    final tapOnly = MediaQuery.accessibleNavigationOf(context);
    final button = AnimatedBuilder(
      animation: _fill,
      builder: (context, _) => Container(
        height: OasisSize.button + 10,
        decoration: BoxDecoration(
          color: tint,
          borderRadius: BorderRadius.circular(OasisRadius.button),
          border: Border.all(color: tone.withValues(alpha: enabled ? 0.35 : 0.15)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // The fill grows from the left while held.
            FractionallySizedBox(
              widthFactor: _fill.value,
              heightFactor: 1,
              child: ColoredBox(color: tone.withValues(alpha: 0.18)),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: OasisText.bodyStrong.copyWith(color: enabled ? tone : OasisColors.muted),
                  ),
                  Text(
                    _fill.value == 0 ? (tapOnly ? 'Double tap to confirm' : widget.hint) : 'Keep holding',
                    style: OasisText.caption.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      onTap: enabled ? _confirm : null,
      // Raw pointer events, not a tap gesture: a tap would be cancelled once the hold turns long.
      child: tapOnly
          ? GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: enabled ? _confirm : null,
              child: Opacity(opacity: enabled ? 1 : 0.5, child: button),
            )
          : Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (_) => _start(),
              onPointerUp: (_) => _stop(),
              onPointerCancel: (_) => _stop(),
              child: Opacity(opacity: enabled ? 1 : 0.5, child: button),
            ),
    );
  }
}
