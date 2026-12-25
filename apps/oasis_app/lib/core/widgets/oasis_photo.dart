import 'package:material_ui/material_ui.dart';

/// A scenic photo of the oasis. The files are placeholders until Al Marmoom sends its own
/// photography: replace them in place (see docs/photo-placeholders.md), no code changes needed.
class OasisPhoto extends StatelessWidget {
  const OasisPhoto(this.path, {super.key, this.alignment = Alignment.center});

  /// The oasis at dusk: dunes, palms and a low sun, with calm sky at the top for text.
  static const dusk = 'assets/images/placeholders/oasis_dusk.webp';

  final String path;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) =>
      Image.asset(path, fit: BoxFit.cover, alignment: alignment, excludeFromSemantics: true, gaplessPlayback: true);
}
