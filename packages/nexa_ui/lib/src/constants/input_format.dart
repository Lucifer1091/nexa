import 'dart:math' as math;

import 'package:flutter/services.dart';

/// A list of [TextInputFormatter]s, as accepted by `TextField.inputFormatters`.
typedef MyFormatters = List<TextInputFormatter>;

/// A utility class for creating various input formatters for text fields.
///
/// The `MyInputFormat` class provides static methods to create formatters
/// that restrict input to specific formats such as numbers, decimals,
/// alphabets, etc. Each method returns a list of [TextInputFormatter]
/// which can be applied to text fields.
///
/// Example usage:
/// ```dart
/// // Apply number formatter with a maximum length of 8 characters
/// inputFormatters: MyInputFormat.number(max: 8);
///
/// // Apply email formatter with a maximum length of 100 characters
/// inputFormatters: MyInputFormat.email(max: 100);
/// ```
/// Remember Input Formatters can be chained so their order matters
/// means output of 1st formatter is used in 2nd formatter.
abstract final class MyInputFormat {
  /// Formatters that accept only a number from 0 to 100 with at most two
  /// decimal places.
  ///
  /// Commas are replaced by periods and input that would make the text invalid
  /// is rejected.
  static final percentage = <TextInputFormatter>[
    // Replace comma with a period to ensure decimal consistency
    FilteringTextInputFormatter.deny(',', replacementString: '.'),

    // Allow numbers between 0 and 100 with up to two decimal places
    TextInputFormatter.withFunction((oldValue, newValue) {
      final text = newValue.text;

      // Allow empty input
      if (text.isEmpty) return newValue;

      // Validate numbers between 0 and 100 with up to two decimal places
      final regex = RegExp(r'^100$|^100\.0{0,2}$|^\d{1,2}(\.\d{0,2})?$');

      if (regex.hasMatch(text)) return newValue;

      // If invalid, return the old value
      return oldValue;
    }),
  ];

  /// Returns a list of [TextInputFormatter] that allows only numeric input.
  ///
  /// The [max] parameter specifies the maximum length of the input.
  ///
  /// Example usage:
  /// ```dart
  /// inputFormatters: MyInputFormat.number(max: 8);
  /// ```
  static List<TextInputFormatter> number({int max = 8}) => <TextInputFormatter>[
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(
      max,
      maxLengthEnforcement: MaxLengthEnforcement.enforced,
    ),
  ];

  /// Returns a list of [TextInputFormatter] that allows only decimal input.
  ///
  /// The [max] parameter specifies the maximum length of the input.
  ///
  /// Example usage:
  /// ```dart
  /// inputFormatters: MyInputFormat.decimal(max: 15);
  /// ```
  static List<TextInputFormatter> decimal({int max = 15}) =>
      <TextInputFormatter>[
        FilteringTextInputFormatter.deny(',', replacementString: '.'),
        _allowWhole(RegExp(r'^\d*\.?\d*$')),
        LengthLimitingTextInputFormatter(
          max,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
        ),
      ];

  /// Returns a list of [TextInputFormatter] that allows decimal input with specified decimal places.
  ///
  /// The [max] parameter specifies the maximum length of the input.
  /// The [dp] parameter specifies the number of decimal places.
  ///
  /// Example usage:
  /// ```dart
  /// inputFormatters: MyInputFormat.decimalWithDp(max: 15, dp: 2);
  /// ```
  static List<TextInputFormatter> decimalWithDp({int max = 15, int dp = 2}) =>
      <TextInputFormatter>[
        FilteringTextInputFormatter.deny(',', replacementString: '.'),
        _allowWhole(
          RegExp(
            r'^\d*\.?\d{0,'
            '$dp'
            r'}$',
          ),
        ),
        LengthLimitingTextInputFormatter(
          max,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
        ),
      ];

  /// Returns a list of [TextInputFormatter] that allows signed decimal input with specified decimal places.
  ///
  /// The [max] parameter specifies the maximum length of the input.
  /// The [dp] parameter specifies the number of decimal places.
  ///
  /// Example usage:
  /// ```dart
  /// inputFormatters: MyInputFormat.signNumber(max: 15, dp: 2);
  /// ```
  static List<TextInputFormatter> signNumber({int max = 15, int dp = 2}) =>
      <TextInputFormatter>[
        FilteringTextInputFormatter.deny(',', replacementString: '.'),
        _allowWhole(
          RegExp(
            r'^[-+]?\d*\.?\d{0,'
            '$dp'
            r'}$',
          ),
        ),
        LengthLimitingTextInputFormatter(
          max,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
        ),
      ];

