import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:nexa_core/nexa_core.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../text/my_text.dart';

/// The shape of a [MyBadge].
enum MyBadgeType {
  /// A small dot without any text.
  redPoint,

  /// A rounded pill (a circle for one character) showing the value.
  message,

  /// A speech-bubble shape showing the value.
  bubble,

  /// A rectangle with rounded corners showing the value.
  square,

  /// A triangular corner ribbon showing the value.
  subscript,
}

/// The corner rounding of a square [MyBadge].
enum MyBadgeBorder {
  /// Corners with a radius of 8.
  large,

  /// Corners with a radius of 2.
  small,
}

/// The size preset of a [MyBadge].
enum MyBadgeSize {
  /// A 20 logical pixel badge with medium label text.
  large,

  /// A 16 logical pixel badge with small label text.
  small,
}

/// A small badge for counts, short messages or status dots.
///
/// [type] selects the shape. The displayed value is [message] when it is not
/// blank, otherwise [count], capped as `maxCount+` once it exceeds [maxCount].
/// When there is no value (no [message] and no [count]) the message, bubble
/// and square types show a plain dot, like [MyBadgeType.redPoint], and the
/// subscript type shows its ribbon without text.
/// Use [MyBadgeWrapper] to attach a badge to another widget.
///
/// ```dart
/// const MyBadge(MyBadgeType.message, count: 120) // shows "99+"
/// ```
class MyBadge extends StatelessWidget {
  /// Creates a badge of the given [type].
  const MyBadge(
    this.type, {
    super.key,
    this.count,
    this.maxCount = 99,
    this.message,
    this.border = MyBadgeBorder.large,
    this.size = MyBadgeSize.small,
    this.color,
    this.textColor,
    this.style,
    this.widthLarge = 32,
    this.widthSmall = 12,
    this.padding,
    this.showZero = true,
    this.semanticsLabel,
  });

  /// The number to display.
  ///
  /// Ignored when [message] is not blank.
  final num? count;

  /// The largest count shown as is.
  ///
  /// A larger [count] is shown as `maxCount+`. A value of 0 or less (or null)
  /// disables the cap.
  final num? maxCount;

  /// The text to display instead of [count].
  final String? message;

  /// The shape of the badge.
  final MyBadgeType type;

  /// The size preset of the badge.
  final MyBadgeSize size;

  /// The corner rounding used by [MyBadgeType.square].
  final MyBadgeBorder border;

  /// The background color; defaults to the theme's destructive color.
  final Color? color;

  /// The color of the text; defaults to the theme's destructive foreground
  /// color.
  final Color? textColor;

  /// The style of the text, merged over the style derived from [size] and
  /// [textColor].
  final TextStyle? style;

  /// The large dimension of the trapezoid clip used by [MyBadgeType.subscript].
  final double widthLarge;

  /// The small dimension of the trapezoid clip used by [MyBadgeType.subscript].
  final double widthSmall;

  /// The padding around the text of [MyBadgeType.subscript].
  final EdgeInsetsGeometry? padding;

  /// Whether a badge whose value is the number 0 is shown.
  ///
  /// Applies to the message, bubble and square types.
  final bool showZero;

  /// What screen readers read for the badge.
  ///
  /// `{count}` is replaced by the shown value, so `'{count} notifications'`
  /// reads "3 notifications" (or "99+ notifications"). Defaults to the shown
  /// value, and to "New" for a dot ([MyBadgeType.redPoint] or a badge without
  /// a value). An empty string hides the badge from screen readers.
  ///
  /// Inside a [MyBadgeWrapper] the label is merged into the wrapped child's,
  /// so an "Inbox" button with a badge reads "Inbox, 3 notifications".
  final String? semanticsLabel;

  double _getBadgeSize() {
    return switch (size) {
      MyBadgeSize.large => 20,
      MyBadgeSize.small => 16,
    };
  }

