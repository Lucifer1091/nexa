import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import 'my_picked_file.dart';

/// Creates a [MyPickedFile] backed by a `dart:io` [File].
MyPickedFile createPathFile(
  String path, {
  String? mimeType,
  String? name,
  int? length,
  DateTime? lastModified,
}) => _IoPickedFile(
  File(path),
  mimeType: mimeType,
  name: name,
  length: length,
  lastModified: lastModified,
);

/// Writes [bytes] to the file at [path].
Future<void> saveBytes(Uint8List bytes, String path, {String? mimeType}) async {
  await File(path).writeAsBytes(bytes, flush: true);
}

final class _IoPickedFile implements MyPickedFile {
  _IoPickedFile(
    this._file, {
    this.mimeType,
    String? name,
    int? length,
    DateTime? lastModified,
  }) : name = name ?? p.basename(_file.path),
       _length = length,
       _lastModified = lastModified;

  final File _file;
  final int? _length;
  final DateTime? _lastModified;

  @override
  String get path => _file.path;

  @override
  final String name;

  @override
  final String? mimeType;

  @override
  Future<int> length() async => _length ?? await _file.length();

  @override
  Future<DateTime> lastModified() async =>
      _lastModified ?? await _file.lastModified();

  @override
  Future<Uint8List> readAsBytes() => _file.readAsBytes();

  @override
  Future<String> readAsString({Encoding encoding = utf8}) =>
      _file.readAsString(encoding: encoding);

  @override
  Stream<Uint8List> openRead([int? start, int? end]) => _file
      .openRead(start, end)
      .map((chunk) => chunk is Uint8List ? chunk : Uint8List.fromList(chunk));

  @override
  Future<void> saveTo(String path) async {
    await _file.copy(path);
  }
}
