import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

/// Scrollable screen with brand padding and an optional back header. As the page scrolls, a small
/// frosted bar with the screen's name ([barTitle], or [title]) fades in at the top, iPhone style.
class OasisPage extends StatefulWidget {
  const OasisPage({
    super.key,
    required this.children,
    this.title,
    this.barTitle,
    this.showBack = false,
    this.bottomPadding = 120,
    this.onBack,
    this.maxWidth = OasisLayout.narrow,
  });

  final List<Widget> children;
  final String? title;

  /// The name in the small bar, for screens that draw their own big title (Explore, Orders).
  final String? barTitle;
  final bool showBack;
  final double bottomPadding;
  final VoidCallback? onBack;

  /// Content width on big screens. Phones always use the full width.
  /// Pass [OasisLayout.maxContent] for screens that spread out (Home, Explore, Orders).
  final double maxWidth;

  @override
  State<OasisPage> createState() => _OasisPageState();
}

class _OasisPageState extends State<OasisPage> {
  final _scroll = ScrollController();

  // 0 with the big title in view, 1 once it has scrolled under the bar.
  final _collapsed = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final v = ((_scroll.offset - 20) / 28).clamp(0.0, 1.0);
      if ((v - _collapsed.value).abs() > 0.02 || v == 0 || v == 1) _collapsed.value = v;
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _collapsed.dispose();
    super.dispose();
  }

  void _back() {
    final onBack = widget.onBack;
    if (onBack != null) return onBack();
    context.canPop() ? context.pop() : context.go('/explore');
  }

  @override
  Widget build(BuildContext context) {
    final wide = OasisLayout.isWide(context);
    final padH = wide ? OasisLayout.widePadH : OasisSpace.screen;
    // The nav and cart bar float over the page (extendBody) and report their height as bottom
    // padding, so the last item can always scroll clear of them.
    final bottom = math.max(widget.bottomPadding, MediaQuery.paddingOf(context).bottom + 24);
    final title = widget.title;
    final barTitle = widget.barTitle ?? title;
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: widget.maxWidth + padH * 2),
                child: ListView(
                  controller: _scroll,
                  padding: EdgeInsets.fromLTRB(padH, wide ? OasisLayout.widePadTop : 12, padH, wide ? 100 : bottom),
                  children: [
                    if (widget.showBack || title != null)
                      EntryRise(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Row(
                            children: [
                              if (widget.showBack)
                                OasisIconButton(
                                  icon: Icons.chevron_left_rounded,
                                  semanticLabel: 'Back',
                                  onPressed: _back,
                                ),
                              if (widget.showBack && title != null) const SizedBox(width: 14),
                              if (title != null)
                                Expanded(
                                  child: Semantics(header: true, child: Text(title, style: OasisText.heading)),
                                ),
                            ],
                          ),
                        ),
                      ),
                    for (var i = 0; i < widget.children.length; i++) EntryRise(index: i + 1, child: widget.children[i]),
                  ],
                ),
              ),
            ),
          ),
          if (barTitle != null)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: _CollapsedBar(collapsed: _collapsed, title: barTitle, onBack: widget.showBack ? _back : null),
            ),
        ],
      ),
    );
  }
}

/// The small frosted bar that takes over from a big title once it scrolls away.
class _CollapsedBar extends StatelessWidget {
  const _CollapsedBar({required this.collapsed, required this.title, this.onBack});
  final ValueListenable<double> collapsed;
  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return ValueListenableBuilder<double>(
      valueListenable: collapsed,
      builder: (context, v, _) {
        if (v == 0) return const SizedBox.shrink();
        return Opacity(
          opacity: v,
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                height: top + 46,
                padding: EdgeInsets.only(top: top),
                decoration: BoxDecoration(
                  color: OasisColors.background.withValues(alpha: 0.72),
                  border: Border(bottom: BorderSide(color: OasisColors.line)),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text(title, style: OasisText.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    if (onBack != null)
                      Positioned(
                        left: 6,
                        child: OasisIconButton(
                          icon: Icons.chevron_left_rounded,
                          semanticLabel: 'Back',
                          onPressed: onBack!,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Small three-step progress bar used during sign-up.
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.value});
  final double value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 22),
    child: GoldProgressBar(value: value, height: 6),
  );
}
