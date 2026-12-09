import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Loads the page again with the new build. The entry files are fetched first past the browser
/// cache, which overwrites the old copies: a plain reload could still run the old build.
void reloadPage() {
  final fresh =
      [web.window.location.href, 'flutter_bootstrap.js', 'main.dart.js'].map(
        (url) => web.window
            .fetch(url.toJS, web.RequestInit(cache: 'reload'))
            .toDart
            .then((_) {}, onError: (_) {}),
      );
  Future.wait(fresh).then((_) => web.window.location.reload());
}
