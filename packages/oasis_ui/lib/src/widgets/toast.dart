import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';

import 'dart:async';

import 'icons.dart';
import 'surfaces.dart';

/// Shows a frosted toast at the top that springs in and fades out.
void showOasisToast(
  BuildContext context, {
  required String title,
  String? message,
  IconData icon = Icons.check_rounded,
}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _Toast(title: title, message: message, icon: icon, onDone: () => entry.remove()),
  );
  overlay.insert(entry);
}

class _Toast extends StatefulWidget {
  const _Toast({required this.title, required this.message, required this.icon, required this.onDone});

  final String title;
  final String? message;
  final IconData icon;
  final VoidCallback onDone;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: OasisMotion.sheet,
    reverseDuration: const Duration(milliseconds: 300),
  );

  Timer? _hide;

  @override
  void initState() {
    super.initState();
    _c.forward();
    _hide = Timer(const Duration(milliseconds: 3200), () async {
      if (!mounted) return;
      await _c.reverse();
      widget.onDone();
    });
  }

  @override
  void dispose() {
    _hide?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slide = CurvedAnimation(parent: _c, curve: OasisMotion.spring, reverseCurve: Curves.easeIn);
    return Positioned(
      left: 12,
      right: 12,
      top: MediaQuery.paddingOf(context).top + 10,
      child: FadeTransition(
        opacity: _c,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, -1.4), end: Offset.zero).animate(slide),
          child: Semantics(
            liveRegion: true,
            label: '${widget.title}. ${widget.message ?? ''}',
            child: ExcludeSemantics(
              child: FrostedGlass(
                radius: OasisRadius.card,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: OasisGradients.black,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: BrandIcon(widget.icon, color: OasisColors.goldLight, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(widget.title, style: OasisText.title.copyWith(fontSize: 14)),
                          if (widget.message != null)
                            Text(widget.message!, style: OasisText.caption.copyWith(fontSize: 12), maxLines: 2),
                        ],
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
