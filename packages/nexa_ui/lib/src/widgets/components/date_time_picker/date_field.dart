// ignore_for_file: use_build_context_synchronously

import 'package:intl/intl.dart' as intl;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../../../extensions/date/date_flutter.dart';
import '../../../extensions/date/time.dart';
import '../../../extensions/widget.dart';
import '../../form/focusable.dart';
import '../../packages/gap/src/widgets/gap.dart';
import '../button/my_button.dart';
import '../text/my_text.dart';
import './date_picker.dart';
import './pickers/my_calendar_picker.dart';

/// Callback invoked when a date and/or time has been selected.
///
/// Either argument is `null` when the corresponding part was not chosen.
typedef MyOnDateTimeSelect = void Function(DateTime? dateTime, TimeOfDay? time);

/// The kind of value a [MyDateField] lets the user pick.
enum MyDateTimeFieldPickerMode {
  /// Picks a calendar date.
  date,

  /// Picks a time of day.
  time,

  /// Picks a calendar date followed by a time of day.
  dateTime,

  /// Picks a month.
  month,

  /// Picks a year.
  year,

  /// Picks a month and a year.
  monthYear,

  /// Picks a date range.
  range;

  /// Returns the default [DateFormat] used to display a value in this mode.
  ///
  /// [range] has no dedicated format and falls back to the default
  /// [DateFormat] of the current locale.
  DateFormat format() => switch (this) {
    MyDateTimeFieldPickerMode.date => DateFormat('MMM dd, yyyy'),
    MyDateTimeFieldPickerMode.time => DateFormat('hh:mm a'),
    MyDateTimeFieldPickerMode.dateTime => DateFormat('MMM dd, yyyy hh:mm a'),
    MyDateTimeFieldPickerMode.month => DateFormat('MMMM'),
    MyDateTimeFieldPickerMode.year => DateFormat('yyyy'),
    MyDateTimeFieldPickerMode.monthYear => DateFormat('MMMM, yyyy'),
    _ => DateFormat(),
  };
}

/// A customizable date picker widget with a button and popover calendar.
///
/// The [MyDateField] widget combines a button with a popover calendar,
/// allowing users to select a single date or a date range.
class MyDateField extends StatefulWidget {
  /// Creates a single-date picker widget with a button and popover calendar.
  const MyDateField({
    super.key,
    this.mode = MyDateTimeFieldPickerMode.date,
    this.placeholder,
    this.selected,
    this.selectedRange,
    this.formatDate,
    this.formatDateRange,
    this.onChanged,
    this.onRangeChanged,
    this.showOutsideDays,
    this.firstDate,
    this.lastDate,
    this.min,
    this.max,
    this.selectableDayPredicate,
    this.onTap,
    this.onLongPress,
    this.leading,
    this.trailing,
    this.child,
    this.type,
    this.size,
    this.width,
    this.height,
    this.margin,
    this.padding,
    this.autofocus = false,
    this.focusNode,
    this.shadows,
    this.gradient,
    this.enabled = true,
    this.gap,
    this.mainAxisAlignment,
    this.shape,
    this.onFocusChange,
    this.expands,
    this.textStyle,
  });

  /// {@template MyDateField.variant}
  /// The kind of value the field picks, defaults to
  /// [MyDateTimeFieldPickerMode.date].
  /// {@endtemplate}
  final MyDateTimeFieldPickerMode mode;

  /// {@template MyDateField.placeholder}
  /// The placeholder of the date picker, shown when no date is selected.
  /// {@endtemplate}
  final String? placeholder;

  /// {@template MyDateField.selected}
  /// The selected date, defaults to `null`.
  /// {@endtemplate}
  final DateTime? selected;

  /// {@template MyDateField.selectedRange}
  /// The selected range, defaults to `null`.
  /// {@endtemplate}
  final DateTimeRange? selectedRange;

  /// {@template MyDateField.formatDate}
  /// A function that formats the selected date.
  /// {@endtemplate}
  final String Function(DateTime)? formatDate;

  /// {@template MyDateField.formatDateRange}
  /// A function that formats the selected date range.
  /// {@endtemplate}
  final String Function(DateTimeRange)? formatDateRange;

  /// Called with the new date when the user picks one in a single-value
  /// mode.
  final ValueChanged<DateTime?>? onChanged;

  /// Called with the new range when the user picks one in
  /// [MyDateTimeFieldPickerMode.range] mode.
  final ValueChanged<DateTimeRange?>? onRangeChanged;

  /// Whether days from adjacent months are shown in the calendar.
  ///
  /// Treated as `true` when `null`.
  final bool? showOutsideDays;

