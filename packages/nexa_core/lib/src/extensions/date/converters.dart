import 'package:intl/intl.dart';

import '../../constants/regex.dart';
import '../../utilities/timeago/timeago.dart';
import '../num/converters.dart';
import '../string/validators.dart';

/// How long a month or weekday name is, as used by `toMonth` and
/// `toWeekday`.
///
/// The names come from intl's `DateFormat`, so they follow the locale. The
/// examples are English.
enum MyDateNameStyle {
  /// The full name, such as `January` or `Monday`.
  full,

  /// The abbreviated name, such as `Jan` or `Mon`.
  short,

  /// The narrowest name, usually one letter, such as `J` or `M`. Different
  /// months or weekdays can share the same letter.
  narrow,
}

/// The part of the day a time falls in, as returned by
/// [MyDateConverters.dayPeriod].
///
/// Map it to your own translated text when [MyDateConverters.greeting]'s
/// English is not enough.
enum MyDayPeriod {
  /// `05:00` to `11:59`.
  morning,

  /// `12:00` to `16:59`.
  afternoon,

  /// `17:00` to `20:59`.
  evening,

  /// `21:00` to `04:59`.
  night;

  /// The period that [hour] (`0..23`) falls in.
  static MyDayPeriod fromHour(int hour) => switch (hour) {
    >= 5 && < 12 => morning,
    >= 12 && < 17 => afternoon,
    >= 17 && < 21 => evening,
    _ => night,
  };
}

/// Ready-made patterns for [MyDateConverters.format].
///
/// Month and weekday names follow the locale, but the order of the parts is
/// fixed. For a locale's own date order, use intl's named formats such as
/// `DateFormat.yMMMd(locale)`.
class MyDateFormats {
  MyDateFormats._();

  /// Sortable date and time pattern, for example `2024-12-31 23:59:59`.
  static const defaultDateTime = 'yyyy-MM-dd HH:mm:ss';

  /// Sortable date pattern, for example `2024-12-31`.
  static const defaultDate = 'yyyy-MM-dd';

  /// Date and 12-hour time pattern, for example `Dec 31, 2024 11:59 PM`.
  static const dateTime = 'MMM dd, yyyy hh:mm a';

  /// Abbreviated month date pattern, for example `Dec 31, 2024`.
  static const date = 'MMM dd, yyyy';

  /// 12-hour time pattern, for example `11:59 PM`.
  static const time = 'hh:mm a';

  /// 24-hour time pattern with seconds, for example `23:59:59`.
  static const time24 = 'HH:mm:ss';

  /// Full month name pattern, for example `December`.
  static const month = 'MMMM';

  /// Four digit year pattern, for example `2024`.
  static const year = 'yyyy';

  /// Full month name and year pattern, for example `December, 2024`.
  static const monthYear = 'MMMM, yyyy';

  /// Abbreviated month and day pattern, for example `Dec 31`.
  static const monthDay = 'MMM dd';

  /// Two digit day of month pattern, for example `31`.
  static const day = 'dd';

  /// Full weekday name pattern, for example `Tuesday`.
  static const fullDay = 'EEEE';

  /// Abbreviated weekday name pattern, for example `Tue`.
  static const shortDay = 'EEE';

  /// Abbreviated weekday, month, day and year pattern, for example `Tue Dec 31,
  /// 2024`.
  static const fullDate = 'EEE MMM dd, yyyy';
}

/// Formatting, names and calendar values for [DateTime].
extension MyDateConverters on DateTime {
  /// Formats this date with an intl [pattern], by default
  /// [MyDateFormats.dateTime].
  ///
  /// When [locale] is `null`, [Intl.defaultLocale] is used. Locales other than
  /// English need their date symbols loaded first, for example with
  /// `initializeDateFormatting` from `package:intl/date_symbol_data_local.dart`
  /// (Flutter's localization delegates do this for you).
  ///
  /// Example:
  /// ```dart
  /// final date = DateTime(2024, 12, 31, 23, 59);
  /// date.format(); // Dec 31, 2024 11:59 PM
  /// date.format(pattern: MyDateFormats.defaultDate); // 2024-12-31
  /// date.format(pattern: 'EEEE', locale: 'de'); // Dienstag
  /// ```
  String format({String pattern = MyDateFormats.dateTime, String? locale}) =>
      DateFormat(pattern, locale).format(this);

