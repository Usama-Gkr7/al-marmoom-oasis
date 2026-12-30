import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../providers/cart.dart';
import '../providers/providers.dart';
import 'catalog_image.dart';
import 'catalog_sheets.dart';
import 'fly_to_cart.dart';
import 'spotlight_carousel.dart';

/// The best sellers as spotlight cards: each dish on a round plate that rolls in. Tap to open it,
/// + to add it to the order.
class PopularDishes extends ConsumerWidget {
  const PopularDishes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menu = ref.watch(menuProvider);
    final sold = ref.watch(soldOutProvider).value ?? const <String>{};
    return SkeletonHandoff(
      child: menu.when(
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
      ),
    );
  }
}

/// The rides (camel, horse, pony) as spotlight cards, from their lowest price. Tap to book.
class PopularRides extends ConsumerWidget {
  const PopularRides({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final acts = ref.watch(activitiesProvider);
    return SkeletonHandoff(
      child: acts.when(
        loading: () => const SkeletonCarousel(),
        error: (e, _) => ErrorView(message: friendlyMessage(e), onRetry: () => ref.invalidate(activitiesProvider)),
        data: (all) {
          final rides = all.where((a) => a.kind != ActivityKind.henna).toList();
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
        },
      ),
    );
  }
}
