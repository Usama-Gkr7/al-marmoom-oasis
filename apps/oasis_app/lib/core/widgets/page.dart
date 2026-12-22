import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

/// Scrollable screen with brand padding and an optional back header.
class OasisPage extends StatelessWidget {
  const OasisPage({
    super.key,
    required this.children,
    this.title,
    this.showBack = false,
    this.bottomPadding = 120,
    this.onBack,
    this.maxWidth = OasisLayout.narrow,
  });

  final List<Widget> children;
  final String? title;
  final bool showBack;
  final double bottomPadding;
  final VoidCallback? onBack;

  /// Content width on big screens. Phones always use the full width.
  /// Pass [OasisLayout.maxContent] for screens that spread out (Home, Explore, Orders).
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final wide = OasisLayout.isWide(context);
    final padH = wide ? OasisLayout.widePadH : OasisSpace.screen;
    // The nav and cart bar float over the page (extendBody) and report their height as bottom
    // padding, so the last item can always scroll clear of them.
    final bottom = math.max(bottomPadding, MediaQuery.paddingOf(context).bottom + 24);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth + padH * 2),
            child: ListView(
              padding: EdgeInsets.fromLTRB(padH, wide ? OasisLayout.widePadTop : 12, padH, wide ? 100 : bottom),
              children: [
                if (showBack || title != null)
                  EntryRise(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        children: [
                          if (showBack)
                            OasisIconButton(
                              icon: Icons.chevron_left_rounded,
                              semanticLabel: 'Back',
                              onPressed: onBack ?? () => context.canPop() ? context.pop() : context.go('/home'),
                            ),
                          if (showBack && title != null) const SizedBox(width: 14),
                          if (title != null)
                            Expanded(
                              child: Semantics(
                                header: true,
                                child: Text(title!, style: OasisText.h2.copyWith(fontSize: 20)),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                for (var i = 0; i < children.length; i++) EntryRise(index: i + 1, child: children[i]),
              ],
            ),
          ),
        ),
      ),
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
