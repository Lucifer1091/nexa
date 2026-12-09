import '../extensions/string/validators.dart';

/// Collection of commonly used regular expressions.
///
/// The patterns are static fields and cannot be instantiated. Use them directly
/// with [RegExp.hasMatch], or through [MyRegexMatcher] for null-safe matching.
class MyRegex {
  MyRegex._();

  /// Matches an email address.
  static RegExp email = RegExp(
    r"^((([a-z]|\d|[!#$%&'*+\-/=?^_`{|}~]|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF])+(\.([a-z]|\d|[!#$%&'*+\-/=?^_`{|}~]|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF])+)*)|((\x22)(((([\x20\x09])*(\x0d\x0a))?([\x20\x09])+)?(([\x01-\x08\x0b\x0c\x0e-\x1f\x7f]|\x21|[\x23-\x5b]|[\x5d-\x7e]|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF])|(\\([\x01-\x09\x0b\x0c\x0d-\x7f]|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF]))))*((([\x20\x09])*(\x0d\x0a))?([\x20\x09])+)?(\x22)))@((([a-z]|\d|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF])|(([a-z]|\d|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF])([a-z]|\d|-|\.|_|~|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF])*([a-z]|\d|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF])))\.)+(([a-z]|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF])|(([a-z]|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF])([a-z]|\d|-|\.|_|~|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF])*([a-z]|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF])))$",
  );

  /// Matches a phone number, with an optional leading `+` and optional
  /// parentheses around the area code.
  static RegExp phone = RegExp(r'^[+]*[(]{0,1}[0-9]{1,4}[)]{0,1}[-\s\./0-9]*$');

  /// Matches a password of 8 to 100 characters with at least one uppercase
  /// letter, one lowercase letter, one digit and one of `!@#$&*`.
  static RegExp password = RegExp(
    r'^(?=.*([A-Z]){1,})(?=.*[!@#$&*]{1,})(?=.*[0-9]{1,})(?=.*[a-z]{1,}).{8,100}$',
  );

  /// Matches four dot-separated groups of one to three digits.
  ///
  /// Only the shape is checked, the groups are not limited to 0-255.
  static RegExp ipv4Maybe = RegExp(
    r'^(\d?\d?\d)\.(\d?\d?\d)\.(\d?\d?\d)\.(\d?\d?\d)$',
  );

  /// Matches an IPv6 address in its full or compressed form.
  static RegExp ipv6 = RegExp(
    r'^((?:[A-Fa-f0-9]{1,4}:){7}[A-Fa-f0-9]{1,4}|(?:[A-Fa-f0-9]{1,4}:){1,7}:|(?:[A-Fa-f0-9]{1,4}:){1,6}:[A-Fa-f0-9]{1,4}|(?:[A-Fa-f0-9]{1,4}:){1,5}(?::[A-Fa-f0-9]{1,4}){1,2}|(?:[A-Fa-f0-9]{1,4}:){1,4}(?::[A-Fa-f0-9]{1,4}){1,3}|(?:[A-Fa-f0-9]{1,4}:){1,3}(?::[A-Fa-f0-9]{1,4}){1,4}|(?:[A-Fa-f0-9]{1,4}:){1,2}(?::[A-Fa-f0-9]{1,4}){1,5}|[A-Fa-f0-9]{1,4}:(?:(?::[A-Fa-f0-9]{1,4}){1,6})|:(?:(?::[A-Fa-f0-9]{1,4}){1,7}|:))$',
  );

  /// MAC Address RegExp
  ///
  /// Example: 00:0a:95:9d:68:16
  static RegExp macAddress = RegExp(
    r'^([0-9A-Fa-f]{2}[:-]){5}([0-9A-Fa-f]{2})$',
  );

  /// Escaped character RegExp
  ///
  /// Example: \t, \n, \r, \v, \f
  static RegExp escapedChar = RegExp(r'[\t\n\r\v\f]');

  /// Matches one or more consecutive whitespace characters.
  static RegExp whiteSpaces = RegExp(r'\s+');

  /// Matches a non-empty string of ASCII letters only.
  static RegExp alpha = RegExp(r'^[a-zA-Z]+$');

  /// Matches a non-empty string of ASCII letters and digits only.
  static RegExp alphanumeric = RegExp(r'^[a-zA-Z0-9]+$');

  /// Matches a non-empty string of hexadecimal digits.
  static RegExp hexadecimal = RegExp(r'^[0-9a-fA-F]+$');

  /// Matches a 3 or 6 digit hexadecimal color with an optional leading `#`.
  static RegExp hexColor = RegExp(r'^#?([0-9a-fA-F]{3}|[0-9a-fA-F]{6})$');

  /// Matches a Base64 encoded string, including its `=` padding.
  static RegExp base64 = RegExp(
    r'^(?:[A-Za-z0-9+/]{4})*(?:[A-Za-z0-9+/]{2}==|[A-Za-z0-9+/]{3}=|[A-Za-z0-9+/]{4})$',
  );

