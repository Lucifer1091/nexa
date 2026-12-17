import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_core/nexa_core.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../../../packages/gap/src/widgets/gap.dart';
import '../../button/my_button.dart';
import '../../dialog/my_dialog_config.dart';
import '../../dialog/my_dialog_widget.dart';

/// The view a calendar is currently showing.
enum MyCalendarViewType {
  /// Shows the days of a month.
  date,

  /// Shows the months of a year.
  month,

  /// Shows a range of years.
  year,
}

/// How many dates a calendar lets the user select.
enum MyCalendarSelectionMode {
  /// Nothing can be selected.
  none,

  /// At most one date is selected at a time.
  single,

  /// Several dates can be selected.
  multi,
}

/// Whether a date can be selected in a calendar.
enum MyDateState {
  /// The date cannot be selected.
  disabled,

  /// The date can be selected.
  enabled,
}

/// Returns whether a given [DateTime] is enabled or disabled in a calendar.
typedef MyDateStateBuilder = MyDateState Function(DateTime date);

/// The app's [MaterialLocalizations], or the English defaults when the app
/// has none.
MaterialLocalizations _materialLocalizations(BuildContext context) =>
    Localizations.of<MaterialLocalizations>(context, MaterialLocalizations) ??
    const DefaultMaterialLocalizations();

/// The locale for intl's month and weekday names: the app's locale when its
/// date data is loaded (Flutter's `flutter_localizations` loads it), and
/// `en_US` otherwise, so the picker never throws for a missing locale.
String _dateLocale(BuildContext context) {
  final Locale? locale = Localizations.maybeLocaleOf(context);
  if (locale == null) return 'en_US';
  try {
    return Intl.verifiedLocale(
          locale.toString(),
          DateFormat.localeExists,
          onFailure: (_) => 'en_US',
        ) ??
        'en_US';
  } on Exception {
    // intl throws when no date data was loaded at all.
    return 'en_US';
  }
}

/// A dialog that lets the user pick a year.
///
/// Pops with the chosen year as an [int]. Usually shown through
/// `MyDatePicker.year`.
class MyYearPickerDialog extends StatefulWidget {
  /// Creates a [MyYearPickerDialog].
  const MyYearPickerDialog({
    required this.initialYear,
    super.key,
    this.firstDate,
    this.lastDate,
    this.stateBuilder,
  });

  /// The year that is selected when the dialog opens.
  final int initialYear;

  /// The earliest selectable date.
  final DateTime? firstDate;

  /// The latest selectable date.
  final DateTime? lastDate;

  /// Decides whether each date is enabled; all are enabled when `null`. A
  /// year is enabled when any of its days is.
  final MyDateStateBuilder? stateBuilder;

  @override
  State<MyYearPickerDialog> createState() => _MyYearPickerDialogState();
}

class _MyYearPickerDialogState extends State<MyYearPickerDialog> {
  late int _yearSelectStart;
  late int _focusYear;

  bool get _canPrevPage {
    if (widget.firstDate == null) return true;
    final minWindow = (widget.firstDate!.year ~/ 16) * 16;
    return _yearSelectStart > minWindow;
  }

  bool get _canNextPage {
    if (widget.lastDate == null) return true;
    final maxWindow = (widget.lastDate!.year ~/ 16) * 16;
    return _yearSelectStart < maxWindow;
  }

  @override
  void initState() {
    super.initState();
    _focusYear = widget.initialYear;
    _yearSelectStart = (_focusYear ~/ 16) * 16;
  }

  void _prev() {
    if (!_canPrevPage) return;
    setState(() => _yearSelectStart -= 16);
  }

  void _next() {
    if (!_canNextPage) return;
    setState(() => _yearSelectStart += 16);
  }

  @override
  Widget build(BuildContext context) {
    return MyDialogScaffold(
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MyDialogInfoWidget(
            title: MyTranslations.of(context).selectYear,
            titleAlignment: AlignmentDirectional.centerStart,
            contentWidget: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const MyGap(16),
                Row(
                  children: [
                    _NavigationButton(
                      label: MyTranslations.of(context).previous,
                      icon: _prevIcon(context),
                      enabled: _canPrevPage,
                      onTap: _prev,
                    ),
                    const MyGap(4),
                    Expanded(
                      child: MyButton(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        type: MyButtonType.ghost,
                        enabled: false,
                        text: '$_yearSelectStart – ${_yearSelectStart + 15}',
                      ),
                    ),
                    const MyGap(4),
                    _NavigationButton(
                      label: MyTranslations.of(context).next,
                      icon: _nextIcon(context),
                      enabled: _canNextPage,
                      onTap: _next,
                    ),
                  ],
                ),
                const MyGap(16),
                _YearCalendar(
                  value: _focusYear,
                  now: DateTime.now(),
                  calendarValue: DateTime(_focusYear).toCalendarValue(),
                  firstDate: widget.firstDate,
                  lastDate: widget.lastDate,
                  yearSelectStart: _yearSelectStart,
                  stateBuilder: widget.stateBuilder,
                  onChanged: (year) {
                    setState(() => _focusYear = year);
                  },
                ),
              ],
            ),
          ),
          const MyGap(24),
          MyDialogShrinkButtons(
            leadingBtn: MyDialogButtonOptions(
              title: MyTranslations.of(context).cancel,
              type: MyButtonType.outline,
              action: () => Navigator.pop(context),
            ),
            trailingBtn: MyDialogButtonOptions(
              title: MyTranslations.of(context).ok,
              titleColor: context.colorScheme.primaryForeground,
              action: () => Navigator.pop<int?>(context, _focusYear),
            ),
          ),
        ],
      ),
    );
  }
}

/// A dialog that lets the user pick a month.
///
/// Pops with a [DateTime] in the chosen month. Usually shown through
/// `MyDatePicker.month`.
class MyMonthPickerDialog extends StatefulWidget {
  /// Creates a [MyMonthPickerDialog].
  const MyMonthPickerDialog({
    required this.initialMonth,
    super.key,
    this.firstDate,
    this.lastDate,
    this.stateBuilder,
  });

