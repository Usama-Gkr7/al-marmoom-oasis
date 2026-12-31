import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/explore_filter.dart';
import '../../../core/providers/providers.dart';
import '../../../core/widgets/catalog_sheets.dart';
import '../../../core/widgets/catalog_widgets.dart';
import '../../../core/widgets/item_grid.dart';
import 'promo_carousel.dart';
import 'search_screen.dart';

/// Explore: a big title that shrinks into a frosted bar with the section tabs pinned under it, the
/// living offer banner, search, then Menu, Bites, Henna and Rides (swipe sideways to change).
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  static const _categories = ['All', 'Mains', 'Sides', 'Drinks'];
  final _scroll = ScrollController();
  int _lastTab = 0;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _search() => context.push('/search');

  void _swipe(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    if (v.abs() < 300) return;
    final next = ref.read(exploreFilterProvider).tab.index + (v < 0 ? 1 : -1);
    if (next < 0 || next >= ExploreTab.values.length) return;
    HapticFeedback.selectionClick();
    ref.read(exploreFilterProvider.notifier).tab(ExploreTab.values[next]);
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(exploreFilterProvider);
    final promos = ref.watch(promosProvider).value ?? const <Promo>[];
    final notifier = ref.read(exploreFilterProvider.notifier);
    final wide = OasisLayout.isWide(context);
    final padH = wide ? OasisLayout.widePadH : OasisSpace.screen;
    final bottom = math.max(120.0, MediaQuery.paddingOf(context).bottom + 24);
    // New sections slide in from the side they were swiped from.
    final dir = filter.tab.index >= _lastTab ? 1.0 : -1.0;
    _lastTab = filter.tab.index;

    return Scaffold(
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: OasisLayout.maxContent + padH * 2),
          child: CustomScrollView(
            controller: _scroll,
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: _ExploreHeader(
                  top: MediaQuery.paddingOf(context).top,
                  // The tabs row grows with larger text sizes (20 is about one line of tab text).
                  tabs: 46 + MediaQuery.textScalerOf(context).scale(20) - 20,
                  padH: padH,
                  tab: filter.tab.index,
                  dark: Theme.of(context).brightness == Brightness.dark,
                  onTab: (i) => notifier.tab(ExploreTab.values[i]),
                  onSearch: _search,
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(padH, 6, padH, 0),
                sliver: SliverList.list(
                  children: [
                    if (promos.isNotEmpty)
                      _LivingBanner(
                        scroll: _scroll,
                        child: PromoCarousel(promos: promos, onAction: (p) => openPromo(context, ref, p)),
                      ),
                    const SizedBox(height: 9),
                    _SearchBar(onTap: _search),
                    const SizedBox(height: 9),
                    GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onHorizontalDragEnd: _swipe,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 320),
                        switchInCurve: OasisMotion.ease,
                        switchOutCurve: Curves.easeIn,
                        layoutBuilder: (current, previous) =>
                            Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
                        transitionBuilder: (child, a) => FadeTransition(
                          opacity: a,
                          child: SlideTransition(
                            position: Tween(begin: Offset(0.12 * dir, 0), end: Offset.zero).animate(a),
                            child: child,
                          ),
                        ),
                        child: KeyedSubtree(
                          key: ValueKey(filter.tab),
                          child: _TabBody(filter: filter, categories: _categories),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SliverToBoxAdapter(child: SizedBox(height: wide ? 100 : bottom)),
            ],
          ),
        ),
      ),
    );
  }
}

/// The pinned top: "Explore" large, shrinking into a small centred title on frosted glass as the
/// page scrolls (with a search button), and the section tabs always in reach underneath.
class _ExploreHeader extends SliverPersistentHeaderDelegate {
  _ExploreHeader({
    required this.top,
    required this.tabs,
    required this.padH,
    required this.tab,
    required this.dark,
    required this.onTab,
    required this.onSearch,
  });

  final double top;

  /// Height of the section tabs row.
  final double tabs;
  final double padH;
  final int tab;

