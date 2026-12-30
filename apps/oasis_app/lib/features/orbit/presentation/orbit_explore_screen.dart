import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/cart.dart';
import '../../../core/providers/providers.dart';
import '../../../core/widgets/catalog_image.dart';
import '../../../core/widgets/catalog_sheets.dart';
import '../../../core/widgets/fly_to_cart.dart';
import 'orbit_parts.dart';

/// One thing on the wheel: a dish or a ride, as Orbit shows it.
class _Pick {
  const _Pick({
    required this.id,
    required this.name,
    required this.description,
    required this.art,
    required this.photo,
    required this.price,
    required this.facts,
    required this.soldOut,
    this.item,
    this.activity,
  });
  final String id;
  final String name;
  final String description;
  final String art;
  final String? photo;
  final String price;
  final List<String> facts;
  final bool soldOut;
  final MenuItem? item;
  final Activity? activity;
}

/// Explore, Orbit design: the chosen dish or ride is a large round plate; the others wait on a
/// slowly turning ring around it. Swipe sideways (or tap a small plate) to bring one to the middle.
/// The list button opens the Heritage list view for scanning the whole menu.
class OrbitExploreScreen extends ConsumerStatefulWidget {
  const OrbitExploreScreen({super.key});

  @override
  ConsumerState<OrbitExploreScreen> createState() => _OrbitExploreScreenState();
}

class _OrbitExploreScreenState extends ConsumerState<OrbitExploreScreen> with SingleTickerProviderStateMixin {
  static const _sections = ['Mains', 'Sides', 'Drinks', 'Bites', 'Rides', 'Henna'];

  /// Where the wheel stands: 0 is the first pick in the middle, 1.5 is halfway to the third.
  late final _turn = AnimationController.unbounded(vsync: this);
  int _section = 0;

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  List<_Pick> _picks(List<MenuItem> menu, List<Activity> acts, Set<String> sold) {
    if (_section < 4) {
      final cat = MenuCategory.values[_section];
      return [
        for (final m in menu.where((m) => m.category == cat))
          _Pick(
            id: m.id,
            name: m.name,
            description: m.description,
            art: m.art,
            photo: m.photo,
            price: Money.format(m.priceFils),
            facts: [if (m.unitLabel != null) m.unitLabel!, ...m.tags.take(2)],
            soldOut: sold.contains(m.id),
            item: m,
          ),
      ];
    }
    final henna = _section == 5;
    return [
      for (final a in acts.where((a) => (a.kind == ActivityKind.henna) == henna))
        _Pick(
          id: a.id,
          name: a.name,
          description: a.description,
          art: a.art,
          photo: a.photo,
          price: a.options.length > 1
              ? 'from ${Money.format(a.fromPriceFils)}'
              : Money.format(a.options.first.priceFils),
          facts: [
            if (a.options.any((o) => o.minutes != null))
              a.options.where((o) => o.minutes != null).map((o) => '${o.minutes} min').join(' · '),
            if (a.unitLabel != null) a.unitLabel!,
            if (a.station.isNotEmpty) a.station,
          ],
          soldOut: sold.contains(a.id),
          activity: a,
        ),
    ];
  }

  void _pickSection(int i) {
    if (i == _section) return;
    _turn.stop();
    _turn.value = 0;
    setState(() => _section = i);
  }

  void _goTo(int i, int count) {
    if (count == 0) return;
    final target = i.clamp(0, count - 1).toDouble();
    if (MediaQuery.disableAnimationsOf(context)) {
      _turn.value = target;
    } else {
      _turn.animateTo(target, duration: const Duration(milliseconds: 520), curve: OasisMotion.spring);
    }
    unawaited(HapticFeedback.selectionClick());
  }

  void _open(_Pick p) {
    if (p.activity != null) {
      showActivitySheet(context, p.activity!);
    } else {
      showItemSheet(context, p.item!, soldOut: p.soldOut);
    }
  }

  void _add(_Pick p, BuildContext buttonContext) {
    final item = p.item;
    // Rides need a length and dishes with choices need a pick: their sheet asks.
    if (item == null || item.choices.isNotEmpty) return _open(p);
    ref.read(cartProvider.notifier).addItem(item);
    final box = buttonContext.findRenderObject() as RenderBox?;
    flyToCart(
      context,
      box?.localToGlobal(box.size.center(Offset.zero)),
      thumb: CatalogImage(art: item.art, photo: item.photo),
    );
    showOasisToast(
      context,
      title: 'Added · +${LoyaltyRules.pointsFor(item.priceFils)} points when you order',
      message: item.name,
      icon: Icons.add_rounded,
    );
  }

