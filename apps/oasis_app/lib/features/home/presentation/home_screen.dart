import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/explore_filter.dart';
import '../../../core/providers/cart.dart';
import '../../../core/providers/providers.dart';
import '../../../core/providers/session.dart';
import '../../../core/providers/theme_mode.dart';
import '../../../core/widgets/catalog_sheets.dart';
import '../../../core/widgets/spotlight_carousel.dart';
import '../../../core/widgets/fly_to_cart.dart';
import '../../../core/widgets/member_tier_card.dart';
import '../../../core/widgets/catalog_image.dart';
import '../../../core/widgets/catalog_widgets.dart';
import '../../../core/widgets/ledger_row.dart';
import '../../../core/widgets/page.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static String _greeting() {
    final h = DateTime.now().hour;
    return h < 12
        ? 'Good morning'
        : h < 17
        ? 'Good afternoon'
        : 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(sessionProvider).profile;
    final wallet = ref.watch(walletSummaryProvider);
    final orders = (ref.watch(ordersProvider).value ?? const <Order>[]).where((o) => o.status.isActive).toList();
    final tier = LoyaltyRules.tierFor(wallet.points);

    void openTab(ExploreTab t) {
      ref.read(exploreFilterProvider.notifier).tab(t);
      context.go('/explore');
    }

    final left = <Widget>[
      Row(
        children: [
          Pressable(
            onTap: () => context.go('/profile'),
            semanticLabel: 'Profile',
            child: GoldRingAvatar(initial: profile?.initial ?? 'G', size: 50),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_greeting(), style: OasisText.caption.copyWith(height: 20 / 13)),
                Text(
                  profile?.firstName ?? 'Guest',
                  style: OasisText.h2.copyWith(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                ),
              ],
            ),
          ),
          _ThemeButton(),
          const SizedBox(width: 10),
          OasisIconButton(
            icon: Icons.notifications_none_rounded,
            semanticLabel: 'Notifications',
            badge: ref.watch(unreadNotificationCountProvider) > 0,
            onPressed: () => context.push('/notifications'),
          ),
        ],
      ),
      const SizedBox(height: 20),
      Tilt(
        maxDegrees: 3,
        child: Pressable(
          onTap: () => context.go('/profile'),
          semanticLabel: 'Membership and wallet',
          scale: 0.98,
          child: MemberTierCard(
            name: profile?.fullName ?? 'Guest',
            points: wallet.points,
            balanceFils: wallet.balanceFils,
          ),
        ),
      ),
      const SizedBox(height: 14),
      Row(
        children: [
          _QuickAction(icon: Icons.add_rounded, label: 'Top up', onTap: () => context.push('/top-up')),
          _QuickAction(icon: Icons.restaurant_menu_rounded, label: 'Menu', onTap: () => openTab(ExploreTab.menu)),
          _QuickAction(icon: Icons.explore_outlined, label: 'Rides', onTap: () => openTab(ExploreTab.rides)),
          _QuickAction(icon: Icons.qr_code_2_rounded, label: 'My QR', onTap: () => context.push('/my-qr')),
        ],
      ),
      const SizedBox(height: 14),
      _JourneyCard(points: wallet.points, tier: tier, onTap: () => context.go('/profile')),
      const SizedBox(height: 12),
      GoldTintCard(
        onTap: () => context.push('/invite'),
        child: Row(
          children: [
            CoinSpin(
              period: const Duration(milliseconds: 3200),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(gradient: OasisGradients.black, borderRadius: BorderRadius.circular(14)),
                child: const BrandIcon(Icons.card_giftcard_rounded, color: OasisColors.goldLight, size: 22),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Invite friends, get 200 pts', style: OasisText.title.copyWith(fontSize: 15)),
                  Text(
                    'They get AED 20 on their first top-up',
                    style: OasisText.caption.copyWith(fontSize: 12, color: OasisColors.goldTextOnTint),
                  ),
                ],
              ),
            ),
            BrandIcon(Icons.chevron_right_rounded, color: OasisColors.goldTextOnTint),
          ],
        ),
      ),
      if (wallet.balanceFils < Money.aed(50)) ...[
        const SizedBox(height: 16),
        GlassBox(
          style: GlassStyle.banner,
          radius: 20,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const BrandIcon(Icons.account_balance_wallet_outlined, size: 22),
              const SizedBox(width: 2),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      wallet.balanceFils == 0 ? 'Add money to get started' : 'Balance running low',
                      style: OasisText.title.copyWith(fontSize: 14),
                    ),
                    Text('Adult package from AED 100 · child AED 50', style: OasisText.caption.copyWith(fontSize: 12)),
                  ],
                ),
              ),
              OasisTextAction(label: 'Top up', onPressed: () => context.push('/top-up')),
            ],
          ),
        ),
      ],
      if (orders.isNotEmpty) ...[
        SectionHeader(
          title: 'Happening now',
          action: OasisLink(label: 'Track', onPressed: () => context.go('/orders')),
        ),
        for (final o in orders.take(2))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GlassCard(
              onTap: () => context.go('/orders'),
              radius: OasisRadius.row,
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  PorcelainTile(icon: o.type == OrderType.food ? Icons.receipt_long_rounded : Icons.schedule_rounded),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          o.type == OrderType.food ? 'Order #${o.number}' : o.lines.first.name,
                          style: OasisText.title.copyWith(fontSize: 14),
                        ),
                        Text(
                          o.type == OrderType.food
                              ? o.status.description
                              : o.queuePosition > 0
                              ? 'Position #${o.queuePosition} · ~${o.queuePosition * 4} min'
                              : 'Ready now at ${o.station}',
                          style: OasisText.caption.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const LiveBadge(),
                ],
              ),
            ),
          ),
      ],
      if (wallet.ledger.isNotEmpty) ...[
        SectionHeader(
          title: 'Recent activity',
          action: OasisLink(label: 'History', onPressed: () => context.go('/profile')),
        ),
        for (final e in wallet.ledger.take(3)) LedgerRow(entry: e),
      ],
      const SizedBox(height: 26),
      GlassCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const PorcelainTile(icon: Icons.place_outlined),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Al Marmoom Oasis · Al Qudra', style: OasisText.title.copyWith(fontSize: 15)),
                  Text(
                    'Café, horse riding, pony and camel rides, Arabian horse stud',
                    style: OasisText.caption.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ];
    final right = <Widget>[
      SectionHeader(
        title: 'Popular dishes',
        action: OasisLink(label: 'Full menu', onPressed: () => openTab(ExploreTab.menu)),
      ),
      const _PopularGrid(),
      SectionHeader(
        title: 'Ride the oasis',
        action: OasisLink(label: 'All rides', onPressed: () => openTab(ExploreTab.rides)),
      ),
      const _RidesRail(),
      const SectionHeader(title: 'Coming soon'),
      const _ComingSoonRail(),
    ];

    return LayoutBuilder(
      builder: (context, c) {
        // Big screens: the home column on the left, dishes and rides on the right (prototype web mode).
        final split = OasisLayout.isWide(context) && c.maxWidth - OasisLayout.widePadH * 2 >= OasisLayout.split;
        if (!split) return OasisPage(maxWidth: OasisLayout.maxContent, children: [...left, ...right]);
        return OasisPage(
          maxWidth: OasisLayout.maxContent,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 11,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: left),
                ),
                const SizedBox(width: 28),
                Expanded(
                  flex: 10,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: right),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _PopularGrid extends ConsumerWidget {
  const _PopularGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menu = ref.watch(menuProvider);
    final sold = ref.watch(soldOutProvider).value ?? const <String>{};
    return menu.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorView(message: friendlyMessage(e), onRetry: () => ref.invalidate(menuProvider)),
      data: (items) => SpotlightCarousel(
        entries: [
          for (final item in items.take(5))
            SpotlightEntry(
              tag: item.tags.firstOrNull ?? item.category.label,
              title: item.name,
              meta: item.description,
              price: Money.format(item.priceFils),
              image: CatalogImage(art: item.art, photo: item.photo),
              heroTag: 'spot/${item.id}',
              onOpen: () => showItemSheet(context, item, soldOut: sold.contains(item.id), heroTag: 'spot/${item.id}'),
              onAdd: sold.contains(item.id)
                  ? null
                  : (from) {
                      ref.read(cartProvider.notifier).addItem(item);
                      flyToCart(
                        context,
                        from,
                        thumb: CatalogImage(art: item.art, photo: item.photo),
                      );
                      showOasisToast(
                        context,
                        title: 'Added · +${LoyaltyRules.pointsFor(item.priceFils)} pts when you order',
                        message: item.name,
                        icon: Icons.add_rounded,
                      );
                    },
            ),
        ],
      ),
    );
  }
}

