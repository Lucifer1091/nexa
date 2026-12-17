import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../checkbox/my_check_box.dart';
import '../checkbox/my_check_box_group.dart';
import '../divider/my_divider.dart';

/// The shape of the indicator drawn by a [MyRadio].
enum MyRadioStyle {
  /// A circular indicator.
  circle,

  /// A rounded-square indicator.
  square,
}

/// A radio button; a [MyCheckbox] that draws a radio indicator.
///
/// All fields common with [MyCheckbox] have the same meaning. Usually used
/// inside a [MyRadioGroup], which keeps at most one radio selected. [cardMode]
/// defaults to false and [showDivider] to true.
///
/// Screen readers announce it as a radio button in a group, checked or not.
/// It is selected with Enter or Space; inside a [MyRadioGroup] the arrow keys
/// move the selection (and focus) to the previous or next radio, wrapping
/// around.
class MyRadio extends MyCheckbox {
  /// Creates a [MyRadio].
  const MyRadio({
    super.id,
    super.key,
    super.title,
    super.enabled,
    super.titleStyle,
    super.subtitle,
    super.subtitleStyle,
    int super.subtitleMaxLine,
    int super.titleMaxLine = 1,
    super.selectedColor,
    super.customContentBuilder,
    super.spacing,
    bool? cardMode,
    bool? showDivider,
    super.size,
    this.radioStyle = MyRadioStyle.circle,
    super.contentDirection,
    super.customIconBuilder,
    super.titleColor,
    super.subtitleColor,
    super.backgroundColor,
    super.checkBoxStartSpace,
  }) : super(cardMode: cardMode ?? false, showDivider: showDivider ?? true);

  /// The shape of the radio indicator.
  ///
  /// Overridden by [MyRadioGroup.radioCheckStyle] when the radio is inside a
  /// group that sets it.
  final MyRadioStyle radioStyle;

  @override
  Widget buildDefaultIcon(
    BuildContext context,
    MyCheckboxGroupState? groupState,
    bool? isSelected,
  ) {
    if (cardMode) return const SizedBox.shrink();

    MyRadioStyle? style;
    if (groupState is MyRadioGroupState) {
      style = (groupState.widget as MyRadioGroup).radioCheckStyle;
    }

    style = style ?? radioStyle;
    final size = this.size == MyCheckboxSize.small ? 20.0 : 24.0;
    final selected = isSelected ?? false;

    return _MyRadioIcon(
      value: selected,
      size: size,
      style: style,
      fillColor: selectedColor,
      checkColor: checkColor,
    );
  }

  @override
  State<StatefulWidget> createState() {
    return MyRadioState();
  }
}

/// The state of a [MyRadio].
///
/// In a strict-mode [MyRadioGroup], the selection cannot be cleared by tapping
/// the selected radio.
class MyRadioState extends MyCheckboxState {
  MyRadioGroupState? _group;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _attachToGroup();
  }

  @override
  void dispose() {
    _group?._radios.remove(this);
    _group = null;
    super.dispose();
  }

  void _attachToGroup() {
    final group = context
        .getInheritedWidgetOfExactType<MyCheckboxGroupInherited>()
        ?.state;
    final radioGroup = group is MyRadioGroupState ? group : null;
    if (identical(radioGroup, _group)) return;
    _group?._radios.remove(this);
    _group = radioGroup?.._radios.add(this);
  }

  /// Selects and focuses the enabled radio [delta] places away in the group,
  /// wrapping around.
  void _moveSelection(int delta) {
    final group = _group;
    if (group == null) return;
    final radios = group._radios
        .where((r) => r.mounted && r.widget.enabled && r.widget.id != null)
        .toList();
    final index = radios.indexOf(this);
    if (index == -1 || radios.length < 2) return;
    final next = radios[(index + delta) % radios.length];
    next
      ..onValueChange(next.widget.id, true, group)
      ..focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final child = _build(context);
    if (_group == null || !widget.enabled) return child;
    // Arrow keys follow the reading direction: in RTL left moves forward.
    final rtl = Directionality.maybeOf(context) == TextDirection.rtl;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
            _moveSelection(-1),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
            _moveSelection(1),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _moveSelection(rtl ? 1 : -1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _moveSelection(rtl ? -1 : 1),
      },
      child: child,
    );
  }

  Widget _build(BuildContext context) {
    // Check if it is contained in MyCheckboxGroup, if so, the state is managed by the Group
    final groupState = MyCheckboxGroupInherited.of(
      context,
      id: widget.id,
    )?.state;
    if (groupState is MyRadioGroupState) {
      final strictMode = (groupState.widget as MyRadioGroup).strictMode;
      // In strict mode, you cannot cancel the option, you can only switch it
      if (strictMode) canNotCancel = true;
    }
    return super.build(context);
  }
}

