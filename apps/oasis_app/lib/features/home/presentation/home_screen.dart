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
import '../../../core/widgets/catalog_image.dart';
import '../../../core/widgets/catalog_widgets.dart';
import '../../../core/widgets/page.dart';
import '../../../core/widgets/member_tier_card.dart';
import '../../explore/presentation/promo_carousel.dart';
import '../../../core/widgets/device_tilt.dart';
import 'for_you.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(sessionProvider).profile;
    final wallet = ref.watch(walletSummaryProvider);
    final orders = (ref.watch(ordersProvider).value ?? const <Order>[]).where((o) => o.status.isActive).toList();
    final tier = LoyaltyRules.tierFor(wallet.points);
    final promos = ref.watch(promosProvider).value ?? const <Promo>[];
    final moment = DayMoment.at(DateTime.now().hour);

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
            child: MonogramAvatar(initial: profile?.initial ?? 'G', size: 50),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(moment.greeting, style: OasisText.caption.copyWith(height: 20 / 13)),
                Text(profile?.firstName ?? 'Guest', style: OasisText.headingLarge),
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
        maxDegrees: 6,
        motion: deviceTilt,
        glare: BorderRadius.circular(TierCard.radius),
        child: Pressable(
          onTap: () => context.push('/my-qr'),
          semanticLabel: 'Membership card. Opens My QR to pay at the counter',
          scale: 0.98,
          child: Hero(
            tag: MemberTierCard.heroTag,
            flightShuttleBuilder: memberCardFlight,
            child: MemberTierCard(
              name: profile?.fullName ?? 'Guest',
              points: wallet.points,
              balanceFils: wallet.balanceFils,
            ),
          ),
        ),
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          _QuickAction(icon: Icons.restaurant_menu_rounded, label: 'Menu', onTap: () => openTab(ExploreTab.menu)),
          _QuickAction(icon: Icons.local_cafe_outlined, label: 'Bites', onTap: () => openTab(ExploreTab.bites)),
          _QuickAction(icon: Icons.brush_outlined, label: 'Henna', onTap: () => openTab(ExploreTab.henna)),
          _QuickAction(icon: Icons.explore_outlined, label: 'Rides', onTap: () => openTab(ExploreTab.rides)),
        ],
      ),
      const SizedBox(height: 14),
      _JourneyCard(points: wallet.points, tier: tier, onTap: () => context.push('/rewards')),
      if (wallet.balanceFils < Money.aed(50)) ...[
        const SizedBox(height: 16),
        GlassBox(
          style: GlassStyle.banner,
          radius: 20,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const BrandIcon(Icons.account_balance_wallet_outlined, size: 22),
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
              onTap: () => context.push('/order/${o.id}'),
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
      ForYou(moment: moment),
      if (promos.isNotEmpty) ...[
        const SectionHeader(title: 'Today at the oasis'),
        PromoCarousel(promos: promos, onAction: (p) => openPromo(context, ref, p)),
      ],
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
      loading: () => const SkeletonCarousel(),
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
                        title: 'Added · +${LoyaltyRules.pointsFor(item.priceFils)} points when you order',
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

/// Where the guest stands on the tier journey: Gold, Platinum, Diamond.
/// The next level, made something to want: the card the guest unlocks next, how far they are,
/// and the levels already reached. At the top level it celebrates instead. Opens Rewards.
class _JourneyCard extends StatelessWidget {
  const _JourneyCard({required this.points, required this.tier, required this.onTap});

  final int points;
  final LoyaltyTier tier;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final next = tier.next;
    final goal = next ?? tier;
    final left = next == null ? 0 : next.minPoints - points;
    return GlassCard(
      onTap: onTap,
      semanticLabel: next == null
          ? 'You reached ${tier.label}, the top level. Open Rewards'
          : '${Money.group(left)} points to unlock ${next.label}. Open Rewards',
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 14, 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        next == null ? 'TOP LEVEL' : 'UNLOCK NEXT',
                        style: OasisText.micro.copyWith(letterSpacing: 2, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(goal.label, style: OasisText.display.copyWith(fontSize: 26, height: 1.15)),
                      const SizedBox(height: 2),
                      Text(
                        next == null
                            ? 'Thank you for being one of our best guests'
                            : '${Money.group(left)} points to go',
                        style: OasisText.caption.copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 6, right: 4),
                  // A new level turns the preview over to the next card.
                  child: AnimatedSwitcher(
                    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : OasisMotion.pill,
                    transitionBuilder: (child, a) => ScaleTransition(
                      scale: Tween(begin: 0.8, end: 1.0).animate(CurvedAnimation(parent: a, curve: OasisMotion.spring)),
                      child: FadeTransition(opacity: a, child: child),
                    ),
                    child: TierCardPreview(key: ValueKey(goal), finish: finishFor(goal), label: goal.label),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
            child: UnlockBar(value: LoyaltyRules.tierProgress(points), colors: TierCard.metal(finishFor(goal))),
          ),
          if (next != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 2, 18, 0),
              child: Row(
                children: [
                  Text('${tier.label} · ${Money.group(tier.minPoints)}', style: OasisText.micro),
                  const Spacer(),
                  Text(Money.group(next.minPoints), style: OasisText.micro),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Container(
            color: OasisColors.ink.withValues(alpha: 0.03),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
            child: Row(
              children: [
                Expanded(
                  // Shrinks rather than overflows on a narrow phone or with large text.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final t in LoyaltyTier.values) ...[
                          if (t != LoyaltyTier.values.first)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              child: Text('—', style: OasisText.caption.copyWith(color: OasisColors.line)),
                            ),
                          if (points >= t.minPoints)
                            Icon(Icons.check_rounded, size: 15, color: OasisColors.ink)
                          else if (t == next)
                            Icon(Icons.diamond_outlined, size: 14, color: TierCard.metal(finishFor(t)).last),
                          const SizedBox(width: 4),
                          Text(
                            t.label,
                            style: OasisText.label.copyWith(
                              fontSize: 12,
                              fontWeight: t == next ? FontWeight.w700 : FontWeight.w500,
                              color: points >= t.minPoints || t == next ? OasisColors.ink : OasisColors.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right_rounded, size: 18, color: OasisColors.muted),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
