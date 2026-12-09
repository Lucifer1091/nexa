import 'dart:math' as math;

import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;

import '../../constants/regex.dart';
import '../../models/picked_file.dart';
import '../num/converters.dart';

/// Extra metadata and file-type helpers for [MyPickedFile].
///
/// Type checks are based on detected MIME type first, then file extension.
extension FileExtensionX on MyPickedFile {
  /// File name with extension (basename of [path]).
  String get fileName => p.basename(path);

  /// File extension including the leading dot (for example `.png`).
  String get extension => p.extension(path);

  /// MIME type inferred from file path, then fallback to [MyPickedFile.mimeType].
  String? get detectedMimeType => lookupMimeType(path) ?? mimeType;

  /// Returns `true` when this file is an image.
  bool get isImage =>
      MyRegexMatcher.matchFile(detectedMimeType ?? extension, MyFileType.image);

  /// Returns `true` when this file is a PDF.
  bool get isPdf =>
      MyRegexMatcher.matchFile(detectedMimeType ?? extension, MyFileType.pdf);

  /// Returns `true` when this file is an audio file.
  bool get isAudio =>
      MyRegexMatcher.matchFile(detectedMimeType ?? extension, MyFileType.audio);

  /// Returns `true` when this file is a video file.
  bool get isVideo =>
      MyRegexMatcher.matchFile(detectedMimeType ?? extension, MyFileType.video);

  /// Returns `true` when this file is a Word document.
  bool get isDoc =>
      MyRegexMatcher.matchFile(detectedMimeType ?? extension, MyFileType.doc);

  /// Returns `true` when this file is a PowerPoint document.
  bool get isPPT =>
      MyRegexMatcher.matchFile(detectedMimeType ?? extension, MyFileType.ppt);

  /// Returns `true` when this file is a spreadsheet.
  bool get isExcel =>
      MyRegexMatcher.matchFile(detectedMimeType ?? extension, MyFileType.excel);

  /// Returns `true` when this file is a text document.
  bool get isTxt =>
      MyRegexMatcher.matchFile(detectedMimeType ?? extension, MyFileType.txt);

  /// Returns `true` when this file is XML.
  bool get isXml =>
      MyRegexMatcher.matchFile(detectedMimeType ?? extension, MyFileType.xml);

  /// Returns `true` when this file is SVG.
  bool get isSvg =>
      MyRegexMatcher.matchFile(detectedMimeType ?? extension, MyFileType.svg);

  /// Returns `true` when this file is CSV.
  bool get isCsv =>
      MyRegexMatcher.matchFile(detectedMimeType ?? extension, MyFileType.csv);

  /// Returns `true` when this file is an archive (zip/rar/...).
  bool get isArchive => MyRegexMatcher.matchFile(
    detectedMimeType ?? extension,
    MyFileType.archive,
  );

  /// Returns `true` when this file is JSON.
  bool get isJson =>
      MyRegexMatcher.matchFile(detectedMimeType ?? extension, MyFileType.json);

  /// Returns `true` when this file matches any supported known type.
  ///
  /// Includes: image, svg, video, audio, pdf, doc, ppt, excel, txt, xml, csv,
  /// archive, and json.
  bool get isFile =>
      isImage ||
      isSvg ||
      isVideo ||
      isAudio ||
      isPdf ||
      isDoc ||
      isPPT ||
      isExcel ||
      isTxt ||
      isXml ||
      isCsv ||
      isArchive ||
      isJson;

  /// Returns a formatted human-readable file size (for example `12.4 MB`).
  ///
  /// [decimals] controls fraction digits in the output.
  ///
  /// Example:
  /// ```dart
  /// final label = await file.getSizeWithSuffix(decimals: 1); // e.g. "2.5 MB"
  /// ```
  Future<String> getSizeWithSuffix({int decimals = 0}) async {
    final bytes = await length();
    if (bytes <= 0) return '0 Bytes';

    const suffixes = ['Bytes', 'KB', 'MB', 'GB', 'TB'];
    final unitIndex = (math.log(bytes) / math.log(1024)).floor().clamp(
      0,
      suffixes.length - 1,
    );

    return '${(bytes / math.pow(1024, unitIndex)).toStringAsFixed(decimals)} ${suffixes[unitIndex]}';
  }

  /// Returns file size converted to the given [unit].
  ///
  /// Example:
  /// ```dart
  /// final sizeInMb = await file.getSize(unit: SizeUnit.MB);
  /// ```
  Future<double> getSize({SizeUnit unit = SizeUnit.MB}) async {
    final bytes = await length();
    if (bytes <= 0) return 0;

    return bytes / math.pow(1024, unit.id);
  }
}
