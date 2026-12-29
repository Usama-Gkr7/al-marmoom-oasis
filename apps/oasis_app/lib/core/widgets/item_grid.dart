import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../providers/cart.dart';
import 'catalog_image.dart';
import 'catalog_sheets.dart';
import 'catalog_widgets.dart';
import 'fly_to_cart.dart';

/// Grid of menu item cards with add-to-cart: two columns on phones, as many as fit on bigger screens.
class ItemGrid extends ConsumerWidget {
  const ItemGrid({super.key, required this.items, required this.soldOut});

  final List<MenuItem> items;

  final Set<String> soldOut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    // Portions added straight from the grid (no kitchen note), which the stepper counts and changes.
    int plain(String id) => cart.lines.indexWhere((l) => l.itemId == id && l.note == null && l.minutes == null);
    return LayoutBuilder(
      builder: (context, c) {
        final columns = OasisLayout.gridColumns(c.maxWidth).clamp(2, 8);
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 252,
          ),
          itemBuilder: (context, i) {
            final item = items[i];
            final out = soldOut.contains(item.id);
            final line = plain(item.id);
            final quantity = line < 0 ? 0 : cart.lines[line].quantity;
            return RevealOnScroll(
              delay: Duration(milliseconds: 70 * (i % columns)),
              child: Builder(
                builder: (cardContext) => ItemCard(
                  item: item,
                  soldOut: out,
                  heroTag: 'grid/${item.id}',
                  quantity: quantity,
                  onRemove: line < 0 ? null : () => ref.read(cartProvider.notifier).changeQuantity(line, -1),
                  onOpen: () => showItemSheet(context, item, soldOut: out, heroTag: 'grid/${item.id}'),
                  onAdd: () {
                    ref.read(cartProvider.notifier).addItem(item);
                    // The plate flies and the note shows for the first portion; after that the stepper speaks.
                    if (quantity > 0) return;
                    final box = cardContext.findRenderObject() as RenderBox?;
                    final from = box?.localToGlobal(box.size.bottomRight(const Offset(-28, -28)));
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
              ),
            );
          },
        );
      },
    );
  }
}
