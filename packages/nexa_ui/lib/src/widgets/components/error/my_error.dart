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
/// Screen readers skip the icon and read the title as a heading, announced
/// when the message appears (a live region).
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
  }) : _presetTexts = false;

  /// Creates a [MyError] for an unknown error with preset texts.
  ///
  /// [title] and [subtitle] default to [MyTranslations.errorTitle] and
  /// [MyTranslations.errorSubtitle].
  const MyError.generic({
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
  }) : type = MyErrorType.generic,
       _presetTexts = true;

  /// Creates a [MyError] for an empty state with preset texts.
  ///
  /// [title] and [subtitle] default to [MyTranslations.emptyTitle] and
  /// [MyTranslations.emptySubtitle].
  const MyError.empty({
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
  }) : type = MyErrorType.empty,
       _presetTexts = true;

  /// Creates a [MyError] for a missing connection with preset texts.
  ///
  /// [title] and [subtitle] default to [MyTranslations.noInternetTitle] and
  /// [MyTranslations.noInternetSubtitle].
  const MyError.noInternet({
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
  }) : type = MyErrorType.noInternet,
       _presetTexts = true;

  /// Creates a [MyError] for restricted access with preset texts.
  ///
  /// [title] and [subtitle] default to [MyTranslations.restrictedTitle] and
  /// [MyTranslations.restrictedSubtitle].
  const MyError.restricted({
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
  }) : type = MyErrorType.restricted,
       _presetTexts = true;

  /// Creates a [MyError] for a missing page with preset texts.
  ///
  /// [title] and [subtitle] default to [MyTranslations.pageNotFoundTitle] and
  /// [MyTranslations.pageNotFoundSubtitle].
  const MyError.pageNotFound({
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
  }) : type = MyErrorType.pageNotFound,
       _presetTexts = true;

  /// The kind of problem, which selects the default [icon].
  final MyErrorType type;

  /// A widget shown instead of the default icon of [type].
  final Widget? icon;

  /// The size of the default icon, defaults to 96.
  final double? iconSize;

  /// The color of the default icon, defaults to a faded muted foreground.
  final Color? iconColor;

  /// The headline and the explanatory text shown below the icon.
  ///
  /// The named constructors fill them from [MyTranslations] when `null`.
  final String? title, subtitle;

  /// Whether `null` [title] and [subtitle] fall back to the texts of [type].
  final bool _presetTexts;

  /// The text styles of [title] and [subtitle].
  final TextStyle? titleStyle, subtitleStyle;

  /// A widget shown below the texts instead of the default button.
  final Widget? action;

  /// Called when the default button is tapped.
  ///
  /// The button is only shown when this or [action] is set.
  final VoidCallback? onAction;

  /// The label of the default button, defaults to
  /// [MyTranslations.tryAgain].
  final String? buttonText;

  /// The type of the default button, defaults to [MyButtonType.primary].
  final MyButtonType? buttonType;

  @override
  Widget build(BuildContext context) {
    final t = MyTranslations.of(context);
    final title =
        this.title ??
        (_presetTexts
            ? switch (type) {
                MyErrorType.generic => t.errorTitle,
                MyErrorType.empty => t.emptyTitle,
                MyErrorType.noInternet => t.noInternetTitle,
                MyErrorType.restricted => t.restrictedTitle,
                MyErrorType.pageNotFound => t.pageNotFoundTitle,
              }
            : null);
    final subtitle =
        this.subtitle ??
        (_presetTexts
            ? switch (type) {
                MyErrorType.generic => t.errorSubtitle,
                MyErrorType.empty => t.emptySubtitle,
                MyErrorType.noInternet => t.noInternetSubtitle,
                MyErrorType.restricted => t.restrictedSubtitle,
                MyErrorType.pageNotFound => t.pageNotFoundSubtitle,
              }
            : null);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Decorative: the title says what happened.
        ExcludeSemantics(child: icon ?? _getIcon(context)),
        const MyGap(16),
        if (title != null) ...[
          // A heading, announced when the error appears.
          Semantics(
            header: true,
            liveRegion: true,
            child: MyText(
              title,
              style: titleStyle ?? context.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ),
          const MyGap(4),
        ],
        if (subtitle != null) ...[
          MyText(
            subtitle,
            style: subtitleStyle ?? context.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
        if (action != null || onAction != null) ...[
          const MyGap(24),
          action ??
              MyButton(
                text: buttonText ?? t.tryAgain,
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
