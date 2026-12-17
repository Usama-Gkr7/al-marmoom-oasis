import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../providers/cart.dart';
import 'catalog_sheets.dart';
import 'catalog_widgets.dart';
import 'fly_to_cart.dart';

/// Two-column grid of menu item cards with add-to-cart.
class ItemGrid extends ConsumerWidget {
  const ItemGrid({super.key, required this.items, required this.soldOut});
  final List<MenuItem> items;
  final Set<String> soldOut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 252,
      ),
      itemBuilder: (context, i) {
        final item = items[i];
        final out = soldOut.contains(item.id);
        return Builder(
          builder: (cardContext) => ItemCard(
            item: item,
            soldOut: out,
            onOpen: () => showItemSheet(context, item, soldOut: out),
            onAdd: () {
              final box = cardContext.findRenderObject() as RenderBox?;
              final from = box?.localToGlobal(box.size.bottomRight(const Offset(-28, -28)));
              ref.read(cartProvider.notifier).addItem(item);
              flyToCart(context, from);
              showOasisToast(
                context,
                title: 'Added · +${LoyaltyRules.pointsFor(item.priceFils)} pts when you order',
                message: item.name,
                icon: Icons.add_rounded,
              );
            },
          ),
        );
      },
    );
  }
}
