import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../text/my_text.dart';

/// Builds a custom row for a picker column.
///
/// Returns null to use the default text row. [content] is the text of the row,
/// [colIndex] and [index] are its column and row, and [distance] is how many
/// rows it is from the selected row (0 when centered). [itemDistanceCalculator]
/// computes the default style for that distance.
typedef MyPickerItemBuilder = Widget? Function(
  /// Context
  BuildContext context,

  /// Text content
  String content,

  /// Column number
  int colIndex,

  /// Row number
  int index,

  /// Calculate font color, transparency, thickness based on distance
  MyItemDistanceCalculator itemDistanceCalculator,

  /// The distance of the subitem from the center at this time
  double distance,
);

/// All selector subcomponents
class MyPickerItem extends StatefulWidget {
  /// Creates a picker row that shows [content].
  const MyPickerItem({
    required this.fixedExtentScrollController,
    required this.colIndex,
    required this.index,
    required this.content,
    required this.itemHeight,
    this.itemDistanceCalculator,
    this.itemBuilder,
    super.key,
  });

  /// The text of the row.
  final String content;

  /// The scroll controller of the column the row belongs to.
  ///
  /// The row listens to it to update its style while scrolling.
  final FixedExtentScrollController fixedExtentScrollController;

  /// The index of the column the row belongs to.
  final int colIndex;

  /// The index of the row within its column.
  final int index;

  /// The height of the row in logical pixels.
  final double itemHeight;

  /// Computes the style of the row from its distance to the selected row.
  ///
  /// If null, a default [MyItemDistanceCalculator] is used.
  final MyItemDistanceCalculator? itemDistanceCalculator;

  /// Builds the row instead of the default text.
  ///
  /// If it returns null, the default text is shown.
  final MyPickerItemBuilder? itemBuilder;

  @override
  State<MyPickerItem> createState() => _MyPickerItemState();
}

class _MyPickerItemState extends State<MyPickerItem> {
  /// The child item listens to scrolling to refresh its own color
  VoidCallback? listener;
  MyItemDistanceCalculator? _itemDistanceCalculator;

  @override
  void initState() {
    super.initState();
    listener = () => setState(() {});
    _itemDistanceCalculator = widget.itemDistanceCalculator;

    /// Sub-item registration scrolling monitor
    widget.fixedExtentScrollController.addListener(listener!);
  }

  @override
  void didUpdateWidget(covariant MyPickerItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The picker may replace (and dispose) the column's controller: follow the
    // new one instead of keeping a listener on the old one.
    if (oldWidget.fixedExtentScrollController !=
        widget.fixedExtentScrollController) {
      oldWidget.fixedExtentScrollController.removeListener(listener!);
      widget.fixedExtentScrollController.addListener(listener!);
    }
    if (oldWidget.itemDistanceCalculator != widget.itemDistanceCalculator) {
      _itemDistanceCalculator = widget.itemDistanceCalculator;
    }
  }

  @override
  Widget build(BuildContext context) {
    /// The distance of the child item from the center at this time
    /// Do not use widget.fixedExtentScrollController.selectedItem
    /// The selectedItem will report an error because minScrollExtent is empty at the beginning
    final distance =
        (widget.fixedExtentScrollController.offset / widget.itemHeight -
                widget.index)
            .abs();

    _itemDistanceCalculator ??= MyItemDistanceCalculator();

    return widget.itemBuilder?.call(
          context,
          widget.content,
          widget.colIndex,
          widget.index,
          _itemDistanceCalculator!,
          distance,
        ) ??
        MyText(
          widget.content,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: _itemDistanceCalculator!.calculateFontWeight(
              context,
              distance,
            ),
            fontSize: _itemDistanceCalculator!.calculateFont(context, distance),
            color: _itemDistanceCalculator!.calculateColor(context, distance),
          ),
        );
  }

  @override
  void dispose() {
    /// Complete monitoring cancellation before destruction
    widget.fixedExtentScrollController.removeListener(listener!);
    super.dispose();
  }
}

/// Computes the text style of a picker row from its distance to the selected
/// row.
///
/// The distance is measured in rows, so 0 is the selected row. Subclass it to
/// change the look of unselected rows.
class MyItemDistanceCalculator {
  /// Creates a calculator with the default style.
  MyItemDistanceCalculator();

  /// Returns the text color for a row at [distance] rows from the center.
  ///
  /// The selected row (distance below 0.5) is fully opaque, others are half
  /// transparent.
  Color calculateColor(BuildContext context, double distance) {
    /// Linear interpolation
    if (distance < 0.5) {
      return context.colorScheme.popoverForeground;
    } else {
      return context.colorScheme.popoverForeground.withValues(alpha: 0.5);
    }
  }

  /// Returns the font weight for a row at [distance] rows from the center.
  ///
  /// The selected row (distance below 0.5) is semi-bold, others are regular.
  FontWeight calculateFontWeight(BuildContext context, double distance) {
    if (distance < 0.5) {
      return FontWeight.w600;
    } else {
      return FontWeight.w400;
    }
  }

  /// Returns the font size for a row at [distance] rows from the center.
  ///
  /// The default is the theme's large body size, independent of [distance].
  double calculateFont(BuildContext context, double distance) {
    return context.textTheme.bodyLarge.fontSize ?? 14;
  }
}
