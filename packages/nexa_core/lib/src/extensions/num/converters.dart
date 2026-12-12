import 'dart:math';

import 'package:intl/intl.dart';

import '../date/converters.dart';
import './operators.dart';
import './validators.dart';

/// Conversion and formatting helpers for nullable numbers.
extension MyNumConverters on num? {
  /// Returns this value, or [value] when `null`.
  ///
  /// Example:
  /// ```dart
  /// final num? input = null;
  /// final resolved = input.getOr(10); // 10
  /// ```
  num getOr([num value = 0]) => this ?? value;

  /// Returns this value as [double], or `0` when `null`.
  double toDouble() => toDoubleOr(0);

  /// Returns this value as [double], or `null` when `null`.
  double? toDoubleOrNull() => this?.toDouble();

  /// Returns this value as [double], or [value] when `null`.
  double toDoubleOr(double value) => toDoubleOrNull() ?? value;

  /// Returns this value as [int], or `0` when it is `null`, `NaN` or
  /// infinite.
  int toInt() => toIntOr(0);

  /// Returns this value as [int], or `null` when it is `null`, `NaN` or
  /// infinite.
  int? toIntOrNull() => this != null && this!.isFinite ? this!.toInt() : null;

  /// Returns this value as [int], or [value] when it is `null`, `NaN` or
  /// infinite.
  int toIntOr(int value) => toIntOrNull() ?? value;

  /// Converts this number to [bool], or `false` when `null`.
  ///
  /// Uses [toBoolOrNull] semantics: only numeric value `1` maps to `true`.
  bool toBool() => toBoolOr(false);

  /// Converts this number to [bool] using `1 => true`, all other non-null values => `false`.
  ///
  /// Returns `null` when this value is `null`.
  bool? toBoolOrNull() => isNotNull ? this == 1 : null;

  /// Converts this number to [bool], or [value] when `null`.
  ///
  /// Uses [toBoolOrNull] semantics: only numeric value `1` maps to `true`.
  bool toBoolOr(bool value) => toBoolOrNull() ?? value;

  /// Converts degrees to radians.
  double? degreesToRadians() => isNotNull ? this! * (pi / 180.0) : null;

  /// Converts radians to degrees.
  double? radiansToDegrees() => isNotNull ? this! * (180.0 / pi) : null;

  /// Converts this number to a simplified mixed-fraction string.
  ///
  /// Fraction precision is based on a fixed denominator of `1,000,000`.
  ///
  /// Example:
  /// ```dart
  /// print(2.5.asFraction()); // 2 1/2
  /// print(0.75.asFraction()); // 3/4
  /// ```
  String asFraction() {
    final value = getOr();
    final intPart = value.truncate();
    final fraction = (value - intPart).abs();
    if (fraction == 0) return intPart.toString();
    final sign = value < 0 && intPart == 0 ? '-' : '';
    final gcd = MyNumbers.gcd((fraction * 1000000).round(), 1000000);
    return '$sign${intPart != 0 ? '$intPart ' : ''}${(fraction * 1000000 / gcd).round()}/${1000000 ~/ gcd}';
  }

  /// Converts this integer to a binary string.
  String toBinaryString() => toInt().toRadixString(2);

  /// Converts this integer to a hexadecimal string.
  String toHexString() => toInt().toRadixString(16).toUpperCase();

  /// The number of `1` bits in the binary form of this value's whole part,
  /// ignoring the sign.
  ///
  /// ```dart
  /// 15.bitCount(); // 4
  /// (-15).bitCount(); // 4
  /// ```
  int bitCount() => toInt().abs().toRadixString(2).replaceAll('0', '').length;

  /// Returns this value as a percentage of [total].
  ///
  /// Example:
  /// ```dart
  /// final a = 25.percentage(200); // 12.5
  /// final b = 25.percentage(200, allowDecimals: false); // 12
  /// ```
  num percentage(num total, {bool allowDecimals = true, int dp = 2}) {
    if (isNull) return 0;
    if (total == 0) {
      throw ArgumentError.value(total, 'total', 'cannot be zero');
    }

    final result = (this! / total) * 100;
    if (allowDecimals) {
      return double.parse(result.toStringAsFixed(dp));
    }

    return result.toInt();
  }

  /// Converts a byte count to [unit], using powers of 1024.
  ///
  /// Returns `0` for `null` or non-positive values.
  ///
  /// ```dart
  /// 1048576.fileSize(); // 1.0 (MB)
  /// 2048.fileSize(unit: SizeUnit.kb); // 2.0
  /// ```
  double fileSize({SizeUnit unit = SizeUnit.mb}) {
    if (isNull || getOr() <= 0) return 0;
    return this! / pow(1024, unit.exponent);
  }

