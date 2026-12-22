import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/cart.dart';
import '../../../core/providers/providers.dart';
import '../../../core/widgets/catalog_image.dart';
import '../../../core/widgets/oasis_photo.dart';
import '../../../core/widgets/page.dart';
import '../../../core/widgets/points_strip.dart';

/// Review the cart, see the balance after payment and the points to earn, then place the order.
class ReviewOrderScreen extends ConsumerStatefulWidget {
  const ReviewOrderScreen({super.key});

  @override
  ConsumerState<ReviewOrderScreen> createState() => _ReviewOrderScreenState();
}

class _ReviewOrderScreenState extends ConsumerState<ReviewOrderScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _place() async {
    final pointsBefore = ref.read(walletSummaryProvider).points;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final made = await ref.read(cartProvider.notifier).placeOrder();
      if (mounted) {
        context.go(
          '/order-placed',
          extra: OrderPlacedArgs(orders: made, pointsBefore: pointsBefore),
        );
      }
    } catch (e) {
      setState(() => _error = friendlyMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final wallet = ref.watch(walletSummaryProvider);
    final after = wallet.balanceFils - cart.totalFils;
    final short = after < 0;
    final hasActivity = cart.lines.any((l) => l.unitName != null);

    if (cart.isEmpty) {
      return OasisPage(
        title: 'Review order',
        showBack: true,
        children: [
          EmptyState(
            picture: const OasisPhoto(OasisPhoto.dusk, alignment: Alignment(0, 0.1)),
            icon: Icons.shopping_bag_outlined,
            title: 'Your order is empty',
            message: 'Pick dishes or rides to get started.',
            actionLabel: 'Browse the menu',
            onAction: () => context.go('/explore'),
          ),
        ],
      );
    }

    return OasisPage(
      title: 'Review order',
      showBack: true,
      bottomPadding: 40,
      children: [
        for (var i = 0; i < cart.lines.length; i++) _LineRow(line: cart.lines[i], index: i),
        Align(
          alignment: Alignment.centerLeft,
          child: OasisLink(label: '+ Add more items', onPressed: () => context.go('/explore')),
        ),
        const SizedBox(height: 6),
        GlassCard(
          child: Column(
            children: [
              _Row('Subtotal', Money.format(cart.totalFils), strong: true),
              _Row('Includes VAT (5%)', Money.format(cart.vatFils)),
              const Divider(height: 22),
              _Row('Total', Money.format(cart.totalFils), big: true),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GlassCard(
          child: Column(
            children: [
              _Row('Wallet balance', Money.format(wallet.balanceFils), strong: true),
              _Row(
                'Balance after payment',
                Money.format(after),
                strong: true,
                color: short ? OasisColors.danger : OasisColors.ink,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        PointsStrip(
          title: Text('+${cart.points} loyalty points'),
          subtitle: 'added the moment this order is placed',
          trailing: ShineText('${wallet.points + cart.points} points', style: OasisText.number.copyWith(fontSize: 12)),
        ),
        if (short) ...[
          const SizedBox(height: 12),
          GlassCard(
            borderColor: OasisColors.danger.withValues(alpha: 0.5),
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                BrandIcon(Icons.account_balance_wallet_outlined, color: OasisColors.danger),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${Money.format(-after)} more needed', style: OasisText.title.copyWith(fontSize: 14)),
                      Text(
                        'Nothing is charged if your balance is short.',
                        style: OasisText.caption.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                OasisLink(label: 'Top up', onPressed: () => context.push('/top-up')),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        GlassCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              const _Note(
                icon: Icons.receipt_long_rounded,
                text: 'Food: collect at the counter when your order shows Ready.',
              ),
              if (hasActivity) ...[
                const SizedBox(height: 8),
                const _Note(
                  icon: Icons.place_outlined,
                  text: 'Rides and henna: head to the station. Your name appears on the station screen.',
                ),
              ],
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(_error!, style: OasisText.caption.copyWith(color: OasisColors.danger)),
          ),
        ],
        const SizedBox(height: 16),
        if (short)
          OasisButton(label: 'Top up to place order', onPressed: () => context.push('/top-up'))
        else
          SlideToConfirm(
            label: 'Slide to pay ${Money.format(cart.totalFils)}',
            busyLabel: 'Placing your order…',
            busy: _busy,
            onConfirmed: _place,
          ),
        const SizedBox(height: 8),
        Text(
          'Paid from your wallet. Food goes straight to the kitchen; rides to the station.',
          textAlign: TextAlign.center,
          style: OasisText.caption.copyWith(fontSize: 12),
        ),
      ],
    );
  }
}

/// Passed to the order-placed screen.
class OrderPlacedArgs {
  const OrderPlacedArgs({required this.orders, required this.pointsBefore});
  final List<Order> orders;
  final int pointsBefore;
}

class _LineRow extends ConsumerWidget {
  const _LineRow({required this.line, required this.index});
  final OrderLine line;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        radius: OasisRadius.row,
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 60,
                height: 60,
                child: CatalogImage(art: line.art, photo: line.photo),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(line.name, style: OasisText.title.copyWith(fontSize: 14)),
                  Text(
                    [if (line.note != null) line.note!, '${Money.format(line.unitPriceFils)} each'].join(' · '),
                    style: OasisText.caption.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            QuantityStepper(
              compact: true,
              value: line.quantity,
              min: 0,
              unit: line.unitName ?? 'item',
              onChanged: (v) => ref.read(cartProvider.notifier).changeQuantity(index, v - line.quantity),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.strong = false, this.big = false, this.color});
  final String label;
  final String value;
  final bool strong;
  final bool big;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: big ? OasisText.title : OasisText.caption.copyWith(fontSize: 14))),
          Text(
            value,
            style:
                (big
                        ? OasisText.number.copyWith(fontSize: 20)
                        : strong
                        ? OasisText.number.copyWith(fontSize: 15)
                        : OasisText.caption.copyWith(fontSize: 14))
                    .copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      BrandIcon(icon, size: 18),
      const SizedBox(width: 10),
      Expanded(
        child: Text(text, style: OasisText.caption.copyWith(color: OasisColors.ink)),
      ),
    ],
  );
}
