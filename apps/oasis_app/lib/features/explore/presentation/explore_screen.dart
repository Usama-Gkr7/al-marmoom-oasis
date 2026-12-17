import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/cart.dart';
import '../../../core/providers/explore_filter.dart';
import '../../../core/providers/providers.dart';
import '../../../core/widgets/catalog_sheets.dart';
import '../../../core/widgets/catalog_widgets.dart';
import '../../../core/widgets/item_grid.dart';
import '../../../core/widgets/page.dart';
import 'promo_carousel.dart';

/// Explore: offers carousel, then Menu, Bites, Henna and Rides.
class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  static const _categories = ['All', 'Mains', 'Sides', 'Drinks'];

  void _onPromo(BuildContext context, WidgetRef ref, Promo p) {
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(exploreFilterProvider);
    final points = ref.watch(walletSummaryProvider).points;
    final promos = ref.watch(promosProvider).value ?? const <Promo>[];
    final notifier = ref.read(exploreFilterProvider.notifier);

    return OasisPage(
      maxWidth: OasisLayout.maxContent,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(header: true, child: Text('Explore', style: OasisText.h1)),
            ),
            Pressable(
              onTap: () => context.go('/profile'),
              semanticLabel: '$points points',
              scale: 0.95,
              child: GlassBox(
                style: GlassStyle.frostedFlat,
                radius: OasisRadius.pill,
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const OasisIcon(OasisIcons.star, size: 18, color: OasisColors.gold),
                    const SizedBox(width: 6),
                    ShineText('$points pts', style: OasisText.number.copyWith(fontSize: 14)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (promos.isNotEmpty) PromoCarousel(promos: promos, onAction: (p) => _onPromo(context, ref, p)),
        const SizedBox(height: 16),
        SegmentedTabs(
          labels: const ['Menu', 'Bites', 'Henna', 'Rides'],
          index: filter.tab.index,
          onChanged: (i) => notifier.tab(ExploreTab.values[i]),
        ),
        const SizedBox(height: 16),
        OasisTextField(
          label: 'Search dishes and rides',
          showLabel: false,
          hint: 'Search dishes and rides',
          icon: Icons.search_rounded,
          onChanged: notifier.search,
          textInputAction: TextInputAction.search,
        ),
        const SizedBox(height: 14),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          switchInCurve: OasisMotion.ease,
          transitionBuilder: (child, a) => FadeTransition(
            opacity: a,
            child: SlideTransition(
              position: Tween(begin: const Offset(0, 0.04), end: Offset.zero).animate(a),
              child: child,
            ),
          ),
          child: KeyedSubtree(
            key: ValueKey(filter.tab),
            child: _TabBody(filter: filter, categories: _categories),
          ),
        ),
      ],
    );
  }
}

class _TabBody extends ConsumerWidget {
  const _TabBody({required this.filter, required this.categories});
  final ExploreFilter filter;
  final List<String> categories;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = filter.query.trim().toLowerCase();
    final sold = ref.watch(soldOutProvider).value ?? const <String>{};
    final menuAsync = ref.watch(menuProvider);
    final actsAsync = ref.watch(activitiesProvider);

    if (filter.tab == ExploreTab.menu || filter.tab == ExploreTab.bites) {
      return menuAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: friendlyMessage(e), onRetry: () => ref.invalidate(menuProvider)),
        data: (menu) {
          final bites = filter.tab == ExploreTab.bites;
          final items = menu.where((m) {
            if (bites != (m.category == MenuCategory.bites)) return false;
            if (!bites && filter.category != 'All' && m.category.label != filter.category) return false;
            return m.name.toLowerCase().contains(q);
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
              const SizedBox(height: 14),
              if (items.isEmpty)
                EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No matches',
                  message: bites ? 'No bites match your search.' : 'No dishes match your search.',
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
      );
    }

    return actsAsync.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorView(message: friendlyMessage(e), onRetry: () => ref.invalidate(activitiesProvider)),
      data: (acts) {
        final henna = filter.tab == ExploreTab.henna;
        final list = acts
            .where((a) => (a.kind == ActivityKind.henna) == henna && a.name.toLowerCase().contains(q))
            .toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (henna) const _HeritageHeader(a: 'Henna', b: 'Painting', c: 'Traditional henna, painted by hand'),
            if (list.isEmpty)
              const EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No matches',
                message: 'Nothing matches your search.',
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
              Container(width: 40, height: 1, color: OasisColors.gold.withValues(alpha: 0.5)),
              const SizedBox(width: 8),
              Transform.rotate(
                angle: 0.785,
                child: Container(width: 8, height: 8, decoration: const BoxDecoration(gradient: OasisGradients.gold)),
              ),
              const SizedBox(width: 8),
              Container(width: 40, height: 1, color: OasisColors.gold.withValues(alpha: 0.5)),
            ],
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '$a '),
                TextSpan(
                  text: b,
                  style: const TextStyle(color: OasisColors.goldTextOnTint),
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