class _RidesRail extends ConsumerWidget {
  const _RidesRail();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final acts = ref.watch(activitiesProvider).value ?? const <Activity>[];
    final rides = acts.where((a) => a.kind != ActivityKind.henna).toList();
    if (rides.isEmpty) return const SizedBox.shrink();
    return SpotlightCarousel(
      entries: [
        for (final r in rides)
          SpotlightEntry(
            tag: r.station,
            title: r.name,
            meta: r.description,
            price: 'from ${Money.format(r.fromPriceFils)}',
            image: CatalogImage(art: r.art, photo: r.photo),
            heroTag: 'spot/${r.id}',
            onOpen: () => showActivitySheet(context, r, heroTag: 'spot/${r.id}'),
          ),
      ],
    );
  }
}

class _ComingSoonRail extends ConsumerWidget {
  const _ComingSoonRail();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final soon = ref.watch(comingSoonProvider).value ?? const <ComingSoon>[];
    return SizedBox(
      height: 230,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: soon.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) =>
            FeatureCard(title: soon[i].name, subtitle: soon[i].note, tag: 'Soon', art: soon[i].art, width: 200),
      ),
    );
  }
}

/// One of the four main actions under the card: a porcelain tile and its name.
class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Pressable(
        onTap: onTap,
        semanticLabel: label,
        scale: 0.94,
        child: Column(
          children: [
            PorcelainTile(icon: icon, size: 54),
            const SizedBox(height: 6),
            ExcludeSemantics(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: OasisText.label.copyWith(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Where the guest stands on the tier journey: Gold, Platinum, Diamond.
class _JourneyCard extends StatelessWidget {
  const _JourneyCard({required this.points, required this.tier, required this.onTap});

  final int points;
  final LoyaltyTier tier;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final next = tier.next;
    return GlassCard(
      onTap: onTap,
      semanticLabel: 'Rewards and tiers',
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Your journey', style: OasisText.title.copyWith(fontSize: 15)),
              const Spacer(),
              Text('Rewards', style: OasisText.label),
              const BrandIcon(Icons.chevron_right_rounded, size: 20),
            ],
          ),
          Text(
            next == null
                ? '${tier.label} · top tier reached'
                : '${next.minPoints - points} pts to ${next.label} · every order earns points',
            style: OasisText.caption.copyWith(fontSize: 12),
          ),
          const SizedBox(height: 16),
          MilestoneTrack(stops: [for (final t in LoyaltyTier.values) (t.label, t.minPoints)], value: points),
        ],
      ),
    );
  }
}

/// Sun in dark mode, moon in light: one tap switches the whole app, and the choice is kept.
class _ThemeButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return OasisIconButton(
      icon: dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
      semanticLabel: dark ? 'Switch to light theme' : 'Switch to dark theme',
      onPressed: () => ref.read(themeModeProvider.notifier).toggle(Theme.of(context).brightness),
    );
  }
}
