import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../../common/a11y.dart';
import '../../common/my_decorator.dart';
import '../../common/my_disabled.dart';
import '../../common/my_gesture_detector.dart';
import '../../form/focusable.dart';
import '../../packages/gap/src/widgets/gap.dart';
import '../divider/my_divider.dart';
import '../radio/my_radio.dart';
import '../text/my_text.dart';
import './my_check_box_group.dart';

part 'my_check_icon.dart';

/// The shape of the indicator of a [MyCheckbox].
enum MyCheckboxShape {
  /// A circular indicator.
  circle,

  /// A rounded-square indicator.
  square,

  /// A bare check mark without a box.
  check,
}

/// Where the content of a [MyCheckbox] is placed relative to its indicator.
///
/// The values follow the reading direction: in a right-to-left
/// [Directionality] the start is on the right.
enum MyContentDirection {
  /// The content is at the start and the indicator at the end (content on the
  /// left in LTR, on the right in RTL).
  start,

  /// The indicator is at the start and the content at the end (indicator on
  /// the left in LTR, on the right in RTL).
  end,
}

/// The size preset of a [MyCheckbox].
enum MyCheckboxSize {
  /// A 24 logical pixel indicator with larger vertical padding.
  large,

  /// A 20 logical pixel indicator.
  small,
}

/// Signature of a function that builds the indicator of a [MyCheckbox].
///
/// [checked] is the current value; a null result hides the indicator.
typedef MyIconBuilder = Widget? Function(BuildContext context, bool? checked);

/// Signature of a function that builds the content of a [MyCheckbox].
///
/// [checked] is the current value and [content] the checkbox's title.
typedef MyContentBuilder = Widget Function(
  BuildContext context,
  bool? checked,
  String? content,
);

/// A checkbox with an optional title and subtitle.
///
/// It can be used on its own, or inside a [MyCheckboxGroup] when it has an
/// [id]. The indicator is customized with [shape], [size] and the color
/// properties; [cardMode] draws it as a selectable card instead.
///
/// Screen readers read the whole row as one checkbox: checked, unchecked or
/// mixed (with [tristate]), labelled by its title and subtitle. It can be
/// focused and toggled with Enter or Space.
///
/// ```dart
/// MyCheckbox(
///   title: 'Accept terms',
///   checked: accepted,
///   onChanged: (value) => setState(() => accepted = value ?? false),
/// )
/// ```
class MyCheckbox extends StatefulWidget {
  /// Creates a checkbox.
  const MyCheckbox({
    this.id,
    super.key,
    this.checked,
    this.title,
    this.titleColor,
    this.titleStyle,
    this.titleMaxLine,
    this.subtitle,
    this.subtitleColor,
    this.subtitleStyle,
    this.subtitleMaxLine = 1,
    this.enabled = true,
    this.tristate = false,
    this.customIconBuilder,
    this.customContentBuilder,
    this.margin,
    this.insetSpacing = 16,
    this.shape,
    this.spacing,
    this.subtitlePadding,
    this.duration,
    this.backgroundColor,
    this.selectedColor,
    this.checkColor,
    this.size = MyCheckboxSize.small,
    this.cardMode = false,
    this.showDivider = true,
    this.contentDirection = MyContentDirection.end,
    this.onChanged,
    this.checkBoxStartSpace,
    this.focus = const MyFocusableParams(),
  });

  /// When [MyCheckbox] is embedded in [MyCheckboxGroup], this value needs to
  /// be assigned, otherwise it will not be included in the Group management
  final String? id;

  /// The text shown next to the indicator.
  final String? title;

  /// The color of [title]; defaults to the foreground color, or the muted
  /// foreground color when the checkbox is disabled.
  final Color? titleColor;

  /// The text style of [title]; defaults to the large body style.
  final TextStyle? titleStyle;

  /// The maximum number of lines of [title].
  ///
  /// Defaults to the value of the enclosing [MyCheckboxGroup].
  final int? titleMaxLine;

  /// Secondary text shown below the title.
  final String? subtitle;

  /// The color of [subtitle]; defaults to the muted foreground color.
  final Color? subtitleColor;

  /// The text style of [subtitle]; defaults to the medium body style.
  final TextStyle? subtitleStyle;

  /// The maximum number of lines of [subtitle].
  final int? subtitleMaxLine;