  /// Returns the name of this date's month in [locale], such as `June`.
  ///
  /// [style] picks the full, short (`Jun`) or narrow (`J`) name. Without a
  /// [locale], `Intl.defaultLocale` is used. See [NumTimeConverters.toMonth].
  ///
  /// Example:
  /// ```dart
  /// final date = DateTime(2024, 6, 23);
  /// print(date.toMonth()); // June
  /// print(date.toMonth(style: MyDateNameStyle.short)); // Jun
  /// print(date.toMonth(locale: 'de')); // Juni
  /// ```
  String toMonth({
    MyDateNameStyle style = MyDateNameStyle.full,
    String? locale,
  }) => month.toMonth(style: style, locale: locale);

  /// Returns the name of this date's weekday in [locale], such as
  /// `Thursday`.
  ///
  /// [style] picks the full, short (`Thu`) or narrow (`T`) name. Without a
  /// [locale], `Intl.defaultLocale` is used. See [NumTimeConverters.toWeekday].
  ///
  /// Example:
  /// ```dart
  /// final date = DateTime(2024, 6, 20);
  /// print(date.toWeekday()); // Thursday
  /// print(date.toWeekday(style: MyDateNameStyle.short)); // Thu
  /// print(date.toWeekday(locale: 'de')); // Donnerstag
  /// ```
  String toWeekday({
    MyDateNameStyle style = MyDateNameStyle.full,
    String? locale,
  }) => weekday.toWeekday(style: style, locale: locale);

  /// The part of the day this time falls in, from its own [hour].
  ///
  /// Use it to pick your own translated greeting:
  /// ```dart
  /// final text = switch (DateTime.now().dayPeriod) {
  ///   MyDayPeriod.morning => l10n.goodMorning,
  ///   MyDayPeriod.afternoon => l10n.goodAfternoon,
  ///   MyDayPeriod.evening => l10n.goodEvening,
  ///   MyDayPeriod.night => l10n.goodNight,
  /// };
  /// ```
  MyDayPeriod get dayPeriod => MyDayPeriod.fromHour(hour);

  /// Returns an English greeting for this time's [dayPeriod]: "Good
  /// Morning", "Good Afternoon", "Good Evening" or "Good Night".
  ///
  /// For other languages, switch on [dayPeriod] instead.
  String greeting() => switch (dayPeriod) {
    MyDayPeriod.morning => 'Good Morning',
    MyDayPeriod.afternoon => 'Good Afternoon',
    MyDayPeriod.evening => 'Good Evening',
    MyDayPeriod.night => 'Good Night',
  };

  /// Minutes since midnight, from this date's hour and minute. Seconds are
  /// ignored.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2024, 1, 1, 14, 30).totalMinutes; // 870
  /// ```
  int get totalMinutes => hour * 60 + minute;

  /// Returns how far this date is from now, such as "about 3 hours ago" or,
  /// for a future date, "about 3 hours from now".
  ///
  /// Shorthand for [MyTimeAgo.format]: [locale] picks the language (default
  /// `en`) and [clock] is the time to compare against (default
  /// [DateTime.now]).
  ///
  /// ```dart
  /// posted.timeAgo(); // about 3 hours ago
  /// posted.timeAgo(locale: 'de'); // vor etwa 3 Stunden
  /// meeting.timeAgo(); // about 2 days from now
  /// ```
  String timeAgo({String? locale, DateTime? clock}) =>
      MyTimeAgo.format(this, locale: locale, clock: clock);

