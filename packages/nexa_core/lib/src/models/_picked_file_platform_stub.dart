import 'dart:typed_data';

import 'my_picked_file.dart';

/// Fallback for platforms with neither `dart:io` nor `dart:js_interop`.
MyPickedFile createPathFile(
  String path, {
  String? mimeType,
  String? name,
  int? length,
  DateTime? lastModified,
}) => throw UnsupportedError(
  'MyPickedFile.fromPath is not supported on this platform. '
  'Use MyPickedFile.fromData instead.',
);

/// Fallback for platforms with neither `dart:io` nor `dart:js_interop`.
Future<void> saveBytes(Uint8List bytes, String path, {String? mimeType}) =>
    throw UnsupportedError('MyPickedFile.saveTo is not supported here.');