  /// Converts a byte value to a human-readable size string.
  ///
  /// Uses powers of 1024. [dp] sets the digits after the point; byte counts
  /// never have any. Returns `'0 bytes'` for `null` or non-positive values.
  ///
  /// Example:
  /// ```dart
  /// final label = 1048576.fileSizeWithSuffix(dp: 2); // 1.00 MB
  /// ```
  String fileSizeWithSuffix({int dp = 0}) {
    if (isNull || getOr() <= 0) return '0 bytes';

    const suffixes = ['bytes', 'KB', 'MB', 'GB', 'TB'];
    final i = min((log(this!) / log(1024)).floor(), suffixes.length - 1);
    if (i == 0) return '${this!.round()} bytes';
    return '${(this! / pow(1024, i)).toStringAsFixed(dp)} ${suffixes[i]}';
  }

  /// Formats this value in compact form, such as `1.2M`. `null` gives `0`.
  String get compact => NumberFormat.compact().format(getOr());

  /// Formats this value with the locale's grouping separators, such as
  /// `1,234,567`. `null` gives `0`.
  String get formatComma => NumberFormat().format(getOr());

  /// Formats this value with [digit] significant digits, dropping zeros after
  /// the decimal point.
  ///
  /// Throws an [ArgumentError] when [digit] is less than 1. `null` and `0`
  /// give `'0'`; very large or small values use exponent notation.
  ///
  /// ```dart
  /// 3.14159.toSignificantDigits(digit: 3); // 3.14
  /// 100.toSignificantDigits(digit: 3); // 100
  /// 0.5.toSignificantDigits(digit: 3); // 0.5
  /// ```
  String toSignificantDigits({int digit = 2}) {
    if (digit < 1) {
      throw ArgumentError.value(digit, 'digit', 'must be greater than zero');
    }
    if (isNull || this == 0) return '0';
    final result = this!.toDouble().toStringAsPrecision(digit);
    if (result.contains('e')) return result;
    return _trimFractionZeros(result);
  }