  /// The first [DateTime] the user can select.
  final DateTime? firstDate;

  /// The last [DateTime] the user can select.
  final DateTime? lastDate;

  /// The minimum number of days a selected range must span.
  final int? min;

  /// The maximum number of days a selected range may span.
  final int? max;

  /// Decides whether a given day can be selected.
  ///
  /// Days for which it returns `false` are disabled in the calendar.
  final bool Function(DateTime day)? selectableDayPredicate;

  // ---
  // BUTTON
  // ---

  /// Called when the field is tapped.
  ///
  /// When `null`, tapping opens the picker for [mode].
  final VoidCallback? onTap;

  /// Called when the field is long-pressed.
  final VoidCallback? onLongPress;

  /// {@template MyInput.leading}
  /// The widget displayed before the date field.
  /// Typically an icon or small graphic.
  /// {@endtemplate}
  final Widget? leading;

  /// {@template MyInput.trailing}
  /// The widget displayed after the date field.
  /// Typically an icon or small graphic.
  /// {@endtemplate}
  final Widget? trailing;

  /// A widget that replaces the default content (leading, formatted value or
  /// placeholder, and trailing).
  final Widget? child;

  /// The shape of the underlying button, defaults to
  /// [MyButtonShape.rectangle].
  final MyButtonShape? shape;

  /// The type of the underlying button, defaults to [MyButtonType.outline].
  final MyButtonType? type;

  /// The size of the underlying button, defaults to [MyButtonSize.large].
  final MyButtonSize? size;

  /// The width of the underlying button.
  final double? width;

  /// The height of the underlying button.
  final double? height;

  /// The margin around the underlying button.
  final EdgeInsetsGeometry? margin;

  /// The padding inside the underlying button.
  ///
  /// Defaults to 12 logical pixels horizontally.
  final EdgeInsetsGeometry? padding;

  /// Whether the field requests focus when first built.
  final bool autofocus;

  /// The focus node of the underlying button.
  final FocusNode? focusNode;

  /// The shadows painted behind the underlying button.
  final List<BoxShadow>? shadows;

  /// The gradient painted as the button background.
  final Gradient? gradient;

  /// Whether the field is enabled, defaults to `true`.
  final bool enabled;

  /// The spacing between [leading] and the value, in logical pixels.
  ///
  /// Defaults to 8 for the leading gap.
  final double? gap;

  /// How the content row is aligned horizontally, defaults to
  /// [MainAxisAlignment.start].
  final MainAxisAlignment? mainAxisAlignment;

  /// Called when the focus state of the field changes.
  final ValueChanged<bool>? onFocusChange;

  /// Whether the button expands to fill the available width.
  final bool? expands;

  /// The text style of the value and placeholder.
  ///
  /// Defaults to the body style, muted when the field is disabled.
  final TextStyle? textStyle;

  @override
  State<MyDateField> createState() => _MyDateFieldState();
}

class _MyDateFieldState extends State<MyDateField> {
  late DateTime? selected = widget.selected;
  late DateTimeRange? selectedRange = widget.selectedRange;

