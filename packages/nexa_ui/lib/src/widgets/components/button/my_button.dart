import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_core/nexa_core.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../../../utilities/my_platform.dart';
import '../../common/a11y.dart';
import '../../common/my_decorator.dart';
import '../../common/my_gesture_detector.dart';
import '../../form/focusable.dart';
import '../../packages/gap/src/widgets/gap.dart';
import '../text/my_text.dart';
import './my_button_style.dart';

/// The size preset of a [MyButton].
enum MyButtonSize {
  /// A 48 logical pixel high button.
  extraLarge,

  /// A 40 logical pixel high button.
  large,

  /// A 36 logical pixel high button.
  medium,

  /// A 32 logical pixel high button.
  small,

  /// A 28 logical pixel high button.
  extraSmall,
}

/// The visual variant of a [MyButton].
enum MyButtonType {
  /// A solid button in the primary color.
  primary,

  /// A solid button in the secondary color.
  secondary,

  /// A solid button in the destructive color, for dangerous actions.
  destructive,

  /// A transparent button with a border.
  outline,

  /// A transparent button that gains a background on hover and press.
  ghost,

  /// A button without background or border whose label highlights on hover.
  text,

  /// A button that looks like a link and is underlined on hover.
  link,
}

/// The outline and proportions of a [MyButton].
enum MyButtonShape {
  /// A rectangle with medium rounded corners.
  rectangle,

  /// A rectangle with fully rounded ends (a pill).
  round,

  /// An equal-sided button with medium rounded corners.
  square,

  /// An equal-sided button with fully rounded corners.
  circle,

  /// A button without rounded corners whose content is centered.
  filled,
}

/// Where the icon of a [MyButton] is placed relative to its text.
///
/// The values follow the reading direction: in a right-to-left
/// [Directionality] the start is on the right.
enum MyButtonIconPosition {
  /// Before the text (on the left in LTR, on the right in RTL).
  start,

  /// After the text (on the right in LTR, on the left in RTL).
  end,
}

/// A button with a text label and/or icon, available in several visual
/// variants, sizes and shapes.
///
/// Choose the look with [type], [size] and [shape]; show a label with [text] or
/// a custom [child], optionally with an [icon]. The button is disabled when
/// [enabled] is false. The button reports taps through [onTap] and supports
/// keyboard activation with Enter and Space.
///
/// Screen readers announce it as a button, disabled when [enabled] is false.
/// An icon-only button needs a [semanticLabel]. On touch platforms the tap
/// area grows to at least 48x48 logical pixels around the painted button (see
/// [tapTargetSize]).
///
/// ```dart
/// MyButton(
///   text: 'Save',
///   icon: Icons.save,
///   type: MyButtonType.primary,
///   onTap: () {},
/// )
/// ```
class MyButton extends StatefulWidget {
  /// Creates a button.
  const MyButton({
    super.key,
    this.text,
    this.child,
    this.enabled = true,
    this.isExpanded = false,
    this.isFloating = false,
    this.size = MyButtonSize.medium,
    this.type = MyButtonType.primary,
    this.shape = MyButtonShape.rectangle,
    this.style,
    this.textStyle,
    this.gradient,
    this.shadows,
    this.focus = const MyFocusableParams(),
    this.onTap,
    this.onLongPress,
    this.icon,
    this.iconWidget,
    this.iconTextSpacing,
    this.iconPosition = MyButtonIconPosition.start,
    this.width,
    this.height,
    this.margin,
    this.padding,
    this.semanticLabel,
    this.tapTargetSize,
  });

  /// The label read by screen readers instead of [text].
  ///
  /// Required for an icon-only button, which otherwise has no accessible name.
  /// The icon itself is never read.
  final String? semanticLabel;

  /// Whether the tap area grows to at least 48x48 logical pixels
  /// ([kMinInteractiveDimension]) around the painted button.
  ///
  /// [MaterialTapTargetSize.padded] adds the space around the button, which
  /// takes it in the layout; [MaterialTapTargetSize.shrinkWrap] keeps the tap
  /// area to the painted size, for dense layouts. Defaults to the ambient
  /// [ThemeData.materialTapTargetSize]: padded on Android, iOS and Fuchsia,
  /// shrink-wrapped on desktop.
  final MaterialTapTargetSize? tapTargetSize;

  /// Whether the button reacts to taps and focus.
  ///
  /// A disabled button is drawn in its disabled style.
  final bool enabled;

  /// A custom widget shown instead of [text] and the icon.
  final Widget? child;

  /// The label of the button.
  final String? text;

  /// The width of the button.
  ///
  /// When null the button sizes itself to its content, except for the square
  /// and
  /// circle shapes which use a width equal to their height for the given
  /// [size].
  final double? width;

  /// The height of the button; defaults to a value depending on [size].
  ///
  /// The default height is a minimum, so the button grows with large text; a
  /// given height is fixed.
  final double? height;