  /// Removes trailing zeros after a decimal point, and the point itself when
  /// nothing is left after it.
  static String _trimFractionZeros(String text) {
    if (!text.contains('.')) return text;
    return text
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  /// This value's whole part with its English ordinal suffix, or `''` for
  /// `null`.
  ///
  /// ```dart
  /// 1.ordinal; // 1st
  /// 22.ordinal; // 22nd
  /// 113.ordinal; // 113th
  /// ```
  String get ordinal {
    if (isNull) return '';
    final value = toInt();
    final magnitude = value.abs();
    final suffix = magnitude % 100 >= 11 && magnitude % 100 <= 13
        ? 'th'
        : switch (magnitude % 10) {
            1 => 'st',
            2 => 'nd',
            3 => 'rd',
            _ => 'th',
          };
    return '$value$suffix';
  }

  /// Returns the Roman numeral representation for integers in `1..3999`.
  ///
  /// ```dart
  /// print(12.roman);   // XII
  /// print(455.roman);  // CDLV
  /// print(1.roman);    // I
  /// print(3999.roman); // MMMCMXCIX
  /// ```
  String get roman {
    if (isNull) return '';

    final int value = toIntOr(0);

    if (value < 1 || value > 3999) {
      throw ArgumentError('Number out of range (1 to 3999)');
    }

    final romanMap = {
      1000: 'M',
      900: 'CM',
      500: 'D',
      400: 'CD',
      100: 'C',
      90: 'XC',
      50: 'L',
      40: 'XL',
      10: 'X',
      9: 'IX',
      5: 'V',
      4: 'IV',
      1: 'I',
    };

    var num = value;
    final buffer = StringBuffer();

    for (final entry in romanMap.entries) {
      while (num >= entry.key) {
        buffer.write(entry.value);
        num -= entry.key;
      }
    }

    return buffer.toString();
  }

  /// Rounds this number to [nthPosition] fractional digits.
  ///
  /// Example:
  /// ```dart
  /// 2.123456789.roundToPrecision(0); // 2.0
  /// 2.123456789.roundToPrecision(1); // 2.1
  /// 2.123456789.roundToPrecision(2); // 2.12
  /// 2.123456789.roundToPrecision(3); // 2.123
  /// ```
  double roundToPrecision(int nthPosition) {
    if (nthPosition < 0) {
      throw ArgumentError.value(
        nthPosition,
        'nthPosition',
        'cannot be negative',
      );
    }

    if (isNull) return 0;

    if (this!.isNaN || this!.isInfinite || this == double.negativeInfinity) {
      return toDouble();
    }

    final factor = pow(10, nthPosition).toDouble();
    return (this! * factor).roundToDouble() / factor;
  }

  /// Floors this number to [digit] decimal places.
  double floorWithDigit(int digit) {
    final digitValue = pow(10, digit);
    return (getOr() * digitValue).floorToDouble() / digitValue;
  }

  /// Returns this integer as a 2-character string with leading zero if needed.
  String twoDigits() {
    final value = toInt();
    if (value < 0) return '-${(-value).twoDigits()}';
    return value < 10 ? '0$value' : value.toString();
  }

  /// Returns the last [n] digits from this integer value.
  ///
  /// Example:
  /// ```dart
  /// 123456.lastDigits(3); // 456
  /// ```
  int lastDigits(int n) {
    if (n <= 0) {
      throw ArgumentError.value(n, 'n', 'must be greater than zero');
    }
    if (isNull) return 0;

    final value = toInt().abs();
    return value % pow(10, n).toInt();
  }

  /// Formats this value with at most [precision] decimals, dropping trailing
  /// zeros. `null` counts as `0`.
  ///
  /// ```dart
  /// 1.005.toPrecision(); // 1
  /// 1.5.toPrecision(); // 1.5
  /// 3.14159.toPrecision(3); // 3.142
  /// ```
  String toPrecision([int precision = 2]) =>
      _trimFractionZeros(getOr().toStringAsFixed(precision));

  /// Returns all numeric digits from this number as a list.
  ///
  /// Non-digit characters (including sign and decimal separator) are ignored.
  List<int> get digits {
    if (isNull) return const <int>[];

    final raw = toString().replaceAll(RegExp('[^0-9]'), '');
    if (raw.isEmpty) return const <int>[];
    return raw.split('').map(int.parse).toList();
  }

  /// Returns [digits].length.
  int get numberOfDigits => digits.length;
}

/// Time and duration helpers for nullable numeric values.
///
/// Values are interpreted in seconds for [toClockFormat].
extension MyNumDurations on num? {
  /// Returns the name of month number `1..12` in [locale], such as
  /// `January`, or `''` when this is `null`.
  ///
  /// [style] picks the full, short (`Jan`) or narrow (`J`) name. The names
  /// come from intl's `DateFormat` in their standalone form, which is the
  /// right one for a label on its own. Without a [locale],
  /// `Intl.defaultLocale` is used. Locales other than `en_US` need their
  /// data loaded first, with `initializeDateFormatting` or Flutter's
  /// `flutter_localizations`.
  ///
  /// Throws [ArgumentError] when this is outside `1..12`.
  ///
  /// Example:
  /// ```dart
  /// print(1.toMonth()); // January
  /// print(1.toMonth(style: MyDateNameStyle.short)); // Jan
  /// print(3.toMonth(locale: 'de')); // März
  /// ```
  String toMonth({
    MyDateNameStyle style = MyDateNameStyle.full,
    String? locale,
  }) {
    if (isNull) return '';
    final month = toInt();
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'must be between 1 and 12');
    }