  @override
  void didUpdateWidget(covariant MyDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Follow both props when they change, including to null (for example
    // after Form.reset()), but keep the user's pick on a same-prop rebuild.
    if (oldWidget.selected != widget.selected) selected = widget.selected;
    if (oldWidget.selectedRange != widget.selectedRange) {
      selectedRange = widget.selectedRange;
    }
  }

  String defaultDateFormat(DateTime date) {
    return widget.mode.format().format(date);
  }

  String defaultDateRangeFormat(DateTimeRange range) {
    final buffer = StringBuffer();

    final start = intl.DateFormat.yMMMd().format(range.start);
    buffer.write(start);

    final end = intl.DateFormat.yMMMd().format(range.end);
    buffer.write(' - $end');

    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final isSelected = switch (widget.mode) {
      MyDateTimeFieldPickerMode.range => selectedRange != null,
      _ => selected != null,
    };

    final dateFormat = widget.formatDate ?? defaultDateFormat;

    final rangeFormat = widget.formatDateRange ?? defaultDateRangeFormat;

    final effectiveButtonTextStyle =
        widget.textStyle ??
        context.textTheme.bodyMedium.copyWith(
          color: widget.enabled
              ? context.colorScheme.foreground
              : context.colorScheme.mutedForeground,
        );

    final text = (isSelected
        ? MyText(switch (widget.mode) {
            MyDateTimeFieldPickerMode.range => rangeFormat(selectedRange!),
            _ => dateFormat(selected!),
          }, style: effectiveButtonTextStyle)
        : DefaultTextStyle(
            style: context.textTheme.bodyMedium.fallback(
              color: context.colorScheme.mutedForeground,
            ),
            child: Text(widget.placeholder ?? ''),
          ));

    return MyButton(
      size: widget.size ?? MyButtonSize.large,
      shape: widget.shape ?? MyButtonShape.rectangle,
      type: widget.type ?? MyButtonType.outline,
      height: widget.height,
      width: widget.width,
      onTap: widget.onTap ?? () => _openPicker(context),
      onLongPress: widget.onLongPress,
      focus: MyFocusableParams(
        autofocus: widget.autofocus,
        focusNode: widget.focusNode,
        onFocusChange: widget.onFocusChange,
      ),
      margin: widget.margin,
      padding: widget.padding ?? EdgeInsets.symmetric(horizontal: 12),
      shadows: widget.shadows,
      gradient: widget.gradient,
      enabled: widget.enabled,
      iconTextSpacing: widget.gap,
      textStyle: effectiveButtonTextStyle,
      child:
          widget.child ??
          Row(
            mainAxisAlignment:
                widget.mainAxisAlignment ?? MainAxisAlignment.start,
            children: [
              if (widget.leading != null) ...[
                widget.leading!,
                MyGap(widget.gap ?? 8),
              ],
              text,
              if (widget.trailing != null) ...[
                const Spacer(),
                widget.trailing!,
              ],
            ],
          ),
    );
  }

  MyDateStateBuilder? get _stateBuilder {
    final predicate = widget.selectableDayPredicate;
    if (predicate == null) return null;
    return (date) =>
        predicate(date) ? MyDateState.enabled : MyDateState.disabled;
  }

  Future<void> _openPicker(BuildContext context) async {
    if (widget.mode == MyDateTimeFieldPickerMode.range) {
      final range = await MyDatePicker.range(
        context: context,
        firstDate: widget.firstDate,
        lastDate: widget.lastDate,
        initialDateRange: selectedRange,
        minRangeDays: widget.min,
        maxRangeDays: widget.max,
      );

      // null means the dialog was cancelled: keep the current range.
      if (range == null || !mounted) return;
      setState(() => selectedRange = range);
      widget.onRangeChanged?.call(selectedRange);
      return;
    }

    switch (widget.mode) {
      case MyDateTimeFieldPickerMode.date:
        if (!mounted) return;

        final date = await MyDatePicker.date(
          context: context,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          initial: selected,
          showOutsideDays: widget.showOutsideDays ?? true,
          stateBuilder: _stateBuilder,
        );

        // The field may have been removed while the dialog was open.
        if (date != null && mounted) {
          setState(() => selected = date);
          widget.onChanged?.call(selected);
        }
      case MyDateTimeFieldPickerMode.time:
        if (!mounted) return;

        final date = (await MyDatePicker.time(
          context: context,
          initial: selected?.timeOfDay,
        )).toDateTime();

        // The field may have been removed while the dialog was open.
        if (date != null && mounted) {
          setState(() => selected = date);
          widget.onChanged?.call(selected);
        }

      case MyDateTimeFieldPickerMode.dateTime:
        if (!mounted) return;

        final date = await MyDatePicker.dateTime(
          context: context,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          initial: selected,
          showOutsideDays: widget.showOutsideDays ?? true,
          stateBuilder: _stateBuilder,
        );
        // The field may have been removed while the dialog was open.
        if (date != null && mounted) {
          setState(() => selected = date);
          widget.onChanged?.call(selected);
        }
      case MyDateTimeFieldPickerMode.month:
        if (!mounted) return;

        final date = await MyDatePicker.month(
          context: context,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          initialMonth: selected,
        );

        // The field may have been removed while the dialog was open.
        if (date != null && mounted) {
          setState(() => selected = date);
          widget.onChanged?.call(selected);
        }
      case MyDateTimeFieldPickerMode.year:
        if (!mounted) return;

        final year = await MyDatePicker.year(
          context: context,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          initialYear: selected?.year,
        );

        if (year != null && mounted) {
          setState(() {
            selected = DateTime(year);
          });
          widget.onChanged?.call(selected);
        }

      case MyDateTimeFieldPickerMode.monthYear:
        if (!mounted) return;

        final date = await MyDatePicker.month(
          context: context,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          initialMonth: selected,
        );

        // The field may have been removed while the dialog was open.
        if (date != null && mounted) {
          setState(() => selected = date);
          widget.onChanged?.call(selected);
        }

      case MyDateTimeFieldPickerMode.range:
        break;
    }
  }
}