  /// Describes this date relative to [clock] (default [DateTime.now]), such
  /// as "Today at 4:30 PM".
  ///
  /// By calendar day, in local time:
  /// - the same day: `Today at 4:30 PM`;
  /// - the next or previous day: `Tomorrow at …` / `Yesterday at …`;
  /// - 2 to 6 days ahead: the weekday, `Thursday at …`;
  /// - 2 to 6 days back: `Last Thursday at …`;
  /// - anything further: the date, `Thu, Mar 14 4:30 PM`, with the year
  ///   added when it is not the current year.
  ///
  /// A UTC value is converted to local time first, for both the day and the
  /// time shown. [locale] (default `Intl.defaultLocale`) formats the weekday,
  /// date and time; the words "Today", "Tomorrow", "Yesterday", "Last" and
  /// "at" are English.
  ///
  /// Example:
  /// ```dart
  /// final monday = DateTime(2024, 3, 11, 9);
  /// DateTime(2024, 3, 11, 16, 30).toHuman(clock: monday); // Today at 4:30 PM
  /// DateTime(2024, 3, 14, 16, 30).toHuman(clock: monday); // Thursday at 4:30 PM
  /// DateTime(2024, 3, 8, 16, 30).toHuman(clock: monday); // Last Friday at 4:30 PM
  /// ```
  String toHuman({String? locale, DateTime? clock}) {
    final DateTime local = toLocal();
    final DateTime now = (clock ?? DateTime.now()).toLocal();
    // Whole calendar days from today to this date, counted on UTC dates so
    // a daylight saving change can't make a day 23 or 25 hours long.
    final int days = DateTime.utc(
      local.year,
      local.month,
      local.day,
    ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;

    final String time = DateFormat.jm(locale).format(local);
    final String weekday = DateFormat.EEEE(locale).format(local);
    return switch (days) {
      0 => 'Today at $time',
      1 => 'Tomorrow at $time',
      -1 => 'Yesterday at $time',
      >= 2 && <= 6 => '$weekday at $time',
      >= -6 && <= -2 => 'Last $weekday at $time',
      _ when local.year == now.year =>
        '${DateFormat.MMMEd(locale).format(local)} $time',
      _ => '${DateFormat.yMMMEd(locale).format(local)} $time',
    };
  }

  /// Returns the ISO 8601 week number, from 1 to 53.
  ///
  /// Weeks start on Monday, and week 1 is the week with the year's first
  /// Thursday, so the first days of January can belong to the previous
  /// year's last week and the last days of December to week 1.
  ///
  /// Reference:
  /// https://en.wikipedia.org/wiki/ISO_week_date#Calculation
  int get weekNumber {
    final int week = (dayOfYear - weekday + 10) ~/ 7;
    if (week < 1) return _isoWeeksIn(year - 1);
    if (week > _isoWeeksIn(year)) return 1;
    return week;
  }

  /// Number of ISO weeks in [year], 52 or 53. December 28th always falls in
  /// the year's last week.
  static int _isoWeeksIn(int year) {
    final DateTime dec28 = DateTime.utc(year, 12, 28);
    return (dec28.dayOfYear - dec28.weekday + 10) ~/ 7;
  }

  /// Returns the number of whole years from this date (a birth date) until
  /// today.
  ///
  /// The age goes up on the birthday itself. Someone born on February 29th
  /// turns a year older on March 1st in years without that day.
  ///
  /// Example:
  /// ```dart
  /// // On 2024-06-15:
  /// DateTime(2000, 6, 15).toAge; // 24
  /// DateTime(2000, 6, 16).toAge; // 23
  /// ```
  int get toAge {
    final DateTime now = DateTime.now();
    final bool beforeBirthday =
        now.month < month || (now.month == month && now.day < day);
    return now.year - year - (beforeBirthday ? 1 : 0);
  }

  /// This moment as Unix time: whole seconds since 1970-01-01 UTC, with the
  /// milliseconds dropped.
  ///
  /// Example:
  /// ```dart
  /// DateTime.utc(2024, 1, 1).timestamp; // 1704067200
  /// ```
  int get timestamp => millisecondsSinceEpoch ~/ 1000;

  /// The number of days in this date's month, from 28 to 31, counting leap
  /// years.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2024, 2).daysInMonth; // 29
  /// DateTime(2023, 2).daysInMonth; // 28
  /// ```
  int get daysInMonth => DateTime.utc(year, month + 1, 0).day;

  /// The day of the year, from 1 (January 1st) to 365, or 366 in a leap year.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2024, 2, 1).dayOfYear; // 32
  /// DateTime(2024, 12, 31).dayOfYear; // 366
  /// ```
  int get dayOfYear {
    // Compare calendar dates in UTC so DST shifts and the time of day cannot
    // shorten the difference by a day.
    final DateTime jan1st = DateTime.utc(year);

    // Add 1 because differenceInDays returns a 0-based difference
    return DateTime.utc(year, month, day).difference(jan1st).inDays + 1;
  }

  /// How far this date is from now: positive when it is in the future,
  /// negative when it is in the past. Same as `difference(DateTime.now())`.
  Duration fromNow() => difference(DateTime.now());

  /// The hour on a 12-hour clock, from 1 to 12. Midnight and noon are both 12.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2024, 1, 1, 0).hour12; // 12
  /// DateTime(2024, 1, 1, 15).hour12; // 3
  /// ```
  int get hour12 {
    if (hour == 0 || hour == 12) return 12;

    return hour % 12;
  }

  /// The quarter of the year this date falls in, from 1 to 4:
  /// - 1: January to March;
  /// - 2: April to June;
  /// - 3: July to September;
  /// - 4: October to December.
  int get quarter => (month - 1) ~/ 3 + 1;

  /// This value's time zone offset as text, such as `+05:30`. A UTC value
  /// gives `+00:00`.
  ///
  /// Pass `false` to leave out the colon, as in `+0530`.
  String timeZoneFormatted([bool separateWithColon = true]) {
    final int inMinutes = timeZoneOffset.abs().inMinutes;

    final int hours = inMinutes ~/ 60;
    final int minutes = inMinutes - (hours * 60);

    return (timeZoneOffset.isNegative ? '-' : '+') +
        hours.toString().padLeft(2, '0') +
        (separateWithColon ? ':' : '') +
        minutes.toString().padLeft(2, '0');
  }

  /// A UTC [DateTime] with the same date and clock fields, down to the
  /// microsecond.
  ///
  /// Unlike [DateTime.toUtc], the moment changes: 10:00 local becomes 10:00
  /// UTC. Use it when a local value really meant UTC.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2024, 1, 1, 10).asUtc; // 2024-01-01 10:00:00.000Z
  /// ```
  DateTime get asUtc => DateTime.utc(
    year,
    month,
    day,
    hour,
    minute,
    second,
    millisecond,
    microsecond,
  );
}

/// Date parsing for nullable strings.
///
/// `null` and blank strings are never dates.
extension MyDateParsing on String? {
  /// Whether this string is a date: either a day-first date matching
  /// [MyRegex.date], such as `31/12/2024`, or anything [DateTime.parse]
  /// accepts, such as `2024-12-31T10:00:00Z`.
  ///
  /// Every string it accepts can be read by [toDateTime].
  ///
  /// Example:
  /// ```dart
  /// '31/12/2024'.isDate; // true
  /// '2024-12-31 10:00'.isDate; // true
  /// 'tomorrow'.isDate; // false
  /// ```
  bool get isDate {
    if (isBlank) return false;

    if (matches(regex: MyRegex.date)) return true;

    try {
      DateTime.parse(this!);
      return true;
    } on FormatException {
      return false;
    }
  }

