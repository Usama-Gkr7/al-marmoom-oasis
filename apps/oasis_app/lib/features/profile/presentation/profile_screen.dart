import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/push/push_service.dart';
import '../../../core/providers/notification_settings.dart';
import '../../../core/providers/providers.dart';
import '../../../core/providers/session.dart';
import '../../../core/widgets/catalog_image.dart';
import '../../../core/widgets/ledger_row.dart';
import '../../../core/widgets/member_tier_card.dart';
import '../../../core/widgets/page.dart';

/// Profile: loyalty, rewards, wallet, history and settings.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  Future<void> _enableDevice() async {
    final problem = await ref.read(pushServiceProvider).enable();
    if (!mounted) return;
    showOasisToast(
      context,
      title: problem == null ? 'Alerts are on for this device' : 'Alerts are off',
      message: problem,
      icon: problem == null ? Icons.notifications_active_outlined : Icons.notifications_off_outlined,
    );
  }

  Future<void> _setAlerts(NotificationSettings next) async {
    try {
      await ref.read(notificationSettingsProvider.notifier).change(next);
    } on AppFailure catch (e) {
      if (mounted) showOasisToast(context, title: 'Not saved', message: e.message, icon: Icons.error_outline_rounded);
    }
  }

  bool _allHistory = false;

  static const _rewards = [
    ('Free Karak Chai', 300, 'karak'),
    ('Luqaimat on us', 600, 'luqaimat'),
    ('10-min pony ride', 1200, 'pony'),
    ('Horse ride upgrade', 2000, 'horse'),
  ];

  Future<void> _confirmDelete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete your account?'),
        content: const Text(
          'Your profile and history will be removed. Any wallet balance must be used or refunded first.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Keep account')),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text('Delete', style: TextStyle(color: OasisColors.danger)),
          ),
        ],
      ),
    );
    if (yes == true && mounted) {
      await ref.read(sessionProvider.notifier).signOut();
      if (mounted) context.go('/sign-in');
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(sessionProvider).profile;
    final wallet = ref.watch(walletSummaryProvider);
    final alerts = ref.watch(notificationSettingsProvider).value ?? const NotificationSettings();
    final tier = LoyaltyRules.tierFor(wallet.points);
    final next = tier.next;
    final spent = wallet.ledger.where((e) => e.amountFils < 0).fold(0, (s, e) => s - e.amountFils);
    final toReward = LoyaltyRules.pointsToNextReward(wallet.points);

    return OasisPage(
      children: [
        Row(
          children: [
            GoldRingAvatar(initial: profile?.initial ?? 'G', size: 56),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile?.fullName ?? 'Guest',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: OasisText.h2.copyWith(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    (profile?.mobile?.isNotEmpty ?? false) ? profile!.mobile! : (profile?.email ?? ''),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: OasisText.caption,
                  ),
                ],
              ),
            ),
            OasisIconButton(
              icon: Icons.notifications_none_rounded,
              semanticLabel: 'Notifications',
              badge: ref.watch(unreadNotificationCountProvider) > 0,
              onPressed: () => context.push('/notifications'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        MemberTierCard(name: profile?.fullName ?? 'Guest', points: wallet.points, balanceFils: wallet.balanceFils),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _Stat(label: 'Spent', value: Money.format(spent)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Stat(label: 'Next reward', value: '$toReward pts'),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Stat(
                label: next == null ? 'Tier' : 'To ${next.label}',
                value: next == null ? 'Top' : '${next.minPoints - wallet.points} pts',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GoldTintCard(
          onTap: () => context.push('/invite'),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(gradient: OasisGradients.black, borderRadius: BorderRadius.circular(14)),
                child: const BrandIcon(Icons.card_giftcard_rounded, color: OasisColors.goldLight, size: 22),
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
        const SectionHeader(
          title: 'Rewards',
          action: StatusPill(label: 'Redeem soon'),
        ),
        SizedBox(
          height: 208,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: _rewards.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final (name, pts, art) = _rewards[i];
              return _RewardCard(name: name, points: pts, art: art, have: wallet.points);
            },
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Reward names and point values are samples until the points rules are set.',
          style: OasisText.caption.copyWith(fontSize: 12),
        ),
        const SectionHeader(title: 'Wallet'),
        Row(
          children: [
            Expanded(
              child: OasisButton(label: 'Top up', icon: Icons.add_rounded, onPressed: () => context.push('/top-up')),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OasisButton(
                label: 'My QR',
                icon: Icons.qr_code_2_rounded,
                style: OasisButtonStyle.ghost,
                onPressed: () => context.push('/my-qr'),
              ),
            ),
          ],
        ),
        const SectionHeader(title: 'Wallet history'),
        if (wallet.ledger.isEmpty)
          Text('No transactions yet.', style: OasisText.caption)
        else ...[
          for (final e in wallet.ledger.take(_allHistory ? 99 : 4)) LedgerRow(entry: e),
          if (wallet.ledger.length > 4 && !_allHistory)
            OasisLink(label: 'Show all', onPressed: () => setState(() => _allHistory = true)),
        ],
        const SectionHeader(title: 'Notifications'),
        GlassGroup(
          children: [
            _Toggle(
              icon: Icons.receipt_long_rounded,
              title: 'Order ready',
              subtitle: 'When the kitchen marks your food Ready',
              value: alerts.orders,
              onChanged: (v) => _setAlerts(alerts.copyWith(orders: v)),
            ),
            _Toggle(
              icon: Icons.explore_outlined,
              title: 'Ride alerts',
              subtitle: 'When your ride or henna ticket is ready',
              value: alerts.rides,
              onChanged: (v) => _setAlerts(alerts.copyWith(rides: v)),
            ),
            _Toggle(
              icon: Icons.card_giftcard_rounded,
              title: 'Offers & points',
              subtitle: 'Rewards news, now and then',
              value: alerts.offers,
              onChanged: (v) => _setAlerts(alerts.copyWith(offers: v)),
            ),
            if (ref.read(pushServiceProvider).available)
              _InfoRow(
                icon: Icons.notifications_active_outlined,
                title: 'Alerts on this device',
                subtitle: 'Tap to turn on push notifications here',
                onTap: _enableDevice,
              ),
          ],
        ),
        const SectionHeader(title: 'App'),
        GlassGroup(
          children: [
            const _InfoRow(
              icon: Icons.language_rounded,
              title: 'Language',
              subtitle: 'English · Arabic comes in Stage 2',
            ),
            const _InfoRow(icon: Icons.place_outlined, title: 'Al Marmoom Oasis', subtitle: 'Al Qudra, Dubai'),
            const _InfoRow(
              icon: Icons.help_outline_rounded,
              title: 'Help & wallet rules',
              subtitle: 'Top-ups, refunds, points',
            ),
          ],
        ),
        const SizedBox(height: 12),
        GlassGroup(
          children: [
            _InfoRow(
              icon: Icons.logout_rounded,
              title: 'Log out',
              onTap: () async {
                await ref.read(sessionProvider.notifier).signOut();
                if (context.mounted) context.go('/sign-in');
              },
            ),
            _InfoRow(
              icon: Icons.delete_outline_rounded,
              title: 'Delete account',
              subtitle: 'Removes your profile and history',
              danger: true,
              onTap: _confirmDelete,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Center(child: Text('Version 0.1.0 · Stage 1 · static data', style: OasisText.caption.copyWith(fontSize: 12))),
      ],
    );
  }
}

/// A small figure under the membership card.
class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => GlassCard(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: OasisText.caption.copyWith(fontSize: 12)),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value, style: OasisText.number.copyWith(fontSize: 16)),
        ),
      ],
    ),
  );
}