  /// The theme it was drawn in, so it redraws when the theme changes.
  final bool dark;
  final ValueChanged<int> onTab;
  final VoidCallback onSearch;

  static const _big = 56.0;
  static const _small = 44.0;

  @override
  double get maxExtent => top + _big + tabs;
  @override
  double get minExtent => top + _small + tabs;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final t = (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);
    final frost = overlapsContent ? 1.0 : t;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (frost > 0)
          Opacity(
            opacity: frost,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: OasisColors.background.withValues(alpha: 0.72),
                    border: Border(bottom: BorderSide(color: OasisColors.line)),
                  ),
                ),
              ),
            ),
          ),
        Positioned(
          top: top,
          left: padH,
          right: padH,
          height: _big + (_small - _big) * t,
          child: Stack(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Opacity(
                  opacity: 1 - t,
                  child: Semantics(header: true, child: Text('Explore', style: OasisText.h1)),
                ),
              ),
              Align(
                alignment: Alignment.center,
                child: Opacity(
                  opacity: t,
                  child: ExcludeSemantics(child: Text('Explore', style: OasisText.title)),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: IgnorePointer(
                  ignoring: t < 0.6,
                  child: Opacity(
                    opacity: t,
                    child: OasisIconButton(icon: Icons.search_rounded, semanticLabel: 'Search', onPressed: onSearch),
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: padH,
          right: padH,
          bottom: 0,
          height: tabs,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: SegmentedTabs(labels: const ['Menu', 'Bites', 'Henna', 'Rides'], index: tab, onChanged: onTab),
          ),
        ),
      ],
    );
  }

  @override
  bool shouldRebuild(_ExploreHeader old) =>
      old.top != top || old.tabs != tabs || old.padH != padH || old.tab != tab || old.dark != dark;
}

/// The offer banner, tied to the scroll: it eases back and fades as the page moves up, and
/// stretches when pulled down at the top.
class _LivingBanner extends StatelessWidget {
  const _LivingBanner({required this.scroll, required this.child});
  final ScrollController scroll;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: scroll,
    child: RepaintBoundary(child: child),
    builder: (context, child) {
      final offset = scroll.hasClients ? scroll.offset : 0.0;
      if (offset < 0) {
        return Transform.scale(scale: 1 + (-offset / 520), alignment: Alignment.topCenter, child: child);
      }
      final p = (offset / 190).clamp(0.0, 1.0);
      return Opacity(
        opacity: 1 - 0.85 * p,
        child: Transform.scale(scale: 1 - 0.06 * p, alignment: Alignment.topCenter, child: child),
      );
    },
  );
}