  /// The month that is selected when the dialog opens.
  final DateTime initialMonth;

  /// The earliest selectable date.
  final DateTime? firstDate;

  /// The latest selectable date.
  final DateTime? lastDate;

  /// Decides whether each date is enabled; all are enabled when `null`. A
  /// month is enabled when any of its days is.
  final MyDateStateBuilder? stateBuilder;

  @override
  State<MyMonthPickerDialog> createState() => _MyMonthPickerDialogState();
}

class _MyMonthPickerDialogState extends State<MyMonthPickerDialog> {
  late _CalendarView _view;

  bool get _atFirstYear =>
      widget.firstDate != null && _view.year <= widget.firstDate!.year;

  bool get _atLastYear =>
      widget.lastDate != null && _view.year >= widget.lastDate!.year;

  @override
  void initState() {
    super.initState();
    _view = _clamp(
      _CalendarView(widget.initialMonth.year, widget.initialMonth.month),
    );
  }

  /// [view] moved into the months between firstDate and lastDate, so paging
  /// a year never lands on (and confirms) a month outside them.
  _CalendarView _clamp(_CalendarView view) {
    final first = widget.firstDate;
    final last = widget.lastDate;
    if (first != null && view.asDate().isBeforeMonth(first)) {
      return first.toCalendarView();
    }
    if (last != null && view.asDate().isAfterMonth(last)) {
      return last.toCalendarView();
    }
    return view;
  }

  void _prev() {
    if (_atFirstYear) return;
    setState(() => _view = _clamp(_view.previousYear));
  }

  void _next() {
    if (_atLastYear) return;
    setState(() => _view = _clamp(_view.nextYear));
  }

