import '../extensions/string/validators.dart';

/// Collection of commonly used regular expressions.
///
/// The patterns are static fields and cannot be instantiated. Use them directly
/// with [RegExp.hasMatch], or through [MyRegexMatcher] for null-safe matching.
abstract final class MyRegex {
  /// One IPv4 octet, 0 to 255.
  static const String _octet = r'(?:25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)';

  /// A dotted IPv4 address with every octet limited to 0-255.
  static const String _ipv4 = '$_octet(?:\\.$_octet){3}';

  /// Builds a case-insensitive pattern matching a file name that ends in one of
  /// the `|`-separated [extensions].
  static RegExp _extension(String extensions) =>
      RegExp(r'\.(?:' + extensions + r')$', caseSensitive: false);

  /// Builds a case-insensitive pattern matching one of the `|`-separated MIME
  /// [types], optionally followed by parameters such as `; charset=utf-8`.
  static RegExp _mime(String types) => RegExp(
    '^(?:$types)'
    r'(?:\s*;.*)?$',
    caseSensitive: false,
  );

  /// The image file extensions shared by [image] and [imageUrl].
  static const String _imageExtensions =
      'jpe?g|gif|png|bmp|webp|heic|heif|avif|ico';

  /// Matches an email address, ignoring case.
  static final RegExp email = RegExp(
    r"^((([a-z]|\d|[!#$%&'*+\-/=?^_`{|}~]|[ -퟿豈-﷏ﷰ-￯])+(\.([a-z]|\d|[!#$%&'*+\-/=?^_`{|}~]|[ -퟿豈-﷏ﷰ-￯])+)*)|((\x22)(((([\x20\x09])*(\x0d\x0a))?([\x20\x09])+)?(([\x01-\x08\x0b\x0c\x0e-\x1f\x7f]|\x21|[\x23-\x5b]|[\x5d-\x7e]|[ -퟿豈-﷏ﷰ-￯])|(\\([\x01-\x09\x0b\x0c\x0d-\x7f]|[ -퟿豈-﷏ﷰ-￯]))))*((([\x20\x09])*(\x0d\x0a))?([\x20\x09])+)?(\x22)))@((([a-z]|\d|[ -퟿豈-﷏ﷰ-￯])|(([a-z]|\d|[ -퟿豈-﷏ﷰ-￯])([a-z]|\d|-|\.|_|~|[ -퟿豈-﷏ﷰ-￯])*([a-z]|\d|[ -퟿豈-﷏ﷰ-￯])))\.)+(([a-z]|[ -퟿豈-﷏ﷰ-￯])|(([a-z]|[ -퟿豈-﷏ﷰ-￯])([a-z]|\d|-|\.|_|~|[ -퟿豈-﷏ﷰ-￯])*([a-z]|[ -퟿豈-﷏ﷰ-￯])))$",
    caseSensitive: false,
  );

  /// Matches a phone number of 3 to 15 digits.
  ///
  /// It allows an optional leading `+`, an optional country code, an optional
  /// area code in parentheses and digit groups separated by a single space,
  /// `-`, `.` or `/`.
  ///
  /// Examples: `+1 (555) 123-4567`, `(210) 123-4567`, `+30 6912345678`.
  static final RegExp phone = RegExp(
    r'^(?=(?:\D*\d){3,15}\D*$)\+?(?:\d{1,4}[-.\s/]?)?(?:\(\d{1,4}\)[-.\s/]?)?\d+(?:[-.\s/]\d+)*$',
  );

