import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// Animates an integer from its previous value to [value].
class CountUpText extends StatefulWidget {
  const CountUpText({super.key, required this.value, required this.format, required this.style, this.semanticsFormat});

  final int value;
  final String Function(int) format;
  final TextStyle style;
  final String Function(int)? semanticsFormat;

  @override
  State<CountUpText> createState() => _CountUpTextState();
}

class _CountUpTextState extends State<CountUpText> {
  late int _from = widget.value;

  @override
  void didUpdateWidget(CountUpText old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) _from = old.value;
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: (widget.semanticsFormat ?? widget.format)(widget.value),
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          key: ValueKey(widget.value),
          tween: Tween(begin: reduce ? widget.value.toDouble() : _from.toDouble(), end: widget.value.toDouble()),
          duration: OasisMotion.countUp,
          curve: OasisMotion.ease,
          builder: (context, v, _) => Text(widget.format(v.round()), style: widget.style),
        ),
      ),
    );
  }
}