  /// Whether the checkbox reacts to taps and keyboard activation.
  final bool enabled;

  /// Whether the checkbox is checked.
  ///
  /// A null value is drawn as indeterminate when [tristate] is true and as
  /// unchecked otherwise.
  final bool? checked;

  /// Whether a null [checked] value is drawn as indeterminate.
  final bool tristate;

  /// Whether the checkbox is drawn as a card with a border and a corner mark
  /// instead of an indicator.
  final bool cardMode;

  /// Whether a divider is drawn below the checkbox.
  ///
  /// Never shown in [cardMode].
  final bool showDivider;

  /// The padding around the checkbox row.
  ///
  /// Defaults to a vertical padding depending on [size] (and on [cardMode]).
  final EdgeInsetsGeometry? margin;

  /// The space between the content and the outer edge of the checkbox.
  ///
  /// Defaults to 16.
  final double? insetSpacing;

  /// The space between the indicator and the content.
  ///
  /// Defaults to the value of the enclosing [MyCheckboxGroup], or else 12.
  final double? spacing;

  /// The padding around [subtitle] when the content is after the indicator
  /// ([MyContentDirection.end]).
  final EdgeInsetsGeometry? subtitlePadding;

  /// The shape of the indicator.
  ///
  /// Defaults to the shape of the enclosing [MyCheckboxGroup], or else
  /// [MyCheckboxShape.circle].
  final MyCheckboxShape? shape;

  /// The size preset of the indicator.
  final MyCheckboxSize size;

  /// Where the content is placed relative to the indicator.
  ///
  /// The direction of an enclosing [MyCheckboxGroup] takes precedence when set.
  final MyContentDirection contentDirection;

  /// Called with the new value when the user toggles the checkbox.
  final ValueChanged<bool?>? onChanged;

  /// Builds a custom indicator in place of the default one.
  ///
  /// Defaults to the builder of the enclosing [MyCheckboxGroup].
  final MyIconBuilder? customIconBuilder;

  /// Builds a custom content widget in place of [title].
  ///
  /// Defaults to the builder of the enclosing [MyCheckboxGroup].
  final MyContentBuilder? customContentBuilder;

  /// How long the default indicator takes to animate its fill and border
  /// colors when the value changes.
  ///
  /// Defaults to no animation. Not used by a [customIconBuilder].
  final Duration? duration;

  /// The background color of the checkbox; defaults to the theme's background.
  final Color? backgroundColor;

  /// The color of the indicator, and of the card border in [cardMode], when
  /// checked; defaults to the theme's primary color.
  final Color? selectedColor;

  /// The color of the check mark.
  final Color? checkColor;

  /// The space before the indicator (on its start side) when the content is
  /// at the end ([MyContentDirection.end]).
  ///
  /// Defaults to 16.
  final double? checkBoxStartSpace;

  /// Focus behavior of the checkbox, such as autofocus and the focus node.
  final MyFocusableParams focus;

  @override
  State createState() => MyCheckboxState();

  /// Builds the default indicator for the given check state.
  ///
  /// [groupState] supplies the group's shape when [shape] is null. Returns an
  /// empty box in [cardMode].
  Widget buildDefaultIcon(
    BuildContext context,
    MyCheckboxGroupState? groupState,
    bool? isChecked,
  ) {
    if (cardMode) return const SizedBox.shrink();

    final shape =
        this.shape ?? groupState?.widget.shape ?? MyCheckboxShape.circle;

    final size = this.size == MyCheckboxSize.small ? 20.0 : 24.0;

    return _MyCheckboxIcon(
      value: tristate ? isChecked : isChecked ?? false,
      size: size,
      shape: shape,
      fillColor: selectedColor,
      checkColor: checkColor,
      duration: duration,
    );
  }
}

/// The state of a [MyCheckbox], which holds its current check value.
class MyCheckboxState extends State<MyCheckbox> {
  FocusNode? _focusNode;

  /// The focus node of the checkbox: the one given in [MyCheckbox.focus], or an
  /// internally created one.
  ///
  /// The internal node is created on demand, so that removing an external
  /// node later still yields a usable one.
  FocusNode get focusNode =>
      widget.focus.focusNode ?? (_focusNode ??= FocusNode());

  /// The current check value.
  bool? checked;