  /// Parses this string into a [DateTime], or returns `null` when it is blank
  /// or cannot be parsed.
  ///
  /// Tried in order:
  /// 1. [format], when given and the text matches it.
  /// 2. [DateTime.tryParse] (ISO 8601 and `yyyy-MM-dd HH:mm:ss`).
  /// 3. A day-first date matching [MyRegex.date], such as `31/12/2024`.
  ///    Two-digit years are placed within 80 years before and 20 years after
  ///    the current year.
  ///
  /// The result is local time, or UTC when [utc] is `true`.
  ///
  /// Example:
  /// ```dart
  /// final local = '15/01/2024 18:45'.toDateTime(
  ///   format: 'dd/MM/yyyy HH:mm',
  /// );
  /// final utc = '2024-01-10T12:00:00Z'.toDateTime(utc: true);
  /// ```
  DateTime? toDateTime({bool utc = false, String? format}) {
    final String? dt = this?.trim();
    if (dt == null || dt.isEmpty) return null;

    if (format != null) {
      final DateTime? formatted = DateFormat(format).tryParse(dt, utc);
      if (formatted != null) return formatted;
    }

    final DateTime? parsed = DateTime.tryParse(dt);
    if (parsed != null) return utc ? parsed.toUtc() : parsed.toLocal();

    return _parseDayFirst(dt, utc: utc);
  }

  /// Parses a [MyRegex.date] value such as `31/12/2024` or `1.1.24`.
  static DateTime? _parseDayFirst(String value, {required bool utc}) {
    if (!MyRegex.date.hasMatch(value)) return null;

    final List<String> parts = value.split(RegExp(r'[/.-]'));
    final int day = int.parse(parts[0]);
    final int month = int.parse(parts[1]);
    int year = int.parse(parts[2]);
    if (parts[2].length <= 2) {
      final int now = DateTime.now().year;
      year += now - now % 100;
      if (year > now + 20) year -= 100;
    }

    return utc ? DateTime.utc(year, month, day) : DateTime(year, month, day);
  }
}