    final String pattern = switch (style) {
      MyDateNameStyle.full => 'LLLL',
      MyDateNameStyle.short => 'LLL',
      MyDateNameStyle.narrow => 'LLLLL',
    };
    return DateFormat(pattern, locale).format(DateTime.utc(2000, month));
  }

  /// Returns the name of weekday number `1..7` (Monday to Sunday) in
  /// [locale], such as `Monday`, or `''` when this is `null`.
  ///
  /// The numbers match [DateTime.monday] … [DateTime.sunday]. [style] picks
  /// the full, short (`Mon`) or narrow (`M`) name. Locales work as in
  /// [toMonth].
  ///
  /// Throws [ArgumentError] when this is outside `1..7`.
  ///
  /// Example:
  /// ```dart
  /// print(1.toWeekday()); // Monday
  /// print(1.toWeekday(style: MyDateNameStyle.short)); // Mon
  /// print(1.toWeekday(style: MyDateNameStyle.narrow)); // M
  /// print(1.toWeekday(locale: 'de')); // Montag
  /// ```
  String toWeekday({
    MyDateNameStyle style = MyDateNameStyle.full,
    String? locale,
  }) {
    if (isNull) return '';
    final day = toInt();
    if (day < 1 || day > 7) {
      throw ArgumentError.value(day, 'day', 'must be between 1 and 7');
    }

    final String pattern = switch (style) {
      MyDateNameStyle.full => 'cccc',
      MyDateNameStyle.short => 'ccc',
      MyDateNameStyle.narrow => 'ccccc',
    };
    // 1 January 2024 was a Monday, so day N of that month is weekday N.
    return DateFormat(pattern, locale).format(DateTime.utc(2024, 1, day));
  }

  /// Formats this number of seconds as `HH:mm`, or `HH:mm:ss` when
  /// [showSeconds] is `true`. Fractions of a second are dropped.
  ///
  /// `null` gives `00:00`. Throws an [ArgumentError] for negative values.
  ///
  /// ```dart
  /// 3661.toClockFormat(); // 01:01
  /// 3661.toClockFormat(showSeconds: true); // 01:01:01
  /// ```
  String toClockFormat({bool showSeconds = false}) {
    if (isNull) return showSeconds ? '00:00:00' : '00:00';
    if (this! < 0) {
      throw ArgumentError.value(this, 'seconds', 'cannot be negative');
    }
    final total = toInt();
    String two(int n) => n.toString().padLeft(2, '0');
    final clock = '${two(total ~/ 3600)}:${two(total % 3600 ~/ 60)}';
    return showSeconds ? '$clock:${two(total % 60)}' : clock;
  }

  /// This many microseconds as a [Duration]; fractions are kept to the
  /// microsecond, and `null` gives [Duration.zero].
  ///
  /// ```dart
  /// 1500.microseconds; // 1.5 ms
  /// ```
  Duration get microseconds => _duration(1);

  /// This many milliseconds as a [Duration]; fractions are kept to the
  /// microsecond, and `null` gives [Duration.zero].
  ///
  /// ```dart
  /// 1.5.milliseconds; // 1500 µs
  /// ```
  Duration get milliseconds => _duration(Duration.microsecondsPerMillisecond);

  /// This many seconds as a [Duration]; fractions are kept to the
  /// microsecond, and `null` gives [Duration.zero].
  ///
  /// ```dart
  /// 1.5.seconds; // 1500 ms
  /// ```
  Duration get seconds => _duration(Duration.microsecondsPerSecond);

  /// This many minutes as a [Duration]; fractions are kept to the
  /// microsecond, and `null` gives [Duration.zero].
  ///
  /// ```dart
  /// 1.5.minutes; // 90 s
  /// ```
  Duration get minutes => _duration(Duration.microsecondsPerMinute);

  /// This many hours as a [Duration]; fractions are kept to the
  /// microsecond, and `null` gives [Duration.zero].
  ///
  /// ```dart
  /// 1.5.hours; // 90 min
  /// ```
  Duration get hours => _duration(Duration.microsecondsPerHour);

  /// This many days as a [Duration]; fractions are kept to the
  /// microsecond, and `null` gives [Duration.zero].
  ///
  /// ```dart
  /// 0.5.days; // 12 h
  /// ```
  Duration get days => _duration(Duration.microsecondsPerDay);

  /// This many weeks as a [Duration]; fractions are kept to the
  /// microsecond, and `null` gives [Duration.zero].
  ///
  /// ```dart
  /// 2.weeks; // 14 days
  /// ```
  Duration get weeks => _duration(Duration.microsecondsPerDay * 7);

  /// This many 30-day months as a [Duration].
  ///
  /// ```dart
  /// 2.months; // 60 days
  /// ```
  Duration get months => _duration(Duration.microsecondsPerDay * 30);

  /// This many 365-day years as a [Duration].
  ///
  /// ```dart
  /// 1.years; // 365 days
  /// ```
  Duration get years => _duration(Duration.microsecondsPerDay * 365);

  Duration _duration(int microsecondsPerUnit) =>
      Duration(microseconds: (getOr() * microsecondsPerUnit).round());
}

/// Converts numeric values to English words.
extension MyNumWords on num? {
  static final List<String> _units = [
    'zero',
    'one',
    'two',
    'three',
    'four',
    'five',
    'six',
    'seven',
    'eight',
    'nine',
  ];

  static final List<String> _teens = [
    'ten',
    'eleven',
    'twelve',
    'thirteen',
    'fourteen',
    'fifteen',
    'sixteen',
    'seventeen',
    'eighteen',
    'nineteen',
  ];

