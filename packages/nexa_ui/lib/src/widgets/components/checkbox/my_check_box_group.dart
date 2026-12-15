import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:nexa_core/nexa_core.dart';

import 'package:nexa_theme/nexa_theme.dart';

import './my_check_box.dart';

/// Signature of the callback that reports the ids of the checked checkboxes of
/// a [MyCheckboxGroup].
typedef MyOnGroupChange = void Function(List<String> checkedIds);

/// Controls the checkboxes of a [MyCheckboxGroup] programmatically.
///
/// Pass it as [MyCheckboxGroup.controller]. Until it is attached to a group,
/// its methods do nothing and its queries return empty results.
class MyCheckboxGroupController {
  MyCheckboxGroupState? _state;

  /// Sets the checkbox with the given [id] to [check] and rebuilds the group.
  ///
  /// Does nothing when checking would exceed [MyCheckboxGroup.maxChecked].
  void toggle(String id, bool? check) {
    _state?.toggle(id, check, true);
  }

  /// Checks or unchecks every checkbox known to the group.
  ///
  /// Stops at the first checkbox that cannot be checked because of
  /// [MyCheckboxGroup.maxChecked].
  void toggleAll(bool check) {
    _state?.toggleAll(check);
  }

  /// Checks the checkboxes with the given [ids].
  void selectWhere(List<String> ids) {
    for (final id in ids) {
      toggle(id, true);
    }
  }

  /// Unchecks the checkboxes with the given [ids].
  void deselectWhere(List<String> ids) {
    for (final id in ids) {
      toggle(id, false);
    }
  }

  /// Inverts the check state of every checkbox known to the group.
  void reverseAll() {
    _state?._reverseAll();
  }

  /// Returns the ids of the checked checkboxes.
  List<String> allChecked() {
    return MyMapFilters(_state?.checkBoxStates ?? <String, bool?>{})
        .where((k, v) => v ?? false)
        .keys
        .toList();
  }

  /// Returns the ids of the checkboxes that are explicitly unchecked.
  List<String> allUnChecked() {
    return MyMapFilters(_state?.checkBoxStates ?? <String, bool?>{})
        .where((k, v) => v == false)
        .keys
        .toList();
  }

  /// Returns whether the number of checked checkboxes differs from [total].
  bool hasUnchecked(int total) {
    final list = allChecked();
    return list.length != total;
  }

  /// Returns whether the checkbox with the given [id] is checked.
  bool checked(String id) {
    return allChecked().contains(id);
  }
}

/// Manages the check state of the [MyCheckbox]es below it.
///
/// Only checkboxes that have an [MyCheckbox.id] take part. Use [controller] to
/// change the state from code and [onChangeGroup] to observe it. The [child]
/// can
/// be any widget tree containing checkboxes. For example:
///
/// ```dart
/// MyCheckboxGroup(
///   onChangeGroup: (ids) {},
///   child: Column(
///     children: [
///       MyCheckbox(id: 'a', title: 'A'),
///       MyCheckbox(id: 'b', title: 'B'),
///     ],
///   ),
/// )
/// ```
class MyCheckboxGroup extends StatefulWidget {
  /// Creates a group that manages the checkboxes in [child].
  const MyCheckboxGroup({
    required this.child,
    super.key,
    this.onChangeGroup,
    this.controller,
    this.checkedIds,
    this.maxChecked,
    this.titleMaxLine,
    this.customContentBuilder,
    this.contentDirection,
    this.shape,
    this.spacing,
    this.customIconBuilder,
    this.onOverloadChecked,
  });

  /// The widget tree that contains the managed checkboxes.
  final Widget child;

  /// Called with the ids of all checked checkboxes whenever the state changes.
  final MyOnGroupChange? onChangeGroup;

  /// Controls the group programmatically.
  final MyCheckboxGroupController? controller;

  /// The maximum number of checkboxes that can be checked at the same time.
  ///
  /// When reached, further checks are rejected and [onOverloadChecked] is
  /// called.
  final int? maxChecked;

  /// The ids of the checkboxes that are initially checked.
  ///
  /// The group's state is reset when the contents of this list change
  /// (compared by value).
  final List<String>? checkedIds;

  /// Called when the user tries to check more than [maxChecked] checkboxes.
  final VoidCallback? onOverloadChecked;

  /// The default maximum number of title lines for the checkboxes in the group.
  final int? titleMaxLine;

  /// The default content builder for the checkboxes in the group.
  final MyContentBuilder? customContentBuilder;

  /// The default space between indicator and content for the checkboxes in the
  /// group.
  final double? spacing;

  /// The default indicator shape for the checkboxes in the group.
  final MyCheckboxShape? shape;

  /// The content direction for the checkboxes in the group.
  ///
  /// Takes precedence over [MyCheckbox.contentDirection].
  final MyContentDirection? contentDirection;

