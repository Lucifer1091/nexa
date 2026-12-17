import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:nexa_core/nexa_core.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../text/my_text.dart';
import './my_swipe_cell_inherited.dart';
import './my_swipe_cell_panel.dart';

/// A button inside a [MySwipeCellPanel], showing an icon, a label or a custom
/// widget.
///
/// At least one of [icon] and [label] must be given. Tapping the action calls
/// [onPressed] and then closes the panel if [autoClose] is true, unless the
/// action has a confirmation (see [MySwipeCellPanel.confirms]).
class MySwipeCellAction extends StatelessWidget {
  /// Creates a [MySwipeCellAction].
  const MySwipeCellAction({
    super.key,
    this.flex = 1,
    this.backgroundColor,
    this.autoClose = true,
    this.onPressed,
    this.icon,
    this.iconColor,
    this.iconSize = 18,
    this.spacing = 2,
    this.label,
    this.labelStyle,
    this.direction = Axis.horizontal,
    this.confirmIndex,
    this.builder,
    this.semanticLabel,
  }) : assert((flex ?? 1) > 0, 'flex must be greater than 0'),
       assert(icon != null || label != null, 'icon or label must not be null');

  /// Width ratio, default is 1, invalid under [MySwipeCellPanel.confirms]
  /// (missing occupies the entire [MySwipeCellPanel] width)
  final int? flex;

  /// The background color of the action.
  final Color? backgroundColor;

  /// Whether the panel is closed after the action is tapped; defaults to true.
  final bool? autoClose;

  /// Called when the action is tapped.
  final void Function(BuildContext context)? onPressed;

  /// An icon shown before the label.
  final IconData? icon;

  /// The color of the icon.
  ///
  /// Defaults to the color of [labelStyle], or white.
  final Color? iconColor;

  /// The size of the icon; defaults to 18.
  final double? iconSize;

  /// The space between the icon and the label along [direction]; defaults
  /// to 2.
  final double? spacing;

  /// The text shown on the action, ellipsized to one line.
  ///
  /// Drawn in the color of [labelStyle], or white.
  final String? label;

  /// The text style of the label; defaults to the theme's `labelMedium` style.
  final TextStyle? labelStyle;

  /// Whether the icon and the label are laid out in a row
  /// ([Axis.horizontal], the default) or a column ([Axis.vertical]).
  final Axis? direction;

  /// The indexes of the [MySwipeCellPanel.children] whose tap shows this
  /// action as a confirmation.
  ///
  /// Only used for actions in [MySwipeCellPanel.confirms].
  final List<int>? confirmIndex;

  /// Builds a widget that replaces the default icon and label content,
  /// including the background color.
  final WidgetBuilder? builder;

  /// The name screen readers announce for this action.
  ///
  /// Defaults to [label]. Give one for an icon-only action, or when
  /// [builder] draws content without text. The cell also offers the action
  /// as a custom accessibility action under this name, so it can be used
  /// without swiping.
  final String? semanticLabel;

  /// The name of the action for accessibility services: [semanticLabel],
  /// else [label].
  String? get effectiveSemanticLabel => semanticLabel ?? label;

  @override
  Widget build(BuildContext context) {
    final style = context.textTheme.labelMedium;

    final children = <Widget>[
      if (icon != null)
        Icon(
          icon,
          size: iconSize ?? 18,
          color: iconColor ?? labelStyle?.color ?? Colors.white,
        ),

      if (icon != null && label != null)
        if (direction == Axis.vertical)
          SizedBox(height: spacing ?? 2)
        else
          SizedBox(width: spacing ?? 2),

      if (label != null)
        Flexible(
          child: MyText(
            label,
            textColor: labelStyle?.color ?? Colors.white,
            style: labelStyle ?? style,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
    ];

    final Color background = builder == null
        ? (backgroundColor ?? Colors.transparent)
        : Colors.transparent;
    final Color focusColor = labelStyle?.color ?? Colors.white;
    // A focusable, keyboard-activatable button: Enter and Space trigger it,
    // and a keyboard focus ring is drawn inside its bounds.
    final child = Semantics(
      container: true,
      button: true,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: Material(
        type: builder == null ? MaterialType.canvas : MaterialType.transparency,
        color: background,
        child: InkWell(
          onTap: () => _handleTap(context),
          focusColor: focusColor.withValues(alpha: 0.24),
          // Keep the original look: no ripple or press highlight.
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          child:
              builder?.call(context) ??
              SizedBox(
                width: double.infinity,
                height: double.infinity,
                child: Flex(
                  mainAxisAlignment: MainAxisAlignment.center,
                  direction: direction ?? Axis.horizontal,
                  children: children,
                ),
              ),
        ),
      ),
    );

    return confirmIndex.isNotBlank
        ? child
        : Expanded(flex: flex ?? 1, child: child);
  }

  void _handleTap(BuildContext context) {
    final swipeInherited = MySwipeCellInherited.of(context)!;
    final openConfirm = swipeInherited.onAction(this);

    if (openConfirm) return;

    onPressed?.call(context);

    if (autoClose ?? true) {
      unawaited(
        swipeInherited.controller.close(duration: swipeInherited.duration),
      );
    }
  }
}
