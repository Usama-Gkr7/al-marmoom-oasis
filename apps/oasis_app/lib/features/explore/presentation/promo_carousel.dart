import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/widgets/catalog_image.dart';

/// Royal-gold heritage carousel of offers and events. Auto-advances; pauses while touched.
class PromoCarousel extends StatefulWidget {
  const PromoCarousel({super.key, required this.promos, required this.onAction});

  final List<Promo> promos;
  final ValueChanged<Promo> onAction;

  @override
  State<PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends State<PromoCarousel> with SingleTickerProviderStateMixin {
  static const _dwell = Duration(milliseconds: 4500);

  final _pages = PageController();

  /// Drives the gold fill in the active dot; when it completes the carousel advances.
  late final AnimationController _progress = AnimationController(vsync: this, duration: _dwell)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) _go(_index + 1);
    });
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _progress.forward();
  }

  void _go(int i) {
    if (!_pages.hasClients || widget.promos.isEmpty) return;
    final n = widget.promos.length;
    _pages.animateToPage((i % n + n) % n, duration: const Duration(milliseconds: 600), curve: OasisMotion.ease);
  }

  @override
  void dispose() {
    _progress.dispose();
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.promos.length;
    return Semantics(
      label: 'Offers and events, ${_index + 1} of $n',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassBox(
            style: const GlassStyle(
              shadows: [
                CssShadow(Color(0x99785014), dy: 22, blur: 44, spread: -20),
                CssShadow(Color(0x59E2B65C), spread: 1),
              ],
            ),
            radius: 26,
            height: 196,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: Stack(
                children: [
                  Listener(
                    onPointerDown: (_) => _progress.stop(),
                    onPointerUp: (_) => _progress.forward(),
                    onPointerCancel: (_) => _progress.forward(),
                    child: PageView.builder(
                      controller: _pages,
                      itemCount: n,
                      onPageChanged: (i) {
                        setState(() => _index = i);
                        _progress.forward(from: 0);
                      },
                      itemBuilder: (context, i) => _Slide(
                        promo: widget.promos[i],
                        active: i == _index,
                        onAction: () => widget.onAction(widget.promos[i]),
                      ),
                    ),
                  ),
                  // Inner gold hairline frame.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Container(
                        margin: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0x80E9C27A)),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 22,
                    bottom: 16,
                    child: Row(
                      children: [
                        for (var i = 0; i < n; i++)
                          GestureDetector(
                            onTap: () => _go(i),
                            behavior: HitTestBehavior.opaque,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
                              child: _Dot(active: i == _index, progress: _progress),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Positioned(
                    right: 16,
                    bottom: 16,
                    child: Row(
                      children: [
                        _ArrowButton(left: true, onTap: () => _go(_index - 1)),
                        const SizedBox(width: 6),
                        _ArrowButton(left: false, onTap: () => _go(_index + 1)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 2),
            child: Text('Sample offers and events for the prototype.', style: OasisText.caption.copyWith(fontSize: 11)),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.active, required this.progress});
  final bool active;
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: OasisMotion.spring,
      width: active ? 30 : 8,
      height: 8,
      decoration: BoxDecoration(color: const Color(0x4DE9C27A), borderRadius: BorderRadius.circular(8)),
      child: active
          ? AnimatedBuilder(
              animation: progress,
              builder: (_, _) => Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: progress.value.clamp(0.27, 1.0),
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: const Color(0xFFF0CF86), borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({required this.left, required this.onTap});
  final bool left;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      semanticLabel: left ? 'Previous offer' : 'Next offer',
      scale: 0.9,
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0x2EE9C27A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0x66E9C27A)),
        ),
        child: Transform.flip(
          flipX: !left,
          child: const OasisIcon(OasisIcons.back, size: 18, color: Color(0xFFF3D892)),
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({required this.promo, required this.active, required this.onAction});

  final Promo promo;
  final bool active;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) => Sheen(
        period: const Duration(milliseconds: 4500),
        opacity: 0.22,
        color: const Color(0xFFFFE2A0),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0.7, -0.7),
                  radius: 1.4,
                  colors: [Color(0xFF7A5520), Color(0xFF2E1F0B), Color(0xFF140D05)],
                  stops: [0, 0.45, 1],
                ),
              ),
            ),
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: c.maxWidth * 0.62,
              child: ClipRect(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    KenBurns(
                      child: ColorFiltered(
                        // Warm heritage grade (sepia .3, saturate 1.15, contrast 1.05).
                        colorFilter: const ColorFilter.matrix([
                          0.93, 0.25, 0.05, 0, -5, //
                          0.10, 0.95, 0.05, 0, -5, //
                          0.06, 0.18, 0.80, 0, -5, //
                          0, 0, 0, 1, 0,
                        ]),
                        child: CatalogImage(art: promo.art, photo: promo.photo),
                      ),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF1A1107), Color(0xBF1A1107), Color(0x001A1107)],
                          stops: [0, 0.22, 0.6],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 22,
              top: 20,
              width: c.maxWidth * 0.58,
              child: Column(
                key: ValueKey(active),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Rise(
                    active: active,
                    index: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(OasisRadius.pill),
                        border: Border.all(color: const Color(0xFFE2B65C)),
                        color: const Color(0x80140D05),
                      ),
                      child: Text(
                        promo.tag,
                        style: OasisText.micro.copyWith(color: const Color(0xFFF3D892), letterSpacing: 0.22),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _Rise(
                    active: active,
                    index: 1,
                    child: ShineText(
                      promo.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      colors: ShineText.champagne,
                      period: const Duration(seconds: 5),
                      style: OasisText.h2.copyWith(
                        fontSize: 19,
                        height: 1.18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.19,
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  _Rise(
                    active: active,
                    index: 2,
                    child: Text(
                      promo.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: OasisText.caption.copyWith(
                        color: const Color(0xFFDCC595),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 7),
                  _Rise(
                    active: active,
                    index: 3,
                    child: Pressable(
                      onTap: onAction,
                      semanticLabel: '${promo.cta}: ${promo.title}',
                      scale: 0.95,
                      child: GlassBox(
                        style: const GlassStyle(
                          fill: CssLinear(135, [Color(0xFFFBE7B0), Color(0xFFE2B05A), Color(0xFFB9832C)], [0, 0.55, 1]),
                          shadows: [CssShadow(Color(0xCCE2B05A), dy: 6, blur: 16, spread: -6)],
                        ),
                        radius: 12,
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              promo.cta,
                              style: OasisText.label.copyWith(
                                color: const Color(0xFF2A1A05),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const OasisIcon(OasisIcons.chevronRight, size: 16, color: Color(0xFF2A1A05)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Slide text steps in one line after another when its slide becomes active.
class _Rise extends StatelessWidget {
  const _Rise({required this.active, required this.index, required this.child});
  final bool active;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      offset: active ? Offset.zero : const Offset(0, 0.4),
      duration: Duration(milliseconds: 500 + index * 80),
      curve: OasisMotion.ease,
      child: AnimatedOpacity(
        opacity: active ? 1 : 0,
        duration: Duration(milliseconds: 400 + index * 80),
        curve: OasisMotion.ease,
        child: child,
      ),
    );
  }
}
