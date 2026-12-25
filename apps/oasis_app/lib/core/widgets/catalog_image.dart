import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

/// Real photo when there is one, otherwise the brand illustration.
class CatalogImage extends StatelessWidget {
  const CatalogImage({super.key, required this.art, this.photo, this.fit = BoxFit.cover, this.preferArt = false});

  final String art;
  final String? photo;
  final BoxFit fit;

  /// Shows the illustration even when a photo exists (gold carousel slides).
  final bool preferArt;

  // The daytime illustrations, toned down on the night theme so they sit with the charcoal.
  Widget _art() => Image.asset(
    'assets/art/$art.webp',
    fit: fit,
    excludeFromSemantics: true,
    color: OasisColors.isDark ? const Color(0xFFA8A39B) : null,
    colorBlendMode: OasisColors.isDark ? BlendMode.multiply : null,
  );

  @override
  Widget build(BuildContext context) {
    // A photo an admin uploaded lives in Storage; the starting menu's photos ship with the app.
    if (photo case final url? when !preferArt && url.startsWith('https://')) {
      return LayoutBuilder(
        builder: (context, box) {
          // Decoded at the size it is shown, not the upload's full size: less memory on long menus.
          final dpr = MediaQuery.devicePixelRatioOf(context);
          final width = box.hasBoundedWidth ? (box.maxWidth * dpr).round() : null;
          return Image.network(
            url,
            fit: fit,
            cacheWidth: width,
            excludeFromSemantics: true,
            // The illustration holds the space until the photo arrives, so nothing jumps or flashes.
            frameBuilder: (context, child, frame, sync) => sync || frame != null ? child : _art(),
            errorBuilder: (_, _, _) => _art(),
          );
        },
      );
    }
    if (photo == null || preferArt) return _art();
    return Image.asset(
      'assets/images/$photo.webp',
      fit: fit,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => _art(),
    );
  }
}
