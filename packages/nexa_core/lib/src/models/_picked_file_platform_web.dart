import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'my_picked_file.dart';

/// Creates a [MyPickedFile] whose contents are fetched from the URL [path]
/// (for example a `blob:` URL).
MyPickedFile createPathFile(
  String path, {
  String? mimeType,
  String? name,
  int? length,
  DateTime? lastModified,
}) => _UrlPickedFile(
  path,
  mimeType: mimeType,
  name: name,
  length: length,
  lastModified: lastModified,
);

/// Starts a browser download of [bytes], suggesting [path] as the file name.
Future<void> saveBytes(Uint8List bytes, String path, {String? mimeType}) async {
  final blob = web.Blob(
    [bytes.toJS].toJS,
    web.BlobPropertyBag(type: mimeType ?? 'application/octet-stream'),
  );
  final url = web.URL.createObjectURL(blob);
  _download(url, path);
  // Revoking immediately can cancel the download in some browsers.
  Timer(const Duration(minutes: 1), () => web.URL.revokeObjectURL(url));
}

void _download(String url, String fileName) {
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = fileName
    ..style.display = 'none';
  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
}

final class _UrlPickedFile implements MyPickedFile {
  _UrlPickedFile(
    this.path, {
    this.mimeType,
    String? name,
    int? length,
    DateTime? lastModified,
  }) : name = name ?? Uri.tryParse(path)?.pathSegments.lastOrNull ?? '',
       _length = length,
       _lastModified = lastModified;

  final int? _length;
  final DateTime? _lastModified;
  Uint8List? _cache;

  @override
  final String path;

  @override
  final String name;

  @override
  final String? mimeType;

  @override
  Future<int> length() async => _length ?? (await readAsBytes()).length;

  @override
  Future<DateTime> lastModified() async => _lastModified ?? DateTime.now();

  @override
  Future<Uint8List> readAsBytes() async {
    final cached = _cache;
    if (cached != null) return cached;
    final response = await web.window.fetch(path.toJS).toDart;
    if (!response.ok) {
      throw StateError(
        'Could not read $path: HTTP ${response.status} ${response.statusText}',
      );
    }
    final buffer = await response.arrayBuffer().toDart;
    return _cache = buffer.toDart.asUint8List();
  }

  @override
  Future<String> readAsString({Encoding encoding = utf8}) async =>
      encoding.decode(await readAsBytes());

  @override
  Stream<Uint8List> openRead([int? start, int? end]) async* {
    final bytes = await readAsBytes();
    yield Uint8List.sublistView(bytes, start ?? 0, end ?? bytes.length);
  }

  @override
  Future<void> saveTo(String path) async {
    _download(this.path, path);
  }
}
