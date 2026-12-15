import 'package:material_ui/material_ui.dart';
import 'package:nexa_core/nexa_core.dart';

import '../../../data_types/time_range.dart';
import '../../../extensions/date/date_flutter.dart';
import '../dialog/my_dialog.dart';
import './pickers/my_calendar_picker.dart';
import './pickers/my_date_range_picker.dart';
import './pickers/my_duration_picker.dart';
import './pickers/my_quick_selector.dart';
import './pickers/my_time_picker.dart';

/// Static helpers that show date and time pickers in a [MyDialog].
///
/// Every method returns a future that completes with the picked value, or
/// `null` when the user dismisses the dialog without confirming. All of them
/// require a [BuildContext] with Material localizations.
///
/// ```dart
/// final date = await MyDatePicker.date(context: context);
/// final range = await MyDatePicker.range(context: context);
/// ```
class MyDatePicker {
  MyDatePicker._();

  /// [date] moved to the nearest day within [first] and [last], compared by
  /// calendar day. A date outside them becomes that bound's day at midnight.
  static DateTime _clampDay(DateTime date, DateTime? first, DateTime? last) {
    if (first != null && date.isBeforeDate(first)) {
      return DateUtils.dateOnly(first);
    }
    if (last != null && date.isAfterDate(last)) {
      return DateUtils.dateOnly(last);
    }
    return date;
  }

  /// The number of calendar days from [start] to [end], inclusive of both,
  /// counted on UTC dates so a daylight saving change can't shift it.
  static int _inclusiveDays(DateTime start, DateTime end) =>
      DateTime.utc(
        end.year,
        end.month,
        end.day,
      ).difference(DateTime.utc(start.year, start.month, start.day)).inDays +
      1;

  /// Shows a calendar dialog to pick a single date.
  ///
  /// [initial] is the preselected date and defaults to today; it is moved
  /// into [firstDate]..[lastDate] when it lies outside them. [firstDate] and
  /// [lastDate] bound the selectable days. [showOutsideDays] controls whether
  /// days of adjacent months are displayed, and [stateBuilder] can disable
  /// individual days. When [barrierDismissible] is `false` the dialog can only
  /// be closed with its buttons.
  static Future<DateTime?> date({
    required BuildContext context,
    DateTime? initial,
    bool barrierDismissible = true,
    DateTime? firstDate,
    DateTime? lastDate,
    bool showOutsideDays = true,
    MyDateStateBuilder? stateBuilder,
  }) async {
    assert(debugCheckHasMaterialLocalizations(context), '');

    final dialog = MyCalendarPickerDialog(
      selectionMode: MyCalendarSelectionMode.single,
      initial: MyCalendarValue.single(
        _clampDay(initial ?? DateTime.now(), firstDate, lastDate),
      ),
      firstDate: firstDate,
      lastDate: lastDate,
      showOutsideDays: showOutsideDays,
      stateBuilder: stateBuilder,
    );

    final MyCalendarValue? result = await MyDialog.show<MyCalendarValue?>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (ctx) => dialog,
    );

