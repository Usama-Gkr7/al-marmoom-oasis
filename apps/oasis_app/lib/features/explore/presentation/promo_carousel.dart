import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/cart.dart';
import '../../../core/providers/explore_filter.dart';
import '../../../core/providers/providers.dart';
import '../../../core/widgets/catalog_image.dart';
import '../../../core/widgets/catalog_sheets.dart';

/// What tapping an offer does, on Home and Explore alike.
void openPromo(BuildContext context, WidgetRef ref, Promo p) {
  final menu = ref.read(menuProvider).value ?? const <MenuItem>[];
  final acts = ref.read(activitiesProvider).value ?? const <Activity>[];
  final sold = ref.read(soldOutProvider).value ?? const <String>{};
  switch (p.action) {
    case PromoAction.openItem:
      final item = menu.where((m) => m.id == p.targetId).firstOrNull;
      if (item != null) showItemSheet(context, item, soldOut: sold.contains(item.id));
    case PromoAction.addDeal:
      for (final id in ['visit', 'karak']) {
        final item = menu.where((m) => m.id == id).firstOrNull;
        if (item != null) ref.read(cartProvider.notifier).addItem(item);
      }
      showOasisToast(
        context,
        title: 'Deal added to your order',
        message: 'Visit Meal + Karak Chai',
        icon: Icons.local_offer_outlined,
      );
    case PromoAction.openRides:
      ref.read(exploreFilterProvider.notifier).tab(ExploreTab.rides);
      context.go('/explore');
    case PromoAction.openActivity:
      final a = acts.where((x) => x.id == p.targetId).firstOrNull;
      if (a != null) showActivitySheet(context, a);
    case PromoAction.notify:
      showOasisToast(
        context,
        title: 'We’ll let you know',
        message: '${p.title} · bookings open soon',
        icon: Icons.notifications_active_outlined,
      );
  }
}

// The carousel's trim: white by day, matte gold on the night theme (carousels may carry gold).
Color get _trim => OasisColors.isDark ? OasisColors.matteGold : Colors.white;
Color _trimA(double a) => _trim.withValues(alpha: a);

/// Editorial carousel of offers and events over the photos: white by day, matte gold at night. Auto-advances; pauses while touched.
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

  /// Drives the fill in the active dot; when it completes the carousel advances.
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
            style: GlassStyle(
              shadows: [
                const CssShadow(Color(0x80000000), dy: 22, blur: 44, spread: -20),
                CssShadow(_trimA(0.15), spread: 1),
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
                  // Inner hairline frame.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Container(
                        margin: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          border: Border.all(color: _trimA(0.25)),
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
      decoration: BoxDecoration(color: _trimA(0.25), borderRadius: BorderRadius.circular(8)),
      child: active
          ? AnimatedBuilder(
              animation: progress,
              builder: (_, _) => Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: progress.value.clamp(0.27, 1.0),
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: _trim, borderRadius: BorderRadius.circular(8)),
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
          color: _trimA(0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _trimA(0.25)),
        ),
        child: Transform.flip(
          flipX: !left,
          child: OasisIcon(OasisIcons.back, size: 18, color: _trim),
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
        color: const Color(0xFFFFFFFF),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0.7, -0.7),
                  radius: 1.4,
                  colors: [Color(0xFF3A3A3C), Color(0xFF1C1C1E), Color(0xFF0E0E0F)],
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
                          colors: [Color(0xFF0E0E0F), Color(0xBF0E0E0F), Color(0x000E0E0F)],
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
                        border: Border.all(color: _trimA(0.6)),
                        color: const Color(0x800E0E0F),
                      ),
                      child: Text(promo.tag, style: OasisText.micro.copyWith(color: _trim, letterSpacing: 0.22)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _Rise(
                    active: active,
                    index: 1,
                    child: Text(
                      promo.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: OasisText.heading.copyWith(fontSize: 24, height: 1.05, color: _trim),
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
                        color: const Color(0xE6FFFFFF),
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
                        // Carousels may carry gold: a matte gold button at night, black by day.
                        style: OasisColors.isDark
                            ? const GlassStyle(fill: CssLinear(180, [Color(0xFFD6BC85), Color(0xFFC5A86E)]))
                            : GlassStyle.gold,
                        radius: OasisRadius.small,
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(promo.cta, style: OasisText.label.copyWith(color: OasisColors.onCta)),
                            const SizedBox(width: 4),
                            OasisIcon(OasisIcons.chevronRight, size: 16, color: OasisColors.onCta),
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
