import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/explore_filter.dart';
import '../../../core/providers/providers.dart';
import '../../../core/providers/session.dart';
import '../../../core/widgets/catalog_sheets.dart';
import '../../../core/widgets/catalog_widgets.dart';
import '../../../core/widgets/item_grid.dart';
import '../../../core/widgets/ledger_row.dart';
import '../../../core/widgets/page.dart';
import '../../../core/widgets/points_strip.dart';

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
    final toReward = LoyaltyRules.pointsToNextReward(wallet.points);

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
            child: Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [OasisColors.coral, OasisColors.gold],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                profile?.initial ?? 'G',
                style: OasisText.number.copyWith(fontSize: 18, color: OasisColors.onGold),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_greeting(), style: OasisText.caption.copyWith(height: 20 / 13)),
                Text(
                  profile?.firstName ?? 'Guest',
                  style: OasisText.h2.copyWith(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.4),
                ),
              ],
            ),
          ),
          OasisIconButton(
            icon: Icons.notifications_none_rounded,
            semanticLabel: 'Notifications',
            badge: orders.isNotEmpty,
            onPressed: () => context.go('/orders'),
          ),
        ],
      ),
      const SizedBox(height: 22),
      Pressable(
        onTap: () => context.go('/profile'),
        semanticLabel: 'Wallet details',
        scale: 0.98,
        child: Tilt(
          child: WalletCard(
            balanceAed: wallet.balanceFils ~/ 100,
            points: wallet.points,
            rewardProgress: (wallet.points % LoyaltyRules.rewardStep) / LoyaltyRules.rewardStep,
            pointsToNextReward: toReward,
          ),
        ),
      ),
      const SizedBox(height: 14),
      PointsStrip(
        onTap: () => context.go('/profile'),
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            ShineText('${wallet.points} pts', style: OasisText.label.copyWith(fontSize: 12)),
            Flexible(child: Text(' · ${tier.label} member', maxLines: 1, overflow: TextOverflow.ellipsis)),
          ],
        ),
        subtitle: '$toReward pts to your next reward · every order earns points',
        trailing: Text('Rewards', style: OasisText.label),
      ),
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
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF2B2B2B), Color(0xFF0D0D0D)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const BrandIcon(Icons.card_giftcard_rounded, color: Color(0xFFF3D892), size: 22),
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
                    style: OasisText.caption.copyWith(fontSize: 12, color: const Color(0xFF6B4510)),
                  ),
                ],
              ),
            ),
            const BrandIcon(Icons.chevron_right_rounded, color: Color(0xFF6B4510)),
          ],
        ),
      ),
      const SizedBox(height: 18),
      Row(
        children: [
          _QuickAction(icon: Icons.add_rounded, label: 'Top up', onTap: () => context.push('/top-up')),
          const SizedBox(width: 10),
          _QuickAction(icon: Icons.restaurant_menu_rounded, label: 'Menu', onTap: () => openTab(ExploreTab.menu)),
          const SizedBox(width: 10),
          _QuickAction(icon: Icons.explore_outlined, label: 'Rides', onTap: () => openTab(ExploreTab.rides)),
          const SizedBox(width: 10),
          _QuickAction(icon: Icons.qr_code_2_rounded, label: 'My QR', onTap: () => context.push('/my-qr')),
        ],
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
                  _RoundIcon(o.type == OrderType.food ? Icons.receipt_long_rounded : Icons.schedule_rounded),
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
            const _RoundIcon(Icons.place_outlined),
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
        scale: 0.95,
        child: Column(
          children: [
            GlassBox(style: GlassStyle.card, radius: 20, width: 56, height: 56, child: BrandIcon(icon, size: 24)),
            const SizedBox(height: 8),
            Text(label, style: OasisText.label.copyWith(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon(this.icon);
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(color: OasisColors.ink.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
    child: BrandIcon(icon, size: 21),
  );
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
      data: (items) => ItemGrid(items: items.take(4).toList(), soldOut: sold, maxColumns: 2, heroScope: 'home'),
    );
  }
}

class _RidesRail extends ConsumerWidget {
  const _RidesRail();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final acts = ref.watch(activitiesProvider).value ?? const <Activity>[];
    final rides = acts.where((a) => a.kind != ActivityKind.henna).toList();
    return SizedBox(
      height: 230,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: rides.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) => FeatureCard(
          title: rides[i].name,
          subtitle: 'from ${Money.format(rides[i].fromPriceFils)}',
          tag: rides[i].station,
          art: rides[i].art,
          photo: rides[i].photo,
          onTap: () => showActivitySheet(context, rides[i]),
        ),
      ),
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