  /// The size preset, which sets the default height, padding and text style.
  final MyButtonSize size;

  /// The visual variant of the button.
  final MyButtonType type;

  /// The outline and proportions of the button.
  final MyButtonShape shape;

  /// Builds the style of the button from its current widget states.
  ///
  /// When set, it replaces the style that [type] would produce.
  final Transformer<Set<WidgetState>, MyButtonStyle>? style;

  /// The text style of [text]; defaults to a style depending on [size] and the
  /// button's style.
  final TextStyle? textStyle;

  /// The shadows drawn below the button.
  ///
  /// Defaults to a large shadow when [isFloating] is true and none otherwise.
  final List<BoxShadow>? shadows;

  /// A gradient painted over the background color of the button.
  final Gradient? gradient;

  /// Called when the button is tapped or activated with the Enter key.
  ///
  /// The button does not react to taps when null.
  final VoidCallback? onTap;

  /// Called when the button is long-pressed.
  final VoidCallback? onLongPress;

  /// An icon shown next to [text], sized according to [size].
  ///
  /// Mirrored in RTL when its [IconData.matchTextDirection] is true (as
  /// [Icon] does). Lucide icons do not set it: for a directional Lucide icon
  /// (an arrow or chevron), pick the icon by direction or pass a mirrored
  /// [iconWidget].
  ///
  /// Ignored when [child] or [iconWidget] is set.
  final IconData? icon;

  /// A custom widget shown as the icon, taking precedence over [icon].
  final Widget? iconWidget;

  /// The space between the icon and [text]; defaults to 8.
  final double? iconTextSpacing;

  /// Whether the icon is shown before or after [text], in reading order.
  final MyButtonIconPosition? iconPosition;

  /// The padding between the button's edge and its content.
  ///
  /// Defaults to a value depending on [size] and [shape].
  final EdgeInsetsGeometry? padding;

  /// The space around the button.
  ///
  /// Defaults to 16 on the left and right when [isExpanded] is true and none
  /// otherwise.
  final EdgeInsetsGeometry? margin;

  /// Whether the button fills the available width, centering its content.
  final bool isExpanded;

  /// Whether the button is drawn with a shadow, as a floating button.
  final bool isFloating;

  /// Focus behavior of the button, such as autofocus, the focus node and the
  /// tap feedback.
  final MyFocusableParams focus;

  @override
  State<StatefulWidget> createState() => _MyButtonState();
}

class _MyButtonState extends State<MyButton> {
  late WidgetStatesController _state;
  FocusNode? _focusNode;

  FocusNode get focusNode => widget.focus.focusNode ?? _focusNode!;

  @override
  void initState() {
    super.initState();
    _state = WidgetStatesController();
    if (widget.focus.focusNode == null) _focusNode = FocusNode();
    _state.update(WidgetState.disabled, !widget.enabled);
    focusNode.addListener(onFocusChange);
    _updateParams();
  }

  @override
  void didUpdateWidget(covariant MyButton oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.enabled != widget.enabled) {
      _state.update(WidgetState.disabled, !widget.enabled);
    }