  /// The default indicator builder for the checkboxes in the group.
  final MyIconBuilder? customIconBuilder;

  @override
  State<StatefulWidget> createState() {
    return MyCheckboxGroupState();
  }
}

/// The state of a [MyCheckboxGroup].
class MyCheckboxGroupState extends State<MyCheckboxGroup> {
  ///
  /// Manage the status of all child CheckBoxes
  ///
  Map<String, bool?> checkBoxStates = {};

  /// Whether a batch operation such as [toggleAll] is running, so that
  /// [toggle] leaves the single change notification to the batch.
  bool _batching = false;

  @override
  void initState() {
    super.initState();
    // If there is a controller, set the state to the controller
    widget.controller?._state = this;

    _syncCheckState(widget.checkedIds);
  }

  /// Synchronize the default selected id configured in the group to the status
  ///
  /// Checkboxes already known to the group and not in [checkIds] are
  /// unchecked; otherwise they would re-register their own last state on the
  /// next build and survive the reset.
  void _syncCheckState(List<String>? checkIds) {
    for (final id in checkBoxStates.keys.toList()) {
      checkBoxStates[id] = false;
    }
    checkIds?.forEach((element) {
      checkBoxStates[element] = true;
    });
  }

  @override
  void didUpdateWidget(MyCheckboxGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldCheckIds = oldWidget.checkedIds;
    final newCheckIds = widget.checkedIds;
    // Compare by value: callers (and MyRadioGroup) often build a fresh list
    // on every build, which must not reset the user's selection.
    if (!listEquals(oldCheckIds, newCheckIds)) {
      _syncCheckState(newCheckIds);
    }
    if (oldWidget.controller != widget.controller) {
      if (oldWidget.controller?._state == this) {
        oldWidget.controller!._state = null;
      }
      widget.controller?._state = this;
    }
  }

  @override
  void dispose() {
    if (widget.controller?._state == this) widget.controller!._state = null;
    super.dispose();
  }

  ///
  /// Get the check status of a CheckBox based on its ID
  ///
  ///
  bool? getCheckBoxStateById(String id, bool? checked) {
    if (!checkBoxStates.containsKey(id)) checkBoxStates[id] = checked;

    return checkBoxStates[id];
  }

  /// Check a single Checkbox
  bool toggle(String id, bool? check, [bool notify = false]) {
    // Check whether the maximum number of check boxes set by the user is exceeded
    if (widget.maxChecked != null && (check ?? false)) {
      if (checkBoxStates.count((k, v) => v ?? false) >= widget.maxChecked!) {
        widget.onOverloadChecked?.call();
        return false;
      }
    }

    checkBoxStates[id] = check;

    if (_batching) return true;

    if (notify) setState(() {});

    _notifyChange();

    return true;
  }

  /// Toggle all CheckBox
  ///
  /// [MyCheckboxGroup.onChangeGroup] is called once when anything changed;
  /// [notify] controls whether the group rebuilds.
  void toggleAll(bool check, [bool notify = true]) {
    var isChanged = false;
    _batching = true;
    try {
      for (final key in checkBoxStates.keys.toList()) {
        // When checking, stop at the first box that can't be checked.
        if (!toggle(key, check) && check) break;
        isChanged = true;
      }
    } finally {
      _batching = false;
    }

    if (isChanged) {
      if (notify) setState(() {});
      _notifyChange();
    }
  }

  /// Invert selection
  void _reverseAll() {
    final reverseValue = checkBoxStates.map(
      (key, value) => MapEntry(key, !(value ?? false)),
    );
    _batching = true;
    try {
      checkBoxStates
        ..forEach((key, value) {
          checkBoxStates[key] = false;
        })
        ..forEach((k, v) {
          final check = reverseValue[k] ?? false;
          toggle(k, check);
        });
    } finally {
      _batching = false;
    }

    setState(() {});
    _notifyChange();
  }

  void _notifyChange() {
    final change = widget.onChangeGroup;
    if (change != null) {
      final checkedIds = MyMapFilters(checkBoxStates)
          .where((k, v) => v ?? false)
          .keys
          .toList();
      change.call(checkedIds);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MyCheckboxGroupInherited(this, widget.child);
  }
}

/// Exposes the [MyCheckboxGroupState] to the checkboxes below a group.
class MyCheckboxGroupInherited extends InheritedWidget {
  /// Creates an inherited widget that exposes [state] to [child].
  const MyCheckboxGroupInherited(this.state, Widget child, {super.key})
    : super(child: child);

  /// The state of the enclosing group.
  final MyCheckboxGroupState state;

  ///
  /// Get the Group node on the tree
  ///
  static MyCheckboxGroupInherited? of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<MyCheckboxGroupInherited>();
  }

