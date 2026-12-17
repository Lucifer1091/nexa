import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_core/nexa_core.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../../common/my_decorator.dart';
import '../../common/my_gesture_detector.dart';
import '../../form/focusable.dart';
import '../../packages/gap/src/widgets/gap.dart';
import '../swipe_cell/my_swipe_cell_inherited.dart';
import '../text/my_text.dart';
import './my_cell_inherited.dart';
import './my_cell_style.dart';

/// The vertical alignment of the parts of a [MyCell].
enum MyCellAlignment {
  /// Aligned to the top.
  top,

  /// Centered vertically.
  middle,

  /// Aligned to the bottom.
  bottom,
}

/// A list row showing a title with optional description, icons, image and note.
///
/// The row is laid out as [image] or [imageWidget], then [leadingIcon], the
/// [title] with its [description], and finally the [note], [trailingIcon] and
/// [arrow] at the end. Give it [onTap] to make it tappable. Place cells in a
/// [MyCellGroup] to share a style and separators.
///
/// A tappable cell is announced as one button (its texts merged into the
/// label; the icons and chevron are not read), can be focused with the
/// keyboard and activated with Enter or Space. A cell without [onTap] is
/// plain content.
///
/// ```dart
/// MyCell(
///   title: 'Notifications',
///   description: 'Push and email',
///   arrow: true,
///   onTap: (cell) {},
/// )
/// ```
class MyCell extends StatefulWidget {
  /// Creates a cell.
  const MyCell({
    super.key,
    this.align = MyCellAlignment.middle,
    this.arrow = false,
    this.bordered = true,
    this.required = false,
    this.description,
    this.descriptionWidget,
    this.hover = true,
    this.image,
    this.imageSize,
    this.imageRadius = 50,
    this.imageWidget,
    this.leadingIcon,
    this.leadingIconWidget,
    this.note,
    this.noteWidget,
    this.title,
    this.titleWidget,
    this.onTap,
    this.onLongPress,
    this.style,
    this.trailingIcon,
    this.trailingIconWidget,
    this.enabled = true,
    this.showBottomBorder = false,
    this.height,
  });

  /// How the image, content and trailing parts are aligned vertically.
  ///
  /// Defaults to centered when null.
  final MyCellAlignment? align;

  /// Whether a chevron is shown at the end of the row.
  ///
  /// The chevron points towards the reading end, so it is mirrored in RTL.
  final bool? arrow;

  /// Whether a separator is drawn below this cell inside a [MyCellGroup].
  ///
  /// Defaults to true when null.
  final bool? bordered;

  /// Secondary text shown below the title.
  ///
  /// Ignored when [descriptionWidget] is set.
  final String? description;

  /// A custom widget shown below the title instead of [description].
  final Widget? descriptionWidget;

  /// Whether the background changes while the cell is hovered or pressed.
  final bool hover;

  /// An image shown at the start of the row, clipped with [imageRadius].
  ///
  /// Ignored when [imageWidget] is set.
  final ImageProvider? image;

  /// The width and height of [image]; defaults to 48.
  final double? imageSize;

  /// The corner radius of [image]; defaults to 50, which makes it circular.
  final double? imageRadius;

  /// A custom widget shown at the start of the row instead of [image].
  final Widget? imageWidget;

  /// An icon shown before the title (at the reading start), using the
  /// style's [MyCellStyle.leadingIconColor].
  ///
  /// Ignored when [leadingIconWidget] is set.
  final IconData? leadingIcon;

  /// A custom widget shown before the title instead of [leadingIcon].
  final Widget? leadingIconWidget;

  /// Text shown at the end of the row, before the trailing icon.
  ///
  /// Ignored when [noteWidget] is set.
  final String? note;

  /// A custom widget shown at the end of the row instead of [note].
  final Widget? noteWidget;

  /// Whether a red asterisk is shown after the title.
  final bool? required;

