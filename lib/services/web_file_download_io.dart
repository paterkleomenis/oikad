import 'dart:typed_data';

/// Non-web stub. Web builds use `web_file_download_web.dart`.
bool get isSupported => false;

void saveBytes(
  Uint8List bytes,
  String fileName, {
  String mimeType = 'application/octet-stream',
}) {
  throw UnsupportedError('File downloads are only available on the web build');
}
