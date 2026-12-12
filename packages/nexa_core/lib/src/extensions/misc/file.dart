import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;

import '../../constants/regex.dart';
import '../../models/picked_file.dart';
import '../num/converters.dart';

/// File-name, file-type and size helpers for [MyPickedFile].
///
/// The type checks match the MIME type or the file extension, so a file is
/// recognised as long as either one is known.
extension MyPickedFileHelpers on MyPickedFile {
  /// The file name with its extension.
  ///
  /// Uses [MyPickedFile.name], falling back to the last segment of
  /// [MyPickedFile.path], so files created from bytes or picked on the web
  /// (where the path is a `blob:` URL) still have one.
  String get fileName => name.isNotEmpty ? name : p.basename(path);

  /// The file extension with its leading dot, for example `.png`, or an empty
  /// string when there is none.
  String get extension => p.extension(fileName);

  /// The MIME type looked up from [fileName], or [MyPickedFile.mimeType] when
  /// the extension is unknown.
  String? get detectedMimeType => lookupMimeType(fileName) ?? mimeType;

  bool _isType(MyFileType type) =>
      MyRegexMatcher.matchFile(detectedMimeType, type) ||
      MyRegexMatcher.matchFile(extension, type);

  /// `true` for a raster image. SVG files are matched by [isSvg] instead.
  bool get isImage => _isType(MyFileType.image);

  /// `true` for a PDF.
  bool get isPdf => _isType(MyFileType.pdf);

  /// `true` for an audio file.
  bool get isAudio => _isType(MyFileType.audio);

  /// `true` for a video file.
  bool get isVideo => _isType(MyFileType.video);

  /// `true` for a Word document.
  bool get isDoc => _isType(MyFileType.doc);

  /// `true` for a PowerPoint presentation.
  bool get isPpt => _isType(MyFileType.ppt);

  /// `true` for a spreadsheet.
  bool get isExcel => _isType(MyFileType.excel);

  /// `true` for a plain-text document.
  bool get isTxt => _isType(MyFileType.txt);

  /// `true` for XML.
  bool get isXml => _isType(MyFileType.xml);

  /// `true` for an SVG image.
  bool get isSvg => _isType(MyFileType.svg);

  /// `true` for CSV.
  bool get isCsv => _isType(MyFileType.csv);

  /// `true` for an archive such as zip, rar or 7z.
  bool get isArchive => _isType(MyFileType.archive);

  /// `true` for JSON.
  bool get isJson => _isType(MyFileType.json);

  /// `true` when this file is any of the types above.
  bool get isKnownType => MyFileType.values.any(_isType);

  /// The file size as text, such as `12 MB`, using powers of 1024.
  ///
  /// [decimals] sets the digits after the point; byte counts never have any.
  ///
  /// ```dart
  /// await file.getSizeWithSuffix(decimals: 1); // '2.5 MB'
  /// ```
  Future<String> getSizeWithSuffix({int decimals = 0}) async =>
      (await length()).fileSizeWithSuffix(dp: decimals);

  /// The file size in [unit], using powers of 1024.
  ///
  /// ```dart
  /// await file.getSize(unit: SizeUnit.kb); // 2.0 for a 2048-byte file
  /// ```
  Future<double> getSize({SizeUnit unit = SizeUnit.mb}) async =>
      (await length()).fileSize(unit: unit);
}