  /// An icon shown at the end of the row (the left in RTL), using the style's
  /// [MyCellStyle.trailingIconColor].
  ///
  /// Ignored when [trailingIconWidget] is set.
  final IconData? trailingIcon;

  /// A custom widget shown at the end of the row instead of [trailingIcon].
  final Widget? trailingIconWidget;

  /// The main text of the cell.
  ///
  /// Ignored when [titleWidget] is set.
  final String? title;

  /// A custom widget shown as the title instead of [title].
  final Widget? titleWidget;

  /// Called with this cell when it is tapped.
  ///
  /// Not called when the cell is not [enabled]. The cell is not tappable when
  /// null.
  final ValueChanged<MyCell>? onTap;

  /// Called with this cell when it is long-pressed.
  ///
  /// Not called when the cell is not [enabled].
  final ValueChanged<MyCell>? onLongPress;

  /// The style of the cell.
  ///
  /// Defaults to the style of the enclosing [MyCellGroup], or else the theme's
  /// default cell style.
  final MyCellStyle? style;

  /// Whether the cell reacts to taps, hovering and long presses.
  final bool enabled;

  /// Whether a border is drawn along the bottom edge of the cell itself.
  final bool? showBottomBorder;

  /// The minimum height of the cell; when null the cell sizes itself to its
  /// content.
  ///
  /// The cell grows past it when its content needs more room, for example
  /// with large text.
  final double? height;

  @override
  State<MyCell> createState() => _MyCellState();
}

class _MyCellState extends State<MyCell> {
  late WidgetStatesController _state;

  @override
  void initState() {
    super.initState();
    _state = WidgetStatesController();
    _state.update(WidgetState.disabled, !widget.enabled);
  }

