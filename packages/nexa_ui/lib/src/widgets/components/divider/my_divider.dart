library;

import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../text/my_text.dart';
part 'dashed_line.dart';
part 'wavy_divider.dart';

/// Where the text or widget of a [MyDivider] sits along the line.
enum MyTextAlignment {
  /// The content sits at the start of the line: the reading start when
  /// horizontal (the left in left-to-right layouts, the right in right-to-left
  /// layouts), the top when vertical.
  start,

  /// The content sits in the middle of the line.
  center,

  /// The content sits at the end of the line: the reading end when
  /// horizontal, the bottom when vertical.
  end,
}

/// The line style of a [MyDivider].
enum MyDividerType {
  /// A continuous line.
  solid,

  /// A line of short dots, 2 pixels long with 2 pixels between them.
  dotted,

  /// A line of dashes, 8 pixels long with 3 pixels between them by default.
  dashed,

  /// A wavy line.
  wavy,
}

/// A horizontal or vertical divider line, optionally with text or a widget.
///
/// When [text] or [widget] is given it is shown on the line, positioned by
/// [alignment]. The line style is chosen with [type].
///
/// ```dart
/// const MyDivider(text: 'OR', type: MyDividerType.dashed)
/// ```
class MyDivider extends StatelessWidget {
  /// Creates a [MyDivider].
  const MyDivider({
    super.key,
    this.thickness,
    this.width,
    this.height,
    this.color,
    this.margin,
    this.text,
    this.textStyle,
    this.widget,
    this.gap,
    this.hideLine = false,
    this.type = MyDividerType.solid,
    this.alignment = MyTextAlignment.center,
    this.direction = Axis.horizontal,
    this.dashLength,
    this.dashSpace,
    this.waveLength,
    this.waveHeight,
  });

  /// The color of the line, defaults to the theme border color.
  final Color? color;

  /// Where the [text] or [widget] sits along the line, defaults to centered.
  final MyTextAlignment alignment;

  /// The style of the line, defaults to [MyDividerType.solid].
  final MyDividerType type;

  /// The space around the divider.
  final EdgeInsetsGeometry? margin;

  /// Gap between the divider and the middle surrounding content.
  final EdgeInsetsGeometry? gap;

  /// The thickness of the line, defaults to 0.75.
  final double? thickness;

  /// The length of a horizontal dotted, dashed or wavy line.
  ///
  /// Ignored by solid lines.
  final double? width;

  /// The length of a vertical line.
  ///
  /// A horizontal dotted or dashed line uses it as its height.
  final double? height;

  /// The text shown on the line, ignored when [widget] is set.
  final String? text;

  /// The style of [text], defaults to the small body style in the muted color.
  final TextStyle? textStyle;

  /// A widget shown on the line instead of [text].
  final Widget? widget;

  /// Whether the line is hidden so only the [text] or [widget] is shown.
  final bool hideLine;

  /// The direction of the line, defaults to [Axis.horizontal].
  final Axis direction;

  /// The length of each dash of a dashed line, defaults to 8.
  final double? dashLength;

  /// The space between dashes of a dashed line, defaults to 3.
  final double? dashSpace;

  /// The length of one wave of a wavy line, defaults to 20.
  final double? waveLength;

  /// The height of a wavy line, defaults to 6.
  final double? waveHeight;

  @override
  Widget build(BuildContext context) {
    if (widget == null && text == null) return _buildLine(context);

    if (hideLine) {
      return Container(
        width: direction == Axis.horizontal ? height : thickness,
        height: direction == Axis.horizontal ? thickness : height,
        margin: margin,
        child: _buildMiddleWidget(context),
      );
    }

    // Handle vertical divider with text or widget
    if (direction == Axis.vertical) {
      return _buildVerticalDividerWithContent(context);
    }

    return _buildDivider(context);
  }

