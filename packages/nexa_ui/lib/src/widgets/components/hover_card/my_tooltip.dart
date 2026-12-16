import 'package:material_ui/material_ui.dart';

import '../../../extensions/context/index.dart';

/// A themed tooltip that is shown when [child] is tapped or long pressed.
///
/// Wraps the Flutter [Tooltip] with the popover colors of the theme. Provide
/// either [message] or [richMessage].
///
/// ```dart
/// const MyTooltip(message: 'Delete', child: Icon(Icons.delete))
/// ```
class MyTooltip extends StatelessWidget {
  /// Creates a [MyTooltip] for [child].
  const MyTooltip({
    required this.child,
    super.key,
    this.message,
    this.richMessage,
    this.height,
    this.padding,
    this.margin,
    this.verticalOffset,
    this.preferBelow,
    this.excludeFromSemantics,
    this.decoration,
    this.textStyle,
    this.textAlign,
    this.waitDuration,
    this.showDuration,
    this.constraints,
    this.cursor,
  });

  /// The widget the tooltip is attached to.
  final Widget child;

  /// The plain text of the tooltip, ignored when [richMessage] is set.
  final String? message;

  /// The styled text of the tooltip, which takes precedence over [message].
  final InlineSpan? richMessage;

  /// The minimum height of the tooltip.
  ///
  /// When [constraints] is also given, it replaces their minimum height.
  final double? height;

  /// The padding inside the tooltip, defaults to 12 horizontally and 8
  /// vertically.
  final EdgeInsetsGeometry? padding;

  /// The space around the tooltip.
  final EdgeInsetsGeometry? margin;

  /// The distance between [child] and the tooltip.
  final double? verticalOffset;

  /// Whether the tooltip is placed below [child] when there is room.
  final bool? preferBelow;

  /// Whether the tooltip message is excluded from the semantics tree.
  final bool? excludeFromSemantics;

  /// The decoration of the tooltip.
  ///
  /// Defaults to a bordered box in the popover color.
  final Decoration? decoration;

  /// The text style of the message, defaults to the small body style.
  final TextStyle? textStyle;

  /// The alignment of the message text.
  final TextAlign? textAlign;

  /// How long the pointer must hover before the tooltip appears.
  final Duration? waitDuration;

  /// How long the tooltip stays visible, defaults to 4 seconds.
  final Duration? showDuration;

  /// The size constraints of the tooltip.
  final BoxConstraints? constraints;

  /// The mouse cursor shown over [child].
  final MouseCursor? cursor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      key: key,
      message: richMessage == null ? message ?? '' : null,
      richMessage: richMessage,
      constraints: height == null
          ? constraints
          : (constraints ?? const BoxConstraints()).copyWith(minHeight: height),
      mouseCursor: cursor,
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      margin: margin,
      verticalOffset: verticalOffset,
      preferBelow: preferBelow,
      excludeFromSemantics: excludeFromSemantics,
      decoration:
          decoration ??
          BoxDecoration(
            color: context.colorScheme.popover,
            border: Border.all(color: context.colorScheme.border),
            // The sharper corner is at the top start, mirrored in
            // right-to-left.
            borderRadius: const BorderRadiusDirectional.only(
              topStart: Radius.circular(4),
              topEnd: Radius.circular(12),
              bottomStart: Radius.circular(12),
              bottomEnd: Radius.circular(12),
            ),
          ),
      textStyle:
          textStyle ??
          context.textTheme.bodySmall.copyWith(
            color: context.colorScheme.popoverForeground,
          ),
      textAlign: textAlign,
      waitDuration: waitDuration,
      showDuration: showDuration ?? const Duration(seconds: 4),
      triggerMode: TooltipTriggerMode.tap,
      child: child,
    );
  }
}
