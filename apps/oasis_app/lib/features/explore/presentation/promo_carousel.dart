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

// The royal gold of the offers carousel (CEO direction: gold lives in the carousels, the card and
// the logo). Readable text on the dark slide stays light gold or cream.
const _gold = Color(0xFFE2B65C);
const _goldLight = Color(0xFFF3D892);
const _goldSoft = Color(0xFFDCC595);
const _goldText = LinearGradient(colors: [Color(0xFFFBEEC6), Color(0xFFE2B65C), Color(0xFFFFF3D0), Color(0xFFE2B65C)]);
const _goldButton = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFFBE7B0), Color(0xFFE2B05A), Color(0xFFB9832C)],
  stops: [0, 0.55, 1],
);

/// Offers and events in royal gold: warm gold light, a faint gold lattice and frame, photos on the
/// right. Auto-advances (the gold dots fill as it waits); pauses while touched.
class PromoCarousel extends StatefulWidget {
  const PromoCarousel({super.key, required this.promos, required this.onAction});

  final List<Promo> promos;
  final ValueChanged<Promo> onAction;

  @override
  State<PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends State<PromoCarousel> with SingleTickerProviderStateMixin {
  static const _dwell = Duration(milliseconds: 4500);
  static const height = 196.0;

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
      child: GlassBox(
        style: const GlassStyle(
          shadows: [
            CssShadow(Color(0x99785014), dy: 22, blur: 44, spread: -20),
            CssShadow(Color(0x59E2B65C), spread: 1),
          ],
        ),
        radius: 26,
        height: height,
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
              // The gold hairline frame.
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
                child: ExcludeSemantics(
                  child: Row(
                    children: [
                      for (var i = 0; i < n; i++) ...[
                        _Dot(active: i == _index, progress: _progress),
                        const SizedBox(width: 6),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A gold dot; the active one stretches and fills while the slide waits.
class _Dot extends StatelessWidget {
  const _Dot({required this.active, required this.progress});
  final bool active;
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 400),
    curve: OasisMotion.ease,
    width: active ? 30 : 8,
    height: 8,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(color: const Color(0x4DE9C27A), borderRadius: BorderRadius.circular(8)),
    child: active
        ? AnimatedBuilder(
            animation: progress,
            builder: (_, _) => FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress.value,
              child: const ColoredBox(color: Color(0xFFF0CF86)),
            ),
          )
        : null,
  );
}

class _Slide extends StatelessWidget {
  const _Slide({required this.promo, required this.active, required this.onAction});

  final Promo promo;
  final bool active;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) => Pressable(
        onTap: onAction,
        semanticLabel: '${promo.cta}: ${promo.title}',
        scale: 0.98,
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
            const IgnorePointer(
              child: RepaintBoundary(child: CustomPaint(painter: _GoldLattice())),
            ),
            Positioned(
              left: 22,
              top: 20,
              bottom: 34,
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
                        border: Border.all(color: _gold),
                        color: const Color(0x80140D05),
                      ),
                      child: Text(promo.tag, style: OasisText.micro.copyWith(color: _goldLight, letterSpacing: 0.2)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Flexible(
                    child: _Rise(
                      active: active,
                      index: 1,
                      child: ShaderMask(
                        shaderCallback: _goldText.createShader,
                        child: Text(
                          promo.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: OasisText.title.copyWith(
                            fontSize: 19,
                            height: 1.18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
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
                      style: OasisText.caption.copyWith(color: _goldSoft, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const Spacer(),
                  _Rise(
                    active: active,
                    index: 3,
                    child: Container(
                      height: 34,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        gradient: _goldButton,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(color: Color(0xCCE2B05A), blurRadius: 16, offset: Offset(0, 6), spreadRadius: -6),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            promo.cta,
                            style: OasisText.label.copyWith(
                              color: const Color(0xFF2A1A05),
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right_rounded, size: 16, color: Color(0xFF2A1A05)),
                        ],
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

/// The faint gold lattice over the slide: a square, the same square turned, and a small ring.
class _GoldLattice extends CustomPainter {
  const _GoldLattice();

  @override
  void paint(Canvas canvas, Size size) {
    const cell = 44.0;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0x21E9C27A);
    final square = Rect.fromCenter(center: Offset.zero, width: 20, height: 20);
    for (var y = cell / 2; y < size.height + cell; y += cell) {
      for (var x = cell / 2; x < size.width + cell; x += cell) {
        canvas
          ..save()
          ..translate(x, y)
          ..drawRect(square, paint)
          ..rotate(0.785398)
          ..drawRect(square, paint)
          ..restore()
          ..drawCircle(Offset(x, y), 4, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_GoldLattice old) => false;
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
