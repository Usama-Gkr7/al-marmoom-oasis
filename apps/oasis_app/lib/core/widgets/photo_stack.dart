import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import 'catalog_image.dart';

/// The photos of what was ordered, fanned like cards: one per dish (a dish ordered twice shows
/// once), up to three, then a "+N" tile. Decorative: the names are in the card's text.
class PhotoStack extends StatelessWidget {
  const PhotoStack({super.key, required this.lines, this.size = 52});
  final List<OrderLine> lines;
  final double size;

  static const _max = 3;

  @override
  Widget build(BuildContext context) {
    final dishes = {for (final l in lines) l.itemId: l}.values.toList();
    final shown = dishes.length > _max ? dishes.take(_max - 1).toList() : dishes;
    final extra = dishes.length - shown.length;
    final overlap = size * 0.27;
    final tiles = <Widget>[
      for (final l in shown) CatalogImage(art: l.art, photo: l.photo),
      if (extra > 0)
        ColoredBox(
          color: OasisColors.surfaceAlt,
          child: Center(
            child: Text('+$extra', style: OasisText.label.copyWith(color: OasisColors.bronze)),
          ),
        ),
    ];
    return ExcludeSemantics(
      child: SizedBox(
        width: size + (tiles.length - 1) * (size - overlap),
        height: size,
        child: Stack(
          children: [
            // Later tiles go underneath, so the first dish sits on top.
            for (var i = tiles.length - 1; i >= 0; i--)
              Positioned(
                left: i * (size - overlap),
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(size * 0.27),
                    border: Border.all(color: OasisColors.surface, width: 2),
                    boxShadow: const [BoxShadow(color: Color(0x40000000), offset: Offset(0, 4), blurRadius: 10)],
                  ),
                  child: ClipRRect(borderRadius: BorderRadius.circular(size * 0.27 - 2), child: tiles[i]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
