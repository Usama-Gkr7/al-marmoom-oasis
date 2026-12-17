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
  });

  /// Lets the photo fly into the detail sheet.
  final Object? heroTag;
  final MenuItem item;
  final bool soldOut;
  final VoidCallback onOpen;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: soldOut ? 0.55 : 1,
      child: GlassCard(
        onTap: onOpen,
        semanticLabel: '${item.name}, ${Money.format(item.priceFils)}${soldOut ? ', sold out' : ''}',
        padding: const EdgeInsets.all(7),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PhotoHero(
                    tag: heroTag,
                    radius: 16,
                    child: CatalogImage(art: item.art, photo: item.photo),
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
              padding: const EdgeInsets.fromLTRB(5, 10, 0, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: OasisText.title.copyWith(fontSize: 14, height: 1.25),
                  ),
                  if (item.unitLabel != null) Text(item.unitLabel!, style: OasisText.caption.copyWith(fontSize: 11)),
                  Row(
                    children: [
                      Expanded(
                        child: Text(Money.format(item.priceFils), style: OasisText.number.copyWith(fontSize: 16)),
                      ),
                      AddButton(onPressed: soldOut ? null : onAdd, semanticLabel: 'Add ${item.name}'),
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
              width: 108,
              height: 92,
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
                      const BrandIcon(Icons.place_outlined, size: 14, color: OasisColors.muted),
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

/// Tall photo card used in horizontal rails (rides, coming soon).
class FeatureCard extends StatelessWidget {
  const FeatureCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.art,
    this.photo,
    this.onTap,
    this.width = 210,
  });

  final String title;
  final String subtitle;
  final String tag;
  final String art;
  final String? photo;
  final VoidCallback? onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    final card = SizedBox(
      width: width,
      height: 230,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(OasisRadius.card),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CatalogImage(art: art, photo: photo),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xCC000000)],
                  stops: [0.45, 1],
                ),
              ),
            ),
            Positioned(
              left: 12,
              top: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xA6050C0A),
                  borderRadius: BorderRadius.circular(OasisRadius.pill),
                ),
                child: Text(tag, style: OasisText.micro.copyWith(color: OasisColors.goldLight)),
              ),
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: OasisText.title.copyWith(color: OasisColors.onInk)),
                  Text(
                    subtitle,
                    style: OasisText.caption.copyWith(color: OasisColors.onInk.withValues(alpha: 0.85), fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return onTap == null ? card : Pressable(onTap: onTap, semanticLabel: '$title, $subtitle', scale: 0.97, child: card);
  }
}
