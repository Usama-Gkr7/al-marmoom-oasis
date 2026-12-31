import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

import 'theme_mode.dart';

/// The picture style the owner is trying out (Settings, "Picture style"), saved on the device.
/// shortcut: a temporary switch while three styles are compared; remove it with the two not chosen.
class ArtStyleController extends Notifier<OasisArtStyle> {
  static const _key = 'art_style';

  @override
  OasisArtStyle build() {
    final saved = ref.watch(sharedPreferencesProvider)?.getString(_key);
    return OasisArtStyle.values.firstWhere((s) => s.name == saved, orElse: () => OasisArtStyle.lantern);
  }

  Future<void> set(OasisArtStyle style) async {
    state = style;
    final prefs = ref.read(sharedPreferencesProvider);
    if (prefs == null) return;
    try {
      await prefs.setString(_key, style.name);
    } on Exception catch (e, s) {
      // The switch already happened; only remembering it failed, so report and carry on.
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: s, library: 'art_style'));
    }
  }
}

final artStyleProvider = NotifierProvider<ArtStyleController, OasisArtStyle>(ArtStyleController.new);
