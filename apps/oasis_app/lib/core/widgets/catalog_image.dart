import 'package:material_ui/material_ui.dart';

/// Real photo when there is one, otherwise the brand illustration.
class CatalogImage extends StatelessWidget {
  const CatalogImage({super.key, required this.art, this.photo, this.fit = BoxFit.cover, this.preferArt = false});

  final String art;
  final String? photo;
  final BoxFit fit;

  /// Shows the illustration even when a photo exists (gold carousel slides).
  final bool preferArt;

  @override
  Widget build(BuildContext context) {
    final path = photo != null && !preferArt ? 'assets/images/$photo.jpg' : 'assets/art/$art.png';
    return Image.asset(
      path,
      fit: fit,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => Image.asset('assets/art/$art.png', fit: fit, excludeFromSemantics: true),
    );
  }
}
