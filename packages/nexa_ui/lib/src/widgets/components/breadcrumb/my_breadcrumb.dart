import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../../common/portal.dart';
import '../button/my_button.dart';
import '../button/my_button_style.dart';
import '../popover/popover.dart';
import '../text/my_text.dart';

/// A navigation trail that shows the path to the current page.
///
/// The [children] are laid out in a [Wrap] with a [separator] between them. All
/// but the last child use [textStyle]; the last one represents the current page
/// and uses [currentTextStyle].
///
/// ```dart
/// MyBreadcrumb(
///   children: [
///     MyBreadcrumbLink(text: 'Home', onTap: () {}),
///     MyBreadcrumbLink(text: 'Library', onTap: () {}),
///     const Text('Data'),
///   ],
/// )
/// ```
class MyBreadcrumb extends StatelessWidget {
  /// Creates a breadcrumb trail from [children].
  const MyBreadcrumb({
    required this.children,
    super.key,
    this.separator,
    this.spacing = 8,
    this.runSpacing,
    this.alignment = WrapAlignment.start,
    this.crossAxisAlignment = WrapCrossAlignment.center,
    this.textDirection,
    this.verticalDirection = VerticalDirection.down,
    this.textStyle,
    this.currentTextStyle,
    this.separatorColor,
  });

  /// A separator showing a chevron icon.
  static const Widget arrowSeparator = MyBreadcrumbSeparator();

  /// A separator showing a slash.
  static const Widget slashSeparator = MyBreadcrumbSeparator.slash();

  /// The items of the trail, from the root to the current page.
  ///
  /// Nothing is built when empty.
  final List<Widget> children;

  /// The widget placed between two items; defaults to [arrowSeparator].
  final Widget? separator;

  /// The horizontal space on each side of a separator.
  ///
  /// Also the vertical space between wrapped lines unless [runSpacing] is set.
  final double spacing;

  /// The vertical space between lines when the trail wraps.
  ///
  /// Defaults to [spacing].
  final double? runSpacing;

  /// How the items are aligned along the main axis of the [Wrap].
  final WrapAlignment alignment;

  /// How the items are aligned within each line of the [Wrap].
  final WrapCrossAlignment crossAxisAlignment;

  /// The direction in which the items are laid out; defaults to the ambient
  /// direction.
  ///
  /// In right-to-left the trail runs from the right and the chevron
  /// separators point left.
  final TextDirection? textDirection;

  /// The direction in which wrapped lines are stacked.
  final VerticalDirection verticalDirection;

  /// The text style of all items except the last.
  ///
  /// Defaults to the small body style in the muted foreground color.
  final TextStyle? textStyle;

  /// The text style of the last item, which represents the current page.
  ///
  /// Defaults to the small body style in the foreground color.
  final TextStyle? currentTextStyle;

  /// The color of the separators; defaults to the muted foreground color.
  final Color? separatorColor;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();

    final effectiveTextStyle =
        textStyle ??
        context.textTheme.bodySmall.copyWith(
          color: context.colorScheme.mutedForeground,
        );
    final effectiveCurrentTextStyle =
        currentTextStyle ??
        context.textTheme.bodySmall.copyWith(
          color: context.colorScheme.foreground,
        );
    final effectiveSeparatorColor =
        separatorColor ?? context.colorScheme.mutedForeground;
    final effectiveSeparator = separator ?? arrowSeparator;

    final Widget trail = Wrap(
      alignment: alignment,
      crossAxisAlignment: crossAxisAlignment,
      spacing: 0,
      runSpacing: runSpacing ?? spacing,
      textDirection: textDirection,
      verticalDirection: verticalDirection,
      children: [
        for (var index = 0; index < children.length; index++)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: DefaultTextStyle.merge(
                  style: index == children.length - 1
                      ? effectiveCurrentTextStyle
                      : effectiveTextStyle,
                  child: children[index],
                ),
              ),
              if (index < children.length - 1)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: spacing),
                  child: IconTheme.merge(
                    data: IconThemeData(color: effectiveSeparatorColor),
                    child: DefaultTextStyle.merge(
                      style: effectiveTextStyle.copyWith(
                        color: effectiveSeparatorColor,
                      ),
                      child: effectiveSeparator,
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
    // The items, separators and the separator's mirroring all follow
    // [textDirection] when it is given.
    final TextDirection? direction = textDirection;
    if (direction == null) return trail;
    return Directionality(textDirection: direction, child: trail);
  }
}

/// A tappable item of a [MyBreadcrumb], rendered as a compact [MyButton].
///
/// Provide either [child] or [text], but not both.
class MyBreadcrumbLink extends StatefulWidget {
  /// Creates a breadcrumb link showing either [child] or [text].
  const MyBreadcrumbLink({
    super.key,
    this.child,
    this.text,
    this.onTap,
    this.enabled = true,
    this.normalColor,
    this.hoverColor,
    this.textStyle,
    this.type = MyButtonType.link,
  }) : assert(
         (child != null) ^ (text != null),
         'Provide either child or text, but not both.',
       );

