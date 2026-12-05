import 'dart:convert';
import 'dart:typed_data';

import '_picked_file_platform_stub.dart'
    if (dart.library.io) '_picked_file_platform_io.dart'
    if (dart.library.js_interop) '_picked_file_platform_web.dart'
    as platform;

/// A cross-platform file selected by a picker or produced by a download.
///
/// This type has no Flutter dependency. Create one from a path with
/// [MyPickedFile.fromPath] or from bytes in memory with [MyPickedFile.fromData].
///
/// On native platforms a path is a file-system path. On the web it is a URL
/// the browser can fetch, such as a `blob:` URL from a file input.
///
/// Packages that integrate with other file types (for example `XFile` from
/// `cross_file`) can implement this interface to wrap them without copying.
abstract interface class MyPickedFile {
  /// Creates a file backed by [path].
  ///
  /// [name] defaults to the last segment of [path]. When [length] or
  /// [lastModified] are given, they are returned instead of being read from
  /// the platform.
  factory MyPickedFile.fromPath(
    String path, {
    String? mimeType,
    String? name,
    int? length,
    DateTime? lastModified,
  }) => platform.createPathFile(
    path,
    mimeType: mimeType,
    name: name,
    length: length,
    lastModified: lastModified,
  );

  /// Creates a file whose contents are [bytes] held in memory.
  ///
  /// [path] is informational only; nothing is read from it.
  factory MyPickedFile.fromData(
    Uint8List bytes, {
    String? mimeType,
    String? name,
    int? length,
    DateTime? lastModified,
    String? path,
  }) => _BytesPickedFile(
    bytes,
    mimeType: mimeType,
    name: name,
    length: length,
    lastModified: lastModified,
    path: path,
  );

  /// The file-system path or URL of the file, or an empty string for a file
  /// created from bytes without a path.
  String get path;

  /// The file name, including its extension.
  String get name;

  /// The MIME type, when known.
  String? get mimeType;

  /// The size of the file in bytes.
  Future<int> length();

  /// When the file was last modified.
  Future<DateTime> lastModified();

  /// Reads the whole file into memory.
  Future<Uint8List> readAsBytes();

  /// Reads the whole file as a string decoded with [encoding].
  Future<String> readAsString({Encoding encoding = utf8});

  /// Streams the file's bytes, optionally from [start] (inclusive) to [end]
  /// (exclusive).
  Stream<Uint8List> openRead([int? start, int? end]);

  /// Saves the file to [path].
  ///
  /// On the web, this starts a browser download and [path] is used as the
  /// suggested file name.
  Future<void> saveTo(String path);
}

final class _BytesPickedFile implements MyPickedFile {
  _BytesPickedFile(
    this._bytes, {
    this.mimeType,
    String? name,
    int? length,
    DateTime? lastModified,
    String? path,
  }) : name = name ?? '',
       path = path ?? '',
       _length = length,
       _lastModified = lastModified ?? DateTime.now();

  final Uint8List _bytes;
  final int? _length;
  final DateTime _lastModified;

  @override
  final String path;

  @override
  final String name;

  @override
  final String? mimeType;

  @override
  Future<int> length() async => _length ?? _bytes.length;

  @override
  Future<DateTime> lastModified() async => _lastModified;

  @override
  Future<Uint8List> readAsBytes() async => _bytes;

  @override
  Future<String> readAsString({Encoding encoding = utf8}) async =>
      encoding.decode(_bytes);

  @override
  Stream<Uint8List> openRead([int? start, int? end]) async* {
    yield Uint8List.sublistView(_bytes, start ?? 0, end ?? _bytes.length);
  }

  @override
  Future<void> saveTo(String path) =>
      platform.saveBytes(_bytes, path, mimeType: mimeType);
}
