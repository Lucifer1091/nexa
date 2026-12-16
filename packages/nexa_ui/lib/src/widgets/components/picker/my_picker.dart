// ignore_for_file: strict_raw_type

import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import './my_multi_picker.dart';
import './my_picker_item.dart';

/// Helpers that show picker sheets.
class MyPicker {
  MyPicker._();

  static AnimationStyle? _animationStyle(Duration? duration) => duration == null
      ? null
      : AnimationStyle(duration: duration, reverseDuration: duration);

  /// Shows a bottom sheet with one scrolling column per list in [data].
  ///
  /// [onConfirm] is called with the selected index of every column when the
  /// confirm button is pressed; the sheet is not closed automatically, so close
  /// it from the callback if needed. [onCancel] receives the selected indexes
  /// as well; if it is null, the cancel button just closes the sheet.
  /// [initialIndexes] sets the initially selected row of each column and
  /// defaults to the first. The result is the value the sheet is popped with.
  ///
  /// [duration] sets how long the sheet takes to slide in and out; when null
  /// the Material bottom sheet default is used.
  static Future<T?> showMultiPicker<T>(
    BuildContext context, {
    required MyMultiPickerCallback? onConfirm,
    required List<List<String>> data,
    String? title,
    MyMultiPickerCallback? onCancel,
    List<int>? initialIndexes,
    Duration? duration,
    Color? barrierColor,
    double pickerHeight = 200,
    String? trailingText,
    String? leadingText,
    TextStyle? centerTextStyle,
    Color? titleDividerColor,
    double? topPadding,
    int pickerItemCount = 5,
    Widget? customSelectWidget,
    MyPickerItemBuilder? itemBuilder,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: Colors.transparent,
      sheetAnimationStyle: _animationStyle(duration),
      barrierColor:
          barrierColor ??
          context.themed(MyColors.lightScrim, MyColors.darkScrim),
      builder: (context) {
        return MyMultiPicker(
          title: title,
          onConfirm: onConfirm,
          onCancel: onCancel,
          data: data,
          trailingText: trailingText,
          leadingText: leadingText,
          centerTextStyle: centerTextStyle,
          initialIndexes: initialIndexes,
          pickerHeight: pickerHeight,
          pickerItemCount: pickerItemCount,
          titleDividerColor: titleDividerColor,
          topPadding: topPadding,
          itemBuilder: itemBuilder,
          customSelectWidget: customSelectWidget,
        );
      },
    );
  }

  /// Shows a bottom sheet with columns whose options depend on the selection to
  /// their left.
  ///
  /// [data] is a tree: the keys of the map are the options of the first column,
  /// and each value is either a map (whose keys are the options of the next
  /// column) or a list of options for the last column. [columnNum] is the
  /// number of columns and [initialData] the initially selected value of each
  /// column. [onConfirm] and [onCancel] receive the selected values, one per
  /// column. The sheet is not closed automatically on confirm.
  ///
  /// [duration] sets how long the sheet takes to slide in and out; when null
  /// the Material bottom sheet default is used.
  static Future<void> showMultiLinkedPicker(
    BuildContext context, {
    required MyMultiPickerCallback? onConfirm,
    required Map data,
    required int columnNum,
    required List initialData,
    String? title,
    MyMultiPickerCallback? onCancel,
    Duration? duration,
    Color? barrierColor,
    String? trailingText,
    String? leadingText,
    TextStyle? centerTextStyle,
    double pickerHeight = 200,
    Color? titleDividerColor,
    Widget? customSelectWidget,
    double? topPadding,
    int pickerItemCount = 5,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      sheetAnimationStyle: _animationStyle(duration),
      barrierColor:
          barrierColor ??
          context.themed(MyColors.lightScrim, MyColors.darkScrim),
      builder: (context) {
        return MyMultiLinkedPicker(
          title: title,
          onConfirm: onConfirm,
          onCancel: onCancel,
          data: data,
          trailingText: trailingText,
          leadingText: leadingText,
          centerTextStyle: centerTextStyle,
          pickerHeight: pickerHeight,
          pickerItemCount: pickerItemCount,
          columnNum: columnNum,
          selectedData: initialData,
          titleDividerColor: titleDividerColor,
          topPadding: topPadding,
          customSelectWidget: customSelectWidget,
        );
      },
    );
  }
}