  @override
  Widget build(BuildContext context) {
    return MyDialogScaffold(
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MyDialogInfoWidget(
            title: MyTranslations.of(context).selectMonth,
            titleAlignment: AlignmentDirectional.centerStart,
            contentWidget: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const MyGap(16),
                Row(
                  children: [
                    _NavigationButton(
                      label: MyTranslations.of(context).previous,
                      icon: _prevIcon(context),
                      enabled: !_atFirstYear,
                      onTap: _prev,
                    ),
                    const MyGap(4),
                    Expanded(
                      child: MyButton(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        type: MyButtonType.ghost,
                        enabled: false,
                        text: '${_view.year}',
                      ),
                    ),
                    const MyGap(4),
                    _NavigationButton(
                      label: MyTranslations.of(context).next,
                      icon: _nextIcon(context),
                      enabled: !_atLastYear,
                      onTap: _next,
                    ),
                  ],
                ),
                const MyGap(16),
                _MonthCalendar(
                  value: _view,
                  calendarValue: DateTime(
                    _view.year,
                    _view.month,
                  ).toCalendarValue(),
                  now: DateTime.now(),
                  stateBuilder: widget.stateBuilder,
                  firstDate: widget.firstDate,
                  lastDate: widget.lastDate,
                  onChanged: (_CalendarView nextView) {
                    setState(() => _view = nextView);
                  },
                ),
              ],
            ),
          ),
          const MyGap(24),
          MyDialogShrinkButtons(
            leadingBtn: MyDialogButtonOptions(
              title: MyTranslations.of(context).cancel,
              type: MyButtonType.outline,
              action: () => Navigator.pop(context),
            ),
            trailingBtn: MyDialogButtonOptions(
              title: MyTranslations.of(context).ok,
              titleColor: context.colorScheme.primaryForeground,
              action: () => Navigator.pop<DateTime?>(
                context,
                DateTime(_view.year, _view.month),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A dialog with a calendar that lets the user pick one or several dates.
///
/// Pops with the chosen [MyCalendarValue]. Usually shown through
/// `MyDatePicker.date` and `MyDatePicker.dates`.
class MyCalendarPickerDialog extends StatefulWidget {
  /// Creates a [MyCalendarPickerDialog].
  const MyCalendarPickerDialog({
    required this.selectionMode,
    super.key,
    this.initial,
    this.onChanged,
    this.stateBuilder,
    this.min,
    this.max,
    this.firstDate,
    this.lastDate,
    this.showOutsideDays = true,
  });

  /// Whether one, several or no dates can be selected.
  final MyCalendarSelectionMode selectionMode;

  /// The value that is selected when the dialog opens.
  final MyCalendarValue? initial;

  /// Called whenever the selection changes, before the dialog is confirmed.
  final ValueChanged<MyCalendarValue?>? onChanged;

  /// Decides whether each date is enabled; all are enabled when `null`.
  final MyDateStateBuilder? stateBuilder;

  /// The minimum number of dates that must be selected in multi mode.
  final int? min;

  /// The maximum number of dates that can be selected in multi mode.
  final int? max;

  /// The earliest selectable date.
  final DateTime? firstDate;

  /// The latest selectable date.
  final DateTime? lastDate;

  /// Whether days of adjacent months are shown around the current month.
  final bool showOutsideDays;

  @override
  State<MyCalendarPickerDialog> createState() => _MyCalendarPickerDialogState();
}

class _MyCalendarPickerDialogState extends State<MyCalendarPickerDialog> {
  late MyCalendarValue? _value;

  @override
  void initState() {
    super.initState();
    _value = widget.initial;
  }

  void _handleChanged(MyCalendarValue? value) {
    setState(() => _value = value);
    widget.onChanged?.call(value);
  }

  bool get _isMulti => widget.selectionMode == MyCalendarSelectionMode.multi;

  /// Whether OK may confirm: in multi mode at least [MyCalendarPickerDialog.min]
  /// dates must be selected.
  bool get _canConfirm {
    final min = widget.min;
    if (!_isMulti || min == null) return true;
    final count = _value?.toMulti().dates.length ?? 0;
    return count >= min;
  }

  void _handleCancel() => Navigator.pop(context);

  void _handleOk() {
    if (!_canConfirm) return;
    // An empty multi selection is a valid answer, unlike `null` (cancel).
    Navigator.pop(
      context,
      _value ?? (_isMulti ? MyCalendarValue.multi(<DateTime>[]) : null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final picker = Padding(
      padding: const EdgeInsets.only(top: 16),
      child: _DatePickerDialog(
        selectionMode: widget.selectionMode,
        initialValue: _value,
        onChanged: _handleChanged,
        min: widget.min,
        max: widget.max,
        stateBuilder: widget.stateBuilder,
        firstDate: widget.firstDate,
        lastDate: widget.lastDate,
        showOutsideDays: widget.showOutsideDays,
      ),
    );

    return MyDialogScaffold(
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MyDialogInfoWidget(
            title: MyTranslations.of(context).selectDate,
            titleAlignment: AlignmentDirectional.centerStart,
            contentWidget: picker,
          ),
          const MyGap(24),
          _horizontalButtons(),
        ],
      ),
    );
  }

  Widget _horizontalButtons() {
    final left = MyDialogButtonOptions(
      title: MyTranslations.of(context).cancel,
      type: MyButtonType.outline,
      action: _handleCancel,
    );

    final right = MyDialogButtonOptions(
      title: MyTranslations.of(context).ok,
      titleColor: _canConfirm
          ? context.colorScheme.primaryForeground
          : context.colorScheme.primaryForeground.scaleAlpha(0.5),
      action: _handleOk,
    );

    return MyDialogShrinkButtons(leadingBtn: left, trailingBtn: right);
  }
}

class _DatePickerDialog extends StatefulWidget {
  const _DatePickerDialog({
    required this.selectionMode,
    this.initialValue,
    this.onChanged,
    this.stateBuilder,
    this.min,
    this.max,
    this.firstDate,
    this.lastDate,
    this.showOutsideDays = true,
  });

  final MyCalendarValue? initialValue;
  final MyCalendarSelectionMode selectionMode;
  final ValueChanged<MyCalendarValue?>? onChanged;
  final MyDateStateBuilder? stateBuilder;
  final int? min;
  final int? max;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final bool showOutsideDays;

  @override
  State<_DatePickerDialog> createState() => _DatePickerDialogState();
}

class _DatePickerDialogState extends State<_DatePickerDialog> {
  late _CalendarView _view;
  late MyCalendarValue? _value;
  late MyCalendarViewType _viewType;
  late int _yearSelectStart;

  @override
  void initState() {
    super.initState();
    _view = widget.initialValue?._view ?? _CalendarView.now();
    _value = widget.initialValue;
    _viewType = MyCalendarViewType.date;
    _yearSelectStart = (_view.year ~/ 16) * 16; // 4x4 year pages
    // Clamp starting view within first/lastDate for sanity
    if (widget.firstDate != null &&
        _view.asDate().isBeforeMonth(widget.firstDate!)) {
      _view = _CalendarView(widget.firstDate!.year, widget.firstDate!.month);
    }
    if (widget.lastDate != null &&
        _view.asDate().isAfterMonth(widget.lastDate!)) {
      _view = _CalendarView(widget.lastDate!.year, widget.lastDate!.month);
    }
  }

  String _headerLabel(_CalendarView v, MyCalendarViewType t) => switch (t) {
    MyCalendarViewType.date => _materialLocalizations(
      context,
    ).formatMonthYear(v.asDate()),
    MyCalendarViewType.month => '${v.year}',
    MyCalendarViewType.year => '',
  };

  // True when the month on show is the first (or last) month that still
  // contains selectable days, so paging further would leave the range.
  bool get _atFirstMonth =>
      widget.firstDate != null &&
      _CalendarView(
        widget.firstDate!.year,
        widget.firstDate!.month,
      ).isAfterOrSameMonth(_view);

  bool get _atLastMonth =>
      widget.lastDate != null &&
      _CalendarView(
        widget.lastDate!.year,
        widget.lastDate!.month,
      ).isBeforeOrSameMonth(_view);

  /// Whether [_goPrev] can move: false on the first month (or year) that
  /// has selectable days.
  bool get _canGoPrev => switch (_viewType) {
    MyCalendarViewType.date => !_atFirstMonth,
    MyCalendarViewType.month =>
      widget.firstDate == null || _view.year > widget.firstDate!.year,
    MyCalendarViewType.year =>
      widget.firstDate == null ||
          _yearSelectStart > (widget.firstDate!.year ~/ 16) * 16,
  };

  /// Whether [_goNext] can move: false on the last month (or year) that has
  /// selectable days.
  bool get _canGoNext => switch (_viewType) {
    MyCalendarViewType.date => !_atLastMonth,
    MyCalendarViewType.month =>
      widget.lastDate == null || _view.year < widget.lastDate!.year,
    MyCalendarViewType.year =>
      widget.lastDate == null ||
          _yearSelectStart < (widget.lastDate!.year ~/ 16) * 16,
  };

  void _goPrev() {
    setState(() {
      switch (_viewType) {
        case MyCalendarViewType.date:
          if (_atFirstMonth) return;
          _view = _view.previous;
        case MyCalendarViewType.month:
          if (widget.firstDate != null) {
            if (_view.year - 1 < widget.firstDate!.year) return;
          }
          _view = _view.previousYear;
        case MyCalendarViewType.year:
          // move the 16-year window back, but respect firstDate if present
          if (widget.firstDate != null) {
            if (_yearSelectStart - 16 < (widget.firstDate!.year ~/ 16) * 16) {
              // still allow if the window would include firstDate
              if (_yearSelectStart > (widget.firstDate!.year ~/ 16) * 16) {
                _yearSelectStart = (widget.firstDate!.year ~/ 16) * 16;
              }
              return;
            }
          }
          _yearSelectStart -= 16;
      }
    });
  }

  void _goNext() {
    setState(() {
      switch (_viewType) {
        case MyCalendarViewType.date:
          if (_atLastMonth) return;
          _view = _view.next;
        case MyCalendarViewType.month:
          if (widget.lastDate != null) {
            if (_view.year + 1 > widget.lastDate!.year) return;
          }
          _view = _view.nextYear;
        case MyCalendarViewType.year:
          if (widget.lastDate != null) {
            if (_yearSelectStart + 16 > (widget.lastDate!.year ~/ 16) * 16) {
              if (_yearSelectStart < (widget.lastDate!.year ~/ 16) * 16) {
                _yearSelectStart = (widget.lastDate!.year ~/ 16) * 16;
              }
              return;
            }
          }
          _yearSelectStart += 16;
      }
    });
  }

  void _promoteView() {
    if (_viewType == MyCalendarViewType.year) return;
    setState(() {
      _viewType = _viewType == MyCalendarViewType.date
          ? MyCalendarViewType.month
          : MyCalendarViewType.year;
    });
  }

  void _handleCalendarChanged(MyCalendarValue? value) {
    setState(() => _value = value);
    widget.onChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _NavigationButton(
              label: _viewType == MyCalendarViewType.date
                  ? _materialLocalizations(context).previousMonthTooltip
                  : MyTranslations.of(context).previous,
              icon: _prevIcon(context),
              enabled: _canGoPrev,
              onTap: _goPrev,
            ),
            const MyGap(4),
            Expanded(
              child: MyButton(
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                enabled: _viewType != MyCalendarViewType.year,
                type: MyButtonType.ghost,
                onTap: _promoteView,
                text: _headerLabel(_view, _viewType),
                textStyle: context.textTheme.bodyLarge,
              ),
            ),
            const MyGap(4),
            _NavigationButton(
              label: _viewType == MyCalendarViewType.date
                  ? _materialLocalizations(context).nextMonthTooltip
                  : MyTranslations.of(context).next,
              icon: _nextIcon(context),
              enabled: _canGoNext,
              onTap: _goNext,
            ),
          ],
        ),
        const MyGap(16),
        _buildView(
          yearSelectStart: _yearSelectStart,
          view: _view,
          viewType: _viewType,
          selectionMode: widget.selectionMode,
          onViewChanged: (value) {
            setState(() {
              _view = value;
              switch (_viewType) {
                case MyCalendarViewType.date:
                  break;
                case MyCalendarViewType.month:
                  _viewType = MyCalendarViewType.date;
                case MyCalendarViewType.year:
                  _viewType = MyCalendarViewType.month;
              }
            });
          },
        ),
      ],
    );
  }

