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

    test('is held in memory', () {
      expect(MyPickedFile.fromData(bytes).isInMemory, isTrue);
    });

    test('takes its name from the path when none is given', () {
      final file = MyPickedFile.fromData(bytes, path: '/a/b/photo.png');
      expect(file.name, 'photo.png');
      expect(file.path, '/a/b/photo.png');
      expect(file.mimeType, 'image/png');
    });

    test('takes a decoded name from a URL path', () {
      final file = MyPickedFile.fromData(
        bytes,
        path: 'https://example.com/files/a%20b.pdf?download=1',
      );
      expect(file.name, 'a b.pdf');
      expect(file.mimeType, 'application/pdf');
    });

    test('an explicit name and MIME type win over the guesses', () {
      final file = MyPickedFile.fromData(
        bytes,
        name: 'data.bin',
        mimeType: 'text/plain',
        path: '/a/photo.png',
      );
      expect(file.name, 'data.bin');
      expect(file.mimeType, 'text/plain');
    });

    test('lastModified is fixed at creation', () async {
      final file = MyPickedFile.fromData(bytes);
      final first = await file.lastModified();
      await Future<void>.delayed(const Duration(milliseconds: 2));
      expect(await file.lastModified(), first);
    });

    test('readAsBytes returns a view that cannot change the file', () async {
      final file = MyPickedFile.fromData(Uint8List.fromList([1, 2, 3]));
      final read = await file.readAsBytes();
      expect(() => read[0] = 9, throwsUnsupportedError);
      expect(await file.readAsBytes(), [1, 2, 3]);
    });

    test('openRead stops at the end of the file', () async {
      final file = MyPickedFile.fromData(bytes);
      final tail = await file.openRead(6, 1000).toList();
      expect(utf8.decode(tail.expand((c) => c).toList()), 'nexa');
      final past = await file.openRead(500, 1000).toList();
      expect(past.expand((c) => c), isEmpty);
    });

    test('toString shows the name, type and path', () {
      expect(
        MyPickedFile.fromData(bytes, path: '/x/a.txt').toString(),
        'MyPickedFile(a.txt, text/plain, /x/a.txt)',
      );
      expect(
        MyPickedFile.fromData(bytes).toString(),
        'MyPickedFile(, unknown type)',
      );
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

  group('MyPickedFile.guessMimeType', () {
    test('maps common extensions, ignoring case', () {
      expect(MyPickedFile.guessMimeType('photo.JPG'), 'image/jpeg');
      expect(MyPickedFile.guessMimeType('clip.mp4'), 'video/mp4');
      expect(MyPickedFile.guessMimeType('/a/b/report.pdf'), 'application/pdf');
      expect(MyPickedFile.guessMimeType('data.json'), 'application/json');
    });

    test('returns null for an unknown or missing extension', () {
      expect(MyPickedFile.guessMimeType('archive.xyz'), isNull);
      expect(MyPickedFile.guessMimeType('README'), isNull);
      expect(MyPickedFile.guessMimeType(''), isNull);
    });
  });
}