/// A reward as a photo card: name and progress sit on a dark fade at the bottom.
class _RewardCard extends StatelessWidget {
  const _RewardCard({required this.name, required this.points, required this.art, required this.have});
  final String name;
  final int points;
  final String art;
  final int have;

  @override
  Widget build(BuildContext context) {
    final ready = have >= points;
    return SizedBox(
      width: 164,
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(OasisRadius.card), boxShadow: OasisShadows.hero),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(OasisRadius.card),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CatalogImage(art: art),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00111111), Color(0x14111111), Color(0xE6111111)],
                    stops: [0, 0.35, 0.78],
                  ),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ready ? 'Ready to redeem' : '${points - have} pts to go',
                      style: OasisText.micro.copyWith(color: OasisColors.goldLight),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: OasisText.title.copyWith(fontSize: 14, color: OasisColors.onInk),
                    ),
                    const SizedBox(height: 8),
                    GoldProgressBar(value: have / points, height: 5),
                  ],
                ),
              ),
              const FoilEdge(radius: OasisRadius.card),
            ],
          ),
        ),
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Pressable(
      onTap: () => onChanged(!value),
      scale: 0.99,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
        child: Row(
          children: [
            PorcelainTile(icon: icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: OasisText.title.copyWith(fontSize: 14)),
                  Text(subtitle, style: OasisText.caption.copyWith(fontSize: 12)),
                ],
              ),
            ),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.title, this.subtitle, this.onTap, this.danger = false});
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? OasisColors.danger : OasisColors.ink;
    final row = Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          PorcelainTile(icon: icon, danger: danger),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: OasisText.title.copyWith(fontSize: 14, color: color)),
                if (subtitle != null) Text(subtitle!, style: OasisText.caption.copyWith(fontSize: 12)),
              ],
            ),
          ),
          if (onTap != null) BrandIcon(Icons.chevron_right_rounded, color: OasisColors.muted),
        ],
      ),
    );
    return onTap == null
        ? Semantics(label: title, child: row)
        : Pressable(onTap: onTap, semanticLabel: title, scale: 0.99, child: row);
  }
}