  /// A custom widget to show; mutually exclusive with [text].
  final Widget? child;

  /// The label to show; mutually exclusive with [child].
  final String? text;

  /// Called when the link is tapped.
  final VoidCallback? onTap;

  /// Whether the link responds to taps.
  final bool enabled;

  /// The color of the text (and of icons in [child]) in its normal state.
  ///
  /// Defaults to the color of the button [type]. It takes precedence over a
  /// color set in [textStyle].
  final Color? normalColor;

  /// The color of the text (and of icons in [child]) while the pointer
  /// hovers the link.
  ///
  /// Defaults to [normalColor], or to the hover color of the button [type].
  final Color? hoverColor;

  /// The text style of [text].
  final TextStyle? textStyle;

  /// The type of the underlying button; defaults to [MyButtonType.link].
  final MyButtonType type;

  @override
  State<MyBreadcrumbLink> createState() => _MyBreadcrumbLinkState();
}

class _MyBreadcrumbLinkState extends State<MyBreadcrumbLink> {
  bool _hovered = false;

  MyButtonStyle _baseStyle(Set<WidgetState> states) {
    return switch (widget.type) {
      MyButtonType.primary => MyButtonStyle.primary(context, states),
      MyButtonType.secondary => MyButtonStyle.secondary(context, states),
      MyButtonType.destructive => MyButtonStyle.destructive(context, states),
      MyButtonType.outline => MyButtonStyle.outline(context, states),
      MyButtonType.ghost => MyButtonStyle.ghost(context, states),
      MyButtonType.text => MyButtonStyle.text(context, states),
      MyButtonType.link => MyButtonStyle.link(context, states),
    };
  }

  @override
  Widget build(BuildContext context) {
    final Color? color;
    if (!widget.enabled) {
      color = null;
    } else if (_hovered) {
      color = widget.hoverColor ?? widget.normalColor;
    } else {
      color = widget.normalColor;
    }

    Widget? child = widget.child;
    if (child != null && color != null) {
      child = IconTheme.merge(
        data: IconThemeData(color: color),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: color),
          child: child,
        ),
      );
    }

    final button = MyButton(
      height: 16,
      enabled: widget.enabled,
      type: widget.type,
      padding: EdgeInsets.zero,
      size: MyButtonSize.extraSmall,
      style: color == null
          ? null
          : (states) => _baseStyle(states)..textColor = color,
      textStyle: color == null
          ? widget.textStyle
          : widget.textStyle?.copyWith(color: color, decorationColor: color),
      onTap: widget.onTap,
      text: widget.text,
      child: child,
    );

    if (widget.normalColor == null && widget.hoverColor == null) return button;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: button,
    );
  }
}

/// A separator between two items of a [MyBreadcrumb].
///
/// Shows an icon (a chevron by default) or, with [MyBreadcrumbSeparator.slash],
/// a slash character.
///
/// The icon points along the reading direction: under a right-to-left
/// [Directionality] it is mirrored, so the default chevron points left.
/// An [IconData] whose `matchTextDirection` is true is mirrored by [Icon]
/// itself.
class MyBreadcrumbSeparator extends StatelessWidget {
  /// Creates a separator showing [icon].
  const MyBreadcrumbSeparator({
    super.key,
    this.icon = LucideIcons.chevronRight,
    this.size = 14,
    this.color,
  }) : slash = null;

  /// Creates a separator showing a slash character.
  const MyBreadcrumbSeparator.slash({super.key, this.size = 14, this.color})
    : icon = null,
      slash = '/';

  /// The icon to show; null for the slash variant.
  final IconData? icon;

  /// The character to show instead of an icon; null for the icon variant.
  final String? slash;

  /// The size of the icon; only used by the icon variant.
  final double? size;

  /// The color of the separator; defaults to the ambient icon color.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? IconTheme.of(context).color;

    if (slash != null) {
      return MyText(
        slash!,
        style: context.textTheme.bodySmall.copyWith(color: effectiveColor),
      );
    }

    final Widget iconWidget = Icon(icon, size: size, color: effectiveColor);
    if (Directionality.of(context) == TextDirection.rtl &&
        !(icon?.matchTextDirection ?? false)) {
      return Transform.flip(flipX: true, child: iconWidget);
    }
    return iconWidget;
  }
}

/// An ellipsis icon that stands for collapsed items of a [MyBreadcrumb].
///
/// Usually used as the child of a [MyBreadcrumbDropdown].
class MyBreadcrumbEllipsis extends StatelessWidget {
  /// Creates an ellipsis icon.
  const MyBreadcrumbEllipsis({super.key, this.size = 16, this.color});

  /// The size of the icon.
  final double? size;

