import 'dart:convert';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:nexa_core/nexa_core.dart';

/// Converts `cross_file` [XFile]s, as returned by image_picker and
/// file_picker, into [MyPickedFile]s.
extension XFileToMyPickedFile on XFile {
  /// Wraps this [XFile] without copying its contents.
  MyPickedFile toMyPickedFile() => _XFilePickedFile(this);
}

/// Converts [MyPickedFile]s back into `cross_file` [XFile]s.
extension MyPickedFileToXFile on MyPickedFile {
  /// Returns the wrapped [XFile] when this file came from one; otherwise
  /// creates an [XFile] from the path, or from the bytes when the file is
  /// held in memory ([MyPickedFile.isInMemory]) or has no path.
  Future<XFile> toXFile() async {
    final self = this;
    if (self is _XFilePickedFile) return self._file;
    if (!isInMemory && path.isNotEmpty) {
      return XFile(
        path,
        name: name,
        mimeType: mimeType,
        length: await length(),
        lastModified: await lastModified(),
      );
    }
    return XFile.fromData(
      await readAsBytes(),
      name: name,
      path: path.isEmpty ? null : path,
      mimeType: mimeType,
      lastModified: await lastModified(),
    );
  }
}

final class _XFilePickedFile implements MyPickedFile {
  _XFilePickedFile(this._file);

  final XFile _file;

  @override
  String get path => _file.path;

  @override
  String get name => _file.name;

  /// The [XFile]'s MIME type, or a guess from [name] when it has none.
  @override
  String? get mimeType =>
      _file.mimeType ?? MyPickedFile.guessMimeType(_file.name);

  /// `XFile` doesn't say where its contents live; one without a path can
  /// only hold them in memory.
  @override
  bool get isInMemory => _file.path.isEmpty;

  @override
  Future<int> length() => _file.length();

  @override
  Future<DateTime> lastModified() => _file.lastModified();

  @override
  Future<Uint8List> readAsBytes() => _file.readAsBytes();

  @override
  Future<String> readAsString({Encoding encoding = utf8}) =>
      _file.readAsString(encoding: encoding);

  @override
  Stream<Uint8List> openRead([int? start, int? end]) =>
      _file.openRead(start, end);

  @override
  Future<void> saveTo(String path) => _file.saveTo(path);

  @override
  String toString() =>
      'MyPickedFile($name, ${mimeType ?? 'unknown type'}'
      '${path.isEmpty ? '' : ', $path'})';
}