  Widget _buildView({
    required int yearSelectStart,
    required _CalendarView view,
    required MyCalendarViewType viewType,
    required MyCalendarSelectionMode selectionMode,
    required ValueChanged<_CalendarView> onViewChanged,
  }) {
    if (viewType == MyCalendarViewType.year) {
      return _YearCalendar(
        value: view.year,
        calendarValue: _value,
        now: DateTime.now(),
        yearSelectStart: yearSelectStart,
        stateBuilder: widget.stateBuilder,
        firstDate: widget.firstDate,
        lastDate: widget.lastDate,
        onChanged: (value) {
          setState(() {
            onViewChanged(view.copyWith(year: () => value));
          });
        },
      );
    }

    if (viewType == MyCalendarViewType.month) {
      return _MonthCalendar(
        value: view,
        calendarValue: _value,
        now: DateTime.now(),
        stateBuilder: widget.stateBuilder,
        onChanged: onViewChanged,
        firstDate: widget.firstDate,
        lastDate: widget.lastDate,
      );
    }

    return _Calendar(
      value: _value,
      view: view,
      now: DateTime.now(),
      onChanged: _handleCalendarChanged,
      selectionMode: selectionMode,
      stateBuilder: widget.stateBuilder,
      min: widget.min,
      max: widget.max,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      showOutsideDays: widget.showOutsideDays,
    );
  }
}

/// The value selected in a calendar: either one date or a list of dates.
///
/// Create instances with [MyCalendarValue.single] or [MyCalendarValue.multi].
abstract class MyCalendarValue {
  /// Creates a [MyCalendarValue].
  const MyCalendarValue();

  _CalendarValueLookup _lookup(int year, [int? month = 1, int? day = 1]);

  /// Creates a value holding exactly one [date].
  static MySingleCalendarValue single(DateTime date) {
    return MySingleCalendarValue(date);
  }

  /// Creates a value holding the given [dates].
  static MyMultiCalendarValue multi(List<DateTime> dates) {
    return MyMultiCalendarValue(dates);
  }

  /// Returns this value as a [MySingleCalendarValue].
  ///
  /// For a [MyMultiCalendarValue] this is its first date.
  MySingleCalendarValue toSingle();

  /// Returns this value as a [MyMultiCalendarValue].
  MyMultiCalendarValue toMulti();

  _CalendarView get _view;
}

DateTime _convertNecessary(DateTime from, int year, [int? month, int? date]) {
  if (month == null) return DateTime(from.year);

  if (date == null) return DateTime(from.year, from.month);

  return DateTime(from.year, from.month, from.day);
}

/// A [MyCalendarValue] holding exactly one date.
class MySingleCalendarValue extends MyCalendarValue {
  /// Creates a [MySingleCalendarValue] for [date].
  MySingleCalendarValue(this.date);

  /// The selected date.
  final DateTime date;

  @override
  _CalendarValueLookup _lookup(int year, [int? month, int? day]) {
    final DateTime current = _convertNecessary(date, year, month, day);
    if (current.isAtSameMomentAs(DateTime(year, month ?? 1, day ?? 1))) {
      return _CalendarValueLookup.selected;
    }
    return _CalendarValueLookup.none;
  }

