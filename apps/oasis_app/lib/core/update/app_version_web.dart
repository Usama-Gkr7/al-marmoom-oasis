import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// The build id of the web app now on the server (build.txt, never cached), or null if unknown.
Future<String?> publishedBuild() async {
  try {
    final res = await web.window
        .fetch('build.txt?t=${DateTime.now().millisecondsSinceEpoch}'.toJS, web.RequestInit(cache: 'no-store'))
        .toDart;
    if (!res.ok) return null;
    return (await res.text().toDart).toDart.trim();
  } on Object {
    return null; // offline or blocked: try again at the next check
  }
}

/// Loads the new version of the web app.
void reloadApp() => web.window.location.reload();