  /// Returns a list of [TextInputFormatter] that allows only alphabetic input.
  ///
  /// The [max] parameter specifies the maximum length of the input.
  ///
  /// Example usage:
  /// ```dart
  /// inputFormatters: MyInputFormat.alphabets(max: 30);
  /// ```
  static List<TextInputFormatter> alphabets({int max = 30}) =>
      <TextInputFormatter>[
        FilteringTextInputFormatter.allow(RegExp('[a-zA-Z]')),
        LengthLimitingTextInputFormatter(
          max,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
        ),
      ];

  /// Returns a list of [TextInputFormatter] that allows alphanumeric input.
  ///
  /// The [max] parameter specifies the maximum length of the input.
  ///
  /// Example usage:
  /// ```dart
  /// inputFormatters: MyInputFormat.alphaNumeric(max: 30);
  /// ```
  static List<TextInputFormatter> alphaNumeric({int max = 30}) =>
      <TextInputFormatter>[
        FilteringTextInputFormatter.allow(RegExp('[0-9a-zA-Z ]')),
        LengthLimitingTextInputFormatter(
          max,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
        ),
      ];

  /// Returns a list of [TextInputFormatter] that allows phone number input.
  ///
  /// The [max] parameter specifies the maximum length of the input.
  ///
  /// Example usage:
  /// ```dart
  /// inputFormatters: MyInputFormat.phoneNo(max: 10);
  /// ```
  static List<TextInputFormatter> phoneNo({int max = 10}) =>
      <TextInputFormatter>[
        FilteringTextInputFormatter.allow(RegExp(r'^\+?\d*')),
        LengthLimitingTextInputFormatter(
          max,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
        ),
      ];

  /// Returns a list of [TextInputFormatter] that allows email input.
  ///
  /// The [max] parameter specifies the maximum length of the input.
  ///
  /// Example usage:
  /// ```dart
  /// inputFormatters: MyInputFormat.email(max: 100);
  /// ```
  static List<TextInputFormatter> email({int max = 100}) =>
      <TextInputFormatter>[
        FilteringTextInputFormatter.deny(RegExp(r'[/\\]')),
        LengthLimitingTextInputFormatter(
          max,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
        ),
      ];

  /// Returns a list of [TextInputFormatter] that allows numeral input with basic arithmetic operators.
  ///
  /// The [max] parameter specifies the maximum length of the input.
  ///
  /// Example usage:
  /// ```dart
  /// inputFormatters: MyInputFormat.numeral(max: 15);
  /// ```
  static List<TextInputFormatter> numeral({int max = 15}) =>
      <TextInputFormatter>[
        FilteringTextInputFormatter.deny(',', replacementString: '.'),
        FilteringTextInputFormatter.allow(RegExp('[0-9-+/*]')),
        LengthLimitingTextInputFormatter(
          max,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
        ),
      ];

  /// Returns a [TextInputFormatter] that denies spaces.
  ///
  /// Example usage:
  /// ```dart
  /// inputFormatters: MyInputFormat.denySpace;
  /// ```
  static final List<TextInputFormatter> denySpace = <TextInputFormatter>[
    FilteringTextInputFormatter.deny(RegExp(r'\s')),
  ];

  /// Returns a [TextInputFormatter] that denies leading spaces.
  ///
  /// Example usage:
  /// ```dart
  /// inputFormatters: MyInputFormat.denyStartSpace;
  /// ```
  static final List<TextInputFormatter> denyStartSpace = <TextInputFormatter>[
    MyNoLeadingSpaceFormatter(),
  ];
}