  /// The color of the icon; defaults to the muted foreground color.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Icon(
      LucideIcons.ellipsis,
      size: size,
      color: color ?? context.colorScheme.mutedForeground,
    );
  }
}

/// A breadcrumb item that opens a popover menu of [items] when tapped.
///
/// The [child] is shown as the trigger, followed by a chevron that rotates
/// while
/// the menu is open.
class MyBreadcrumbDropdown extends StatefulWidget {
  /// Creates a dropdown item with the given trigger [child] and menu [items].
  const MyBreadcrumbDropdown({
    required this.child,
    required this.items,
    super.key,
    this.controller,
    this.anchor,
    this.padding,
    this.showDropdownArrow = true,
  });

  /// The trigger content, such as a [MyBreadcrumbEllipsis] or a label.
  final Widget child;

  /// The widgets shown in the popover, typically [MyBreadcrumbMenuItem]s.
  final List<Widget> items;

  /// Controls and reports whether the popover is open.
  ///
  /// When null the dropdown manages its own controller.
  final MyPopoverController? controller;

  /// Where the popover is placed relative to the trigger.
  ///
  /// Defaults to just below the trigger, aligned to its reading-start edge
  /// (the left in a left-to-right layout, the right in right-to-left).
  final MyAnchorBase? anchor;

  /// The padding inside the popover; defaults to 4 on all sides.
  final EdgeInsetsGeometry? padding;

  /// Whether a chevron is shown after [child].
  final bool showDropdownArrow;

  @override
  State<MyBreadcrumbDropdown> createState() => _MyBreadcrumbDropdownState();
}

class _MyBreadcrumbDropdownState extends State<MyBreadcrumbDropdown> {
  MyPopoverController? _controller;

  MyPopoverController get _effectiveController =>
      widget.controller ?? _controller!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _controller = MyPopoverController();
    }
    _effectiveController.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(covariant MyBreadcrumbDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _controller)?.removeListener(
        _handleControllerChanged,
      );
      if (widget.controller == null && oldWidget.controller != null) {
        _controller = MyPopoverController();
      } else if (widget.controller != null) {
        _controller?.dispose();
        _controller = null;
      }
      _effectiveController.addListener(_handleControllerChanged);
    }
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_handleControllerChanged);
    _controller?.dispose();
    super.dispose();
  }

  void _handleControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final controller = _effectiveController;
    final color = controller.isOpen
        ? context.colorScheme.foreground
        : context.colorScheme.mutedForeground;

    return MyPopover(
      controller: controller,
      // By default the menu hangs from the reading-start edge of the item.
      anchor:
          widget.anchor ??
          (Directionality.of(context) == TextDirection.rtl
              ? const MyAnchorAuto(
                  offset: Offset(0, 4),
                  targetAnchor: Alignment.bottomRight,
                  followerAnchor: Alignment.topRight,
                )
              : const MyAnchorAuto(
                  offset: Offset(0, 4),
                  targetAnchor: Alignment.bottomLeft,
                  followerAnchor: Alignment.topLeft,
                )),
      padding: widget.padding ?? const EdgeInsets.all(4),
      popover: (context) => IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: widget.items,
        ),
      ),
      child: MyBreadcrumbLink(
        normalColor: color,
        hoverColor: context.colorScheme.foreground,
        onTap: controller.toggle,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            widget.child,
            if (widget.showDropdownArrow) ...[
              const SizedBox(width: 4),
              AnimatedRotation(
                turns: controller.isOpen ? 0.5 : 0,
                duration: const Duration(milliseconds: 150),
                child: Icon(LucideIcons.chevronDown, size: 14, color: color),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A row inside the popover of a [MyBreadcrumbDropdown].
///
/// Provide either [child] or [text], but not both.
class MyBreadcrumbMenuItem extends StatelessWidget {
  /// Creates a menu item showing either [child] or [text].
  const MyBreadcrumbMenuItem({
    super.key,
    this.child,
    this.text,
    this.onTap,
    this.padding,
    this.textStyle,
  }) : assert(
         (child != null) ^ (text != null),
         'Provide either child or text, but not both.',
       );

  /// A custom widget to show; mutually exclusive with [text].
  final Widget? child;

  /// The label to show; mutually exclusive with [child].
  final String? text;

  /// Called when the item is tapped.
  final VoidCallback? onTap;

  /// The padding inside the item; defaults to 12 horizontally and 8 vertically.
  final EdgeInsetsGeometry? padding;

  /// The text style of the item.
  ///
  /// Defaults to the small body style in the popover foreground color.
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    return MyButton(
      type: MyButtonType.ghost,
      size: MyButtonSize.small,
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      onTap: onTap,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: DefaultTextStyle.merge(
          style:
              textStyle ??
              context.textTheme.bodySmall.copyWith(
                color: context.colorScheme.popoverForeground,
              ),
          child: child ?? MyText(text!),
        ),
      ),
    );
  }
}
