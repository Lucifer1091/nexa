// ignore_for_file: strict_raw_type, avoid_dynamic_calls

import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../button/my_button.dart';
import '../text/my_text.dart';
import './my_picker_item.dart';
import './no_wave_behavior.dart';

/// Called with the picker's selection, one entry per column.
typedef MyMultiPickerCallback = void Function(List selected);

/// A bottom-sheet style picker with one scrolling column for each list in
/// [data].
///
/// Usually shown with [MyPicker.showMultiPicker]. The confirm button calls
/// [onConfirm] with the selected index of each column.
///
/// Screen readers announce each column as an adjustable value (its selected
/// row) that swiping up or down moves by one row.
class MyMultiPicker extends StatelessWidget {
  /// Creates a [MyMultiPicker].
  const MyMultiPicker({
    required this.title,
    required this.onConfirm,
    required this.data,
    required this.pickerHeight,
    required this.pickerItemCount,
    this.onCancel,
    this.initialIndexes,
    this.trailingText,
    this.leadingText,
    this.centerTextStyle,
    this.titleHeight,
    this.topPadding,
    this.startPadding,
    this.endPadding,
    this.titleDividerColor,
    this.backgroundColor,
    this.topRadius,
    this.padding,
    this.itemDistanceCalculator,
    this.customSelectWidget,
    this.itemBuilder,
    super.key,
  });

  /// The title shown between the buttons, or null for none.
  final String? title;

  /// Called with the selected index of each column when confirm is pressed.
  ///
  /// The picker does not close itself.
  final MyMultiPickerCallback? onConfirm;

  /// Called with the selected index of each column when cancel is pressed.
  ///
  /// If null, the picker pops the current route instead.
  final MyMultiPickerCallback? onCancel;

  /// The options of each column.
  final List<List<String>> data;

  /// The height of the wheel area in logical pixels.
  final double pickerHeight;

  /// The number of rows visible in a column at once.
  final int pickerItemCount;

  /// A widget drawn behind the selected row.
  ///
  /// If null, a rounded highlight bar is used.
  final Widget? customSelectWidget;

  /// The text of the confirm button at the end of the header (the
  /// right in LTR, the left in RTL). Defaults to [MyTranslations.confirm].
  final String? trailingText;

  /// The text of the cancel button at the start of the header (the
  /// left in LTR, the right in RTL). Defaults to [MyTranslations.cancel].
  final String? leadingText;

  /// The text style of the [title], or null for the theme's medium title style.
  final TextStyle? centerTextStyle;

  /// The height of the header with the buttons.
  ///
  /// Defaults to 56.
  final double? titleHeight;

  /// The padding above the header buttons. Defaults to 0.
  final double? topPadding;

  /// The padding before the header's leading button (the left in LTR, the
  /// right in RTL). Defaults to 12.
  final double? startPadding;

  /// The padding after the header's trailing button (the right in LTR, the
  /// left in RTL). Defaults to 12.
  final double? endPadding;

  /// The color of the line below the header, or null for the theme's border
  /// color.
  final Color? titleDividerColor;

  /// The background color of the picker, or null for the theme's popover color.
  final Color? backgroundColor;

  /// The radius of the top corners. Defaults to 12.
  final double? topRadius;

  /// Computes the text style of rows from their distance to the selected row.
  final MyItemDistanceCalculator? itemDistanceCalculator;

  /// The padding around the picker.
  ///
  /// If null, only the bottom safe-area inset is applied.
  final EdgeInsetsGeometry? padding;

  /// The initially selected row of each column.
  ///
  /// Defaults to the first row of every column.
  final List<int>? initialIndexes;

  /// Builds a custom row; see [MyPickerItemBuilder].
  final MyPickerItemBuilder? itemBuilder;
  static const _pickerTitleHeight = 56.0;

  @override
  Widget build(BuildContext context) {
    return _ScrollControllers(
      initialItems: initialIndexes ?? List<int>.filled(data.length, 0),
      builder: (controllers) => _buildPicker(context, controllers),
    );
  }