  /// Matches the number of a Visa, MasterCard, American Express, Diners Club,
  /// Discover or JCB credit card.
  static RegExp creditCard = RegExp(
    r'^(?:4[0-9]{12}(?:[0-9]{3})?|5[1-5][0-9]{14}|6(?:011|5[0-9][0-9])[0-9]{12}|3[47][0-9]{13}|3(?:0[0-5]|[68][0-9])[0-9]{11}|(?:2131|1800|35\d{3})\d{11})$',
  );

  /// Matches a ten character ISBN-10 shape (nine digits and a digit or `X`).
  ///
  /// The check digit is not verified.
  static RegExp isbn10Maybe = RegExp(r'^(?:[0-9]{9}X|[0-9]{10})$');

  /// Matches thirteen digits, the shape of an ISBN-13.
  ///
  /// The check digit is not verified.
  static RegExp isbn13Maybe = RegExp(r'^[0-9]{13}$');

  /// SHA1 regex
  ///
  /// Example: 2fd4e1c67a2d28fced849ee1bb76e7391b93eb12
  static RegExp sha1 = RegExp(
    r'^(([A-Fa-f0-9]{2}\:){19}[A-Fa-f0-9]{2}|[A-Fa-f0-9]{40})$',
  );

  /// SHA256 regex
  ///
  /// Example: 2fd4e1c67a2d28fced849ee1bb76e7391b93eb12
  static RegExp sha256 = RegExp(
    r'^((?:[A-Fa-f0-9]{2}\:){31}[A-Fa-f0-9]{2}|[A-Fa-f0-9]{64})$',
  );

  /// Matches a UUID, keyed by version.
  ///
  /// The keys are `'3'`, `'4'`, `'5'` for the respective UUID version and
  /// `'all'` for any version. Letters must be uppercase.
  static Map<String, RegExp> uuid = {
    '3': RegExp(
      r'^[0-9A-F]{8}-[0-9A-F]{4}-3[0-9A-F]{3}-[0-9A-F]{4}-[0-9A-F]{12}$',
    ),
    '4': RegExp(
      r'^[0-9A-F]{8}-[0-9A-F]{4}-4[0-9A-F]{3}-[89AB][0-9A-F]{3}-[0-9A-F]{12}$',
    ),
    '5': RegExp(
      r'^[0-9A-F]{8}-[0-9A-F]{4}-5[0-9A-F]{3}-[89AB][0-9A-F]{3}-[0-9A-F]{12}$',
    ),
    'all': RegExp(
      r'^[0-9A-F]{8}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{12}$',
    ),
  };

  /// Matches a GUID, optionally wrapped in curly braces.
  static RegExp guid = RegExp(
    r'^(\{{0,1}([0-9a-fA-F]){8}-([0-9a-fA-F]){4}-([0-9a-fA-F]){4}-([0-9a-fA-F]){4}-([0-9a-fA-F]){12}\}{0,1})$',
  );

  /// Matches a single character outside the ASCII range.
  static RegExp multibyte = RegExp(r'[^\x00-\x7F]');

  /// Matches a non-empty string made only of ASCII characters.
  static RegExp ascii = RegExp(r'^[\x00-\x7F]+$');

  /// Matches an `http` or `https` URL that contains an image file name.
  static RegExp imageUrl = RegExp(
    r'(http(s?):)([/|.\w\s-])*\.(?:jpg|gif|png|jpeg|bmp|webp)',
  );

  /// Image RegExp
  ///
  /// Example: test.jpg
  static RegExp image = RegExp(
    r'\.(jpg|gif|png|jpeg|bmp|webp)$',
    caseSensitive: false,
  );

  /// Matches any `image/*` MIME type.
  static RegExp mimeTypeImage = RegExp(r'^image\/.*$');

  /// Matches a file name ending in `.svg`, ignoring case.
  static RegExp svg = RegExp(r'\.svg$', caseSensitive: false);

  /// Matches the `image/svg+xml` MIME type.
  static RegExp mimeTypeSvg = RegExp(r'^image\/svg\+xml$');

  /// Matches a file name with a common audio extension, ignoring case.
  static RegExp audio = RegExp(
    r'\.(mp3|wav|wma|amr|ogg|wav|flac|aac)$',
    caseSensitive: false,
  );

  /// Matches any `audio/*` MIME type.
  static RegExp mimeTypeAudio = RegExp(r'^audio\/.*$');

  /// Matches a file name with a common video extension, ignoring case.
  static RegExp video = RegExp(
    r'\.(mp4|avi|wmv|rmvb|mpg|mpeg|3gp|mkv|flv|mov|webm)$',
    caseSensitive: false,
  );

  /// Matches any `video/*` MIME type.
  static RegExp mimeTypeVideo = RegExp(r'^video\/.*$');

  /// Matches a file name ending in `.txt` or `.rtf`, ignoring case.
  static RegExp txt = RegExp(r'\.(txt|rtf)$', caseSensitive: false);

  /// Matches the `text/plain` and `application/rtf` MIME types.
  static RegExp mimeTypeTxt = RegExp(r'^(application\/rtf|text\/plain)$');