    if (oldWidget.focus.focusNode != widget.focus.focusNode) {
      final FocusNode oldNode = oldWidget.focus.focusNode ?? _focusNode!;
      oldNode.removeListener(onFocusChange);
      if (widget.focus.focusNode == null) {
        _focusNode ??= FocusNode();
      } else {
        _focusNode?.dispose();
        _focusNode = null;
      }
      focusNode.addListener(onFocusChange);
      _state.update(WidgetState.focused, focusNode.hasFocus);
    }
    _updateParams();
  }

  @override
  void dispose() {
    focusNode.removeListener(onFocusChange);
    _state.dispose();
    _focusNode?.dispose();
    _focusNode = null;
    super.dispose();
  }

  void onFocusChange() {
    _state.update(WidgetState.focused, focusNode.hasFocus);
  }

  static Future<void> feedbackForTap(BuildContext context) async {
    context.findRenderObject()!.sendSemanticsEvent(const TapSemanticEvent());
    if (MyPlatform.isMobile) {
      return SystemSound.play(SystemSoundType.click);
    }
    return Future<void>.value();
  }

  double? _width;
  double? _height;
  EdgeInsetsGeometry? _margin;
  Alignment? _alignment;
  double? _iconSize;

  void _updateParams() {
    _width = _getWidth();
    _height = _getHeight();
    _margin = _getMargin();

    _alignment = widget.shape == MyButtonShape.filled || widget.isExpanded
        ? Alignment.center
        : null;

    if (widget.icon != null) _iconSize = _getIconSize();
  }

  void _onTap() {
    if (!widget.enabled) return;
    widget.onTap?.call();
    if (widget.focus.enableFeedback) unawaited(feedbackForTap(context));
  }

  @override
  Widget build(BuildContext context) {
    final padTarget = padsTapTarget(context, widget.tapTargetSize);
    // Merged, so the flags, label and actions form one node. It sits above
    // the CallbackShortcuts focus: below it, a button smaller than its
    // parent's clip (a shrink-wrapped field suffix scrolled to the edge)
    // was left in the tree as an invisible node.
    return MergeSemantics(
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.enter): _onTap,
          const SingleActivator(LogicalKeyboardKey.space): _onTap,
        },
        child: ValueListenableBuilder(
          valueListenable: _state,
          builder: (context, states, _) {
            final enabled = !states.contains(WidgetState.disabled);

            final MyButtonStyle style =
                widget.style?.call(states) ?? _generateInnerStyle(states);

            final Widget display = ExcludeSemantics(
              // A semanticLabel replaces the text, so it is not read twice.
              excluding: widget.semanticLabel != null,
              child: Container(
                width: _width,
                height: widget.height,
                // The default height is a minimum, so large text is not clipped.
                constraints: widget.height == null
                    ? BoxConstraints(minHeight: _height!)
                    : null,
                alignment: _alignment,
                padding: _getPadding(style),
                decoration: BoxDecoration(
                  color: style.backgroundColor,
                  border: _getBorder(context, style),
                  borderRadius: style.radius ?? _getRadius(style),
                  gradient: widget.gradient,
                  boxShadow:
                      widget.shadows ??
                      (widget.isFloating ? MyBoxShadows.lg2 : null),
                ),
                child: widget.child ?? _getChild(style),
              ),
            );

            if (!widget.enabled) {
              // Same footprint as the enabled button, so toggling enabled does
              // not move the layout.
              return Semantics(
                button: true,
                container: true,
                enabled: false,
                label: widget.semanticLabel,
                child: Padding(
                  padding: _margin ?? EdgeInsets.zero,
                  child: MyMinTapTarget(enabled: padTarget, child: display),
                ),
              );
            }

            return Semantics(
              button: true,
              container: true,
              focusable: enabled,
              enabled: enabled,
              label: widget.semanticLabel,
              child: MyGestureDetector(
                behavior: HitTestBehavior.opaque,
                cursor: _getCursor(states),
                onTap: widget.onTap != null ? _onTap : null,
                onLongPress: widget.onLongPress,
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
                child: Padding(
                  padding: _margin ?? EdgeInsets.zero,
                  child: MyMinTapTarget(
                    enabled: padTarget,
                    child: MyFocusable(
                      params: widget.focus.copyWith(focusNode: focusNode),
                      builder: (_, focused, child) => MyDecorator(
                        focused: focused,
                        radius: _getRadius(style),
                        child: child,
                      ),
                      child: display,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Border? _getBorder(BuildContext context, MyButtonStyle style) {
    if (style.borderWidth != null && style.borderWidth != 0) {
      return Border.all(
        color: style.borderColor ?? context.colorScheme.border,
        width: style.borderWidth!,
      );
    }
    return null;
  }

  Widget _getChild(MyButtonStyle style) {
    final icon = getIcon(style);

    if (widget.text == null && icon == null) return const SizedBox.shrink();

    final children = <Widget>[];

    if (icon != null && widget.iconPosition == MyButtonIconPosition.start) {
      children.add(icon);
    }

    if (widget.text != null) {
      final text = MyText(
        widget.text,
        style: widget.textStyle ?? _getTextStyle(style),
      );
      // Flexible, so large text wraps inside a bounded button instead of
      // overflowing it (loose, so an unbounded button still sizes to it).
      children.add(Flexible(child: text));
    }

    if (icon != null && widget.iconPosition == MyButtonIconPosition.end) {
      children.add(icon);
    }

    if (children.length == 2) {
      children.insert(1, MyGap(widget.iconTextSpacing ?? 8));
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: children,
    );
  }

  Widget? getIcon(MyButtonStyle style) {
    // The icon is decoration: the button is named by its text or
    // semanticLabel, and a glyph would be read as a private-use character.
    final icon = _getIcon(style);
    return icon == null ? null : ExcludeSemantics(child: icon);
  }

  Widget? _getIcon(MyButtonStyle style) {
    if (widget.iconWidget != null) {
      return widget.iconWidget;
    }
    if (widget.icon != null) {
      // The glyph is drawn as text, which ignores IconData.matchTextDirection;
      // mirror it here like Icon does.
      final mirror =
          widget.icon!.matchTextDirection &&
          Directionality.maybeOf(context) == TextDirection.rtl;
      final glyph = RichText(
        overflow: TextOverflow.visible,
        text: TextSpan(
          text: String.fromCharCode(widget.icon!.codePoint),
          style: TextStyle(
            inherit: false,
            color: style.textColor,
            height: 1,
            fontSize: _iconSize,
            fontFamily: widget.icon!.fontFamily,
            package: widget.icon!.fontPackage,
          ),
        ),
      );
      return mirror ? Transform.flip(flipX: true, child: glyph) : glyph;
    }
    return null;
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

  TextStyle _getTextStyle(MyButtonStyle style) {
    return switch (widget.size) {
      MyButtonSize.extraLarge => context.textTheme.bodyLarge,
      MyButtonSize.large => context.textTheme.bodyLarge,
      MyButtonSize.medium => context.textTheme.bodyMedium,
      MyButtonSize.small => context.textTheme.bodyMedium,
      MyButtonSize.extraSmall => context.textTheme.bodySmall,
    }.copyWith(
      color: style.textColor ?? context.colorScheme.foreground,
      decoration: style.decoration,
      decorationColor: style.textColor ?? context.colorScheme.foreground,
    );
  }

  double? _getWidth() {
    if (widget.width != null) return widget.width;

    if (!widget.isExpanded &&
        (widget.shape == MyButtonShape.square ||
            widget.shape == MyButtonShape.circle)) {
      return switch (widget.size) {
        MyButtonSize.extraLarge => 48,
        MyButtonSize.large => 40,
        MyButtonSize.medium => 36,
        MyButtonSize.small => 32,
        MyButtonSize.extraSmall => 28,
      };
    }
    return null;
  }

  double _getHeight() {
    if (widget.height != null) return widget.height!;

    return switch (widget.size) {
      MyButtonSize.extraLarge => 48,
      MyButtonSize.large => 40,
      MyButtonSize.medium => 36,
      MyButtonSize.small => 32,
      MyButtonSize.extraSmall => 28,
    };
  }

  double _getIconSize() {
    return switch (widget.size) {
      MyButtonSize.extraLarge => 24,
      MyButtonSize.large => 20,
      MyButtonSize.medium => 18,
      MyButtonSize.small => 18,
      MyButtonSize.extraSmall => 14,
    };
  }

  EdgeInsetsGeometry? _getMargin() {
    if (widget.margin != null) return widget.margin;

    return widget.isExpanded
        ? const EdgeInsets.symmetric(horizontal: 16)
        : null;
  }

  EdgeInsetsGeometry? _getPadding(MyButtonStyle style) {
    if (widget.padding != null) return widget.padding;

    final equalSide =
        widget.shape == MyButtonShape.square ||
        widget.shape == MyButtonShape.circle;

    double horizontalPadding;
    double verticalPadding;

    switch (widget.size) {
      case MyButtonSize.extraLarge:
        horizontalPadding = equalSide ? 12 : 20;
        verticalPadding = 12;
      case MyButtonSize.large:
        horizontalPadding = equalSide ? 10 : 16;
        verticalPadding = equalSide ? 10 : 8;
      case MyButtonSize.medium:
        horizontalPadding = equalSide ? 8 : 14;
        verticalPadding = equalSide ? 8 : 6;
      case MyButtonSize.small:
        horizontalPadding = equalSide ? 7 : 12;
        verticalPadding = equalSide ? 7 : 5;
      case MyButtonSize.extraSmall:
        horizontalPadding = equalSide ? 5 : 8;
        verticalPadding = equalSide ? 5 : 3;
    }

    if (style.borderWidth != null && style.borderWidth != 0) {
      horizontalPadding = horizontalPadding - style.borderWidth!;
      verticalPadding = verticalPadding - style.borderWidth!;

      if (horizontalPadding < 0) horizontalPadding = 0;

      if (verticalPadding < 0) verticalPadding = 0;
    }

    return EdgeInsets.symmetric(
      horizontal: horizontalPadding,
      vertical: verticalPadding,
    );
  }

  BorderRadius _getRadius(MyButtonStyle style) {
    return style.radius ??
        switch (widget.shape) {
          MyButtonShape.rectangle ||
          MyButtonShape.square => MyBorderRadius.medium,
          MyButtonShape.round || MyButtonShape.circle => MyBorderRadius.round,
          MyButtonShape.filled => BorderRadius.zero,
        };
  }

  MyButtonStyle _generateInnerStyle(Set<WidgetState> states) {
    switch (widget.type) {
      case MyButtonType.primary:
        return MyButtonStyle.primary(context, states);
      case MyButtonType.secondary:
        return MyButtonStyle.secondary(context, states);
      case MyButtonType.destructive:
        return MyButtonStyle.destructive(context, states);
      case MyButtonType.outline:
        return MyButtonStyle.outline(context, states);
      case MyButtonType.ghost:
        return MyButtonStyle.ghost(context, states);
      case MyButtonType.text:
        return MyButtonStyle.text(context, states);
      case MyButtonType.link:
        return MyButtonStyle.link(context, states);
    }
  }
}
