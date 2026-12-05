import 'package:material_ui/material_ui.dart';

import '../button/my_button.dart';
import '../button/my_button_style.dart';

/// Describes one button of a dialog: its label, look and action.
class MyDialogButtonOptions {
  /// Creates a [MyDialogButtonOptions] with the given [title].
  MyDialogButtonOptions({
    required this.title,
    this.action,
    this.titleColor,
    this.titleSize,
    this.style,
    this.type,
    this.height,
    this.fontWeight,
  });

  /// The label of the button.
  final String title;

  /// The color of the label, or `null` to use the default of the button type.
  Color? titleColor;

  /// The font size of the label.
  final double? titleSize;

  /// The font weight of the label.
  final FontWeight? fontWeight;

  /// The style of the button.
  final MyButtonStyle? style;

  /// The type of the button, which decides its default colors.
  final MyButtonType? type;

  /// The height of the button.
  final double? height;

  /// Called when the button is pressed.
  ///
  /// When `null`, pressing the button just pops the dialog route.
  final VoidCallback? action;
}
