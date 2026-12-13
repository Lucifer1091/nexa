@TestOn('browser')
library;

import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';
import 'package:web/web.dart' as web;

void main() {
  test('fromPath fetches a blob URL', () async {
    final blob = web.Blob(
      [Uint8List.fromList(utf8.encode('from a blob')).toJS].toJS,
      web.BlobPropertyBag(type: 'text/plain'),
    );
    final url = web.URL.createObjectURL(blob);
    addTearDown(() => web.URL.revokeObjectURL(url));

    final file = MyPickedFile.fromPath(url, name: 'blob.txt');

    expect(file.name, 'blob.txt');
    expect(await file.readAsString(), 'from a blob');
    expect(await file.length(), 11);
    final chunks = await file.openRead(5, 6).toList();
    expect(utf8.decode(chunks.expand((c) => c).toList()), 'a');
  });

  test('fromPath shares one fetch and fixes lastModified', () async {
    final blob = web.Blob(
      [Uint8List.fromList(utf8.encode('abc')).toJS].toJS,
      web.BlobPropertyBag(type: 'text/plain'),
    );
    final url = web.URL.createObjectURL(blob);
    addTearDown(() => web.URL.revokeObjectURL(url));

    final file = MyPickedFile.fromPath(url, name: 'a.txt');
    final results = await Future.wait([file.readAsBytes(), file.readAsBytes()]);

    expect(identical(results[0], results[1]), isTrue);
    expect(file.mimeType, 'text/plain');
    expect(file.isInMemory, isFalse);
    expect(await file.lastModified(), await file.lastModified());
    final past = await file.openRead(1, 100).toList();
    expect(utf8.decode(past.expand((c) => c).toList()), 'bc');
  });

  test('fromPath reports a failed fetch', () async {
    final file = MyPickedFile.fromPath('/does-not-exist-${DateTime.now()}');
    await expectLater(file.readAsBytes(), throwsStateError);
  });
}