  /// Cannot be unchecked. In strict mode of radioButton, you can only toggle
  /// but not uncheck.
  bool canNotCancel = false;

  @override
  void initState() {
    checked = widget.checked;
    super.initState();
  }

  @override
  void dispose() {
    _focusNode?.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _registerWithGroup();
  }

  @override
  void didUpdateWidget(MyCheckbox oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only follow the prop when it changed, so an uncontrolled checkbox keeps
    // the user's choice when the parent rebuilds with the same value.
    if (oldWidget.checked != widget.checked) checked = widget.checked;
    if (oldWidget.id != widget.id) _registerWithGroup();
  }

  /// Adds this checkbox's own value to the enclosing group, unless the group
  /// already knows its id (from [MyCheckboxGroup.ids],
  /// [MyCheckboxGroup.checkedIds] or an earlier toggle).
  void _registerWithGroup() {
    final id = widget.id;
    if (id == null) return;
    final group = context
        .getInheritedWidgetOfExactType<MyCheckboxGroupInherited>()
        ?.state;
    group?.register(id, checked);
  }

  @override
  Widget build(BuildContext context) {
    // Checks if it is contained in a MyCheckboxGroup. If so, the state is managed by the Group.
    final id = widget.id;
    // Depend on this checkbox's id only, so the group rebuilds it only when
    // its own state (or the group configuration) changes.
    final groupState = MyCheckboxGroupInherited.of(context, id: id)?.state;

    //  Only CheckBox with id set will be included in Group management
    if (groupState != null && id != null) {
      // The priority of obtaining the checked state of the CheckBox embedded in the CheckBoxGroup:
      // 1.The checkedIds set in the CheckBoxGroup contains the current id
      // 2.There is no checkedIds attribute, and it has not been checked, so the
      //   checked attribute set by the current CheckedBox is used
      // 3.The state after the user checks
      checked = groupState.checkStateOf(id, checked);
    }

    final shape =
        widget.shape ?? groupState?.widget.shape ?? MyCheckboxShape.circle;

    final check = _buildCheckboxIcon(context, groupState, checked);

    void activate() {
      if (!(canNotCancel && (checked ?? false))) {
        onValueChange(id, !(checked ?? false), groupState);
      }
    }

    Widget buildFocus(Widget child, [BorderRadius? radius]) {
      final isMixed = widget.tristate && checked == null;
      return Semantics(
        // The effective value: in a group, or when uncontrolled, it differs
        // from widget.checked.
        checked: checked ?? false,
        mixed: widget.tristate ? isMixed : null,
        inMutuallyExclusiveGroup: widget is MyRadio ? true : null,
        focusable: widget.enabled,
        enabled: widget.enabled,
        child: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.enter): activate,
            const SingleActivator(LogicalKeyboardKey.space): activate,
          },
          child: widget.enabled
              ? MyFocusable(
                  params: widget.focus.copyWith(focusNode: focusNode),
                  builder: (_, focused, child) {
                    final radius0 = shape == MyCheckboxShape.circle
                        ? MyBorderRadius.round
                        : MyBorderRadius.small;

                    return MyDecorator(
                      focused: focused,
                      radius: radius ?? radius0,
                      child: child,
                    );
                  },
                  child: child,
                )
              : child,
        ),
      );
    }

    final icon = check != null && !widget.cardMode ? buildFocus(check) : check;

    final content = _buildContent(context, groupState, checked);

    if (icon == null && content == null) {
      throw Exception('Icon and content cannot both be null!');
    }

    Widget? current;

    if (icon == null) {
      current = content;
    } else {
      current = icon;

      if (content != null) {
        final spacing = _spacing(groupState);
        final contentDirection =
            groupState?.widget.contentDirection ?? widget.contentDirection;

        switch (contentDirection) {
          case MyContentDirection.start:
            current = Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Padding(
                  padding: _getPadding(widget.size),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: EdgeInsetsDirectional.only(
                                start: widget.insetSpacing ?? 16,
                              ),
                              child: content,
                            ),
                          ),
                          MyGap(spacing),
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 16),
                            child: icon,
                          ),
                        ],
                      ),
                      Visibility(
                        visible:
                            widget.subtitle != null && widget.subtitle != '',
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(
                            start: widget.insetSpacing ?? 16,
                            end: 16,
                          ),
                          child: MyText(
                            widget.subtitle ?? '',
                            maxLines: widget.subtitleMaxLine,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.bodyMedium.copyWith(
                              color:
                                  widget.subtitleColor ??
                                  context.colorScheme.mutedForeground,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Visibility(
                  visible: !widget.cardMode && widget.showDivider,
                  child: const MyDivider(
                    margin: EdgeInsetsDirectional.only(start: 16),
                  ),
                ),
              ],
            );
          case MyContentDirection.end:
            current = Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Padding(
                  padding: _getPadding(widget.size),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: EdgeInsetsDirectional.only(
                              start: widget.checkBoxStartSpace ?? 16,
                            ),
                            child: icon,
                          ),
                          SizedBox(width: widget.cardMode ? 0 : spacing),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsetsDirectional.only(
                                end: widget.insetSpacing ?? 16,
                              ),
                              child: content,
                            ),
                          ),
                        ],
                      ),
                      Visibility(
                        visible:
                            widget.subtitle != null && widget.subtitle != '',
                        child: Padding(
                          padding:
                              widget.subtitlePadding ??
                              EdgeInsetsDirectional.only(
                                top: widget.cardMode ? 4 : 0,
                                start: widget.cardMode ? 16 : 48,
                                end: widget.insetSpacing ?? 16,
                              ),
                          child: MyText(
                            widget.subtitle ?? '',
                            maxLines: widget.subtitleMaxLine,
                            overflow: TextOverflow.ellipsis,
                            style:
                                (widget.subtitleStyle ??
                                        context.textTheme.bodyMedium)
                                    .copyWith(
                                      color:
                                          widget.subtitleColor ??
                                          context.colorScheme.mutedForeground,
                                    ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Visibility(
                  visible: !widget.cardMode && widget.showDivider,
                  child: const MyDivider(
                    margin: EdgeInsetsDirectional.only(start: 48),
                  ),
                ),
              ],
            );
        }
      }
    }

    // A row with a title is at least 48 pixels high where the theme pads
    // tap targets (touch platforms), with its content centered.
    if (content != null && !widget.cardMode && padsTapTarget(context, null)) {
      current = ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: current,
        ),
      );
    }

    if (!(canNotCancel && (checked ?? false))) {
      current = MyDisabled(
        showForbiddenCursor: true,
        disabled: !widget.enabled,
        child: MyGestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => onValueChange(id, !(checked ?? false), groupState),
          child: current,
        ),
      );
    }

    final child = widget.cardMode && (checked ?? false)
        ? Stack(
            children: [
              ?current,
              PositionedDirectional(
                top: 0,
                start: 0,
                child: MyRadioCornerIcon(
                  length: 30,
                  radius: 4,
                  selectColor:
                      widget.selectedColor ?? context.colorScheme.primary,
                ),
              ),
            ],
          )
        : current;

    final container = Container(
      clipBehavior: widget.cardMode ? Clip.hardEdge : Clip.none,
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? context.colorScheme.background,
        border: widget.cardMode
            ? checked ?? false
                  ? Border.all(
                      width: 1.5,
                      color:
                          widget.selectedColor ?? context.colorScheme.primary,
                    )
                  : Border.all(width: 1.5, color: Colors.transparent)
            : null,
        borderRadius: widget.cardMode ? MyBorderRadius.medium : null,
      ),
      child: child,
    );

    // One node for screen readers: the check state, the title and subtitle as
    // its label, and the tap action.
    return MergeSemantics(
      child: widget.cardMode
          ? buildFocus(container, MyBorderRadius.medium)
          : container,
    );
  }

  /// Sets the check value to [value] and notifies the group and
  /// [MyCheckbox.onChanged].
  ///
  /// Does nothing when the checkbox is disabled. [id] and [groupState] identify
  /// the checkbox within its [MyCheckboxGroup], if any.
  void onValueChange(
    String? id,
    bool? value,
    MyCheckboxGroupState? groupState,
  ) {
    if (!widget.enabled) return;

    // The group rejects the change, for example when it would exceed
    // MyCheckboxGroup.maxChecked: keep the value and do not report it.
    if (groupState != null && id != null && !groupState.toggle(id, value)) {
      return;
    }

    setState(() => checked = value);

    widget.onChanged?.call(checked);

    if (!focusNode.hasFocus) FocusScope.of(context).unfocus();
  }

  Widget? _buildContent(
    BuildContext context,
    MyCheckboxGroupState? groupState,
    bool? checked,
  ) {
    final title = widget.title;
    final customContent =
        widget.customContentBuilder ?? groupState?.widget.customContentBuilder;

    var content = customContent?.call(context, checked, title);

    if (content == null) {
      if (title != null || customContent != null && title != null) {
        content = MyText(
          title,
          maxLines: widget.titleMaxLine ?? groupState?.widget.titleMaxLine,
          overflow: TextOverflow.ellipsis,
          style: (widget.titleStyle ?? context.textTheme.bodyLarge).copyWith(
            color: widget.enabled
                ? (widget.titleColor ?? context.colorScheme.foreground)
                : context.colorScheme.mutedForeground,
          ),
        );
      }
    }

    return content;
  }

  Widget? _buildCheckboxIcon(
    BuildContext context,
    MyCheckboxGroupState? groupState,
    bool? isCheck,
  ) {
    final iconBuilder =
        widget.customIconBuilder ?? groupState?.widget.customIconBuilder;
    if (iconBuilder != null) {
      return iconBuilder.call(context, isCheck);
    }
    return widget.buildDefaultIcon(context, groupState, isCheck);
  }

  double _spacing(MyCheckboxGroupState? groupState) {
    return widget.spacing ?? groupState?.widget.spacing ?? 12;
  }

  EdgeInsetsGeometry _getPadding(MyCheckboxSize size) {
    if (widget.margin != null) return widget.margin!;

    if (widget.cardMode) return const EdgeInsets.only(top: 16);

    switch (size) {
      case MyCheckboxSize.small:
        return const EdgeInsets.only(top: 12, bottom: 12);
      case MyCheckboxSize.large:
        return const EdgeInsets.only(top: 16, bottom: 16);
    }
  }
}