  @override
  _CalendarView get _view => date.toCalendarView();

  @override
  String toString() {
    return 'MySingleCalendarValue($date)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is MySingleCalendarValue && other.date == date;
  }

  @override
  int get hashCode => date.hashCode;

  @override
  MySingleCalendarValue toSingle() {
    return this;
  }

  @override
  MyMultiCalendarValue toMulti() {
    return MyCalendarValue.multi([date]);
  }
}

/// A [MyCalendarValue] holding a list of dates.
class MyMultiCalendarValue extends MyCalendarValue {
  /// Creates a [MyMultiCalendarValue] for [dates].
  MyMultiCalendarValue(this.dates);

  /// The selected dates.
  final List<DateTime> dates;

  @override
  _CalendarValueLookup _lookup(int year, [int? month, int? day]) {
    final DateTime current = DateTime(year, month ?? 1, day ?? 1);
    if (dates.any(
      (element) => _convertNecessary(
        element,
        year,
        month,
        day,
      ).isAtSameMomentAs(current),
    )) {
      return _CalendarValueLookup.selected;
    }
    return _CalendarValueLookup.none;
  }

  @override
  _CalendarView get _view =>
      dates.firstOrNull?.toCalendarView() ?? _CalendarView.now();

  @override
  String toString() {
    return 'MyMultiCalendarValue($dates)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is MyMultiCalendarValue && listEquals(other.dates, dates);
  }

  @override
  int get hashCode => Object.hashAll(dates);

  @override
  MySingleCalendarValue toSingle() {
    return MyCalendarValue.single(dates.first);
  }

  @override
  MyMultiCalendarValue toMulti() {
    return this;
  }
}

enum _CalendarValueLookup { none, selected }

class _CalendarView {
  _CalendarView(this.year, this.month)
    : assert(month >= 1 && month <= 12, 'Month must be between 1 and 12');

  factory _CalendarView.now() {
    final now = DateTime.now();
    return _CalendarView(now.year, now.month);
  }

  factory _CalendarView.fromDateTime(DateTime date) =>
      _CalendarView(date.year, date.month);

  final int year;
  final int month;

  _CalendarView get next {
    if (month == 12) {
      return _CalendarView(year + 1, 1);
    }
    return _CalendarView(year, month + 1);
  }

  _CalendarView get previous {
    if (month == 1) {
      return _CalendarView(year - 1, 12);
    }
    return _CalendarView(year, month - 1);
  }

  _CalendarView get nextYear {
    return _CalendarView(year + 1, month);
  }

  _CalendarView get previousYear {
    return _CalendarView(year - 1, month);
  }

  @override
  String toString() => 'CalendarView($year, $month)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is _CalendarView && other.year == year && other.month == month);

  @override
  int get hashCode => year.hashCode ^ month.hashCode;

  _CalendarView copyWith({ValueGetter<int>? year, ValueGetter<int>? month}) =>
      _CalendarView(
        year == null ? this.year : year(),
        month == null ? this.month : month(),
      );

  DateTime asDate() => DateTime(year, month);

  bool isBeforeOrSameMonth(_CalendarView other) {
    if (year < other.year) return true;
    if (year > other.year) return false;
    return month <= other.month;
  }

  bool isAfterOrSameMonth(_CalendarView other) {
    if (year > other.year) return true;
    if (year < other.year) return false;
    return month >= other.month;
  }
}

extension _DateHelpers on DateTime {
  _CalendarView toCalendarView() => _CalendarView.fromDateTime(this);
  MyCalendarValue toCalendarValue() => MyCalendarValue.single(this);

  bool isBeforeMonth(DateTime other) =>
      year < other.year || (year == other.year && month < other.month);
  bool isAfterMonth(DateTime other) =>
      year > other.year || (year == other.year && month > other.month);
}

/// Whether some day from [start] to [end] (inclusive, compared by calendar
/// day) lies within [firstDate] and [lastDate] and is enabled by
/// [stateBuilder]. Month and year views use it so that a month or year is
/// disabled only when none of its days can be picked; the time of day of the
/// bounds is ignored.
bool _anyDayEnabled(
  DateTime start,
  DateTime end, {
  DateTime? firstDate,
  DateTime? lastDate,
  MyDateStateBuilder? stateBuilder,
}) {
  var from = start;
  var to = end;
  if (firstDate != null && from.isBeforeDate(firstDate)) {
    from = DateTime(firstDate.year, firstDate.month, firstDate.day);
  }
  if (lastDate != null && to.isAfterDate(lastDate)) {
    to = DateTime(lastDate.year, lastDate.month, lastDate.day);
  }
  if (from.isAfterDate(to)) return false;
  if (stateBuilder == null) return true;
  for (
    var day = from;
    !day.isAfterDate(to);
    day = DateTime(day.year, day.month, day.day + 1)
  ) {
    if (stateBuilder(day) != MyDateState.disabled) return true;
  }
  return false;
}

class _Calendar extends StatefulWidget {
  const _Calendar({
    required this.view,
    required this.selectionMode,
    this.value,
    this.onChanged,
    this.stateBuilder,
    this.min,
    this.max,
    this.now,
    this.firstDate,
    this.lastDate,
    this.showOutsideDays = true,
  });

  final MyCalendarValue? value;
  final _CalendarView view;
  final DateTime? now;
  final MyCalendarSelectionMode selectionMode;
  final ValueChanged<MyCalendarValue?>? onChanged;
  final MyDateStateBuilder? stateBuilder;
  final int? min;
  final int? max;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final bool showOutsideDays;