  /// Matches a password of 8 to 100 characters with at least one uppercase
  /// letter, one lowercase letter, one digit and one special character.
  ///
  /// Any character that is not an ASCII letter, a digit or whitespace counts as
  /// special.
  static final RegExp password = RegExp(
    r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[^A-Za-z0-9\s]).{8,100}$',
  );

  /// Matches four dot-separated groups of one to three digits.
  ///
  /// Only the shape is checked, the groups are not limited to 0-255.
  static final RegExp ipv4Maybe = RegExp(
    r'^(\d?\d?\d)\.(\d?\d?\d)\.(\d?\d?\d)\.(\d?\d?\d)$',
  );

  /// Matches an IPv6 address in its full or compressed form, including
  /// addresses ending in an embedded IPv4 address such as `::ffff:1.2.3.4`.
  ///
  /// Zone identifiers such as `%eth0` are not accepted.
  static final RegExp ipv6 = RegExp(
    r'^((?:[A-Fa-f0-9]{1,4}:){7}[A-Fa-f0-9]{1,4}|(?:[A-Fa-f0-9]{1,4}:){1,7}:|(?:[A-Fa-f0-9]{1,4}:){1,6}:[A-Fa-f0-9]{1,4}|(?:[A-Fa-f0-9]{1,4}:){1,5}(?::[A-Fa-f0-9]{1,4}){1,2}|(?:[A-Fa-f0-9]{1,4}:){1,4}(?::[A-Fa-f0-9]{1,4}){1,3}|(?:[A-Fa-f0-9]{1,4}:){1,3}(?::[A-Fa-f0-9]{1,4}){1,4}|(?:[A-Fa-f0-9]{1,4}:){1,2}(?::[A-Fa-f0-9]{1,4}){1,5}|[A-Fa-f0-9]{1,4}:(?:(?::[A-Fa-f0-9]{1,4}){1,6})|:(?:(?::[A-Fa-f0-9]{1,4}){1,7}|:)'
    r'|(?:[A-Fa-f0-9]{1,4}:){6}'
    '$_ipv4'
    r'|::(?:[Ff]{4}(?::0{1,4})?:)?'
    '$_ipv4'
    r'|(?:[A-Fa-f0-9]{1,4}:){1,4}:'
    '$_ipv4'
    r')$',
  );

  /// Matches a MAC address of six hexadecimal pairs separated by `:` or `-`.
  ///
  /// Example: `00:0a:95:9d:68:16`.
  static final RegExp macAddress = RegExp(
    r'^([0-9A-Fa-f]{2}[:-]){5}([0-9A-Fa-f]{2})$',
  );

  /// Matches a tab, newline, carriage return, vertical tab or form feed
  /// character.
  static final RegExp escapedChar = RegExp(r'[\t\n\r\v\f]');

  /// Matches one or more consecutive whitespace characters.
  static final RegExp whiteSpaces = RegExp(r'\s+');

  /// Matches a non-empty string of ASCII letters only.
  static final RegExp alpha = RegExp(r'^[a-zA-Z]+$');

  /// Matches a non-empty string of ASCII letters and digits only.
  static final RegExp alphanumeric = RegExp(r'^[a-zA-Z0-9]+$');

  /// Matches a non-empty string of hexadecimal digits.
  static final RegExp hexadecimal = RegExp(r'^[0-9a-fA-F]+$');

  /// Matches a 3, 4, 6 or 8 digit hexadecimal color with an optional leading
  /// `#`.
  ///
  /// The 4 and 8 digit forms include an alpha channel. Only the shape is
  /// checked, so whether alpha comes first or last is up to the parser.
  static final RegExp hexColor = RegExp(
    r'^#?(?:[0-9a-fA-F]{3,4}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$',
  );

  /// Matches a Base64 encoded string, including its `=` padding.
  static final RegExp base64 = RegExp(
    r'^(?:[A-Za-z0-9+/]{4})*(?:[A-Za-z0-9+/]{2}==|[A-Za-z0-9+/]{3}=|[A-Za-z0-9+/]{4})$',
  );

  /// Matches the number of a Visa, MasterCard (including the 2221-2720
  /// range), American Express, Diners Club, Discover, JCB or UnionPay credit
  /// card.
  ///
  /// The number must contain digits only and the Luhn check digit is not
  /// verified.
  static final RegExp creditCard = RegExp(
    r'^(?:4[0-9]{12}(?:[0-9]{3})?|5[1-5][0-9]{14}|2(?:2(?:2[1-9]|[3-9][0-9])|[3-6][0-9]{2}|7(?:[01][0-9]|20))[0-9]{12}|6(?:011|5[0-9][0-9])[0-9]{12}|62[0-9]{14,17}|3[47][0-9]{13}|3(?:0[0-5]|[68][0-9])[0-9]{11}|(?:2131|1800|35\d{3})\d{11})$',
  );

  /// Matches a ten character ISBN-10 shape (nine digits and a digit or `X`).
  ///
  /// The check digit is not verified.
  static final RegExp isbn10Maybe = RegExp(r'^(?:[0-9]{9}X|[0-9]{10})$');

  /// Matches thirteen digits, the shape of an ISBN-13.
  ///
  /// The check digit is not verified.
  static final RegExp isbn13Maybe = RegExp(r'^[0-9]{13}$');

  /// Matches a SHA-1 hash as 40 hexadecimal digits, or as 20 pairs separated
  /// by `:`.
  ///
  /// Example: `2fd4e1c67a2d28fced849ee1bb76e7391b93eb12`.
  static final RegExp sha1 = RegExp(
    r'^(([A-Fa-f0-9]{2}\:){19}[A-Fa-f0-9]{2}|[A-Fa-f0-9]{40})$',
  );

  /// Matches a SHA-256 hash as 64 hexadecimal digits, or as 32 pairs separated
  /// by `:`.
  ///
  /// Example: `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`.
  static final RegExp sha256 = RegExp(
    r'^((?:[A-Fa-f0-9]{2}\:){31}[A-Fa-f0-9]{2}|[A-Fa-f0-9]{64})$',
  );

  /// Matches a UUID, keyed by version, ignoring case.
  ///
  /// The keys are `'3'`, `'4'`, `'5'` for the respective UUID version and
  /// `'all'` for any version. The map cannot be modified.
  static final Map<String, RegExp> uuid = Map.unmodifiable({
    '3': RegExp(
      r'^[0-9A-F]{8}-[0-9A-F]{4}-3[0-9A-F]{3}-[0-9A-F]{4}-[0-9A-F]{12}$',
      caseSensitive: false,
    ),
    '4': RegExp(
      r'^[0-9A-F]{8}-[0-9A-F]{4}-4[0-9A-F]{3}-[89AB][0-9A-F]{3}-[0-9A-F]{12}$',
      caseSensitive: false,
    ),
    '5': RegExp(
      r'^[0-9A-F]{8}-[0-9A-F]{4}-5[0-9A-F]{3}-[89AB][0-9A-F]{3}-[0-9A-F]{12}$',
      caseSensitive: false,
    ),
    'all': RegExp(
      r'^[0-9A-F]{8}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{12}$',
      caseSensitive: false,
    ),
  });

  /// Matches a GUID, optionally wrapped in curly braces.
  static final RegExp guid = RegExp(
    r'^(\{{0,1}([0-9a-fA-F]){8}-([0-9a-fA-F]){4}-([0-9a-fA-F]){4}-([0-9a-fA-F]){4}-([0-9a-fA-F]){12}\}{0,1})$',
  );

  /// Matches a single character outside the ASCII range.
  static final RegExp multibyte = RegExp(r'[^\x00-\x7F]');

  /// Matches a non-empty string made only of ASCII characters.
  static final RegExp ascii = RegExp(r'^[\x00-\x7F]+$');

  /// Matches a whole `http` or `https` URL whose path ends in an image file
  /// name, ignoring case.
  ///
  /// A query string or fragment may follow the file name, for example
  /// `https://cdn.example.com:8080/a/photo.JPG?size=large`.
  static final RegExp imageUrl = RegExp(
    r'^https?:\/\/[^\s/?#]+\/[^\s?#]*\.(?:' +
        _imageExtensions +
        r')(?:[?#]\S*)?$',
    caseSensitive: false,
  );

  /// Matches a file name with a common image extension, ignoring case.
  ///
  /// SVG is not included, see [svg].
  ///
  /// Example: `test.jpg`.
  static final RegExp image = _extension(_imageExtensions);

  /// Matches any `image/*` MIME type except `image/svg+xml`, see
  /// [mimeTypeSvg].
  static final RegExp mimeTypeImage = _mime(r'image\/(?!svg\+xml)[^;\s]+');

  /// Matches a file name ending in `.svg`, ignoring case.
  static final RegExp svg = _extension('svg');

  /// Matches the `image/svg+xml` MIME type.
  static final RegExp mimeTypeSvg = _mime(r'image\/svg\+xml');

  /// Matches a file name with a common audio extension, ignoring case.
  static final RegExp audio = _extension(
    'mp3|wav|wma|amr|ogg|oga|opus|flac|aac|m4a',
  );

  /// Matches any `audio/*` MIME type.
  static final RegExp mimeTypeAudio = _mime(r'audio\/[^;\s]+');

  /// Matches a file name with a common video extension, ignoring case.
  static final RegExp video = _extension(
    'mp4|avi|wmv|rmvb|mpg|mpeg|3gp|mkv|flv|mov|webm',
  );

  /// Matches any `video/*` MIME type.
  static final RegExp mimeTypeVideo = _mime(r'video\/[^;\s]+');

  /// Matches a file name ending in `.txt` or `.rtf`, ignoring case.
  static final RegExp txt = _extension('txt|rtf');

  /// Matches the `text/plain`, `text/rtf` and `application/rtf` MIME types.
  static final RegExp mimeTypeTxt = _mime(
    r'text\/plain|text\/rtf|application\/rtf',
  );

  /// Matches a file name ending in `.doc` or `.docx`, ignoring case.
  static final RegExp doc = _extension('docx?');

  /// Matches the MIME types of Word documents.
  static final RegExp mimeTypeDoc = _mime(
    r'application\/(?:msword|vnd\.openxmlformats-officedocument\.wordprocessingml\.document)',
  );

  /// Matches a file name ending in `.csv`, ignoring case.
  static final RegExp csv = _extension('csv');

  /// Matches the `text/csv` and `text/comma-separated-values` MIME types.
  static final RegExp mimeTypeCsv = _mime(
    r'text\/(?:csv|comma-separated-values)',
  );

  /// Matches a file name ending in `.xls` or `.xlsx`, ignoring case.
  static final RegExp excel = _extension('xlsx?');

  /// Matches the MIME types of Excel spreadsheets.
  static final RegExp mimeTypeExcel = _mime(
    r'application\/(?:vnd\.ms-excel|vnd\.openxmlformats-officedocument\.spreadsheetml\.sheet)',
  );

  /// Matches a file name ending in `.ppt` or `.pptx`, ignoring case.
  static final RegExp ppt = _extension('pptx?');

  /// Matches the MIME types of PowerPoint presentations.
  static final RegExp mimeTypePpt = _mime(
    r'application\/(?:vnd\.ms-powerpoint|vnd\.openxmlformats-officedocument\.presentationml\.presentation)',
  );

  /// Matches a file name ending in `.pdf`, ignoring case.
  static final RegExp pdf = _extension('pdf');

  /// Matches the `application/pdf` MIME type.
  static final RegExp mimeTypePdf = _mime(r'application\/pdf');

  /// Matches a file name ending in `.json`, ignoring case.
  static final RegExp json = _extension('json');

  /// Matches the `application/json` MIME type.
  static final RegExp mimeTypeJson = _mime(r'application\/json');

  /// Matches a file name ending in `.zip`, `.rar`, `.7z`, `.tar`, `.gz`,
  /// `.tgz` or `.bz2`, ignoring case.
  static final RegExp archive = _extension('zip|rar|7z|tar|gz|tgz|bz2');

  /// Matches the MIME types of zip, rar, 7z, tar, gzip and bzip2 archives.
  static final RegExp mimeTypeArchive = _mime(
    r'application\/(?:zip|x-zip-compressed|vnd\.rar|x-rar-compressed|x-7z-compressed|x-tar|gzip|x-gzip|x-bzip2)',
  );

  /// Matches a file name ending in `.xml`, ignoring case.
  static final RegExp xml = _extension('xml');

  /// Matches the `application/xml` and `text/xml` MIME types.
  static final RegExp mimeTypeXml = _mime(r'application\/xml|text\/xml');

  /// Matches a day-first date such as `31/12/2024`, using `/`, `-` or `.` as
  /// separator.
  ///
  /// Month lengths and leap years are validated.
  static final RegExp date = RegExp(
    r'^(?:(?:31(\/|-|\.)(?:0?[13578]|1[02]))\1|(?:(?:29|30)(\/|-|\.)(?:0?[13-9]|1[0-2])\2))(?:(?:1[6-9]|[2-9]\d)?\d{2})$|^(?:29(\/|-|\.)0?2\3(?:(?:(?:1[6-9]|[2-9]\d)?(?:0[48]|[2468][048]|[13579][26])|(?:(?:16|[2468][048]|[3579][26])00))))$|^(?:0?[1-9]|1\d|2[0-8])(\/|-|\.)(?:(?:0?[1-9])|(?:1[0-2]))\4(?:(?:1[6-9]|[2-9]\d)?\d{2})$',
  );
}

