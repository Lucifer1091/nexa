@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:nexa_core/nexa_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('nexa_core_test');
  });

  tearDown(() async {
    await dir.delete(recursive: true);
  });

  test('fromPath reads a file on disk', () async {
    final source = File(p.join(dir.path, 'notes.md'));
    await source.writeAsString('# nexa');

    final file = MyPickedFile.fromPath(source.path, mimeType: 'text/markdown');

    expect(file.name, 'notes.md');
    expect(file.path, source.path);
    expect(file.mimeType, 'text/markdown');
    expect(await file.length(), 6);
    expect(await file.readAsString(), '# nexa');
    expect(await file.lastModified(), await source.lastModified());
  });

  test('fromPath prefers explicit name, length and lastModified', () async {
    final source = File(p.join(dir.path, 'a.bin'));
    await source.writeAsBytes([1, 2, 3]);
    final modified = DateTime.utc(2020);

    final file = MyPickedFile.fromPath(
      source.path,
      name: 'renamed.bin',
      length: 99,
      lastModified: modified,
    );

    expect(file.name, 'renamed.bin');
    expect(await file.length(), 99);
    expect(await file.lastModified(), modified);
  });

  test('openRead streams a byte range from disk', () async {
    final source = File(p.join(dir.path, 'range.txt'));
    await source.writeAsString('0123456789');

    final chunks = await MyPickedFile.fromPath(source.path)
        .openRead(2, 5)
        .toList();

    expect(chunks, everyElement(isA<Uint8List>()));
    expect(utf8.decode(chunks.expand((c) => c).toList()), '234');
  });

  test('saveTo copies a path-backed file', () async {
    final source = File(p.join(dir.path, 'in.txt'));
    await source.writeAsString('copy me');
    final target = p.join(dir.path, 'out.txt');

    await MyPickedFile.fromPath(source.path).saveTo(target);

    expect(await File(target).readAsString(), 'copy me');
  });

  test('saveTo writes a bytes-backed file', () async {
    final target = p.join(dir.path, 'bytes.txt');

    await MyPickedFile.fromData(Uint8List.fromList(utf8.encode('from memory')))
        .saveTo(target);

    expect(await File(target).readAsString(), 'from memory');
  });

  test('fromPath guesses the MIME type and is not in memory', () async {
    final source = File(p.join(dir.path, 'photo.png'));
    await source.writeAsBytes([1]);

    final file = MyPickedFile.fromPath(source.path);

    expect(file.mimeType, 'image/png');
    expect(file.isInMemory, isFalse);
    expect(
      file.toString(),
      'MyPickedFile(photo.png, image/png, ${source.path})',
    );
  });

  test('openRead past the end matches an in-memory file', () async {
    final source = File(p.join(dir.path, 'short.txt'));
    await source.writeAsString('abc');
    final onDisk = MyPickedFile.fromPath(source.path);
    final inMemory = MyPickedFile.fromData(await source.readAsBytes());

    Future<List<int>> read(MyPickedFile f) async =>
        (await f.openRead(1, 100).toList()).expand((c) => c).toList();

    expect(await read(onDisk), utf8.encode('bc'));
    expect(await read(inMemory), utf8.encode('bc'));
  });
}
