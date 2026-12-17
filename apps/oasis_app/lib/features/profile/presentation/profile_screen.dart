import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../../../core/providers/session.dart';
import '../../../core/widgets/catalog_image.dart';
import '../../../core/widgets/ledger_row.dart';
import '../../../core/widgets/page.dart';

/// Profile: loyalty, rewards, wallet, history and settings.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _orderAlerts = true;
  bool _rideAlerts = true;
  bool _offers = false;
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
            child: const Text('Delete', style: TextStyle(color: OasisColors.danger)),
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
    final tier = LoyaltyRules.tierFor(wallet.points);
    final next = tier.next;
    final spent = wallet.ledger.where((e) => e.amountFils < 0).fold(0, (s, e) => s - e.amountFils);

    return OasisPage(
      children: [
        Row(
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [OasisColors.coral, OasisColors.gold],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                profile?.initial ?? 'G',
                style: OasisText.number.copyWith(color: OasisColors.onGold, fontSize: 22),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile?.fullName ?? 'Guest',
                    style: OasisText.h2.copyWith(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    (profile?.mobile?.isNotEmpty ?? false) ? profile!.mobile! : (profile?.email ?? ''),
                    style: OasisText.caption,
                  ),
                ],
              ),
            ),
            OasisIconButton(
              icon: Icons.notifications_none_rounded,
              semanticLabel: 'Notifications',
              onPressed: () => context.go('/orders'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        GlassBox(
          style: const GlassStyle(
            fill: CssLinear(
              135,
              [Color(0xFFFFF6E2), Color(0xFFFFE4D4), Color(0xFFF3F0EA), Color(0xFFE9E3FF)],
              [0, 0.4, 0.75, 1],
            ),
            border: Color(0x40C58A2A),
            shadows: [
              CssShadow(Color(0x59FFFFFF), dy: 1, inset: true),
              CssShadow(Color(0x1AFFFFFF), dy: -1, inset: true),
              CssShadow(Color(0x8C000000), dy: 28, blur: 50, spread: -26),
            ],
          ),
          radius: OasisRadius.hero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(OasisRadius.hero),
            child: Sheen(
              period: const Duration(seconds: 5),
              opacity: 0.45,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${tier.label} member',
                          style: OasisText.label.copyWith(color: OasisColors.goldTextOnTint, fontSize: 12),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: OasisColors.ink,
                            borderRadius: BorderRadius.circular(OasisRadius.pill),
                          ),
                          child: Row(
                            children: [
                              const BrandIcon(Icons.star_rounded, size: 14, color: OasisColors.goldLight),
                              const SizedBox(width: 4),
                              Text(tier.label, style: OasisText.micro.copyWith(color: OasisColors.goldLight)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        CountUpText(
                          value: wallet.points,
                          format: (v) => '$v',
                          style: OasisText.display.copyWith(fontSize: 44, color: OasisColors.goldTextOnTint),
                        ),
                        const SizedBox(width: 6),
                        Text('points', style: OasisText.label.copyWith(color: OasisColors.goldTextOnTint)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    GoldProgressBar(value: LoyaltyRules.tierProgress(wallet.points)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            next == null
                                ? 'Top tier reached'
                                : '${next.minPoints - wallet.points} pts to ${next.label}',
                            style: OasisText.caption.copyWith(fontSize: 12),
                          ),
                        ),
                        Text(
                          '${LoyaltyRules.pointsToNextReward(wallet.points)} pts to next reward',
                          style: OasisText.caption.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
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
              const BrandIcon(Icons.chevron_right_rounded, color: OasisColors.goldTextOnTint),
            ],
          ),
        ),
        const SectionHeader(
          title: 'Rewards',
          action: StatusPill(label: 'Redeem soon'),
        ),
        SizedBox(
          height: 196,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: _rewards.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final (name, pts, art) = _rewards[i];
              return SizedBox(
                width: 150,
                child: GlassCard(
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: SizedBox(
                          height: 96,
                          width: double.infinity,
                          child: CatalogImage(art: art),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: OasisText.title.copyWith(fontSize: 13),
                            ),
                            Text(
                              '$pts pts',
                              style: OasisText.caption.copyWith(
                                fontSize: 12,
                                color: OasisColors.goldTextOnTint,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            GoldProgressBar(value: wallet.points / pts, height: 5),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Reward names and point values are samples until the points rules are set.',
          style: OasisText.caption.copyWith(fontSize: 12),
        ),
        const SectionHeader(title: 'Wallet'),
        WalletCard(
          balanceAed: wallet.balanceFils ~/ 100,
          points: wallet.points,
          rewardProgress: (wallet.points % LoyaltyRules.rewardStep) / LoyaltyRules.rewardStep,
          pointsToNextReward: LoyaltyRules.pointsToNextReward(wallet.points),
        ),
        const SizedBox(height: 12),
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
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _Stat(label: 'Spent this visit', value: Money.format(spent)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Stat(label: 'Points this visit', value: '+${wallet.points}'),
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
        _Toggle(
          title: 'Order ready',
          subtitle: 'When the kitchen marks your food Ready',
          value: _orderAlerts,
          onChanged: (v) => setState(() => _orderAlerts = v),
        ),
        _Toggle(
          title: 'Ride alerts',
          subtitle: 'When an animal is free for you',
          value: _rideAlerts,
          onChanged: (v) => setState(() => _rideAlerts = v),
        ),
        _Toggle(
          title: 'Offers & points',
          subtitle: 'Rewards news, now and then',
          value: _offers,
          onChanged: (v) => setState(() => _offers = v),
        ),
        const SectionHeader(title: 'App'),
        const _InfoRow(icon: Icons.language_rounded, title: 'Language', subtitle: 'English · Arabic comes in Stage 2'),
        const _InfoRow(icon: Icons.place_outlined, title: 'Al Marmoom Oasis', subtitle: 'Al Qudra, Dubai'),
        const _InfoRow(
          icon: Icons.help_outline_rounded,
          title: 'Help & wallet rules',
          subtitle: 'Top-ups, refunds, points',
        ),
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
        const SizedBox(height: 12),
        Center(child: Text('Version 0.1.0 · Stage 1 · static data', style: OasisText.caption.copyWith(fontSize: 12))),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => GlassCard(
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: OasisText.caption.copyWith(fontSize: 12)),
        Text(value, style: OasisText.number.copyWith(fontSize: 20)),
      ],
    ),
  );
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.title, required this.subtitle, required this.value, required this.onChanged});
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: MergeSemantics(
      child: GlassCard(
        onTap: () => onChanged(!value),
        radius: OasisRadius.row,
        padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: OasisText.title.copyWith(fontSize: 14)),
                  Text(subtitle, style: OasisText.caption.copyWith(fontSize: 12)),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeTrackColor: OasisColors.ink,
              activeThumbColor: OasisColors.goldLight,
            ),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        onTap: onTap,
        semanticLabel: title,
        radius: OasisRadius.row,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: danger ? OasisColors.dangerTint : OasisColors.surfaceAlt,
                borderRadius: BorderRadius.circular(14),
              ),
              child: BrandIcon(icon, size: 21, color: color),
            ),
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
            if (onTap != null) const BrandIcon(Icons.chevron_right_rounded, color: OasisColors.muted),
          ],
        ),
      ),
    );
  }
}
