import 'package:flutter/widgets.dart';

/// An extension of [TextEditingController] that stores the previous value.
class MyTextEditController extends TextEditingController {
  /// Creates a controller with the initial [text].
  MyTextEditController({super.text});

  /// Creates a controller from an existing [TextEditingValue].
  MyTextEditController.fromValue(TextEditingValue super.value)
    : super.fromValue();

  /// The value held before the most recent change, or null if it has not
  /// changed yet.
  TextEditingValue? previous;

  @override
  set value(TextEditingValue newValue) {
    if (newValue == value) return;
    previous = value;
    super.value = newValue;
  }

  /// Whether [text] is empty.
  bool get isEmpty => text.isEmpty;

  /// Whether [text] is not empty.
  bool get isNotEmpty => text.isNotEmpty;

  /// The number of UTF-16 code units in [text].
  int get length => text.length;

  /// Appends [input] to the end of [text].
  void append(String input) => text = '$text$input';

  /// Appends a line break followed by [input] to the end of [text].
  void appendNewLine(String input) => text = '$text\n$input';

  /// Select all the [text]
  void selectAll() {
    selection = TextSelection(baseOffset: 0, extentOffset: text.length);
  }
}