  Widget _buildPicker(
    BuildContext context,
    List<FixedExtentScrollController> controllers,
  ) {
    final maxWidth = MediaQuery.of(context).size.width;
    return Container(
      width: maxWidth,
      padding:
          padding ??
          EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: backgroundColor ?? context.colorScheme.popover,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(topRadius ?? 12),
          topRight: Radius.circular(topRadius ?? 12),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(context, controllers),
          Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child:
                    customSelectWidget ??
                    Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: context.colorScheme.secondary,
                        borderRadius: MyBorderRadius.medium,
                      ),
                    ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                height: pickerHeight,
                width: maxWidth,
                child: Row(
                  children: [
                    for (var i = 0; i < data.length; i++)
                      Expanded(child: _buildList(context, i, controllers)),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                child: IgnorePointer(
                  child: Container(
                    height: _pickerTitleHeight,
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          context.colorScheme.popover,
                          context.colorScheme.popover.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                child: IgnorePointer(
                  child: Container(
                    height: _pickerTitleHeight,
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          context.colorScheme.popover,
                          context.colorScheme.popover.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    List<FixedExtentScrollController> controllers,
  ) {
    return Container(
      padding: EdgeInsetsDirectional.only(
        start: startPadding ?? 12,
        end: endPadding ?? 12,
        top: topPadding ?? 0,
      ),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            width: 0.5,
            color: titleDividerColor ?? context.colorScheme.border,
          ),
        ),
      ),
      height: _getTitleHeight(),
      child: Row(
        children: [
          MyButton(
            type: MyButtonType.ghost,
            text: leadingText ?? MyTranslations.of(context).cancel,
            onTap: () {
              if (onCancel != null) {
                onCancel!([
                  for (var i = 0; i < controllers.length; i++)
                    controllers[i].selectedItem,
                ]);
              } else {
                Navigator.of(context).pop();
              }
            },
          ),
          Expanded(
            child: title == null
                ? const SizedBox.shrink()
                : Center(
                    child: MyText(
                      title,
                      style: centerTextStyle ?? context.textTheme.titleMedium,
                    ),
                  ),
          ),
          MyButton(
            type: MyButtonType.ghost,
            text: trailingText ?? MyTranslations.of(context).confirm,
            textStyle: context.textTheme.titleSmall.copyWith(
              color: context.colorScheme.primary,
            ),
            onTap: () {
              onConfirm?.call([
                for (var i = 0; i < controllers.length; i++)
                  controllers[i].selectedItem,
              ]);
            },
          ),
        ],
      ),
    );
  }

  double _getTitleHeight() => titleHeight ?? _pickerTitleHeight;

  Widget _buildList(
    BuildContext context,
    int position,
    List<FixedExtentScrollController> controllers,
  ) {
    final maxWidth = MediaQuery.of(context).size.width;
    return _PickerColumnSemantics(
      controller: controllers[position],
      items: data[position],
      child: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: ScrollConfiguration(
          behavior: MyNoWaveBehavior(),
          child: ListWheelScrollView.useDelegate(
            itemExtent: pickerHeight / pickerItemCount,
            diameterRatio: 100,
            controller: controllers[position],
            physics: const FixedExtentScrollPhysics(),
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: data[position].length,
              builder: (context, index) {
                return Container(
                  key: UniqueKey(),
                  alignment: Alignment.center,
                  height: pickerHeight / pickerItemCount,
                  width: maxWidth,
                  child: MyPickerItem(
                    colIndex: position,
                    index: index,
                    key: UniqueKey(),
                    itemHeight: pickerHeight / pickerItemCount,
                    content: data[position][index],
                    itemDistanceCalculator: itemDistanceCalculator,
                    fixedExtentScrollController: controllers[position],
                    itemBuilder: itemBuilder,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// A picker whose columns depend on the selection of the previous columns.
///
/// Usually shown with [MyPicker.showMultiLinkedPicker]. Changing a column
/// resets the columns to its right to their first option.
///
/// Screen readers announce each column as an adjustable value (its selected
/// row) that swiping up or down moves by one row.
class MyMultiLinkedPicker extends StatefulWidget {
  /// Creates a [MyMultiLinkedPicker].
  const MyMultiLinkedPicker({
    required this.onConfirm,
    required this.selectedData,
    required this.data,
    required this.columnNum,
    this.title,
    this.onCancel,
    this.pickerHeight = 200,
    this.pickerItemCount = 5,
    this.customSelectWidget,
    this.trailingText,
    this.leadingText,
    this.centerTextStyle,
    this.titleHeight,
    this.topPadding,
    this.startPadding,
    this.endPadding,
    this.titleDividerColor,
    this.backgroundColor,
    this.topRadius,
    this.padding,
    this.itemDistanceCalculator,
    this.itemBuilder,
    super.key,
  });

  /// The title shown between the buttons, or null for none.
  final String? title;

  /// Called with the selected value of each column when confirm is pressed.
  ///
  /// The picker does not close itself.
  final MyMultiPickerCallback? onConfirm;

  /// Called with the selected value of each column when cancel is pressed.
  ///
  /// If null, the picker pops the current route instead.
  final MyMultiPickerCallback? onCancel;

  /// The initially selected value of each column.
  ///
  /// Missing or unknown values fall back to the first option.
  final List selectedData;

  /// The options as a tree.
  ///
  /// The keys are the options of the first column; each value is a map (whose
  /// keys are the next column's options) or a list of options for the last
  /// column.
  final Map data;

  /// The number of columns.
  final int columnNum;

  /// The height of the wheel area in logical pixels. Defaults to 200.
  final double pickerHeight;

  /// The number of rows visible in a column at once. Defaults to 5.
  final int pickerItemCount;

  /// A widget drawn behind the selected row.
  ///
  /// If null, a rounded highlight bar is used.
  final Widget? customSelectWidget;

  /// The text of the confirm button at the end of the header (the
  /// right in LTR, the left in RTL). Defaults to [MyTranslations.confirm].
  final String? trailingText;

  /// The text of the cancel button at the start of the header (the
  /// left in LTR, the right in RTL). Defaults to [MyTranslations.cancel].
  final String? leadingText;

  /// The text style of the [title], or null for the theme's medium title style.
  final TextStyle? centerTextStyle;

  /// The padding around the picker.
  ///
  /// If null, only the bottom safe-area inset is applied.
  final EdgeInsetsGeometry? padding;

  /// The height of the header with the buttons.
  ///
  /// Defaults to 56.
  final double? titleHeight;

  /// The padding above the header buttons. Defaults to 0.
  final double? topPadding;

  /// The padding before the header's leading button (the left in LTR, the
  /// right in RTL). Defaults to 12.
  final double? startPadding;

  /// The padding after the header's trailing button (the right in LTR, the
  /// left in RTL). Defaults to 12.
  final double? endPadding;

  /// The color of the line below the header, or null for the theme's border
  /// color.
  final Color? titleDividerColor;

  /// The background color of the picker, or null for the theme's popover color.
  final Color? backgroundColor;

  /// The radius of the top corners. Defaults to 12.
  final double? topRadius;

  /// Computes the text style of rows from their distance to the selected row.
  final MyItemDistanceCalculator? itemDistanceCalculator;

  /// Builds a custom row; see [MyPickerItemBuilder].
  final MyPickerItemBuilder? itemBuilder;

  @override
  State<StatefulWidget> createState() => _MyMultiLinkedPickerState();
}

class _MyMultiLinkedPickerState extends State<MyMultiLinkedPicker> {
  late MyMultiLinkedPickerModel model;

  double pickerHeight = 0;

  static const _pickerTitleHeight = 56.0;

  @override
  void initState() {
    super.initState();
    pickerHeight = widget.pickerHeight;
    model = MyMultiLinkedPickerModel(
      data: widget.data,
      columnNum: widget.columnNum,
      initialData: widget.selectedData,
    );
  }

  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.of(context).size.width;
    return Container(
      width: maxWidth,
      padding:
          widget.padding ??
          EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? context.colorScheme.popover,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(widget.topRadius ?? 12),
          topRight: Radius.circular(widget.topRadius ?? 12),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(context),
          SizedBox(
            height: widget.pickerHeight,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child:
                      widget.customSelectWidget ??
                      Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: context.colorScheme.secondary,
                          borderRadius: MyBorderRadius.medium,
                        ),
                      ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  height: pickerHeight,
                  width: maxWidth,
                  child: Row(
                    children: [
                      for (var i = 0; i < widget.columnNum; i++)
                        Expanded(child: _buildList(context, i)),
                    ],
                  ),
                ),
                Positioned(
                  top: 0,
                  child: IgnorePointer(
                    child: Container(
                      height: _pickerTitleHeight,
                      width: MediaQuery.of(context).size.width,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            context.colorScheme.popover,
                            context.colorScheme.popover.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  child: IgnorePointer(
                    child: Container(
                      height: _pickerTitleHeight,
                      width: MediaQuery.of(context).size.width,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            context.colorScheme.popover,
                            context.colorScheme.popover.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, int position) {
    final maxWidth = MediaQuery.of(context).size.width;
    return _PickerColumnSemantics(
      controller: model.controllers[position],
      items: [for (final item in model.presentData[position]) item.toString()],
      child: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: ScrollConfiguration(
          behavior: MyNoWaveBehavior(),
          child: ListWheelScrollView.useDelegate(
            itemExtent: pickerHeight / widget.pickerItemCount,
            diameterRatio: 100,
            controller: model.controllers[position],
            physics: const FixedExtentScrollPhysics(),
            onSelectedItemChanged: (index) {
              setState(() {
                // The position parameter indicates the column number
                model.refreshPresentDataAndController(position, index, false);

                // Use dynamic height to force the list component's state to
                // refresh to display updated data. See the link below for details.
                // FIX:https://github.com/flutter/flutter/issues/22999
                pickerHeight = pickerHeight - Random().nextDouble() / 100000000;
              });
            },
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: model.presentData[position].length,
              builder: (context, index) {
                return Container(
                  alignment: Alignment.center,
                  height: pickerHeight / widget.pickerItemCount,
                  width: maxWidth,
                  child: MyPickerItem(
                    colIndex: position,
                    index: index,
                    itemHeight: pickerHeight / widget.pickerItemCount,
                    content: model.presentData[position][index].toString(),
                    fixedExtentScrollController: model.controllers[position],
                    itemDistanceCalculator: widget.itemDistanceCalculator,
                    itemBuilder: widget.itemBuilder,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.only(
        start: widget.startPadding ?? 12,
        end: widget.endPadding ?? 12,
        top: widget.topPadding ?? 0,
      ),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            width: 0.5,
            color: widget.titleDividerColor ?? context.colorScheme.border,
          ),
        ),
      ),
      height: _getTitleHeight() - 0.5,
      child: Row(
        children: [
          MyButton(
            type: MyButtonType.ghost,
            text: widget.leadingText ?? MyTranslations.of(context).cancel,
            onTap: () {
              if (widget.onCancel != null) {
                widget.onCancel!(model.selectedData);
              } else {
                Navigator.of(context).pop();
              }
            },
          ),
          Expanded(
            child: widget.title == null
                ? const SizedBox.shrink()
                : Center(
                    child: MyText(
                      widget.title,
                      style:
                          widget.centerTextStyle ??
                          context.textTheme.titleMedium,
                    ),
                  ),
          ),
          MyButton(
            type: MyButtonType.ghost,
            text: widget.trailingText ?? MyTranslations.of(context).confirm,
            textStyle: context.textTheme.titleSmall.copyWith(
              color: context.colorScheme.primary,
            ),
            onTap: () {
              widget.onConfirm?.call(model.selectedData);
            },
          ),
        ],
      ),
    );
  }

  double _getTitleHeight() => widget.titleHeight ?? _pickerTitleHeight;
}

/// The state behind a [MyMultiLinkedPicker]: the selected values and the
/// options of each column.
class MyMultiLinkedPickerModel {
  /// Creates the model for [columnNum] columns, selecting [initialData] where
  /// it matches the options.
  MyMultiLinkedPickerModel({
    required this.data,
    required this.columnNum,
    required List initialData,
  }) {
    selectedData = [];
    selectedIndexes = [];
    for (var i = 0; i < columnNum; ++i) {
      if (i >= initialData.length) {
        selectedData.add('');
      } else {
        selectedData.add(initialData[i]);
      }
      selectedIndexes.add(0);
    }
    _init(initialData);
  }

  /// The placeholder option of a column that has no options because an earlier
  /// column is not selected.
  static const placeData = '';

  /// The option tree, see [MyMultiLinkedPicker.data].
  late Map data;

  /// The selected row index of each column.
  late List<int> selectedIndexes;

  /// The number of columns.
  late int columnNum;

  /// The selected value of each column.
  late List selectedData;

  /// The scroll controller of each column.
  late List<FixedExtentScrollController> controllers = [];

  /// The options currently shown in each column.
  late List<List> presentData = [];

  /// Disposes the scroll controllers of every column.
  void dispose() {
    for (final controller in controllers) {
      controller.dispose();
    }
  }

  void _init(List initialData) {
    int pIndex;
    controllers.clear();
    presentData.clear();
    for (var i = 0; i < columnNum; ++i) {
      pIndex = 0;
      if (i == 0) {
        pIndex = data.keys.toList().indexOf(selectedData[i]);
        if (pIndex < 0) {
          selectedData[i] = data.keys.first;
          pIndex = 0;
        }
        selectedIndexes[i] = pIndex;
        presentData.add(data.keys.toList());
      } else {
        final dynamic date = findNextData(i);
        if (date is Map) {
          pIndex = date.keys.toList().indexOf(selectedData[i]);
          if (pIndex < 0) {
            selectedData[i] = date.keys.first;
            pIndex = 0;
          }
          presentData.add(date.keys.toList());
        } else if (date is List) {
          pIndex = date.indexOf(selectedData[i]);
          if (pIndex < 0) {
            selectedData[i] = date.first;
            pIndex = 0;
          }
          presentData.add(date);
        } else {
          selectedData[i] = date;
          pIndex = 0;
          presentData.add([date]);
        }
        selectedIndexes[i] = pIndex;
      }
      controllers.add(FixedExtentScrollController(initialItem: pIndex));
    }
  }

  /// Returns what lies below the current selection of the columns before
  /// [position].
  ///
  /// The result is a map or list for column [position], or a list holding
  /// [placeData] if an earlier column has no options.
  dynamic findNextData(int position) {
    dynamic nextData;
    for (var i = 0; i < position; i++) {
      if (i == 0) {
        nextData = data[selectedData[0]];
      } else {
        final dynamic data = nextData[selectedData[i]];
        if (data is Map) {
          nextData = data;
        } else if (data is List) {
          nextData = data;
        } else {
          nextData = [data];
        }
      }
      if (nextData is! Map && (i < position - 1)) {
        return [placeData];
      }
    }
    return nextData;
  }

  /// [position] The column to change
  /// [selectedIndex] The corresponding selected index
  /// [jump] Whether to jump to the item
  void refreshPresentDataAndController(
    int position,
    int selectedIndex,
    bool jump,
  ) {
    final selectValue = presentData[position][selectedIndex];
    selectedData[position] = selectValue;
    selectedIndexes[position] = selectedIndex;
    if (jump) {
      controllers[position].jumpToItem(selectedIndex);
    }
    if (position < columnNum - 1) {
      if (presentData[position].length == 1 &&
          presentData[position].first == placeData) {
        presentData[position + 1] = [placeData];
      } else {
        presentData[position + 1] = findColumnData(position + 1);
      }
      refreshPresentDataAndController(position + 1, 0, true);
    }
  }

  /// Returns the options of column [position] given the selection of the
  /// earlier columns.
  List findColumnData(int position) {
    dynamic nextData;
    for (var i = 0; i < position; i++) {
      if (i == 0) {
        nextData = data[selectedData[0]];
      } else {
        final dynamic data = nextData[selectedData[i]];
        if (data is Map) {
          nextData = data;
        } else if (data is List) {
          nextData = data;
        } else {
          nextData = [data];
        }
      }

      if ((nextData is Map) && (i == position - 1)) {
        return nextData.keys.toList();
      }

      if (nextData is! Map && (i < position - 1)) {
        return [placeData];
      }
    }

    return nextData as List;
  }
}

/// Owns one [FixedExtentScrollController] per column, so they are created
/// once instead of on every build, and disposed with the picker.
class _ScrollControllers extends StatefulWidget {
  const _ScrollControllers({required this.initialItems, required this.builder});

  final List<int> initialItems;
  final Widget Function(List<FixedExtentScrollController> controllers) builder;

  @override
  State<_ScrollControllers> createState() => _ScrollControllersState();
}

class _ScrollControllersState extends State<_ScrollControllers> {
  late List<FixedExtentScrollController> _controllers = _create();

  List<FixedExtentScrollController> _create() => [
    for (final item in widget.initialItems)
      FixedExtentScrollController(initialItem: item),
  ];

  @override
  void didUpdateWidget(_ScrollControllers oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.initialItems, widget.initialItems)) {
      _disposeAll();
      _controllers = _create();
    }
  }

  void _disposeAll() {
    for (final controller in _controllers) {
      controller.dispose();
    }
  }

  @override
  void dispose() {
    _disposeAll();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_controllers);
}

/// Announces a wheel column as one adjustable value: the selected row, which
/// swiping up or down moves to the next or previous row. The rows themselves
/// are not read one by one.
class _PickerColumnSemantics extends StatelessWidget {
  const _PickerColumnSemantics({
    required this.controller,
    required this.items,
    required this.child,
  });

  final FixedExtentScrollController controller;
  final List<String> items;
  final Widget child;

  int get _selected =>
      controller.hasClients ? controller.selectedItem : controller.initialItem;

  void _moveBy(int delta) {
    final next = _selected + delta;
    if (next < 0 || next >= items.length || !controller.hasClients) return;
    unawaited(
      controller.animateToItem(
        next,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final selected = _selected.clamp(
          0,
          items.isEmpty ? 0 : items.length - 1,
        );
        final hasItems = items.isNotEmpty;
        final canIncrease = hasItems && selected < items.length - 1;
        final canDecrease = hasItems && selected > 0;
        return Semantics(
          container: true,
          value: hasItems ? items[selected] : null,
          increasedValue: canIncrease ? items[selected + 1] : null,
          decreasedValue: canDecrease ? items[selected - 1] : null,
          onIncrease: canIncrease ? () => _moveBy(1) : null,
          onDecrease: canDecrease ? () => _moveBy(-1) : null,
          child: ExcludeSemantics(child: child),
        );
      },
      child: child,
    );
  }
}
