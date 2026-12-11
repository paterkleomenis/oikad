import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Web download helper. Creates a Blob URL and triggers a download.
/// Safari on iOS 13+ supports the `download` attribute for blob URLs.
bool get isSupported => true;

void saveBytes(
  Uint8List bytes,
  String fileName, {
  String mimeType = 'application/octet-stream',
}) {
  final blob = web.Blob(
    [bytes.toJS].toJS,
    web.BlobPropertyBag(type: mimeType),
  );
  final url = web.URL.createObjectURL(blob);

  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = fileName
    ..rel = 'noopener'
    ..style.display = 'none';

  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();

  // Keep the URL alive briefly so Safari can start the download.
  Timer(const Duration(seconds: 60), () => web.URL.revokeObjectURL(url));
}