  @override
  State<_Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<_Calendar> {
  _CalendarGridData? _gridData;

  /// The grid for the month on show, rebuilt only when the month, the
  /// outside-days setting or the locale's first day of the week changes.
  _CalendarGridData _grid(int firstDayOfWeek) {
    final _CalendarGridData? cached = _gridData;
    if (cached != null &&
        cached.month == widget.view.month &&
        cached.year == widget.view.year &&
        cached.showOutsideDays == widget.showOutsideDays &&
        cached.firstDayOfWeek == firstDayOfWeek) {
      return cached;
    }
    return _gridData = _CalendarGridData(
      month: widget.view.month,
      year: widget.view.year,
      showOutsideDays: widget.showOutsideDays,
      firstDayOfWeek: firstDayOfWeek,
    );
  }

  // Compared by calendar day: a bound with a time of day still allows its
  // own day.
  bool _withinBounds(DateTime d) {
    if (d.isBeforeDate(widget.firstDate)) return false;
    if (d.isAfterDate(widget.lastDate)) return false;
    return true;
  }

  bool _enabled(DateTime date) {
    if (!_withinBounds(date)) return false;
    final state = widget.stateBuilder?.call(date) ?? MyDateState.enabled;
    if (state == MyDateState.disabled) return false;

    // MULTI: cap logic – if at cap, only allow toggling already selected.
    if (widget.selectionMode == MyCalendarSelectionMode.multi &&
        widget.max != null &&
        widget.value is MyMultiCalendarValue) {
      final multi = widget.value!.toMulti();
      final atCap = multi.dates.length >= widget.max!;
      if (atCap) {
        return multi.dates.any((d) => d.isSameDate(date));
      }
    }
    return true;
  }

  bool _canDeselectSingle(DateTime date) {
    // min==1 prevents going to empty.
    if (widget.min != null && widget.min! >= 1) return false;
    return true;
  }

  bool _canDeselectMulti(int nextCount) {
    if (widget.min == null) return true;
    return nextCount >= widget.min!;
  }

  void _handleTap(DateTime date) {
    final calendarValue = widget.value;
    if (widget.selectionMode == MyCalendarSelectionMode.none) return;

    if (widget.selectionMode == MyCalendarSelectionMode.single) {
      if (!_enabled(date)) return;

      if (calendarValue is MySingleCalendarValue &&
          date.isSameDate(calendarValue.date)) {
        if (_canDeselectSingle(date)) widget.onChanged?.call(null);
        return;
      }
      widget.onChanged?.call(MyCalendarValue.single(date));
      return;
    }

    if (widget.selectionMode == MyCalendarSelectionMode.multi) {
      if (calendarValue == null) {
        widget.onChanged?.call(MyCalendarValue.single(date));
        return;
      }

      final lookup = calendarValue._lookup(date.year, date.month, date.day);

      if (lookup == _CalendarValueLookup.none) {
        if (!_enabled(date)) return;

        // Adding a date can never go below min, so only max applies here.
        // Work on a copy: the current value's list may be the caller's (or
        // const), and the old and new values must differ.
        final dates = [...calendarValue.toMulti().dates, date];
        // Prevent exceeding max explicitly (safety in case _enabled path changes)
        if (widget.max != null && dates.length > widget.max!) return;
        widget.onChanged?.call(MyCalendarValue.multi(dates));
        return;
      } else {
        // Match by calendar day, like the lookup: selected dates may carry a
        // time of day or be UTC.
        final dates = [
          for (final d in calendarValue.toMulti().dates)
            if (!d.isSameDate(date)) d,
        ];
        if (!_canDeselectMulti(dates.length)) return;

        // An empty selection stays a (multi) value: null means cancelled.
        widget.onChanged?.call(MyCalendarValue.multi(dates));
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _CalendarGrid(
      data: _grid(_materialLocalizations(context).firstDayOfWeekIndex),
      itemBuilder: (item) {
        final date = item.date;

        final inBounds = _withinBounds(date);
        final lookup =
            widget.value?._lookup(date.year, date.month, date.day) ??
            _CalendarValueLookup.none;

        _CalendarItemType type = _CalendarItemType.none;
        switch (lookup) {
          case _CalendarValueLookup.none:
            if (widget.now != null &&
                DateTime(
                  widget.now!.year,
                  widget.now!.month,
                  widget.now!.day,
                ).isAtSameMomentAs(date)) {
              type = _CalendarItemType.today;
            }
          case _CalendarValueLookup.selected:
            type = _CalendarItemType.selected;
        }

        final enabled = _enabled(date) && inBounds;

        final localizations = _materialLocalizations(context);
        final isToday =
            widget.now != null && DateUtils.isSameDay(widget.now, date);
        final calendarItem = _CalendarItem(
          type: type,
          indexAtRow: item.indexInRow,
          rowCount: 7,
          onTap: enabled ? () => _handleTap(date) : null,
          state: enabled ? MyDateState.enabled : MyDateState.disabled,
          text: '${date.day}',
          // The day first, as screen readers users look for it, then the
          // full date, as in Material's date picker.
          semanticLabel:
              '${localizations.formatDecimal(date.day)}, '
              '${localizations.formatFullDate(date)}'
              '${isToday ? ', ${localizations.currentDateLabel}' : ''}',
        );

        if (item.fromAnotherMonth && !widget.showOutsideDays) {
          return const SizedBox.shrink();
        }

        if (item.fromAnotherMonth) {
          return Opacity(opacity: 0.5, child: calendarItem);
        }

        return calendarItem;
      },
    );
  }
}

class _MonthCalendar extends StatelessWidget {
  const _MonthCalendar({
    required this.value,
    required this.onChanged,
    this.now,
    this.calendarValue,
    this.stateBuilder,
    this.firstDate,
    this.lastDate,
  });

  final _CalendarView value;
  final ValueChanged<_CalendarView> onChanged;
  final DateTime? now;
  final MyCalendarValue? calendarValue;
  final MyDateStateBuilder? stateBuilder;
  final DateTime? firstDate;
  final DateTime? lastDate;

  // A month is enabled when any of its days can be picked.
  bool _enabled(DateTime date) => _anyDayEnabled(
    DateTime(date.year, date.month),
    DateTime(date.year, date.month + 1, 0),
    firstDate: firstDate,
    lastDate: lastDate,
    stateBuilder: stateBuilder,
  );

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    final months = <Widget>[];

    for (int i = 1; i <= 12; i++) {
      final date = DateTime(value.year, i);

      _CalendarItemType type = _CalendarItemType.none;
      if (calendarValue != null) {
        final lookup = calendarValue!._lookup(date.year, date.month);
        switch (lookup) {
          case _CalendarValueLookup.none:
            if (now != null &&
                DateTime(now!.year, now!.month).isAtSameMomentAs(date)) {
              type = _CalendarItemType.today;
            }
          case _CalendarValueLookup.selected:
            type = _CalendarItemType.selected;
        }
      } else {
        if (now != null &&
            DateTime(now!.year, now!.month).isAtSameMomentAs(date)) {
          type = _CalendarItemType.today;
        }
      }

      final enabled = _enabled(date);

      months.add(
        _CalendarItem(
          key: ValueKey(date),
          type: type,
          indexAtRow: (i - 1) % 4,
          rowCount: 4,
          onTap: enabled
              ? () {
                  onChanged(value.copyWith(month: () => i));
                }
              : null,
          state: enabled ? MyDateState.enabled : MyDateState.disabled,
          text: i.toMonth(
            style: MyDateNameStyle.short,
            locale: _dateLocale(context),
          ),
          semanticLabel: _materialLocalizations(context).formatMonthYear(date),
        ),
      );
    }

    for (int i = 0; i < months.length; i += 4) {
      rows
        ..add(const MyGap(8))
        ..add(
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: months.sublist(i, i + 4),
          ),
        );
    }
    return Column(mainAxisSize: MainAxisSize.min, children: rows);
  }
}

class _YearCalendar extends StatelessWidget {
  const _YearCalendar({
    required this.value,
    required this.yearSelectStart,
    required this.onChanged,
    this.now,
    this.calendarValue,
    this.stateBuilder,
    this.firstDate,
    this.lastDate,
  });

