import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// Progress towards a goal: a track that fills from empty when it appears, in [colors], with a
/// marker at the end that softly glows. Still, and already full, when the phone asks for less motion.
class UnlockBar extends StatefulWidget {
  const UnlockBar({super.key, required this.value, required this.colors, this.height = 8});

  /// From 0 to 1.
  final double value;

  /// Light to deep.
  final List<Color> colors;
  final double height;

  @override
  State<UnlockBar> createState() => _UnlockBarState();
}

class _UnlockBarState extends State<UnlockBar> with SingleTickerProviderStateMixin {
  late final AnimationController _glow = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _glow.value = 0;
      _glow.stop();
    } else if (!_glow.isAnimating) {
      _glow.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final deep = widget.colors.last;
    const knob = 18.0;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: still ? widget.value : 0, end: widget.value.clamp(0, 1)),
      duration: still ? Duration.zero : const Duration(milliseconds: 1100),
      curve: OasisMotion.ease,
      builder: (context, v, _) => LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          final x = (w * v).clamp(knob / 2, w - knob / 2);
          return SizedBox(
            height: knob + 8,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.centerLeft,
              children: [
                Container(
                  height: widget.height,
                  decoration: BoxDecoration(
                    color: OasisColors.ink.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(widget.height),
                  ),
                ),
                Container(
                  width: x,
                  height: widget.height,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: widget.colors),
                    borderRadius: BorderRadius.circular(widget.height),
                  ),
                ),
                Positioned(
                  left: x - knob / 2,
                  child: AnimatedBuilder(
                    animation: _glow,
                    builder: (context, _) => Container(
                      width: knob,
                      height: knob,
                      decoration: BoxDecoration(
                        color: OasisColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: deep, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: deep.withValues(alpha: 0.12 + 0.14 * _glow.value),
                            spreadRadius: 3 + 3 * _glow.value,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
