import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:path/path.dart' as p;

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
  /// [name] defaults to the last segment of [path]. On the web the last
  /// segment of a `blob:` URL is a random ID, so pass [name] there.
  ///
  /// [mimeType] defaults to a guess from the name's extension; see
  /// [guessMimeType]. When [length] or [lastModified] are given, they are
  /// returned instead of being read from the platform.
  factory MyPickedFile.fromPath(
    String path, {
    String? mimeType,
    String? name,
    int? length,
    DateTime? lastModified,
  }) {
    final String fileName = name ?? _lastSegment(path);
    return platform.createPathFile(
      path,
      mimeType: mimeType ?? guessMimeType(fileName),
      name: fileName,
      length: length,
      lastModified: lastModified,
    );
  }

  /// Creates a file whose contents are [bytes] held in memory.
  ///
  /// [path] is informational only; nothing is read from or written to it.
  /// [name] defaults to its last segment, and [mimeType] to a guess from the
  /// name's extension. [lastModified] defaults to the time of creation.
  ///
  /// The file keeps [bytes] without copying them, so changing [bytes]
  /// afterwards changes the file.
  factory MyPickedFile.fromData(
    Uint8List bytes, {
    String? mimeType,
    String? name,
    DateTime? lastModified,
    String? path,
  }) {
    final String fileName = name ?? _lastSegment(path ?? '');
    return _BytesPickedFile(
      bytes,
      mimeType: mimeType ?? guessMimeType(fileName),
      name: fileName,
      lastModified: lastModified,
      path: path,
    );
  }

  /// The file-system path or URL of the file, or an empty string for a file
  /// created from bytes without a path.
  ///
  /// For a file held in memory (see [isInMemory]) the path is only a label.
  String get path;

  /// The file name, including its extension.
  String get name;

  /// The MIME type, when known.
  String? get mimeType;

  /// `true` when the contents are held in memory rather than read from
  /// [path], as for [MyPickedFile.fromData].
  ///
  /// Code that converts a file to another type should copy the bytes in
  /// this case, because [path] may not point at the contents.
  bool get isInMemory;

  /// The size of the file in bytes.
  Future<int> length();

  /// When the file was last modified.
  Future<DateTime> lastModified();

  /// Reads the whole file into memory.
  ///
  /// The result may be an unmodifiable view; copy it before changing it.
  Future<Uint8List> readAsBytes();

  /// Reads the whole file as a string decoded with [encoding].
  Future<String> readAsString({Encoding encoding = utf8});

  /// Streams the file's bytes, optionally from [start] (inclusive) to [end]
  /// (exclusive).
  ///
  /// An [end] past the end of the file stops at the end, as for a `dart:io`
  /// file.
  Stream<Uint8List> openRead([int? start, int? end]);

  /// Saves the file to [path], replacing any file already there.
  ///
  /// On the web, this starts a browser download instead. Only the last
  /// segment of [path] is used, as the suggested file name.
  Future<void> saveTo(String path);

  /// Guesses a MIME type from the extension of [fileName], such as
  /// `image/png` for `photo.PNG`.
  ///
  /// Returns `null` for an unknown or missing extension.
  static String? guessMimeType(String fileName) {
    final String extension = p.extension(fileName).toLowerCase();
    return extension.isEmpty ? null : _mimeTypes[extension.substring(1)];
  }

  static const Map<String, String> _mimeTypes = {
    // Images.
    'png': 'image/png',
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'gif': 'image/gif',
    'webp': 'image/webp',
    'bmp': 'image/bmp',
    'svg': 'image/svg+xml',
    'ico': 'image/x-icon',
    'heic': 'image/heic',
    'heif': 'image/heif',
    'avif': 'image/avif',
    'tif': 'image/tiff',
    'tiff': 'image/tiff',
    // Video.
    'mp4': 'video/mp4',
    'm4v': 'video/x-m4v',
    'mov': 'video/quicktime',
    'webm': 'video/webm',
    'mkv': 'video/x-matroska',
    'avi': 'video/x-msvideo',
    '3gp': 'video/3gpp',
    // Audio.
    'mp3': 'audio/mpeg',
    'm4a': 'audio/mp4',
    'aac': 'audio/aac',
    'wav': 'audio/wav',
    'ogg': 'audio/ogg',
    'oga': 'audio/ogg',
    'flac': 'audio/flac',
    // Documents.
    'pdf': 'application/pdf',
    'doc': 'application/msword',
    'docx': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'xls': 'application/vnd.ms-excel',
    'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'ppt': 'application/vnd.ms-powerpoint',
    'pptx': 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    'rtf': 'application/rtf',
    // Text and data.
    'txt': 'text/plain',
    'md': 'text/markdown',
    'csv': 'text/csv',
    'html': 'text/html',
    'htm': 'text/html',
    'css': 'text/css',
    'js': 'text/javascript',
    'json': 'application/json',
    'xml': 'application/xml',
    'yaml': 'application/yaml',
    'yml': 'application/yaml',
    // Archives.
    'zip': 'application/zip',
    'gz': 'application/gzip',
    'tar': 'application/x-tar',
    '7z': 'application/x-7z-compressed',
    'rar': 'application/vnd.rar',
    'apk': 'application/vnd.android.package-archive',
  };
}

/// Formats [file] for `toString`, as in `MyPickedFile(photo.png, image/png)`.
String describePickedFile(MyPickedFile file) {
  final String type = file.mimeType ?? 'unknown type';
  final String location = file.path.isEmpty ? '' : ', ${file.path}';
  return 'MyPickedFile(${file.name}, $type$location)';
}

/// Returns `bytes[start, end)` with [end] clamped to the length, matching how
/// a `dart:io` file's `openRead` stops at the end of the file.
Uint8List sliceBytes(Uint8List bytes, int? start, int? end) {
  final int stop = math.min(end ?? bytes.length, bytes.length);
  return Uint8List.sublistView(bytes, math.min(start ?? 0, stop), stop);
}

/// The last segment of [path]: a file-system path, or a URL such as
/// `https://example.com/a%20b.png?x=1` (giving `a b.png`).
String _lastSegment(String path) {
  if (path.isEmpty) return '';
  final Uri? uri = Uri.tryParse(path);
  // A one-letter scheme is a Windows drive, as in `C:\photo.png`.
  if (uri != null && uri.scheme.length > 1) {
    return uri.pathSegments.lastWhere((s) => s.isNotEmpty, orElse: () => '');
  }
  return p.basename(path);
}

final class _BytesPickedFile implements MyPickedFile {
  _BytesPickedFile(
    this._bytes, {
    this.mimeType,
    required this.name,
    DateTime? lastModified,
    String? path,
  }) : path = path ?? '',
       _lastModified = lastModified ?? DateTime.now();

  final Uint8List _bytes;
  final DateTime _lastModified;

  @override
  final String path;

  @override
  final String name;

  @override
  final String? mimeType;

  @override
  bool get isInMemory => true;

  @override
  Future<int> length() async => _bytes.length;

  @override
  Future<DateTime> lastModified() async => _lastModified;

  @override
  Future<Uint8List> readAsBytes() async => _bytes.asUnmodifiableView();

  @override
  Future<String> readAsString({Encoding encoding = utf8}) async =>
      encoding.decode(_bytes);

  @override
  Stream<Uint8List> openRead([int? start, int? end]) async* {
    yield sliceBytes(_bytes, start, end).asUnmodifiableView();
  }

  @override
  Future<void> saveTo(String path) =>
      platform.saveBytes(_bytes, path, mimeType: mimeType);

  @override
  String toString() => describePickedFile(this);
}