    if (result == null) return null;
    final single = result.toSingle();
    return single.date;
  }

  /// Opens a dialog that lets the user pick multiple dates.
  /// Returns the full set as a [List<DateTime>], or null if cancelled.
  static Future<List<DateTime>?> dates({
    required BuildContext context,
    List<DateTime>? initial,
    bool barrierDismissible = true,
    int? min,
    int? max,
    DateTime? firstDate,
    DateTime? lastDate,
    bool showOutsideDays = true,
    MyDateStateBuilder? stateBuilder,
  }) async {
    assert(debugCheckHasMaterialLocalizations(context), '');

    final dialog = MyCalendarPickerDialog(
      selectionMode: MyCalendarSelectionMode.multi,
      initial: MyCalendarValue.multi(List<DateTime>.from(initial ?? const [])),
      min: min,
      max: max,
      firstDate: firstDate,
      lastDate: lastDate,
      showOutsideDays: showOutsideDays,
      stateBuilder: stateBuilder,
    );

    final MyCalendarValue? result = await MyDialog.show<MyCalendarValue?>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (ctx) => dialog,
    );

    if (result == null) return null;
    final multi = result.toMulti();
    return List<DateTime>.from(multi.dates);
  }

  /// Shows a dialog to pick a month.
  ///
  /// [initialMonth] defaults to the current month. [firstDate] and [lastDate]
  /// bound the selectable months and [stateBuilder] can disable individual
  /// ones. Completes with a [DateTime] in the chosen month.
  static Future<DateTime?> month({
    required BuildContext context,
    DateTime? initialMonth,
    DateTime? firstDate,
    DateTime? lastDate,
    bool barrierDismissible = true,
    MyDateStateBuilder? stateBuilder,
  }) async {
    return MyDialog.show<DateTime?>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (_) {
        return MyMonthPickerDialog(
          initialMonth: initialMonth ?? DateTime.now(),
          firstDate: firstDate,
          lastDate: lastDate,
          stateBuilder: stateBuilder,
        );
      },
    );
  }

  /// Shows a dialog to pick a year.
  ///
  /// [initialYear] defaults to the current year. [firstDate] and [lastDate]
  /// bound the selectable years and [stateBuilder] can disable individual
  /// ones. Completes with the chosen year.
  static Future<int?> year({
    required BuildContext context,
    int? initialYear,
    DateTime? firstDate,
    DateTime? lastDate,
    bool barrierDismissible = true,
    MyDateStateBuilder? stateBuilder,
  }) async {
    return MyDialog.show<int?>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (_) {
        return MyYearPickerDialog(
          initialYear: initialYear ?? DateTime.now().year,
          firstDate: firstDate,
          lastDate: lastDate,
          stateBuilder: stateBuilder,
        );
      },
    );
  }

  /// Shows a date picker followed by a time picker.
  ///
  /// The time dialog is only shown once a date was chosen. Completes with the
  /// chosen date combined with the chosen time, or `null` if the date dialog
  /// was cancelled. [use24HrFormat] switches the time dialog to a 24 hour
  /// clock; the remaining parameters behave as in [date].
  static Future<DateTime?> dateTime({
    required BuildContext context,
    DateTime? initial,
    DateTime? firstDate,
    DateTime? lastDate,
    bool showOutsideDays = true,
    bool use24HrFormat = false,
    MyDateStateBuilder? stateBuilder,
    bool barrierDismissible = true,
  }) async {
    TimeOfDay? time;

    final date =
        await MyDatePicker.date(
          context: context,
          initial: initial,
          firstDate: firstDate,
          lastDate: lastDate,
          barrierDismissible: barrierDismissible,
          showOutsideDays: showOutsideDays,
          stateBuilder: stateBuilder,
        ).then((date) async {
          if (date != null) {
            final initialTime = TimeOfDay(
              hour: initial?.hour ?? DateTime.now().hour,
              minute: initial?.minute ?? DateTime.now().minute,
            );
            if (context.mounted) {
              time = await MyDatePicker.time(
                context: context,
                initial: initialTime,
                barrierDismissible: barrierDismissible,
                use24HrFormat: use24HrFormat,
              );
            }
          }
          return date;
        });

    return date?.copyTime(time);
  }

  /// Shows a dialog to pick a date range.
  ///
  /// [initialDateRange] is the preselected range. [firstDate] and [lastDate]
  /// default to 1960 and 2099, and [currentDate] to today.
  /// [selectableDayPredicate] can disable days depending on the selected
  /// start and end. [minRangeDays] and [maxRangeDays] limit the length of the
  /// range in days, inclusive of both ends; a result outside that limit
  /// completes with `null`. [showQuickSelector] toggles the shortcuts panel
  /// and [ranges] provides its entries.
  static Future<DateTimeRange?> range({
    required BuildContext context,
    DateTime? firstDate,
    DateTime? lastDate,
    DateTimeRange? initialDateRange,
    DateTime? currentDate,
    bool barrierDismissible = true,
    SelectableDayForRangePredicate? selectableDayPredicate,
    bool? showQuickSelector,
    int? minRangeDays,
    int? maxRangeDays,
    List<MyQuickDateRange>? ranges,
  }) async {
    firstDate ??= DateTime(1960);
    lastDate ??= DateTime(2099);

    assert(debugCheckHasMaterialLocalizations(context), '');

    initialDateRange = initialDateRange == null
        ? null
        : DateUtils.datesOnly(initialDateRange);
    firstDate = DateUtils.dateOnly(firstDate);
    lastDate = DateUtils.dateOnly(lastDate);

    currentDate = DateUtils.dateOnly(currentDate ?? DateTime.now());

    SelectableDayForRangePredicate? combinedSelectable;

    if (selectableDayPredicate != null ||
        minRangeDays != null ||
        maxRangeDays != null) {
      combinedSelectable = (DateTime day, DateTime? start, DateTime? end) {
        final bool baseOk =
            selectableDayPredicate?.call(day, start, end) ?? true;
        if (!baseOk) return false;

        if (start != null && end == null && !DateUtils.isSameDay(day, start)) {
          // Calendar-day arithmetic: adding a Duration of days is off by an
          // hour (and so by a day at midnight) across daylight saving.
          if (minRangeDays != null) {
            final earliestAllowedEnd = DateTime(
              start.year,
              start.month,
              start.day + minRangeDays - 1,
            );
            if (day.isBeforeDate(earliestAllowedEnd)) return false;
          }
          if (maxRangeDays != null) {
            final latestAllowedEnd = DateTime(
              start.year,
              start.month,
              start.day + maxRangeDays - 1,
            );
            if (day.isAfterDate(latestAllowedEnd)) return false;
          }
        }

        return true;
      };
    }

    final Widget dialog = MyDateRangePickerDialog(
      initialDateRange: initialDateRange,
      firstDate: firstDate,
      lastDate: lastDate,
      currentDate: currentDate,
      selectableDayPredicate: combinedSelectable ?? selectableDayPredicate,
      showQuickSelector: showQuickSelector,
      minRangeDays: minRangeDays,
      maxRangeDays: maxRangeDays,
    );

    final DateTimeRange? picked = await MyDialog.show<DateTimeRange>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (BuildContext context) {
        return dialog;
      },
    );

    // Final safety check (in case the dialog allows confirming outside the predicate)
    if (picked != null && (minRangeDays != null || maxRangeDays != null)) {
      final selLen = _inclusiveDays(picked.start, picked.end);
      if ((minRangeDays != null && selLen < minRangeDays) ||
          (maxRangeDays != null && selLen > maxRangeDays)) {
        return null;
      }
    }

    return picked;
  }

  /// Shows a dialog to pick a time of day.
  ///
  /// [initial] defaults to now. When [use24HrFormat] is `true` the dialog is
  /// shown with a 24 hour clock.
  static Future<TimeOfDay?> time({
    required BuildContext context,
    TimeOfDay? initial,
    bool use24HrFormat = false,
    bool barrierDismissible = true,
  }) async {
    assert(debugCheckHasMaterialLocalizations(context), '');

    final Widget dialog = MyTimePickerDialog(
      initialTime: initial ?? TimeOfDay.now(),
    );

    return MyDialog.show<TimeOfDay>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (BuildContext context) {
        return use24HrFormat
            ? MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(alwaysUse24HourFormat: true),
                child: dialog,
              )
            : dialog;
      },
    );
  }

  /// Shows a dialog to pick a start and an end time.
  ///
  /// [startTime] and [endTime] are the initial values. [autoAdjust] defaults
  /// to `true` and is forwarded to the dialog. When [use24HrFormat] is `true`
  /// a 24 hour clock is used.
  static Future<MyTimeRange?> timeRange({
    required BuildContext context,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    bool? autoAdjust,
    bool use24HrFormat = false,
    bool barrierDismissible = true,
  }) {
    assert(debugCheckHasMaterialLocalizations(context), '');

    final Widget dialog = MyTimeRangeDialog(
      autoAdjust: autoAdjust ?? true,
      startTime: startTime,
      endTime: endTime,
    );

    return MyDialog.show<MyTimeRange>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (BuildContext context) {
        return use24HrFormat
            ? MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(alwaysUse24HourFormat: true),
                child: dialog,
              )
            : dialog;
      },
    );
  }

  /// Shows a dialog containing the duration picker.
  ///
  /// The returned Future resolves to the duration selected by the user when
  /// the user closes the dialog. If the user cancels the dialog, null is
  /// returned.
  ///
  /// To show a dialog starting at zero:
  ///
  /// ```dart
  /// MyDatePicker.duration(
  ///   initial: Duration.zero,
  ///   context: context,
  /// );
  /// ```
  static Future<Duration?> duration({
    required BuildContext context,
    Duration? initial,
    MyBaseUnit baseUnit = MyBaseUnit.minute,
    BoxDecoration? decoration,
    Duration? upperBound,
    Duration? lowerBound,
    int? snapTo,
  }) async {
    return MyDialog.show<Duration>(
      context: context,
      builder: (context) {
        return MyDurationPickerDialog(
          initialTime: initial ?? Duration.zero,
          baseUnit: baseUnit,
          decoration: decoration,
          upperBound: upperBound,
          lowerBound: lowerBound,
          snapTo: snapTo,
        );
      },
    );
  }
}