/// The check mark painted in the top-start corner (top-left in LTR,
/// top-right in RTL) of a selected card-mode checkbox.
///
/// The corner shape is mirrored in RTL so its rounded corner stays in the
/// card's corner; the check glyph itself is not mirrored.
class MyRadioCornerIcon extends StatelessWidget {
  /// Creates a corner mark of the given [length] and [radius].
  const MyRadioCornerIcon({
    required this.length,
    required this.radius,
    required this.selectColor,
    super.key,
  });

  /// The side length of the mark.
  final double length;

  /// The corner radius of the mark's rounded corner.
  final double radius;

  /// The fill color of the mark; defaults to the theme's primary color.
  final Color? selectColor;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;
    return SizedBox(
      width: length,
      height: length,
      child: Stack(
        alignment: AlignmentDirectional.topStart,
        clipBehavior: Clip.none,
        children: [
          PositionedDirectional(
            top: -1,
            start: -1,
            child: Transform.flip(
              flipX: isRtl,
              child: CustomPaint(
                size: Size(length, length),
                painter: MyRadioCorner(
                  length: length,
                  radius: radius,
                  fillColor: selectColor ?? context.colorScheme.primary,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: 3,
            start: 2,
            child: Icon(
              LucideIcons.check,
              size: 14,
              color: context.colorScheme.primaryForeground,
            ),
          ),
        ],
      ),
    );
  }
}

/// A painter that draws the filled triangular corner shape of a
/// [MyRadioCornerIcon].
class MyRadioCorner extends CustomPainter {
  /// Creates a painter for a corner of the given [length] and [radius].
  MyRadioCorner({
    required this.length,
    required this.radius,
    required this.fillColor,
  });

  /// The side length of the corner shape.
  final double length;

  /// The radius of the rounded corner.
  final double radius;

  /// The color the shape is filled with.
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..isAntiAlias = true
      ..strokeWidth = 1
      ..color = fillColor
      ..style = PaintingStyle.fill;

    final rect = Rect.fromCircle(
      center: Offset(radius, radius),
      radius: radius,
    );

    final pi = 3.1415;

    final path = Path()
      ..moveTo(0, radius)
      ..addArc(rect, 180 * (pi / 180.0), 90 * (pi / 180.0))
      ..moveTo(radius, 0)
      ..lineTo(length, 0)
      ..lineTo(0, length)
      ..lineTo(0, radius);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