/// A text input formatter that removes leading spaces from input text.
///
/// This formatter ensures that any input text does not begin with a space
/// character by trimming leading spaces when detected.
///
/// Example usage:
/// ```dart
/// TextField(
///   inputFormatters: [
///     MyNoLeadingSpaceFormatter(),
///   ],
/// )
/// ```
/// Keeps an edit only when the whole text matches [pattern], otherwise keeps
/// the previous value.
///
/// `FilteringTextInputFormatter.allow` with an anchored pattern keeps only
/// matching substrings, so one invalid keystroke (a second `.`) cleared the
/// whole field.
TextInputFormatter _allowWhole(RegExp pattern) {
  return TextInputFormatter.withFunction(
    (oldValue, newValue) =>
        pattern.hasMatch(newValue.text) ? newValue : oldValue,
  );
}

/// A [TextInputFormatter] that removes whitespace at the start of the text.
class MyNoLeadingSpaceFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.startsWith(' ')) {
      final String trimmedText = newValue.text.trimLeft();
      final removed = newValue.text.length - trimmedText.length;

      // Shift the caret left by the number of removed characters, so it stays
      // next to the same character.
      int shift(int offset) =>
          offset < 0 ? offset : math.max(0, offset - removed);

      return TextEditingValue(
        text: trimmedText,
        selection: newValue.selection.copyWith(
          baseOffset: shift(newValue.selection.baseOffset),
          extentOffset: shift(newValue.selection.extentOffset),
        ),
      );
    }

    return newValue;
  }
}

/// A text input formatter that does not allow spaces.
///
/// This formatter ensures that any input text does not contain whitespace
/// by removing all whitespace characters when detected.
///
/// Example usage:
/// ```dart
/// TextField(
///   inputFormatters: [
///     MyNoSpaceFormatter(),
///   ],
/// )
/// ```
class MyNoSpaceFormatter extends TextInputFormatter {
  static final RegExp _whiteSpace = RegExp(r'\s+');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (_whiteSpace.hasMatch(newValue.text)) {
      final String trimmedText = newValue.text.replaceAll(_whiteSpace, '');

      return TextEditingValue(
        text: trimmedText,
        selection: TextSelection(
          baseOffset: trimmedText.length,
          extentOffset: trimmedText.length,
        ),
      );
    }

    return newValue;
  }
}

/// A text input formatter for formatting IP address input.
///
/// This formatter ensures that the input text adheres to the format of an IPv4 address,
/// allowing only valid characters and ensuring correct placement of dots ('.') to separate
/// IP address octets. It also limits each octet to values between 0 and 255.
///
/// Example usage:
/// ```dart
/// TextField(
///   inputFormatters: [
///     MyIpAddressInputFormatter(),
///   ],
///   keyboardType: TextInputType.number,
///   decoration: InputDecoration(
///     labelText: 'Enter IP Address',
///   ),
/// )
/// ```
class MyIpAddressInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;

    if (newValue.selection.baseOffset == 0) {
      return newValue;
    }

    int dotCounter = 0;
    final buffer = StringBuffer();
    String ipField = '';

    for (int i = 0; i < text.length; i++) {
      final char = text[i];

      if (dotCounter < 4) {
        if (char != '.') {
          if (char.codeUnitAt(0) < 48 || char.codeUnitAt(0) > 57) {
            continue;
          }

          ipField += char;
          if (ipField.length < 3) {
            buffer.write(char);
          } else if (ipField.length == 3) {
            final octet = int.tryParse(ipField);
            if (octet != null && octet <= 255) {
              buffer.write(char);
            } else {
              if (dotCounter < 3) {
                buffer.write('.');
                dotCounter++;
                buffer.write(char);
                ipField = char;
              }
            }
          } else if (ipField.length == 4) {
            if (dotCounter < 3) {
              buffer.write('.');
              dotCounter++;
              buffer.write(char);
              ipField = char;
            }
          }
        } else {
          if (dotCounter < 3) {
            buffer.write('.');
            dotCounter++;
            ipField = '';
          }
        }
      }
    }

    final string = buffer.toString();
    return newValue.copyWith(
      text: string,
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}

/// A [TextInputFormatter] that converts the text to upper case.
class MyUpperCaseTextInputFormatter extends TextInputFormatter {
  /// Creates a formatter that converts the text to upper case.
  const MyUpperCaseTextInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}

/// A [TextInputFormatter] that converts the text to lower case.
class MyLowerCaseTextInputFormatter extends TextInputFormatter {
  /// Creates a formatter that converts the text to lower case.
  const MyLowerCaseTextInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toLowerCase(),
      selection: newValue.selection,
    );
  }
}