  /// Matches a file name ending in `.doc` or `.docx`, ignoring case.
  static RegExp doc = RegExp(r'\.(doc|docx)$', caseSensitive: false);

  /// Matches the MIME types of Word documents.
  static RegExp mimeTypeDoc = RegExp(
    r'^application\/(msword|vnd\.openxmlformats-officedocument\.wordprocessingml\.document)$',
  );

  /// Matches a file name ending in `.csv`, ignoring case.
  static RegExp csv = RegExp(r'\.csv$', caseSensitive: false);

  /// Matches the `text/csv` and `text/comma-separated-values` MIME types.
  static RegExp mimeTypeCsv = RegExp(r'^text\/(csv|comma-separated-values)$');

  /// Matches a file name ending in `.xls` or `.xlsx`, ignoring case.
  static RegExp excel = RegExp(r'\.(xls|xlsx)$', caseSensitive: false);

  /// Matches the MIME types of Excel spreadsheets.
  static RegExp mimeTypeExcel = RegExp(
    r'^application\/(vnd.ms-excel|vnd.openxmlformats-officedocument.spreadsheetml.sheet)$',
  );

  /// Matches a file name ending in `.ppt` or `.pptx`, ignoring case.
  static RegExp ppt = RegExp(r'\.(ppt|pptx)$', caseSensitive: false);

  /// Matches the MIME types of PowerPoint presentations.
  static RegExp mimeTypePpt = RegExp(
    r'^application\/(vnd.ms-powerpoint|vnd.openxmlformats-officedocument.presentationml.presentation)$',
  );

  /// Matches a file name ending in `.pdf`, ignoring case.
  static RegExp pdf = RegExp(r'\.pdf$', caseSensitive: false);

  /// Matches the `application/pdf` MIME type.
  static RegExp mimeTypePdf = RegExp(r'^application\/pdf$');

  /// Matches a file name ending in `.json`, ignoring case.
  static RegExp json = RegExp(r'\.json$', caseSensitive: false);

  /// Matches the `application/json` MIME type.
  static RegExp mimeTypeJson = RegExp(r'^application\/json$');

  /// Matches a file name ending in `.zip`, `.rar`, `.7z`, `.tar` or `.gz`,
  /// ignoring case.
  static RegExp archive = RegExp(
    r'\.(zip|rar|7z|tar|gz)$',
    caseSensitive: false,
  );

  /// Matches the MIME types of zip, tar, gzip and bzip2 archives.
  static RegExp mimeTypeArchive = RegExp(
    r'^application\/(zip|x-tar|x-gzip|x-bzip2)$',
  );

  /// Matches a file name ending in `.xml`, ignoring case.
  static RegExp xml = RegExp(r'\.xml$', caseSensitive: false);

  /// Matches the `application/xml` and `text/xml` MIME types.
  static RegExp mimeTypeXml = RegExp(r'^(application\/xml|text\/xml)$');

  /// Matches a day-first date such as `31/12/2024`, using `/`, `-` or `.` as
  /// separator.
  ///
  /// Month lengths and leap years are validated.
  static RegExp date = RegExp(
    r'^(?:(?:31(\/|-|\.)(?:0?[13578]|1[02]))\1|(?:(?:29|30)(\/|-|\.)(?:0?[13-9]|1[0-2])\2))(?:(?:1[6-9]|[2-9]\d)?\d{2})$|^(?:29(\/|-|\.)0?2\3(?:(?:(?:1[6-9]|[2-9]\d)?(?:0[48]|[2468][048]|[13579][26])|(?:(?:16|[2468][048]|[3579][26])00))))$|^(?:0?[1-9]|1\d|2[0-8])(\/|-|\.)(?:(?:0?[1-9])|(?:1[0-2]))\4(?:(?:1[6-9]|[2-9]\d)?\d{2})$',
  );
}

/// Helpers that test strings against [RegExp]s or patterns without throwing on
/// null or blank input.
abstract class MyRegexMatcher {
  const MyRegexMatcher._();

  /// Matches the input with the given pattern
  static bool match(
    String? input, {
    RegExp? regex,
    String? pattern,
    bool multiLine = false,
    bool caseSensitive = true,
    bool unicode = false,
    bool dotAll = false,
  }) {
    if (input.isBlank || (regex == null && pattern == null)) return false;

    return (regex ??
            RegExp(
              pattern ?? '',
              multiLine: multiLine,
              caseSensitive: caseSensitive,
              unicode: unicode,
              dotAll: dotAll,
            ))
        .hasMatch(input!);
  }

  /// matches the input with the given patterns
  static bool matchMultiple(String? input, List<RegExp> patterns) {
    if (input.isBlank) return false;

    for (final pattern in patterns) {
      if (pattern.hasMatch(input!)) return true;
    }
    return false;
  }

  /// Matches the input with the given pattern for the given file type
  static bool matchFile(String input, MyFileType type) {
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
  /// A file name or MIME type of an image.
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

  /// A zip, rar, 7z, tar or gz archive.
  archive,

  /// An XML file.
  xml,
}