/// A group of [MyRadio] buttons of which at most one is selected.
///
/// Inherited from [MyCheckboxGroup]; fields common with it have the same
/// meaning. Provide the radios either as an arbitrary `child` subtree, or as
/// `radios` laid out along `direction` (the two are mutually
/// exclusive: with a `direction` the `child` is ignored).
///
/// With `cardMode`, every [MyRadio] in `radios` must also set its
/// own `cardMode` to true. Violations of these rules throw a [FlutterError]
/// in debug builds.
class MyRadioGroup extends MyCheckboxGroup {
  /// Creates a [MyRadioGroup].
  ///
  /// `selectId` is the id of the initially selected radio and
  /// `onRadioGroupChange` receives the id of the selected radio, or null when
  /// none is selected. `passThrough` styles the group as one rounded block and
  /// `margin` is the outer margin of cards in `cardMode`.
  MyRadioGroup({
    super.key,
    Widget? child, // Do not set direction if using child
    Axis? direction, // Direction applies to radios
    List<MyRadio>? radios,
    String? selectId, // Default selected item ID
    bool? passThrough, // Non-throughout radio selection style. For use with child or direction == Axis.vertical
    bool cardMode = false,
    EdgeInsetsGeometry? margin,
    this.strictMode = false,
    this.radioCheckStyle,
    super.titleMaxLine, // Number of item lines
    super.customIconBuilder,
    super.customContentBuilder,
    super.spacing, // Distance between icon and text
    this.rowCount = 1,
    super.contentDirection,
    MyOnRadioGroupChange? onRadioGroupChange, // Toggle listener
    this.showDivider = false,
    this.divider,
  }) : assert(() {
         // Using the direction property requires radios; the child field is invalid
         if (direction != null && radios == null) {
           throw FlutterError(
             '[MyRadioGroup] direction and radios must set at the same time',
           );
         }
         // If direction is not used, child must be set
         if (direction == null && child == null) {
           throw FlutterError(
             '[MyRadioGroup] direction means use child as the exact one, but child is null',
           );
         }
         // Horizontal radio buttons. Each option has a character limit.
         if (direction == Axis.horizontal && radios != null) {
           for (final element in radios) {
             if (element.subtitle != null) {
               throw FlutterError(
                 'Horizontal radio style should not have subTitle, '
                 'because there is no room for it',
               );
             }
           }
         }
         // Card mode requires that each MyRadio must have the cardMode property
         // set to true and cannot have a subTitle (insufficient space)
         if (cardMode) {
           assert(direction != null && radios != null, '');
           for (final element in radios!) {
             // if use cardMode at MyRadioGroup, then every MyRadio should
             // set its own cardMode to true.
             if (!element.cardMode) {
               throw FlutterError(
                 'if use cardMode at MyRadioGroup, then every '
                 "MyRadio should set its own cardMode to true.",
               );
             }
             if (element.subtitle != null && direction == Axis.horizontal) {
               throw FlutterError(
                 'horizontal card style should not have subTilte, '
                 'because there left no room for it',
               );
             }
           }
         }
         return true;
       }(), ''),
       super(
         child: Container(
           clipBehavior: (passThrough ?? false) && direction != Axis.horizontal
               ? Clip.hardEdge
               : Clip.none,
           decoration: (passThrough ?? false) && direction != Axis.horizontal
               ? BoxDecoration(borderRadius: MyBorderRadius.large)
               : null,
           margin: (passThrough ?? false) && direction != Axis.horizontal
               ? const EdgeInsets.symmetric(horizontal: 16)
               : null,
           child: direction == null
               ? child!
               : (direction == Axis.vertical
                     ? ListView.separated(
                         padding: EdgeInsets.zero,
                         shrinkWrap: true,
                         physics: const NeverScrollableScrollPhysics(),
                         itemBuilder: (BuildContext context, int index) {
                           return Container(
                             margin: cardMode
                                 ? margin ??
                                       const EdgeInsets.symmetric(
                                         horizontal: 16,
                                       )
                                 : null,
                             // A minimum, so large text is not clipped.
                             constraints: cardMode
                                 ? const BoxConstraints(minHeight: 82)
                                 : null,
                             child: radios[index],
                           );
                         },
                         itemCount: radios!.length,
                         separatorBuilder: (BuildContext context, int index) {
                           if (cardMode) {
                             return const SizedBox(height: 12);
                           }
                           return const SizedBox.shrink();
                         },
                       )
                     : Container(
                         margin: cardMode
                             ? margin ??
                                   const EdgeInsets.symmetric(horizontal: 16)
                             : null,
                         alignment: cardMode
                             ? AlignmentDirectional.topStart
                             : null,
                         child: cardMode
                             // Rows of rowCount equal-width cards, at
                             // least 56 high, that grow with large text.
                             ? Column(
                                 spacing: 10,
                                 children: [
                                   for (
                                     var start = 0;
                                     start < radios!.length;
                                     start += rowCount
                                   )
                                     Row(
                                       crossAxisAlignment:
                                           CrossAxisAlignment.start,
                                       spacing: 10,
                                       children: [
                                         for (
                                           var i = start;
                                           i < start + rowCount;
                                           i++
                                         )
                                           Expanded(
                                             child: i < radios.length
                                                 ? ConstrainedBox(
                                                     constraints:
                                                         const BoxConstraints(
                                                           minHeight: 56,
                                                         ),
                                                     child: radios[i],
                                                   )
                                                 : const SizedBox.shrink(),
                                           ),
                                       ],
                                     ),
                                 ],
                               )
                             : Column(
                                 children: [
                                   Row(
                                     mainAxisSize: MainAxisSize.min,
                                     children: radios!
                                         .map((e) => Expanded(child: e))
                                         .toList(),
                                   ),
                                   if (showDivider)
                                     divider ??
                                         const MyDivider(
                                           margin: EdgeInsetsDirectional.only(
                                             start: 16,
                                           ),
                                         ),
                                 ],
                               ),
                       )),
         ),
         onChangeGroup: (ids) {
           onRadioGroupChange?.call(ids.isNotEmpty ? ids[0] : null);
         },
         controller: null,
         checkedIds: selectId != null ? [selectId] : null,
         maxChecked: 1,
         shape: null,
       );

