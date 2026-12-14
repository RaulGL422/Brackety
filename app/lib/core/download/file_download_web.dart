import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Hands [bytes] to the browser as a download called [name].
Future<void> saveFile(String name, List<int> bytes, String mimeType) async {
  final url = _blobUrl(bytes, mimeType);
  web.HTMLAnchorElement()
    ..href = url
    ..download = name
    ..click();
  web.URL.revokeObjectURL(url);
}

String _blobUrl(List<int> bytes, String mimeType) => web.URL.createObjectURL(
  web.Blob(
    [Uint8List.fromList(bytes).toJS].toJS,
    web.BlobPropertyBag(type: mimeType),
  ),
);
