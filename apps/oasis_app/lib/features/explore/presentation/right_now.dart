import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/cart.dart';
import '../../../core/providers/providers.dart';
import '../../../core/widgets/catalog_image.dart';
import '../../../core/widgets/catalog_sheets.dart';

/// "Right now": the kitchen's usual wait and the line for each ride and henna, so guests know how
/// long things take before they order. Hidden until the numbers arrive; tapping a ride opens it.
class RightNowStrip extends ConsumerWidget {
  const RightNowStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(rightNowProvider).value;
    final acts = ref.watch(activitiesProvider).value ?? const <Activity>[];
    if (now == null) return const SizedBox.shrink();
    final items = <({String value, String label, Activity? activity})>[
      (value: '${now.kitchenMinutes} min', label: 'Kitchen wait', activity: null),
      for (final a in acts.where((a) => now.waiting.containsKey(a.id)))
        (value: now.waiting[a.id] == 0 ? 'No wait' : '${now.waiting[a.id]} ahead', label: a.name, activity: a),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 0, 12),
      decoration: BoxDecoration(
        color: OasisColors.surface,
        borderRadius: BorderRadius.circular(OasisRadius.card),
        border: Border.all(color: OasisColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: OasisColors.gold),
              ),
              const SizedBox(width: 8),
              Text(
                'RIGHT NOW',
                style: OasisText.caption.copyWith(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.6),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(right: 16),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  for (final (i, item) in items.indexed) ...[
                    if (i > 0) VerticalDivider(width: 28, thickness: 1, color: OasisColors.line),
                    Pressable(
                      onTap: item.activity == null ? null : () => showActivitySheet(context, item.activity!),
                      semanticLabel: '${item.label}: ${item.value}',
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: OasisSize.tap),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(item.value, style: OasisText.h1.copyWith(fontSize: 20)),
                            Text(item.label, style: OasisText.caption.copyWith(fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The guest's last collected food order, ready to order again in one tap. Only dishes still on
/// the menu and in stock come back, at today's prices (the server prices the order anyway).
class OrderAgainCard extends ConsumerWidget {
  const OrderAgainCard({super.key});

  /// The lines of [orders]' latest collected food order that can be ordered today, with their dish.
  static List<({MenuItem item, OrderLine line})> againLines(
    List<Order> orders,
    List<MenuItem> menu,
    Set<String> soldOut,
  ) {
    final served = orders.where((o) => o.type == OrderType.food && o.status == OrderStatus.served).toList()
      ..sort((a, b) => b.placedAt.compareTo(a.placedAt));
    final last = served.firstOrNull;
    if (last == null) return const [];
    final byId = {for (final m in menu) m.id: m};
    return [
      for (final l in last.lines)
        if (byId[l.itemId] case final m? when !soldOut.contains(m.id)) (item: m, line: l),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lines = againLines(
      ref.watch(ordersProvider).value ?? const [],
      ref.watch(menuProvider).value ?? const [],
      ref.watch(soldOutProvider).value ?? const {},
    );
    if (lines.isEmpty) return const SizedBox.shrink();
    final total = lines.fold<int>(0, (s, e) => s + e.item.priceFils * e.line.quantity);
    final names = lines.map((e) => '${e.line.quantity} × ${e.item.name}').join(', ');
    final first = lines.first.item;
    void again() {
      final cart = ref.read(cartProvider.notifier);
      for (final e in lines) {
        cart.addItem(e.item, quantity: e.line.quantity, note: e.line.note);
      }
      showOasisToast(context, title: 'Added to your order', message: names, icon: Icons.replay_rounded);
      context.push('/review');
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: OasisColors.surface,
        borderRadius: BorderRadius.circular(OasisRadius.card),
        border: Border.all(color: OasisColors.line),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 56,
              height: 56,
              child: CatalogImage(art: first.art, photo: first.photo),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Your last order', style: OasisText.caption.copyWith(fontSize: 12)),
                Text(
                  names,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: OasisText.title.copyWith(fontSize: 15),
                ),
                Text(Money.format(total), style: OasisText.caption),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OasisButton(label: 'Order again', expand: false, onPressed: again),
        ],
      ),
    );
  }
}
