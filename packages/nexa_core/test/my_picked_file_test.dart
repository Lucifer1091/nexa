import 'dart:convert';
import 'dart:typed_data';

import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  group('MyPickedFile.fromData', () {
    final bytes = Uint8List.fromList(utf8.encode('hello nexa'));

    test('exposes metadata and contents', () async {
      final modified = DateTime.utc(2026, 12, 5);
      final file = MyPickedFile.fromData(
        bytes,
        name: 'greeting.txt',
        mimeType: 'text/plain',
        lastModified: modified,
      );

      expect(file.name, 'greeting.txt');
      expect(file.mimeType, 'text/plain');
      expect(file.path, isEmpty);
      expect(await file.length(), bytes.length);
      expect(await file.lastModified(), modified);
      expect(await file.readAsBytes(), bytes);
      expect(await file.readAsString(), 'hello nexa');
    });

    test('an explicit length overrides the byte count', () async {
      final file = MyPickedFile.fromData(bytes, length: 3);
      expect(await file.length(), 3);
    });

    test('openRead honours start and end', () async {
      final file = MyPickedFile.fromData(bytes);
      final chunks = await file.openRead(6, 10).toList();
      expect(utf8.decode(chunks.expand((c) => c).toList()), 'nexa');
    });

    test('readAsString uses the given encoding', () async {
      final file = MyPickedFile.fromData(
        Uint8List.fromList(latin1.encode('café')),
      );
      expect(await file.readAsString(encoding: latin1), 'café');
    });
  });
}