/// Looks like the search field; a tap opens the search screen, the bar flying up to its top.
class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Hero(
    tag: searchHeroTag,
    child: Material(
      type: MaterialType.transparency,
      child: Pressable(
        onTap: onTap,
        semanticLabel: 'Search dishes and rides',
        scale: 0.99,
        // The field is drawn 34 tall; the invisible padding makes the tap area 44.
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: (OasisSize.tap - OasisSize.search) / 2),
          child: AbsorbPointer(
            child: ExcludeSemantics(
              child: OasisTextField(
                label: 'Search dishes and rides',
                showLabel: false,
                hint: 'Search dishes and rides',
                icon: Icons.search_rounded,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _TabBody extends ConsumerWidget {
  const _TabBody({required this.filter, required this.categories});
  final ExploreFilter filter;
  final List<String> categories;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sold = ref.watch(soldOutProvider).value ?? const <String>{};
    final menuAsync = ref.watch(menuProvider);
    final actsAsync = ref.watch(activitiesProvider);

    if (filter.tab == ExploreTab.menu || filter.tab == ExploreTab.bites) {
      return SkeletonHandoff(
        child: menuAsync.when(
          loading: () => const _GridSkeleton(),
          error: (e, _) => ErrorView(message: friendlyMessage(e), onRetry: () => ref.invalidate(menuProvider)),
          data: (menu) {
            final bites = filter.tab == ExploreTab.bites;
            final items = menu.where((m) {
              if (bites != (m.category == MenuCategory.bites)) return false;
              if (!bites && filter.category != 'All' && m.category.label != filter.category) return false;
              return true;
            }).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (bites)
                  const _HeritageHeader(a: 'Oasis', b: 'Bites', c: 'Traditional Emirati treats')
                else
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    child: Row(
                      children: [
                        for (final c in categories) ...[
                          OasisChip(
                            label: c,
                            selected: filter.category == c,
                            onTap: () => ref.read(exploreFilterProvider.notifier).category(c),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                // The chips carry 8 px of invisible tap area below them.
                const SizedBox(height: 6),
                if (items.isEmpty)
                  EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matches',
                    message: 'Nothing in ${filter.category} right now.',
                    // A category can hide the dish they want: one tap shows the whole menu.
                    actionLabel: !bites && filter.category != 'All' ? 'Show all dishes' : null,
                    onAction: !bites && filter.category != 'All'
                        ? () => ref.read(exploreFilterProvider.notifier).category('All')
                        : null,
                  )
                else
                  ItemGrid(items: items, soldOut: sold),
                const SizedBox(height: 14),
                Text(
                  bites
                      ? 'Prices include 5% VAT. Made fresh at the counter.'
                      : 'Prices include 5% VAT. Paid orders go straight to the kitchen.',
                  style: OasisText.caption.copyWith(fontSize: 12),
                ),
              ],
            );
          },
        ),
      );
    }

    return SkeletonHandoff(
      child: actsAsync.when(
        loading: () => const SkeletonRows(count: 3),
        error: (e, _) => ErrorView(message: friendlyMessage(e), onRetry: () => ref.invalidate(activitiesProvider)),
        data: (acts) {
          final henna = filter.tab == ExploreTab.henna;
          final list = acts.where((a) => (a.kind == ActivityKind.henna) == henna).toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (henna) const _HeritageHeader(a: 'Henna', b: 'Painting', c: 'Traditional henna, painted by hand'),
              if (list.isEmpty)
                const EmptyState(
                  icon: Icons.event_busy_outlined,
                  title: 'Nothing here right now',
                  message: 'Check back soon, or ask at the counter.',
                )
              else
                AdaptiveColumns(
                  maxColumns: 2,
                  children: [
                    for (final a in list)
                      ActivityTile(
                        activity: a,
                        heroTag: 'act/${a.id}',
                        onTap: () => showActivitySheet(context, a, heroTag: 'act/${a.id}'),
                      ),
                  ],
                ),
              if (henna)
                GlassCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('How it works', style: OasisText.title.copyWith(fontSize: 14)),
                      const SizedBox(height: 4),
                      Text(
                        'Pick how many hands, pay from your wallet, then head to the henna corner. You’ll get an alert when it’s your turn.',
                        style: OasisText.caption,
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Ornamental heading for Bites and Henna.
class _HeritageHeader extends StatelessWidget {
  const _HeritageHeader({required this.a, required this.b, required this.c});
  final String a;
  final String b;
  final String c;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 40, height: 1, color: OasisColors.accent.withValues(alpha: 0.5)),
              const SizedBox(width: 8),
              Transform.rotate(
                angle: 0.785,
                child: Container(width: 8, height: 8, decoration: BoxDecoration(gradient: OasisGradients.gold)),
              ),
              const SizedBox(width: 8),
              Container(width: 40, height: 1, color: OasisColors.accent.withValues(alpha: 0.5)),
            ],
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '$a '),
                TextSpan(
                  text: b,
                  style: TextStyle(color: OasisColors.goldTextOnTint),
                ),
              ],
            ),
            style: OasisText.h1.copyWith(fontSize: 24),
            textAlign: TextAlign.center,
          ),
          Text(c, style: OasisText.caption, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

/// The menu grid while it loads, with the same columns and card height as the real one.
class _GridSkeleton extends StatelessWidget {
  const _GridSkeleton();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => SkeletonGrid(columns: OasisLayout.gridColumns(c.maxWidth).clamp(2, 8), count: 4),
  );
}