  final int yearSelectStart;
  final int value;
  final DateTime? now;
  final ValueChanged<int> onChanged;
  final MyCalendarValue? calendarValue;
  final MyDateStateBuilder? stateBuilder;
  final DateTime? firstDate;
  final DateTime? lastDate;

  // A year is enabled when any of its days can be picked.
  bool _enabled(DateTime date) => _anyDayEnabled(
    DateTime(date.year),
    DateTime(date.year, 12, 31),
    firstDate: firstDate,
    lastDate: lastDate,
    stateBuilder: stateBuilder,
  );

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    final years = <Widget>[];

    for (int i = yearSelectStart; i < yearSelectStart + 16; i++) {
      final date = DateTime(i);

      _CalendarItemType type = _CalendarItemType.none;

      if (calendarValue != null) {
        final lookup = calendarValue!._lookup(date.year);
        switch (lookup) {
          case _CalendarValueLookup.none:
            if (now != null && now!.year == date.year) {
              type = _CalendarItemType.today;
            }
          case _CalendarValueLookup.selected:
            type = _CalendarItemType.selected;
        }
      } else {
        if (now != null && now!.year == date.year) {
          type = _CalendarItemType.today;
        }
      }

      final enabled = _enabled(date);

      years.add(
        _CalendarItem(
          key: ValueKey(date),
          type: type,
          indexAtRow: (i - yearSelectStart) % 4,
          rowCount: 4,
          onTap: enabled ? () => onChanged(date.year) : null,
          state: enabled ? MyDateState.enabled : MyDateState.disabled,
          text: '$i',
        ),
      );
    }

    for (int i = 0; i < years.length; i += 4) {
      rows
        ..add(const MyGap(8))
        ..add(
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: years.sublist(i, i + 4),
          ),
        );
    }
    return Column(mainAxisSize: MainAxisSize.min, children: rows);
  }
}

enum _CalendarItemType { none, today, selected }

class _CalendarItem extends StatelessWidget {
  const _CalendarItem({
    required this.text,
    required this.type,
    required this.indexAtRow,
    required this.rowCount,
    required this.state,
    super.key,
    this.onTap,
    this.semanticLabel,
  });

  /// What screen readers announce, [text] when null.
  final String? semanticLabel;

  final String text;
  final _CalendarItemType type;
  final VoidCallback? onTap;
  final int indexAtRow;
  final int rowCount;
  final MyDateState state;

