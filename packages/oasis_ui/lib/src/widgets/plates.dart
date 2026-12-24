import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'icons.dart';
import 'motion.dart';

/// A round plate: the photo clipped to a circle inside a white rim, with a soft drop shadow.
class Plate extends StatelessWidget {
  const Plate({super.key, required this.child, required this.size, this.rim = true});

  final Widget child;
  final double size;
  final bool rim;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(rim ? size * 0.045 : 0),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: OasisColors.surface,
        boxShadow: [
          BoxShadow(
            color: const Color(0x47000000),
            offset: Offset(0, size * 0.08),
            blurRadius: size * 0.16,
            spreadRadius: -size * 0.04,
          ),
        ],
      ),
      child: ClipOval(child: SizedBox.expand(child: child)),
    );
  }
}

/// Slide the gold knob to the end to confirm (slide to pay). Releasing early springs it back.
/// Screen readers get a plain button with the same [label]. While [busy] the knob spins.
class SlideToConfirm extends StatefulWidget {
  const SlideToConfirm({
    super.key,
    required this.label,
    required this.onConfirmed,
    this.busy = false,
    this.busyLabel = 'Paying…',
  });

  final String label;
  final VoidCallback onConfirmed;
  final bool busy;
  final String busyLabel;

  @override
  State<SlideToConfirm> createState() => _SlideToConfirmState();
}

class _SlideToConfirmState extends State<SlideToConfirm> with SingleTickerProviderStateMixin {
  static const _height = 64.0;
  static const _knob = 56.0;
  double _pos = 0;
  double _max = 1;
  late final AnimationController _back = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  double _from = 0;

  @override
  void initState() {
    super.initState();
    _back.addListener(() => setState(() => _pos = _from * (1 - OasisMotion.spring.transform(_back.value))));
  }

  @override
  void didUpdateWidget(SlideToConfirm old) {
    super.didUpdateWidget(old);
    // A failed payment hands the slider back.
    if (old.busy && !widget.busy) _release();
  }

  @override
  void dispose() {
    _back.dispose();
    super.dispose();
  }

  void _release() {
    _from = _pos;
    _back.forward(from: 0);
  }

  void _end() {
    if (_pos >= _max * 0.85) {
      HapticFeedback.mediumImpact();
      setState(() => _pos = _max);
      widget.onConfirmed();
    } else {
      _release();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.busy ? widget.busyLabel : widget.label,
      onTap: widget.busy ? null : widget.onConfirmed,
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, c) {
            _max = math.max(1, c.maxWidth - _knob - 8);
            final pos = widget.busy ? _max : _pos;
            final f = pos / _max;
            return Container(
              height: _height,
              decoration: BoxDecoration(
                gradient: OasisGradients.black,
                borderRadius: BorderRadius.circular(_height / 2),
                border: Border.all(color: const Color(0x33FFFFFF)),
                boxShadow: OasisShadows.primaryButton,
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 4,
                    top: 4,
                    bottom: 4,
                    width: _knob + pos,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0x1FFFFFFF),
                        borderRadius: BorderRadius.circular(_knob / 2),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    left: _knob + 12,
                    right: 16,
                    child: Center(
                      child: Opacity(
                        opacity: widget.busy ? 1 : (1 - f * 1.4).clamp(0.0, 1.0),
                        child: Text(
                          widget.busy ? widget.busyLabel : widget.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: OasisText.label.copyWith(fontSize: 15, color: OasisColors.onInk),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 4 + pos,
                    top: 4,
                    width: _knob,
                    height: _knob,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onHorizontalDragStart: widget.busy ? null : (_) => _back.stop(),
                      onHorizontalDragUpdate: widget.busy
                          ? null
                          : (d) => setState(() => _pos = (_pos + d.delta.dx).clamp(0, _max)),
                      onHorizontalDragEnd: widget.busy ? null : (_) => _end(),
                      child: DecoratedBox(
                        // A white knob on the black track, in both themes.
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.white, Color(0xFFE5E5EA)],
                          ),
                        ),
                        child: Center(
                          child: widget.busy
                              ? SizedBox.square(
                                  dimension: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2.5, color: OasisColors.black),
                                )
                              : const BrandIcon(Icons.arrow_forward_rounded, color: OasisColors.black, size: 24),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