  TextStyle _getBadgeStyle(BuildContext context) {
    final foreground = textColor ?? context.colorScheme.destructiveForeground;

    return switch (size) {
      MyBadgeSize.large => context.textTheme.labelMedium,
      MyBadgeSize.small => context.textTheme.labelSmall.copyWith(
        fontSize: 10.5,
      ),
    }.copyWith(color: foreground, fontWeight: FontWeight.w500).merge(style);
  }

  bool _isVisible() {
    final value = _getValue();
    try {
      return showZero || double.parse(value) != 0;
    } catch (e) {
      return true;
    }
  }

  String _getValue() {
    if (message.isNotBlank) return message!;
    if (count == null) return '';

    // If count exceeds maxCount, display '${maxCount}+ such as 99+'
    if (maxCount.getOr() > 0 && count.getOr() > maxCount.getOr()) {
      return '$maxCount+';
    } else {
      return '$count';
    }
  }

  /// Whether a message, bubble or square badge is hidden by [showZero].
  bool _isHidden() {
    final hideable =
        type == MyBadgeType.message ||
        type == MyBadgeType.bubble ||
        type == MyBadgeType.square;
    return hideable && _getValue().isNotEmpty && !_isVisible();
  }

  String? _semanticsLabel() {
    final value = _getValue();
    final isDot =
        type == MyBadgeType.redPoint ||
        (value.isEmpty && type != MyBadgeType.subscript);
    final label = semanticsLabel?.replaceAll('{count}', value);
    if (label != null) return label.isEmpty ? null : label;
    if (isDot) return 'New';
    return value.isEmpty ? null : value;
  }

  @override
  Widget build(BuildContext context) {
    final Widget badge = _buildBadge(context);
    final label = _isHidden() ? null : _semanticsLabel();
    if (label == null) return ExcludeSemantics(child: badge);
    // Its own node, so inside a MyBadgeWrapper it is read after the child.
    return Semantics(
      container: true,
      label: label,
      excludeSemantics: true,
      child: badge,
    );
  }

  Widget _buildBadge(BuildContext context) {
    final background = color ?? context.colorScheme.destructive;

    // Sizes to the text (at least the badge size below), so large text
    // grows the badge instead of overflowing it.
    final Widget child = Align(
      widthFactor: 1,
      heightFactor: 1,
      child: MyText(
        _getValue(),
        style: _getBadgeStyle(context),
        textAlign: TextAlign.center,
      ),
    );

    final dot = Container(
      alignment: Alignment.center,
      height: _getBadgeSize() / 2,
      width: _getBadgeSize() / 2,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(_getBadgeSize() / 4),
      ),
    );
    final value = _getValue();
    if (value.isEmpty && type != MyBadgeType.subscript) return dot;

    switch (type) {
      case MyBadgeType.redPoint:
        return dot;
      case MyBadgeType.message:
        return Visibility(
          visible: _isVisible(),
          child: _getValue().length == 1
              ? Container(
                  constraints: BoxConstraints(
                    minHeight: _getBadgeSize(),
                    minWidth: _getBadgeSize(),
                  ),
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(_getBadgeSize() / 2),
                  ),
                  child: child,
                )
              : Container(
                  constraints: BoxConstraints(minHeight: _getBadgeSize()),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(_getBadgeSize() / 2),
                  ),
                  child: child,
                ),
        );
      case MyBadgeType.subscript:
        // The ribbon sits in the top-end corner: top-right in LTR and
        // top-left in RTL.
        final rtl = Directionality.maybeOf(context) == TextDirection.rtl;
        return ClipPath(
          clipper: _TrapezoidPath(widthLarge, widthSmall, mirrored: rtl),
          child: Container(
            alignment: AlignmentDirectional.topEnd,
            color: background,
            height: 32,
            width: 32,
            child: Transform.rotate(
              angle: rtl ? -pi / 4 : pi / 4,
              child: Padding(
                padding:
                    padding ??
                    const EdgeInsetsDirectional.only(start: 4, bottom: 12),
                child: child,
              ),
            ),
          ),
        );
      case MyBadgeType.bubble:
        return Visibility(
          visible: _isVisible(),
          child: Container(
            constraints: const BoxConstraints(minHeight: 16),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: background,
              borderRadius: const BorderRadiusDirectional.only(
                topStart: Radius.circular(10),
                topEnd: Radius.circular(10),
                bottomEnd: Radius.circular(10),
                bottomStart: Radius.circular(1),
              ),
            ),
            child: child,
          ),
        );
      case MyBadgeType.square:
        return Visibility(
          visible: _isVisible(),
          child: IntrinsicWidth(
            child: Container(
              constraints: BoxConstraints(minHeight: _getBadgeSize()),
              padding: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: background,
                borderRadius: border == MyBadgeBorder.large
                    ? BorderRadius.circular(8)
                    : BorderRadius.circular(2),
              ),
              child: child,
            ),
          ),
        );
    }
  }
}