  @override
  Widget build(BuildContext context) {
    final enabled = state == MyDateState.enabled;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      selected: type == _CalendarItemType.selected,
      label: semanticLabel ?? text,
      onTap: enabled ? onTap : null,
      excludeSemantics: true,
      child: MyButton(
        type: switch (type) {
          _CalendarItemType.none => MyButtonType.ghost,
          _CalendarItemType.selected => MyButtonType.primary,
          _CalendarItemType.today => MyButtonType.outline,
        },
        enabled: enabled,
        shape: MyButtonShape.square,
        onTap: onTap,
        text: text,
        width: rowCount < 5 ? 260 / rowCount : null,
        // A dense 7-column grid: the cells are as big as the dialog allows.
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

class _CalendarGridData {
  factory _CalendarGridData({
    required int month,
    required int year,
    required bool showOutsideDays,
    required int firstDayOfWeek,
  }) {
    final firstDayOfMonth = DateTime(year, month);
    final daysInMonth = firstDayOfMonth.daysInMonth;

    // Days of the previous month before the 1st. [firstDayOfWeek] counts
    // from Sunday = 0, like MaterialLocalizations.firstDayOfWeekIndex, and
    // `weekday % 7` turns DateTime's Sunday = 7 into 0.
    final leading = (firstDayOfMonth.weekday % 7 - firstDayOfWeek) % 7;

    final items = <_CalendarGridItem>[];
    var itemCount = 0;

    for (int i = 0; i < leading; i++) {
      final idx = itemCount++;
      items.add(
        showOutsideDays
            // Calendar days, not 24-hour steps, so a DST change can't move
            // a day to 23:00 of the day before.
            ? _CalendarGridItem(
                firstDayOfMonth.addDays(i - leading),
                idx % 7,
                true,
                idx ~/ 7,
              )
            : _CalendarGridItem.placeholder(idx % 7, idx ~/ 7),
      );
    }

    for (int i = 0; i < daysInMonth; i++) {
      final idx = itemCount++;
      final day = DateTime(year, month, i + 1);
      items.add(_CalendarGridItem(day, idx % 7, false, idx ~/ 7));
    }

    final remaining = (7 - (items.length % 7)) % 7;
    final nextMonthFirstDay = DateTime(year, month + 1);

    if (showOutsideDays) {
      if (remaining < 7) {
        for (int i = 0; i < remaining; i++) {
          final idx = itemCount++;
          items.add(
            _CalendarGridItem(
              nextMonthFirstDay.addDays(i),
              idx % 7,
              true,
              idx ~/ 7,
            ),
          );
        }
      }
    } else {
      if (remaining < 7) {
        for (int i = 0; i < remaining; i++) {
          final idx = itemCount++;
          items.add(_CalendarGridItem.placeholder(idx % 7, idx ~/ 7));
        }
      }
    }

    return _CalendarGridData._(
      month,
      year,
      showOutsideDays,
      firstDayOfWeek,
      items,
    );
  }

  _CalendarGridData._(
    this.month,
    this.year,
    this.showOutsideDays,
    this.firstDayOfWeek,
    this.items,
  );

  final int month;
  final int year;
  final bool showOutsideDays;

  /// First column of the week, from Sunday = 0 to Saturday = 6.
  final int firstDayOfWeek;
  final List<_CalendarGridItem> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is _CalendarGridData &&
          other.month == month &&
          other.year == year &&
          listEquals(other.items, items));

  @override
  int get hashCode => Object.hash(month, year, items);
}

class _CalendarGridItem {
  _CalendarGridItem(
    this.date,
    this.indexInRow,
    this.fromAnotherMonth,
    this.rowIndex,
  ) : placeholder = false;

  _CalendarGridItem.placeholder(this.indexInRow, this.rowIndex)
    : date = DateTime(0),
      fromAnotherMonth = true,
      placeholder = true;

  final DateTime date;
  final int indexInRow;
  final int rowIndex;
  final bool fromAnotherMonth;
  final bool placeholder;

  bool get isToday {
    final now = DateTime.now();
    return !placeholder &&
        date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is _CalendarGridItem &&
          (placeholder && other.placeholder ||
              (!placeholder &&
                  !other.placeholder &&
                  other.date.isAtSameMomentAs(date))) &&
          other.indexInRow == indexInRow &&
          other.fromAnotherMonth == fromAnotherMonth &&
          other.rowIndex == rowIndex);

  @override
  int get hashCode => Object.hash(
    placeholder ? 'p' : date,
    indexInRow,
    fromAnotherMonth,
    rowIndex,
  );
}

class _CalendarGrid extends StatelessWidget {
  const _CalendarGrid({required this.data, required this.itemBuilder});

  final _CalendarGridData data;
  final Widget Function(_CalendarGridItem item) itemBuilder;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    final weekDays = <Widget>[];

    final String locale = _dateLocale(context);
    for (int i = 0; i < 7; i++) {
      // Column i shows day (firstDayOfWeek + i), counted from Sunday = 0;
      // DateTime numbers Sunday as 7.
      final int fromSunday = (data.firstDayOfWeek + i) % 7;
      final int weekday = fromSunday == 0 ? DateTime.sunday : fromSunday;
      // Screen readers read the weekday in each day's full date instead.
      weekDays.add(
        ExcludeSemantics(
          child: MyButton(
            enabled: false,
            shape: MyButtonShape.square,
            type: MyButtonType.ghost,
            padding: EdgeInsets.zero,
            text: weekday.toWeekday(
              style: MyDateNameStyle.short,
              locale: locale,
            ),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      );
    }

    rows.add(
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: weekDays,
      ),
    );

    for (int i = 0; i < data.items.length; i += 7) {
      rows.add(
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: data.items
              .sublist(i, i + 7)
              .map(
                (item) => item.placeholder
                    ? SizedBox(width: 1300 / data.items.length)
                    : itemBuilder(item),
              )
              .toList(),
        ),
      );
    }

    return Column(mainAxisSize: MainAxisSize.min, spacing: 8, children: rows);
  }
}

/// The icon of a "previous page" button, pointing towards the reading start.
IconData _prevIcon(BuildContext context) =>
    Directionality.maybeOf(context) == TextDirection.rtl
    ? LucideIcons.arrowRight
    : LucideIcons.arrowLeft;

/// The icon of a "next page" button, pointing towards the reading end.
IconData _nextIcon(BuildContext context) =>
    Directionality.maybeOf(context) == TextDirection.rtl
    ? LucideIcons.arrowLeft
    : LucideIcons.arrowRight;

/// A previous or next page button of a calendar header, announced as
/// [label] by screen readers, disabled when [enabled] is false, with a tap
/// area of at least [kMinInteractiveDimension] square.
///
/// The tap area is 6 pixels wider than the button on each side, so the gaps
/// next to it are 12 pixels smaller than elsewhere in the header.
class _NavigationButton extends StatelessWidget {
  const _NavigationButton({
    required this.label,
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: label,
      onTap: enabled ? onTap : null,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: enabled ? onTap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: kMinInteractiveDimension,
            minHeight: kMinInteractiveDimension,
          ),
          child: Align(
            widthFactor: 1,
            heightFactor: 1,
            child: MyButton(
              type: MyButtonType.secondary,
              shape: MyButtonShape.square,
              enabled: enabled,
              icon: icon,
              onTap: onTap,
              // The surrounding box already gives the 48px hit area.
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ),
      ),
    );
  }
}
