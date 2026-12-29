import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import 'catalog_image.dart';
import 'photo_hero.dart';

/// Menu item card for grids: photo, name, unit, price and quick add.
class ItemCard extends StatelessWidget {
  const ItemCard({
    super.key,
    required this.item,
    required this.soldOut,
    required this.onOpen,
    required this.onAdd,
    this.heroTag,
    this.quantity = 0,
    this.onRemove,
  });

  /// Lets the photo fly into the detail sheet.
  final Object? heroTag;
  final MenuItem item;
  final bool soldOut;
  final VoidCallback onOpen;
  final VoidCallback onAdd;

  /// How many are in the order already; above zero the + opens into a − count + stepper.
  final int quantity;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: soldOut ? 0.55 : 1,
      // Heritage preview: no card, the photo sits straight on the page with the name below.
      child: Pressable(
        onTap: onOpen,
        semanticLabel: '${item.name}, ${Money.format(item.priceFils)}${soldOut ? ', sold out' : ''}',
        scale: 0.97,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PhotoHero(
                    tag: heroTag,
                    radius: 12,
                    child: Parallax(
                      child: CatalogImage(art: item.art, photo: item.photo),
                    ),
                  ),
                  if (soldOut)
                    const Positioned(
                      left: 8,
                      top: 8,
                      child: StatusPill(label: 'Sold out', tone: StatusTone.dark),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 6, 0, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: item.unitLabel == null ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: OasisText.title.copyWith(fontSize: 12.5, height: 1.2),
                  ),
                  if (item.unitLabel != null) Text(item.unitLabel!, style: OasisText.caption.copyWith(fontSize: 11)),
                  Row(
                    children: [
                      Expanded(
                        child: Text(Money.format(item.priceFils), style: OasisText.number.copyWith(fontSize: 13.5)),
                      ),
                      AddStepper(
                        quantity: quantity,
                        onAdd: soldOut ? null : onAdd,
                        onRemove: onRemove ?? () {},
                        name: item.name,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Wide row for rides, tours and henna.
class ActivityTile extends StatelessWidget {
  const ActivityTile({super.key, required this.activity, required this.onTap, this.heroTag});

  /// Lets the photo fly into the detail sheet.
  final Object? heroTag;
  final Activity activity;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lengths = activity.options.first.minutes == null
        ? (activity.unitLabel ?? 'Guided tour')
        : activity.options.map((o) => '${o.minutes} min').join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        onTap: onTap,
        semanticLabel: '${activity.name}, from ${Money.format(activity.fromPriceFils)}',
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            SizedBox(
              width: 96,
              height: 82,
              child: PhotoHero(
                tag: heroTag,
                radius: 16,
                child: CatalogImage(art: activity.art, photo: activity.photo),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(activity.name, style: OasisText.title),
                  Text(lengths, style: OasisText.caption.copyWith(fontSize: 12)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        activity.options.length > 1
                            ? 'from ${Money.format(activity.fromPriceFils)}'
                            : Money.format(activity.fromPriceFils),
                        style: OasisText.bodyStrong.copyWith(fontSize: 15),
                      ),
                      const Spacer(),
                      BrandIcon(Icons.place_outlined, size: 14, color: OasisColors.muted),
                      const SizedBox(width: 2),
                      Flexible(
                        child: Text(
                          activity.station,
                          overflow: TextOverflow.ellipsis,
                          style: OasisText.caption.copyWith(fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
