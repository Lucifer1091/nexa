import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexa_services/nexa_services.dart';

void main() {
  test('image_converter.dart does not import dart:io', () {
    // pana marks a library importing dart:io as not web-compatible; File
    // sources go through the conditional `_io_file.dart` helper instead.
    final source = File('lib/src/services/image_converter.dart')
        .readAsStringSync();
    expect(source, isNot(contains("import 'dart:io'")));
  });

  test('toBase64String reads a dart:io File', () async {
    final dir = Directory.systemTemp.createTempSync('nexa_conv');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/a.bin')..writeAsBytesSync([1, 2, 3]);
    expect(await ImageConverter.toBase64String(file), base64Encode([1, 2, 3]));
    expect(await ImageConverter.toBase64String(Object()), '');
  });

  test('isCupertino follows defaultTargetPlatform', () {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    for (final platform in TargetPlatform.values) {
      debugDefaultTargetPlatformOverride = platform;
      expect(
        ImageConverter.isCupertino,
        platform == TargetPlatform.iOS || platform == TargetPlatform.macOS,
        reason: platform.name,
      );
    }
  });
}
