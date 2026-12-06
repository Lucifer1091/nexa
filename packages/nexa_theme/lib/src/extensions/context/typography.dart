import 'package:material_ui/material_ui.dart';

import '../../themes/theme.dart';
import '../../themes/typography.dart';

/// Typography shortcuts for [BuildContext].
///
/// Exposes [MyTypography] tokens directly from the active [MyTheme].
///
/// Example:
/// ```dart
/// Text(
///   'Section Title',
///   style: context.textTheme.titleLarge,
/// );
/// ```
extension ContextTypographyExtension on BuildContext {
  /// Returns the nearest [DefaultTextStyle] widget.
  ///
  /// Use `defaultTextStyle.style` to access the inherited [TextStyle].
  DefaultTextStyle get defaultTextStyle => DefaultTextStyle.of(this);

  /// Returns the package typography from the active theme.
  MyTypography get textTheme => MyTheme.of(this).typography;
}