  Widget _buildVerticalDividerWithContent(BuildContext context) {
    final gap = this.gap ?? const EdgeInsets.only(top: 8, bottom: 8);

    final Widget middle = Padding(
      padding: gap,
      child: RotatedBox(
        quarterTurns: widget == null ? 3 : 0,
        child: _buildMiddleWidget(context),
      ),
    );

    switch (alignment) {
      case MyTextAlignment.start:
        // For vertical, "start" means content at the top
        return Column(
          children: [
            _buildLine(context, fixedLength: 16),
            middle,
            Expanded(child: Center(child: _buildLine(context))),
          ],
        );
      case MyTextAlignment.center:
        return Column(
          children: [
            Expanded(child: Center(child: _buildLine(context))),
            middle,
            Expanded(child: Center(child: _buildLine(context))),
          ],
        );
      case MyTextAlignment.end:
        // For vertical, "end" means content at the bottom
        return Column(
          children: [
            Expanded(child: Center(child: _buildLine(context))),
            middle,
            _buildLine(context, fixedLength: 16),
          ],
        );
    }
  }

  Widget _buildDivider(BuildContext context) {
    final gap = this.gap ?? const EdgeInsets.symmetric(horizontal: 8);

    // Rows follow the ambient Directionality, so start/end mirror in
    // right-to-left layouts.
    final Row? row;

    switch (alignment) {
      case MyTextAlignment.start:
        row = Row(
          children: [
            _buildLine(context, fixedLength: 16),
            Padding(padding: gap, child: _buildMiddleWidget(context)),
            Expanded(child: Center(child: _buildLine(context))),
          ],
        );
      case MyTextAlignment.center:
        row = Row(
          children: [
            Expanded(child: Center(child: _buildLine(context))),
            Padding(padding: gap, child: _buildMiddleWidget(context)),
            Expanded(child: Center(child: _buildLine(context))),
          ],
        );
      case MyTextAlignment.end:
        row = Row(
          children: [
            Expanded(child: Center(child: _buildLine(context))),
            Padding(padding: gap, child: _buildMiddleWidget(context)),
            _buildLine(context, fixedLength: 16),
          ],
        );
    }

    return Container(margin: margin, child: row);
  }

  Widget _buildLine(BuildContext context, {double? fixedLength}) {
    final lineColor = color ?? context.colorScheme.border;
    final horizontal = direction == Axis.horizontal;
    final lineThickness = thickness ?? 0.75;
    final lineLength = fixedLength ?? (horizontal ? null : height);

    switch (type) {
      case MyDividerType.solid:
        return Container(
          width: horizontal ? lineLength : lineThickness,
          height: horizontal ? lineThickness : lineLength ?? double.maxFinite,
          margin: margin,
          color: lineColor,
        );
      case MyDividerType.dotted:
        return Padding(
          padding: margin ?? EdgeInsets.zero,
          child: _DashedLine(
            width: fixedLength ?? width,
            height: horizontal ? height : fixedLength ?? height,
            thickness: lineThickness,
            dashLength: 2,
            dashSpace: 2,
            color: lineColor,
            direction: direction,
          ),
        );
      case MyDividerType.dashed:
        return Padding(
          padding: margin ?? EdgeInsets.zero,
          child: _DashedLine(
            width: fixedLength ?? width,
            height: horizontal ? height : fixedLength ?? height,
            thickness: lineThickness,
            dashLength: dashLength ?? 8,
            dashSpace: dashSpace ?? 3,
            color: lineColor,
            direction: direction,
          ),
        );
      case MyDividerType.wavy:
        return Padding(
          padding: margin ?? EdgeInsets.zero,
          child: _WavyDivider(
            color: lineColor,
            length: horizontal
                ? lineLength ?? width ?? double.infinity
                : fixedLength ?? height,
            thickness: lineThickness,
            direction: direction,
            waveLength: waveLength ?? 20,
            waveHeight: waveHeight ?? 6,
          ),
        );
    }
  }

  Widget _buildMiddleWidget(BuildContext context) {
    return widget ??
        MyText(
          text,
          style:
              textStyle ??
              context.textTheme.bodySmall.copyWith(
                color: context.colorScheme.mutedForeground,
              ),
        );
  }
}