/// Helpers that test strings against [RegExp]s or patterns without throwing on
/// null or blank input.
abstract final class MyRegexMatcher {
  /// Returns `true` when [input] matches [regex], or [pattern] when no [regex]
  /// is given.
  ///
  /// [multiLine], [caseSensitive], [unicode] and [dotAll] only apply to
  /// [pattern]; a [regex] keeps its own flags. Returns `false` when [input] is
  /// blank, or when neither a [regex] nor a non-empty [pattern] is given.
  static bool match(
    String? input, {
    RegExp? regex,
    String? pattern,
    bool multiLine = false,
    bool caseSensitive = true,
    bool unicode = false,
    bool dotAll = false,
  }) {
    if (input.isBlank) return false;

    final RegExp? matcher =
        regex ??
        (pattern == null || pattern.isEmpty
            ? null
            : RegExp(
                pattern,
                multiLine: multiLine,
                caseSensitive: caseSensitive,
                unicode: unicode,
                dotAll: dotAll,
              ));

    return matcher?.hasMatch(input!) ?? false;
  }

  /// Returns `true` when [input] matches at least one of [patterns].
  ///
  /// Returns `false` when [input] is blank.
  static bool matchMultiple(String? input, Iterable<RegExp> patterns) {
    if (input.isBlank) return false;

    return patterns.any((pattern) => pattern.hasMatch(input!));
  }