  @override
  void didUpdateWidget(covariant MyCell oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.enabled != widget.enabled) {
      _state.update(WidgetState.disabled, !widget.enabled);
    }
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _state,
      builder: (context, states, _) {
        final pressed = states.contains(WidgetState.pressed);
        final hovered = states.contains(WidgetState.hovered);
        final enabled = !states.contains(WidgetState.disabled);

        final canHover = widget.hover;

        final style =
            widget.style ??
            MyCellInherited.of(context)?.style ??
            MyCellStyle.style(context);

        final crossAxisAlignment = _getAlign();
        final color = !enabled
            ? context.colorScheme.muted.withValues(alpha: 0)
            : !canHover || !hovered && !pressed
            ? style.backgroundColor
            : style.hoverColor;

        Border? border;
        if (widget.showBottomBorder!) {
          border = Border(
            bottom: BorderSide(
              color: style.borderedColor ?? context.colorScheme.border,
            ),
          );
        }

        final tappable = widget.onTap != null;
        void handleTap() {
          if (widget.enabled) widget.onTap!(widget);
          MySwipeCellInherited.of(context)?.onTap();
        }

        Widget content = Container(
          constraints: widget.height == null
              ? null
              : BoxConstraints(minHeight: widget.height!),
          padding: style.padding,
          decoration: BoxDecoration(color: color, border: border),
          // A disabled cell fades its content (not its divider), so it reads
          // as disabled on any colour scheme.
          child: enabled
              ? _buildRow(style, crossAxisAlignment)
              : Opacity(
                  opacity: 0.5,
                  child: _buildRow(style, crossAxisAlignment),
                ),
        );

        if (tappable && enabled) {
          content = CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.enter): handleTap,
              const SingleActivator(LogicalKeyboardKey.space): handleTap,
            },
            child: MyFocusable(
              builder: (context, focused, child) =>
                  MyDecorator(focused: focused, child: child),
              child: content,
            ),
          );
        }

        return Semantics(
          container: true,
          button: tappable,
          enabled: tappable ? enabled : null,
          child: MyGestureDetector(
            behavior: HitTestBehavior.opaque,
            // A cell without onTap still tracks presses for its hover color,
            // but has no action for screen readers.
            excludeFromSemantics: !tappable && widget.onLongPress == null,
            cursor: _getCursor(states),
            onTap: tappable ? handleTap : null,
            onLongPress: widget.onLongPress != null
                ? () {
                    if (widget.enabled) widget.onLongPress!(widget);
                  }
                : null,
            onHover: (bool value) {
              _state.update(WidgetState.hovered, value);
            },
            onTapDown: (TapDownDetails details) {
              _state.update(WidgetState.pressed, true);
            },
            onTapUp: (TapUpDetails details) {
              _state.update(WidgetState.pressed, false);
            },
            onTapCancel: () {
              _state.update(WidgetState.pressed, false);
            },
            child: content,
          ),
        );
      },
    );
  }

  Widget _buildRow(MyCellStyle style, CrossAxisAlignment crossAxisAlignment) {
    return Row(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        ..._getImage(),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.leadingIcon != null ||
                  widget.leadingIconWidget != null) ...[
                widget.leadingIconWidget ??
                    Icon(
                      widget.leadingIcon,
                      size: 24,
                      color: style.leadingIconColor,
                    ),
                const MyGap(12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (widget.titleWidget != null)
                          Flexible(child: widget.titleWidget!)
                        else if (widget.title.isNotBlank)
                          Flexible(
                            child: MyText(
                              widget.title,
                              style: style.titleStyle,
                            ),
                          ),
                        if (widget.required ?? false)
                          MyText(' *', style: style.requiredStyle),
                      ],
                    ),
                    if ((widget.titleWidget != null || widget.title != null) &&
                        (widget.descriptionWidget != null ||
                            widget.description.isNotBlank))
                      const MyGap(4),
                    if (widget.descriptionWidget != null)
                      widget.descriptionWidget!
                    else if (widget.description.isNotBlank)
                      MyText(widget.description, style: style.descriptionStyle),
                  ],
                ),
              ),
            ],
          ),
        ),
        Wrap(
          spacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (widget.noteWidget != null)
              widget.noteWidget!
            else if (widget.note.isNotBlank)
              MyText(widget.note, style: style.noteStyle),
            if (widget.trailingIconWidget != null)
              widget.trailingIconWidget!
            else if (widget.trailingIcon != null)
              Icon(
                widget.trailingIcon,
                size: 24,
                color: style.trailingIconColor,
              ),
            if (widget.arrow ?? false)
              // chevron_right sets matchTextDirection, so it
              // points left in RTL.
              ExcludeSemantics(
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 24,
                  color: style.arrowColor,
                ),
              ),
          ],
        ),
      ],
    );
  }

  MouseCursor _getCursor(Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) {
      return SystemMouseCursors.forbidden;
    }
    if (states.contains(WidgetState.pressed)) {
      return SystemMouseCursors.click;
    }
    if (states.contains(WidgetState.hovered)) {
      return SystemMouseCursors.click;
    }
    return SystemMouseCursors.basic;
  }

  CrossAxisAlignment _getAlign() {
    switch (widget.align) {
      case MyCellAlignment.top:
        return CrossAxisAlignment.start;
      case MyCellAlignment.middle:
        return CrossAxisAlignment.center;
      case MyCellAlignment.bottom:
        return CrossAxisAlignment.end;
      case null:
        return CrossAxisAlignment.center;
    }
  }

  List<Widget> _getImage() {
    final imageSize = widget.imageSize ?? 48;
    final list = <Widget>[];

    if (widget.imageWidget != null) {
      list.add(widget.imageWidget!);
    } else if (widget.image != null) {
      list.add(
        ClipRRect(
          borderRadius: BorderRadius.circular(widget.imageRadius ?? 50),
          child: Image(
            image: widget.image!,
            width: imageSize,
            height: imageSize,
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    if (list.isEmpty) return list;

    list.add(const SizedBox(width: 12));
    return list;
  }
}
