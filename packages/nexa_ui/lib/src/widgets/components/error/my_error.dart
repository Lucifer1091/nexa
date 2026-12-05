import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../../packages/gap/src/widgets/gap.dart';
import '../button/my_button.dart';
import '../text/my_text.dart';

/// The kind of problem a [MyError] reports; it selects the default icon.
enum MyErrorType {
  /// An unknown error.
  generic,

  /// No data to show.
  empty,

  /// The device has no internet connection.
  noInternet,

  /// The user is not allowed to see the content.
  restricted,

  /// The requested page does not exist.
  pageNotFound,
}

/// A centered message for error and empty states.
///
/// Shows an icon, a [title], a [subtitle] and, when [action] or [onAction] is
/// given, a retry button. The named constructors preset the texts for common
/// cases.
///
/// ```dart
/// MyError.noInternet(onAction: () => reload())
/// ```
class MyError extends StatelessWidget {
  /// Creates a [MyError] of the given [type].
  ///
  /// Unlike the named constructors it has no default [title] or [subtitle].
  const MyError({
    this.type = MyErrorType.generic,
    this.icon,
    this.iconSize,
    this.iconColor,
    this.title,
    this.subtitle,
    this.titleStyle,
    this.subtitleStyle,
    this.action,
    this.onAction,
    this.buttonText,
    this.buttonType,
    super.key,
  });

  /// Creates a [MyError] for an unknown error with preset texts.
  const MyError.generic({
    this.icon,
    this.iconSize,
    this.iconColor,
    this.title = 'Something Went Wrong !!',
    this.subtitle = 'The application has encountered an unknown error.\nPlease try again later.',
    this.titleStyle,
    this.subtitleStyle,
    this.action,
    this.onAction,
    this.buttonText,
    this.buttonType,
    super.key,
  }) : type = MyErrorType.generic;

  /// Creates a [MyError] for an empty state with preset texts.
  const MyError.empty({
    this.icon,
    this.iconSize,
    this.iconColor,
    this.title = 'No Records Found !!',
    this.subtitle =
        'If using a custom view, try adjusting the filters.\n'
        'Otherwise, create some data !',
    this.titleStyle,
    this.subtitleStyle,
    this.action,
    this.onAction,
    this.buttonText,
    this.buttonType,
    super.key,
  }) : type = MyErrorType.empty;

  /// Creates a [MyError] for a missing connection with preset texts.
  const MyError.noInternet({
    this.icon,
    this.iconSize,
    this.iconColor,
    this.title = 'No Internet Connection !!',
    this.subtitle = 'Please check your internet connection and try again.',
    this.titleStyle,
    this.subtitleStyle,
    this.action,
    this.onAction,
    this.buttonText,
    this.buttonType,
    super.key,
  }) : type = MyErrorType.noInternet;

  /// Creates a [MyError] for restricted access with preset texts.
  const MyError.restricted({
    this.icon,
    this.iconSize,
    this.iconColor,
    this.title = 'Restricted Access !!',
    this.subtitle = 'Please refer to your system administrator.',
    this.titleStyle,
    this.subtitleStyle,
    this.action,
    this.onAction,
    this.buttonText,
    this.buttonType,
    super.key,
  }) : type = MyErrorType.restricted;

  /// Creates a [MyError] for a missing page with preset texts.
  const MyError.pageNotFound({
    this.icon,
    this.iconSize,
    this.iconColor,
    this.title = '404, Page Not Found !!',
    this.subtitle = "The page you are looking for doesn't seem to exist.",
    this.titleStyle,
    this.subtitleStyle,
    this.action,
    this.onAction,
    this.buttonText,
    this.buttonType,
    super.key,
  }) : type = MyErrorType.pageNotFound;

  /// The kind of problem, which selects the default [icon].
  final MyErrorType type;

  /// A widget shown instead of the default icon of [type].
  final Widget? icon;

  /// The size of the default icon, defaults to 96.
  final double? iconSize;

  /// The color of the default icon, defaults to a faded muted foreground.
  final Color? iconColor;

  /// The headline and the explanatory text shown below the icon.
  final String? title, subtitle;

  /// The text styles of [title] and [subtitle].
  final TextStyle? titleStyle, subtitleStyle;

  /// A widget shown below the texts instead of the default button.
  final Widget? action;

  /// Called when the default button is tapped.
  ///
  /// The button is only shown when this or [action] is set.
  final VoidCallback? onAction;

  /// The label of the default button, defaults to "Try Again".
  final String? buttonText;

  /// The type of the default button, defaults to [MyButtonType.primary].
  final MyButtonType? buttonType;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        icon ?? _getIcon(context),
        const Gap(16),
        if (title != null) ...[
          MyText(
            title,
            style: titleStyle ?? context.titleMedium,
            textAlign: TextAlign.center,
          ),
          const Gap(4),
        ],
        if (subtitle != null) ...[
          MyText(
            subtitle,
            style: subtitleStyle ?? context.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
        if (action != null || onAction != null) ...[
          const Gap(24),
          action ??
              MyButton(
                text: buttonText ?? 'Try Again',
                type: buttonType ?? MyButtonType.primary,
                onTap: onAction,
              ),
        ],
      ],
    );
  }

  Icon _getIcon(BuildContext context) {
    final size = iconSize ?? 96.0;
    final color =
        iconColor ?? context.colorScheme.mutedForeground.scaleAlpha(0.4);

    return switch (type) {
      MyErrorType.generic => Icon(
        Icons.error_rounded,
        size: size,
        color: color,
      ),
      MyErrorType.empty => Icon(Icons.report_rounded, size: size, color: color),
      MyErrorType.noInternet => Icon(
        Icons.perm_scan_wifi_rounded,
        size: size,
        color: color,
      ),
      MyErrorType.restricted => Icon(
        Icons.gpp_maybe_rounded,
        size: size,
        color: color,
      ),
      MyErrorType.pageNotFound => Icon(
        Icons.warning_rounded,
        size: size,
        color: color,
      ),
    };
  }
}
