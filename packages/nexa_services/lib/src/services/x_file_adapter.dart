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
  /// creates an [XFile] from the path, or from the bytes when there is no path.
  Future<XFile> toXFile() async {
    final self = this;
    if (self is _XFilePickedFile) return self._file;
    if (path.isNotEmpty) {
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

  @override
  String? get mimeType => _file.mimeType;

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
}