  /// Returns `true` when [input], a file name or MIME type, is of the given
  /// [type].
  ///
  /// Returns `false` when [input] is blank.
  static bool matchFile(String? input, MyFileType type) {
    return switch (type) {
      MyFileType.image => matchMultiple(input, [
        MyRegex.image,
        MyRegex.mimeTypeImage,
      ]),
      MyFileType.svg => matchMultiple(input, [
        MyRegex.svg,
        MyRegex.mimeTypeSvg,
      ]),
      MyFileType.audio => matchMultiple(input, [
        MyRegex.audio,
        MyRegex.mimeTypeAudio,
      ]),
      MyFileType.video => matchMultiple(input, [
        MyRegex.video,
        MyRegex.mimeTypeVideo,
      ]),
      MyFileType.txt => matchMultiple(input, [
        MyRegex.txt,
        MyRegex.mimeTypeTxt,
      ]),
      MyFileType.doc => matchMultiple(input, [
        MyRegex.doc,
        MyRegex.mimeTypeDoc,
      ]),
      MyFileType.csv => matchMultiple(input, [
        MyRegex.csv,
        MyRegex.mimeTypeCsv,
      ]),
      MyFileType.excel => matchMultiple(input, [
        MyRegex.excel,
        MyRegex.mimeTypeExcel,
      ]),
      MyFileType.ppt => matchMultiple(input, [
        MyRegex.ppt,
        MyRegex.mimeTypePpt,
      ]),
      MyFileType.pdf => matchMultiple(input, [
        MyRegex.pdf,
        MyRegex.mimeTypePdf,
      ]),
      MyFileType.json => matchMultiple(input, [
        MyRegex.json,
        MyRegex.mimeTypeJson,
      ]),
      MyFileType.archive => matchMultiple(input, [
        MyRegex.archive,
        MyRegex.mimeTypeArchive,
      ]),
      MyFileType.xml => matchMultiple(input, [
        MyRegex.xml,
        MyRegex.mimeTypeXml,
      ]),
    };
  }
}

/// The kinds of files [MyRegexMatcher.matchFile] can recognise.
enum MyFileType {
  /// A raster image such as PNG, JPEG or WebP. SVG is matched by [svg].
  image,

  /// An SVG image.
  svg,

  /// An audio file.
  audio,

  /// A video file.
  video,

  /// A plain text or rich text file.
  txt,

  /// A Word document.
  doc,

  /// A CSV file.
  csv,

  /// An Excel spreadsheet.
  excel,

  /// A PowerPoint presentation.
  ppt,

  /// A PDF document.
  pdf,

  /// A JSON file.
  json,

  /// A zip, rar, 7z, tar, gzip or bzip2 archive.
  archive,

  /// An XML file.
  xml,
}