  static final List<String> _tens = [
    '',
    '',
    'twenty',
    'thirty',
    'forty',
    'fifty',
    'sixty',
    'seventy',
    'eighty',
    'ninety',
  ];

  static final List<String> _thousands = [
    '',
    'thousand',
    'million',
    'billion',
    'trillion',
    'quadrillion',
    'quintillion',
  ];

  /// Converts this value to English words. `null` gives `zero`.
  ///
  /// Digits after the decimal point are read one by one. A [double] is read
  /// from its shortest form, so `0.1 + 0.2` (really `0.30000000000000004`)
  /// reads every digit; set [decimals] to round first.
  ///
  /// Set [useAnd] for British-style "and" after hundreds. Throws an
  /// [ArgumentError] for `NaN`, infinity and values too large for an `int`.
  ///
  /// ```dart
  /// 13578921.toWords();
  /// // thirteen million five hundred seventy-eight thousand nine hundred twenty-one
  /// 1234.56.toWords(); // one thousand two hundred thirty-four point five six
  /// 1e-7.toWords(); // zero point zero zero zero zero zero zero one
  /// (0.1 + 0.2).toWords(decimals: 2); // zero point three
  /// ```
  String toWords({bool useAnd = false, int? decimals}) {
    final value = getOr();
    if (!value.isFinite) {
      throw ArgumentError.value(value, 'value', 'must be a finite number');
    }
    if (value < 0) {
      return 'minus ${(-value).toWords(useAnd: useAnd, decimals: decimals)}';
    }

    final text = _plainDecimal(value, decimals);
    final dot = text.indexOf('.');
    final whole = int.tryParse(dot == -1 ? text : text.substring(0, dot));
    if (whole == null) {
      throw ArgumentError.value(value, 'value', 'is too large');
    }
    final fraction = dot == -1 ? '' : text.substring(dot + 1);

    var words = '';
    var integerPart = whole;
    var thousandCounter = 0;
    while (integerPart > 0) {
      if (integerPart % 1000 != 0) {
        words = [
          _convertLessThanThousand(integerPart % 1000, useAnd),
          if (thousandCounter > 0) _thousands[thousandCounter],
          if (words.isNotEmpty) words,
        ].join(' ');
      }
      integerPart ~/= 1000;
      thousandCounter++;
    }

    final fractionWords = fraction.isEmpty
        ? ''
        : ' point ${fraction.split('').map((d) => _units[int.parse(d)]).join(' ')}';
    return '${words.isEmpty ? _units[0] : words}$fractionWords';
  }

  /// [value] written out without exponent notation or trailing fraction
  /// zeros, rounded to [decimals] when given.
  static String _plainDecimal(num value, int? decimals) {
    if (value is int) return value.toString();
    var text = decimals != null
        ? value.toStringAsFixed(decimals)
        : value.toString();
    final e = text.indexOf('e');
    if (e != -1) {
      final mantissa = text.substring(0, e);
      final exponent = int.parse(text.substring(e + 1));
      final point = mantissa.indexOf('.');
      final digits = mantissa.replaceAll('.', '');
      final position = (point == -1 ? mantissa.length : point) + exponent;
      if (position <= 0) {
        text = '0.${'0' * -position}$digits';
      } else if (position >= digits.length) {
        text = digits + '0' * (position - digits.length);
      } else {
        text = '${digits.substring(0, position)}.${digits.substring(position)}';
      }
    }
    if (!text.contains('.')) return text;
    return text
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  String _convertLessThanThousand(int number, bool useAnd) {
    final parts = <String>[];

    if (number >= 100) {
      parts.add('${_units[number ~/ 100]} hundred');
      number %= 100;
      if (useAnd && number > 0) parts.add('and');
    }

    if (number >= 20) {
      parts.add(
        _tens[number ~/ 10] +
            (number % 10 > 0 ? '-${_units[number % 10]}' : ''),
      );
    } else if (number >= 10) {
      parts.add(_teens[number - 10]);
    } else if (number > 0) {
      parts.add(_units[number]);
    }

    return parts.join(' ');
  }
}

/// File-size unit for [MyNumConverters.fileSize].
enum SizeUnit {
  /// Bytes, exponent 0.
  bytes(0),

  /// Kilobytes (1024 bytes), exponent 1.
  kb(1),

  /// Megabytes, exponent 2.
  mb(2),

  /// Gigabytes, exponent 3.
  gb(3),

  /// Terabytes, exponent 4.
  tb(4);

  const SizeUnit(this.exponent);

  /// The power of 1024 for this unit.
  final int exponent;
}