  @override
  Widget build(BuildContext context) {
    final menu = ref.watch(menuProvider);
    final acts = ref.watch(activitiesProvider);
    final sold = ref.watch(soldOutProvider).value ?? const <String>{};
    final loading = (menu.isLoading && !menu.hasValue) || (acts.isLoading && !acts.hasValue);
    final error = menu.error ?? acts.error;
    final picks = _picks(menu.value ?? const [], acts.value ?? const [], sold);
    final top = MediaQuery.paddingOf(context).top;
    final bottom = math.max(120.0, MediaQuery.paddingOf(context).bottom + 24);

    return Scaffold(
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: EdgeInsets.fromLTRB(0, top + 14, 0, bottom),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: OasisSpace.screen),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(header: true, child: Text('Explore', style: OasisText.h1)),
                    ),
                    OasisIconButton(
                      icon: Icons.view_agenda_outlined,
                      semanticLabel: 'See the full menu as a list',
                      onPressed: () => context.push('/explore/list'),
                    ),
                    const SizedBox(width: 8),
                    OasisIconButton(
                      icon: Icons.search_rounded,
                      semanticLabel: 'Search',
                      onPressed: () => context.push('/search'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: OasisSpace.screen),
                child: SegmentedTabs(labels: _sections, index: _section, onChanged: _pickSection),
              ),
              if (loading)
                const Padding(padding: EdgeInsets.only(top: 80), child: LoadingView())
              else if (error != null && picks.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(OasisSpace.screen),
                  child: ErrorView(
                    message: friendlyMessage(error),
                    onRetry: () => ref
                      ..invalidate(menuProvider)
                      ..invalidate(activitiesProvider),
                  ),
                )
              else if (picks.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(OasisSpace.screen),
                  child: EmptyState(
                    icon: Icons.restaurant_menu_rounded,
                    title: 'Nothing here right now',
                    message: 'Try another section.',
                  ),
                )
              else
                AnimatedBuilder(
                  animation: _turn,
                  builder: (context, _) => _Wheel(
                    key: ValueKey(_section),
                    picks: picks,
                    turn: _turn.value,
                    onDrag: (dx) => _turn.value = (_turn.value - dx / 140).clamp(-0.4, picks.length - 0.6),
                    onDragEnd: (v) => _goTo((_turn.value - v / 2400).round(), picks.length),
                    onTapPick: (i) => i == _turn.value.round() ? _open(picks[i]) : _goTo(i, picks.length),
                    onAdd: _add,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The plates on the ring and the chosen one's name, story, price and add button.
class _Wheel extends StatelessWidget {
  const _Wheel({
    super.key,
    required this.picks,
    required this.turn,
    required this.onDrag,
    required this.onDragEnd,
    required this.onTapPick,
    required this.onAdd,
  });
  final List<_Pick> picks;
  final double turn;
  final ValueChanged<double> onDrag;
  final ValueChanged<double> onDragEnd;
  final ValueChanged<int> onTapPick;
  final void Function(_Pick pick, BuildContext buttonContext) onAdd;

  static const _stageH = 372.0;
  static const _small = 56.0;

  @override
  Widget build(BuildContext context) {
    final current = turn.round().clamp(0, picks.length - 1);
    final p = picks[current];
    return Column(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragUpdate: (d) => onDrag(d.delta.dx),
          onHorizontalDragEnd: (d) => onDragEnd(d.primaryVelocity ?? 0),
          child: SizedBox(
            height: _stageH,
            child: LayoutBuilder(
              builder: (context, c) {
                final w = c.maxWidth;
                final r = math.min(170.0, w / 2 - 34);
                final big = r * 1.37;
                final centre = Offset(w / 2, _stageH / 2 + 20);
                final order = [for (var i = 0; i < picks.length; i++) i]
                  ..sort((a, b) => (b - turn).abs().compareTo((a - turn).abs()));
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(left: centre.dx - 150, top: centre.dy - 150, child: const OrbitGlow(size: 300)),
                    Positioned(
                      left: centre.dx - r,
                      top: centre.dy - r,
                      child: OrbitTrack(size: r * 2),
                    ),
                    for (final i in order)
                      if ((i - turn).abs() < 2.9) _plate(context, i, centre, r, big),
                  ],
                );
              },
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: OasisSpace.screen),
          child: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : OasisMotion.press,
            child: Column(
              key: ValueKey(p.id),
              children: [
                OrbitEyebrow('${current + 1} of ${picks.length} · swipe to browse'),
                const SizedBox(height: 8),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    p.name,
                    textAlign: TextAlign.center,
                    style: OasisText.h1.copyWith(fontSize: 34, height: 1.08),
                  ),
                ),
                if (p.description.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    p.description,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: OasisText.body.copyWith(color: OasisColors.inkSoft, fontSize: 14),
                  ),
                ],
                if (p.facts.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final f in p.facts)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: OasisColors.line),
                          ),
                          child: Text(f, style: OasisText.caption.copyWith(fontWeight: FontWeight.w600)),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: OasisSpace.screen),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Price', style: OasisText.caption),
                    Text(p.price, style: OasisText.h1.copyWith(fontSize: 30, color: OrbitColors.price)),
                  ],
                ),
              ),
              Builder(
                builder: (buttonContext) => OasisButton(
                  label: p.soldOut ? 'Sold out' : (p.activity != null ? 'Book' : 'Add to order'),
                  icon: p.soldOut ? null : Icons.add_rounded,
                  expand: false,
                  onPressed: p.soldOut ? null : () => onAdd(p, buttonContext),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _plate(BuildContext context, int i, Offset centre, double r, double big) {
    final rel = i - turn;
    final t = rel.abs().clamp(0.0, 1.0);
    // Neighbours sit on the upper arc, 35° apart either side of the top; the chosen one in the middle.
    final slot = rel.abs() < 1 ? rel.sign : rel.clamp(-2.6, 2.6);
    final angle = (270 + slot * 35) * math.pi / 180;
    final pos = centre + Offset(math.cos(angle), math.sin(angle)) * r * t;
    final size = lerpDouble(big, _small, t)!;
    final fade = rel.abs() > 2.4 ? (1 - (rel.abs() - 2.4) / 0.5).clamp(0.0, 1.0) : 1.0;
    final pick = picks[i];
    return Positioned(
      left: pos.dx - size / 2,
      top: pos.dy - size / 2,
      child: Opacity(
        opacity: fade,
        child: Semantics(
          button: true,
          label: rel.abs() < 0.5 ? '${pick.name}, ${pick.price}. Opens details' : pick.name,
          child: GestureDetector(
            onTap: () => onTapPick(i),
            child: OrbitPlate(art: pick.art, photo: pick.photo, size: size, dim: pick.soldOut),
          ),
        ),
      ),
    );
  }
}
