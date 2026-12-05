import 'dart:typed_data';

import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

MyPickedFile fileAt(String path, {int size = 4, String? mimeType}) =>
    MyPickedFile.fromData(
      Uint8List(size),
      path: path,
      name: path.split('/').last,
      mimeType: mimeType,
    );

void main() {
  group('FileExtensionX', () {
    test('name, extension and detected MIME type', () {
      final file = fileAt('/tmp/photo.PNG');
      expect(file.fileName, 'photo.PNG');
      expect(file.extension, '.PNG');
      expect(file.detectedMimeType, 'image/png');
    });

    test('falls back to the given MIME type', () {
      final file = fileAt('/tmp/blob', mimeType: 'application/pdf');
      expect(file.detectedMimeType, 'application/pdf');
      expect(file.isPdf, isTrue);
    });

    test('type checks', () {
      final cases = <String, bool Function(MyPickedFile)>{
        'a.jpg': (f) => f.isImage,
        'a.pdf': (f) => f.isPdf,
        'a.mp3': (f) => f.isAudio,
        'a.mp4': (f) => f.isVideo,
        'a.docx': (f) => f.isDoc,
        'a.pptx': (f) => f.isPPT,
        'a.xlsx': (f) => f.isExcel,
        'a.txt': (f) => f.isTxt,
        'a.xml': (f) => f.isXml,
        'a.svg': (f) => f.isSvg,
        'a.csv': (f) => f.isCsv,
        'a.zip': (f) => f.isArchive,
        'a.json': (f) => f.isJson,
      };
      cases.forEach((path, check) {
        final file = fileAt('/tmp/$path');
        expect(check(file), isTrue, reason: path);
        expect(file.isFile, isTrue, reason: path);
      });
      expect(fileAt('/tmp/a.jpg').isPdf, isFalse);
      expect(fileAt('/tmp/a.pdf').isImage, isFalse);
    });

    test('unknown types are not files', () {
      expect(fileAt('/tmp/a.unknownext').isFile, isFalse);
    });

    test('getSize and getSizeWithSuffix', () async {
      expect(
        await fileAt('/tmp/a.bin', size: 2048).getSize(unit: SizeUnit.KB),
        2,
      );
      expect(await fileAt('/tmp/a.bin', size: 0).getSize(), 0);
      expect(
        await fileAt('/tmp/a.bin', size: 0).getSizeWithSuffix(),
        '0 Bytes',
      );
      expect(
        await fileAt('/tmp/a.bin', size: 500).getSizeWithSuffix(),
        '500 Bytes',
      );
      expect(
        await fileAt('/tmp/a.bin', size: 1536).getSizeWithSuffix(decimals: 1),
        '1.5 KB',
      );
    });
  });
}