  /// In strict mode, users cannot uncheck the selected radio; they can only
  /// select another one.
  final bool strictMode;

  /// The indicator style used by every radio in the group.
  ///
  /// When null, each [MyRadio] uses its own [MyRadio.radioStyle].
  final MyRadioStyle? radioCheckStyle;

  /// Whether a divider is drawn below the row of radios in a horizontal group
  /// (when not in card mode).
  final bool showDivider;

  /// The divider drawn when [showDivider] is true; defaults to a [MyDivider]
  /// indented by 16.
  final Widget? divider;

  /// The number of columns of the grid used by horizontal groups in card mode.
  final int rowCount;

  @override
  State<StatefulWidget> createState() {
    return MyRadioGroupState();
  }
}

/// The state of a [MyRadioGroup].
///
/// Selecting a radio deselects all others.
class MyRadioGroupState extends MyCheckboxGroupState {
  /// The radios of the group, in the order they were inserted into the tree;
  /// used for arrow-key navigation.
  final List<MyRadioState> _radios = [];

  @override
  bool toggle(String id, bool? check, [bool notify = false]) {
    checkBoxStates.forEach((key, value) {
      checkBoxStates[key] = false;
    });
    return super.toggle(id, check ?? false, true);
  }
}

/// Signature of the callback invoked when the selection of a [MyRadioGroup]
/// changes.
///
/// `selectedId` is the id of the selected radio, or null if none is selected.
typedef MyOnRadioGroupChange = void Function(String? selectedId);

// Horizontal card radio buttons, according to the designer's requirement of
// 'maintain consistent spacing and adapt width'. The implementation method is
// to add a SizedBox with a fixed width between the two radio buttons, and
// each radio button is Expanded, so that it can divide the entire Row equally.
/// Yields [child] wrapped in an [Expanded] followed by a 12 pixel wide gap.
///
/// Used to lay out horizontal card radios so that they share the row equally.
Iterable<Widget> horizontalChild(Widget child) sync* {
  yield Expanded(child: child);
  yield const SizedBox(width: 12);
}

class _MyRadioIcon extends StatelessWidget {
  const _MyRadioIcon({
    required this.size,
    required this.style,
    this.value,
    this.fillColor,
    this.checkColor,
  });

  final bool? value;
  final double size;
  final MyRadioStyle style;
  final Color? fillColor, checkColor;

  @override
  Widget build(BuildContext context) {
    final fill = (value ?? true
        ? fillColor ?? context.colorScheme.primary
        : Colors.transparent);

    final border = (value ?? true) ? fill : context.colorScheme.border;

    final radius = style == MyRadioStyle.circle ? null : MyBorderRadius.medium;

    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: border, width: 2),
        shape: style == MyRadioStyle.circle
            ? BoxShape.circle
            : BoxShape.rectangle,
      ),
      alignment: Alignment.center,
      child: Container(
        height: size * 0.5,
        width: size * 0.5,
        decoration: BoxDecoration(
          borderRadius: style == MyRadioStyle.circle
              ? null
              : MyBorderRadius.small,
          shape: style == MyRadioStyle.circle
              ? BoxShape.circle
              : BoxShape.rectangle,
          color: switch (value) {
            true => fill,
            _ => null,
          },
        ),
      ),
    );
  }
}
