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
/// Screen readers skip the icon and read the title as a heading, announced
/// when the result appears (a live region).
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
  /// When null, an icon matching [theme] is shown, sized by [iconSize] and
  /// colored by [iconColor].
  final Widget? icon;

  /// The main text, shown below the icon.
  final String title;

  /// The text styles of the title and of the subtitle.
  ///
  /// They default to the theme's `titleLarge` and `bodyMedium` styles.
  final TextStyle? titleStyle, subtitleStyle;

  /// Optional secondary text shown below the title.
  final String? subtitle;

  /// The size of the default icon; defaults to 70.
  ///
  /// Not applied to a custom [icon].
  final double? iconSize;

  /// The color of the default icon; defaults to the color of [theme].
  ///
  /// Not applied to a custom [icon].
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final Widget displayIcon = icon ?? _getDefaultIconByTheme(context, theme);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // The status is carried by the title, so the icon is not read.
        ExcludeSemantics(child: displayIcon),
        const MyGap(16),
        // A heading, announced when the result appears.
        Semantics(
          header: title.isNotEmpty ? true : null,
          liveRegion: title.isNotEmpty ? true : null,
          child: MyText(
            title,
            style: titleStyle ?? context.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
        ),
        const MyGap(4),
        if (subtitle != null) ...[
          MyText(
            subtitle,
            style: subtitleStyle ?? context.textTheme.bodyMedium,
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
          color: iconColor ?? MyColors.success,
          size: iconSize ?? 70,
        );
      case MyResultTheme.error:
        return Icon(
          CupertinoIcons.xmark_circle_fill,
          color: iconColor ?? context.colorScheme.destructive,
          size: iconSize ?? 70,
        );
      case MyResultTheme.warning:
        return Icon(
          CupertinoIcons.exclamationmark_triangle_fill,
          color: iconColor ?? MyColors.warning,
          size: iconSize ?? 70,
        );
      case MyResultTheme.primary:
        return Icon(
          Icons.info_rounded,
          color: iconColor ?? context.colorScheme.primary,
          size: iconSize ?? 70,
        );
    }
  }
}
