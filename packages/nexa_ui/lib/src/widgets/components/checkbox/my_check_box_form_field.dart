import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../form/field.dart';
import './my_check_box.dart';

/// A form field that holds the bool value of a [MyCheckbox].
///
/// Use it inside a [MyForm]. The value defaults to false when it is null.
class MyCheckboxFormField extends MyFormBuilderField<bool> {
  /// Creates a form field showing a checkbox with the given [initialValue].
  ///
  /// [title], [subtitle], [shape], [size], [showDivider] and [duration]
  /// configure
  /// the checkbox; [onChanged] and [validator] receive bool values.
  MyCheckboxFormField({
    required bool initialValue,

    super.id,
    super.key,
    super.onSaved,
    super.forceErrorText,
    super.label,
    super.error,
    super.description,
    void Function(bool)? onChanged,
    super.valueTransformer,
    super.onReset,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.focusNode,

    String? title,
    String? subtitle,
    MyCheckboxShape? shape,
    bool showDivider = false,
    String? Function(bool)? validator,
    MyCheckboxSize size = MyCheckboxSize.small,
    Duration? duration,
  }) : super(
         initialValue: initialValue,
         onChanged: onChanged == null ? null : (v) => onChanged(v ?? false),
         validator: validator == null ? null : (v) => validator(v ?? false),
         builder: (field) {
           final state = field as _MyFormBuilderCheckboxState;
           return MyCheckbox(
             checked: state.value,
             onChanged: state.didChange,
             enabled: state.enabled,
             size: size,
             duration: duration,
             title: title,
             subtitle: subtitle,
             shape: shape,
             showDivider: showDivider,
             checkBoxStartSpace: 0,
             insetSpacing: 0,
             subtitlePadding: EdgeInsetsDirectional.only(end: 16, start: 32),
             margin: EdgeInsets.zero,
           );
         },
       );

  @override
  MyFormBuilderFieldState<MyCheckboxFormField, bool> createState() =>
      _MyFormBuilderCheckboxState();
}

class _MyFormBuilderCheckboxState
    extends MyFormBuilderFieldState<MyCheckboxFormField, bool> {}
