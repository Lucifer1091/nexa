import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../form/field.dart';
import './otp_field.dart';

/// A form field that wraps a [MyOtp] and stores the code as a [String].
///
/// Empty slots are represented by spaces in the value, so the value always has
/// [MyOtp.maxLength] characters. The validator receives only the entered
/// characters, without the spaces of empty slots, so a required check can test
/// `isEmpty` and a complete check can compare the length with `maxLength`.
class MyOtpFormField extends MyFormBuilderField<String> {
  /// Creates a [MyOtpFormField] for a code of [maxLength] characters.
  MyOtpFormField({
    /// {@macro MyOtp.maxLength}
    required int maxLength,

    /// {@macro MyOtp.children}
    required List<Widget> children,

    super.id,
    super.key,
    super.onSaved,
    super.forceErrorText,

    /// {@macro MyFormBuilderField.validator}
    String? Function(String)? validator,

    /// {@macro MyOtp.initialValue}
    super.initialValue,

    /// {@macro MyOtp.enabled}
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.label,
    super.error,
    super.description,

    /// {@macro MyOtp.onChanged}
    void Function(String)? onChanged,
    super.valueTransformer,
    super.onReset,
    super.readOnly,

    /// {@macro MyOtp.gap}
    double? gap,

    /// {@macro MyOtp.jumpToNextWhenFilled}
    bool jumpToNextWhenFilled = true,

    /// {@macro MyOtp.inputFormatters}
    List<TextInputFormatter>? inputFormatters,

    /// {@macro MyOtp.keyboardType}
    TextInputType? keyboardType,
  }) : super(
         validator: validator == null
             ? null
             : (v) => validator((v ?? '').replaceAll(' ', '')),
         onChanged: onChanged == null
             ? null
             : (v) => onChanged(v ?? ''.padRight(maxLength)),
         builder: (field) {
           final state = field as _MyOtpFormFieldState;
           // A new key on reset remounts the OTP so its slots are cleared and
           // refilled from the initial value.
           return MyOtp(
             key: ValueKey(state._resetCount),
             enabled: state.enabled,
             readOnly: state.widget.readOnly,
             keyboardType: keyboardType,
             inputFormatters: inputFormatters,
             gap: gap,
             maxLength: maxLength,
             jumpToNextWhenFilled: jumpToNextWhenFilled,
             onChanged: state.didChange,
             initialValue: state.initialValue,
             children: children,
           );
         },
       );

  @override
  MyFormBuilderFieldState<MyOtpFormField, String> createState() =>
      _MyOtpFormFieldState();
}

class _MyOtpFormFieldState
    extends MyFormBuilderFieldState<MyOtpFormField, String> {
  int _resetCount = 0;

  @override
  void reset() {
    _resetCount++;
    super.reset();
  }
}
