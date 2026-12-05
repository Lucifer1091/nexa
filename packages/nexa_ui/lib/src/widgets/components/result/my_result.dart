import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../../packages/gap/src/widgets/gap.dart';
import '../text/my_text.dart';

/// The theme of a [MyResult], which selects its default icon.
enum MyResultTheme {
  /// An informational icon in the primary color.
  primary,

  /// A check mark in the success color.
  success,

  /// A warning triangle in the warning color.
  warning,

  /// A cross in the destructive color.
  error,
}

/// A result page body that shows an icon, a title and an optional subtitle,
/// centered in a column.
///
/// Typically used for the outcome of an operation, such as a success or an
/// error state.
///
/// ```dart
/// const MyResult(
///   theme: MyResultTheme.success,
///   title: 'Payment completed',
///   subtitle: 'A receipt was sent to your email.',
/// )
/// ```
class MyResult extends StatelessWidget {
  /// Creates a [MyResult].
  const MyResult({
    super.key,
    this.theme = MyResultTheme.primary,
    this.icon,
    this.iconSize,
    this.iconColor,
    this.title = '',
    this.subtitle,
    this.titleStyle,
    this.subtitleStyle,
  });

  /// The theme that selects the default [icon] when none is given.
  final MyResultTheme theme;

  /// The icon shown above the title.
  ///
  /// When null, a 70 pixel icon matching [theme] is shown.
  final Widget? icon;

  /// The main text, shown below the icon.
  final String title;

  /// The text styles of the title and of the subtitle.
  ///
  /// They default to the theme's `titleLarge` and `bodyMedium` styles.
  final TextStyle? titleStyle, subtitleStyle;

  /// Optional secondary text shown below the title.
  final String? subtitle;

  /// The intended size of the icon.
  ///
  /// Currently not applied: the default icon is always 70 pixels.
  final double? iconSize;

  /// The intended color of the icon.
  ///
  /// Currently not applied: the default icon uses the color of [theme].
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final Widget displayIcon = icon ?? _getDefaultIconByTheme(context, theme);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        displayIcon,
        const Gap(16),
        MyText(
          title,
          style: titleStyle ?? context.titleLarge,
          textAlign: TextAlign.center,
        ),
        const Gap(4),
        if (subtitle != null) ...[
          MyText(
            subtitle,
            style: subtitleStyle ?? context.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  Widget _getDefaultIconByTheme(BuildContext context, MyResultTheme theme) {
    switch (theme) {
      case MyResultTheme.success:
        return Icon(
          CupertinoIcons.check_mark_circled_solid,
          color: MyColors.success,
          size: 70,
        );
      case MyResultTheme.error:
        return Icon(
          CupertinoIcons.xmark_circle_fill,
          color: context.colorScheme.destructive,
          size: 70,
        );
      case MyResultTheme.warning:
        return Icon(
          CupertinoIcons.exclamationmark_triangle_fill,
          color: MyColors.warning,
          size: 70,
        );
      case MyResultTheme.primary:
        return Icon(
          Icons.info_rounded,
          color: context.colorScheme.primary,
          size: 70,
        );
    }
  }
}
