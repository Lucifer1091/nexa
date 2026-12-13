import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'picked_file.dart';

/// Creates a [MyPickedFile] whose contents are fetched from the URL [path]
/// (for example a `blob:` URL).
///
/// [name] and [mimeType] are already resolved by [MyPickedFile.fromPath].
MyPickedFile createPathFile(
  String path, {
  required String name,
  String? mimeType,
  int? length,
  DateTime? lastModified,
}) => _UrlPickedFile(
  path,
  name: name,
  mimeType: mimeType,
  length: length,
  lastModified: lastModified,
);

/// Starts a browser download of [bytes], suggesting the last segment of
/// [path] as the file name.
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

void _download(String url, String path) {
  // Browsers ignore folders in the suggested name; keep only the file name.
  final String fileName = path.split(RegExp(r'[/\\]')).last;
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
    required this.name,
    this.mimeType,
    this._length,
    DateTime? lastModified,
  }) : _lastModified = lastModified ?? DateTime.now();

  final int? _length;
  final DateTime _lastModified;
  Future<Uint8List>? _bytes;

  @override
  final String path;

  @override
  final String name;

  @override
  final String? mimeType;

  @override
  bool get isInMemory => false;

  @override
  Future<int> length() async => _length ?? (await readAsBytes()).length;

  /// The given time, or when this object was created; browsers don't expose
  /// a modification time for URLs.
  @override
  Future<DateTime> lastModified() async => _lastModified;

  /// Fetches the URL once; calls made while a fetch is running share it, and
  /// a failed fetch is retried on the next call.
  @override
  Future<Uint8List> readAsBytes() {
    final Future<Uint8List>? running = _bytes;
    if (running != null) return running;
    final Future<Uint8List> fetch = _bytes = _fetch();
    unawaited(
      fetch.then<void>(
        (_) {},
        onError: (Object _) {
          if (identical(_bytes, fetch)) _bytes = null;
        },
      ),
    );
    return fetch;
  }

  Future<Uint8List> _fetch() async {
    final web.Response response;
    try {
      response = await web.window.fetch(path.toJS).toDart;
    } catch (error) {
      throw StateError('Could not read $path: $error');
    }
    if (!response.ok) {
      throw StateError(
        'Could not read $path: HTTP ${response.status} ${response.statusText}',
      );
    }
    final buffer = await response.arrayBuffer().toDart;
    return buffer.toDart.asUint8List().asUnmodifiableView();
  }

  @override
  Future<String> readAsString({Encoding encoding = utf8}) async =>
      encoding.decode(await readAsBytes());

  @override
  Stream<Uint8List> openRead([int? start, int? end]) async* {
    yield sliceBytes(await readAsBytes(), start, end);
  }

  @override
  Future<void> saveTo(String path) async {
    _download(this.path, path);
  }

  @override
  String toString() => describePickedFile(this);
}