  @override
  bool updateShouldNotify(covariant MyCheckboxGroupInherited oldWidget) {
    return true;
  }
}

/// A [MyCheckboxGroup] that also lays out its checkboxes.
///
/// Either pass an arbitrary [child], or a `direction` together with
/// `directionalMyCheckboxes` to lay the checkboxes out in a column or row.
/// `selectIds` sets the initially checked ids and `maxSelected` the limit.
/// In `cardMode` every checkbox must itself be in card mode.
class MyCheckboxGroupContainer extends MyCheckboxGroup {
  /// Creates a group that lays out its checkboxes.
  ///
  /// Asserts that `direction` and `directionalMyCheckboxes` are given together,
  /// that a `child` is given otherwise, and that horizontal layouts do not use
  /// subtitles.
  MyCheckboxGroupContainer({
    super.key,
    Widget? child, // If you use child, do not set direction
    Axis? direction, // direction works on directional MyRadios
    List<MyCheckbox>? directionalMyCheckboxes,
    List<String>? selectIds, // Default selection id group
    // Non-full-bar radio selection style for use with child or direction == Axis.vertical scenarios
    bool? passThrough,
    bool cardMode = false,
    super.titleMaxLine,
    int? maxSelected,
    // Maximum number of checkboxes
    super.shape,
    super.controller,
    super.customIconBuilder,
    super.customContentBuilder,
    super.spacing, // The distance between icon and text
    super.contentDirection,
    MyOnCheckBoxGroupChange? onCheckBoxGroupChange,
    super.onOverloadChecked,
  }) : assert(() {
         // If you use the direction attribute, you must use directional MyCheckboxes, and the child field is invalid.
         if (direction != null && directionalMyCheckboxes == null) {
           throw FlutterError(
             '[MyCheckboxGroupContainer] direction and directionalMyCheckboxes must set at the same time',
           );
         }
         // If direction is not used, child must be set
         if (direction == null && child == null) {
           throw FlutterError(
             '[MyCheckboxGroupContainer] direction means use child as the exact one, but child is null',
           );
         }
         if (direction == Axis.horizontal && directionalMyCheckboxes != null) {
           for (final element in directionalMyCheckboxes) {
             if (element.subtitle != null) {
               throw FlutterError(
                 'horizontal checkbox style should not have subTilte, '
                 'because there left no room for it',
               );
             }
           }
         }
         // Card mode requires that each MyRadio must set the cardMode property to true and cannot have a subtitle (insufficient space)
         if (cardMode) {
           assert(direction != null && directionalMyCheckboxes != null, '');
           for (final element in directionalMyCheckboxes!) {
             // if use cardMode at MyRadioGroup, then every MyRadio should
             // set its own cardMode to true.
             if (!element.cardMode) {
               throw FlutterError(
                 'if use cardMode at MyCheckboxGroupContainer, then every '
                 "MyCheckbox should set its own cardMode to true.",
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
                                 ? const EdgeInsets.symmetric(horizontal: 16)
                                 : null,
                             height: cardMode ? 82 : null,
                             child: directionalMyCheckboxes[index],
                           );
                         },
                         itemCount: directionalMyCheckboxes!.length,
                         separatorBuilder: (BuildContext context, int index) {
                           if (cardMode) {
                             return const SizedBox(height: 12);
                           }
                           return const SizedBox.shrink();
                         },
                       )
                     : Container(
                         margin: cardMode
                             ? EdgeInsets.symmetric(horizontal: 16)
                             : null,
                         alignment: cardMode ? Alignment.topLeft : null,
                         child: cardMode
                             ? Wrap(
                                 spacing: 12,
                                 runSpacing: 12,
                                 runAlignment: WrapAlignment.spaceEvenly,
                                 children: directionalMyCheckboxes!.map((
                                   element,
                                 ) {
                                   return SizedBox(
                                     width: 106.3,
                                     height: 56,
                                     child: element,
                                   );
                                 }).toList(),
                               )
                             : Row(
                                 mainAxisSize: MainAxisSize.min,
                                 children: directionalMyCheckboxes!
                                     .map((e) => Expanded(child: e))
                                     .toList(),
                               ),
                       )),
         ),
         onChangeGroup: (ids) {
           selectIds = ids;
           onCheckBoxGroupChange?.call(ids);
         },
         checkedIds: selectIds,
         maxChecked: maxSelected,
       );

  @override
  State<StatefulWidget> createState() {
    return MyCheckboxGroupContainerState();
  }
}

/// The state of a [MyCheckboxGroupContainer].
class MyCheckboxGroupContainerState extends MyCheckboxGroupState {}

/// Signature of the callback that reports the ids of the checked checkboxes of
/// a [MyCheckboxGroupContainer].
typedef MyOnCheckBoxGroupChange = void Function(List<String> ids);