class _TrapezoidPath extends CustomClipper<Path> {
  _TrapezoidPath(this.widthLarge, this.widthSmall, {this.mirrored = false});

  final double widthLarge;
  final double widthSmall;

  /// Whether the trapezoid is mirrored horizontally (for right-to-left).
  final bool mirrored;

  @override
  Path getClip(Size size) {
    double x(double value) => mirrored ? size.width - value : value;
    final path = Path()
      ..moveTo(x(0), 0)
      ..lineTo(x(widthLarge - widthSmall), 0)
      ..lineTo(x(widthLarge), widthSmall)
      ..lineTo(x(widthLarge), widthLarge)
      ..lineTo(x(0), 0);
    return path;
  }

  @override
  bool shouldReclip(_TrapezoidPath oldClipper) =>
      oldClipper.widthLarge != widthLarge ||
      oldClipper.widthSmall != widthSmall ||
      oldClipper.mirrored != mirrored;
}

/// Overlays an optional [MyBadge] on a [child].
///
/// When [badge] is null only [child] is built. The badge is positioned with
/// [top], [end], [start] and [bottom] relative to the child's stack. [start]
/// and [end] follow the ambient [Directionality]: in right-to-left layouts
/// [end] measures from the left edge.
class MyBadgeWrapper extends StatelessWidget {
  /// Creates a wrapper that overlays [badge] on [child].
  const MyBadgeWrapper({
    required this.child,
    this.badge,
    super.key,
    this.top,
    this.end,
    this.start,
    this.bottom,
    this.height,
    this.width,
    this.mergeSemantics = true,
  });

  /// Whether the badge's label is merged into [child]'s semantics node, so
  /// both are read together (for example "Inbox, 3 notifications, button").
  ///
  /// Turn it off when [child] holds several separate controls.
  final bool mergeSemantics;

  /// The widget the badge is attached to.
  final Widget child;

  /// The badge to overlay, or null to show only [child].
  final MyBadge? badge;

  /// The offsets of the badge from the edges of the stack.
  ///
  /// [start] and [end] are measured from the reading-start and reading-end
  /// edges.
  final double? top, end, start, bottom, height, width;

  @override
  Widget build(BuildContext context) {
    if (badge == null) return child;

    final stack = Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        PositionedDirectional(
          top: top,
          end: end,
          start: start,
          bottom: bottom,
          child: badge!,
        ),
      ],
    );

    final Widget sized = height != null || width != null
        ? SizedBox(height: height, width: width, child: stack)
        : stack;

    return mergeSemantics ? MergeSemantics(child: sized) : sized;
  }
}

/// Describes whether and where to show a badge on another widget.
///
/// Used by components that can display a badge, such as navigation items.
class MyBadgeConfig {
  /// Creates a badge configuration.
  ///
  /// [badge] defaults to a red point.
  const MyBadgeConfig({this.enabled = true, this.top, this.end, MyBadge? badge})
    : badge = badge ?? const MyBadge(MyBadgeType.redPoint);

  /// Whether the badge is shown.
  final bool enabled;

  /// The distance from the top edge of the host widget.
  final double? top;

  /// The distance from the reading-end edge of the host widget (the right
  /// edge in left-to-right layouts, the left edge in right-to-left layouts).
  final double? end;

  /// The badge to show.
  final MyBadge badge;
}
