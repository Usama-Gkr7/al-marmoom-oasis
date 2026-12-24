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

  // The daytime illustrations, tinted to a warm dusk on the night theme so they sit with the dark panels.
  Widget _art() => Image.asset(
    'assets/art/$art.png',
    fit: fit,
    excludeFromSemantics: true,
    color: OasisColors.isDark ? const Color(0xFFB8A28A) : null,
    colorBlendMode: OasisColors.isDark ? BlendMode.multiply : null,
  );

  @override
  Widget build(BuildContext context) {
    // A photo an admin uploaded lives in Storage; the starting menu's photos ship with the app.
    if (photo case final url? when !preferArt && url.startsWith('https://')) {
      return Image.network(url, fit: fit, excludeFromSemantics: true, errorBuilder: (_, _, _) => _art());
    }
    if (photo == null || preferArt) return _art();
    return Image.asset(
      'assets/images/$photo.jpg',
      fit: fit,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => _art(),
    );
  }
}
