import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../overlays/my_overlay_scope.dart';
import '../utilities/my_platform.dart';
import '../widgets/common/my_platform_scope.dart';
import 'my_ui_defaults.dart';

/// The default duration of theme change animations.
const kDefaultDuration = Duration(milliseconds: 150);

/// The root widget of a nexa_ui application.
///
/// Place it above the app content, for example in `MaterialApp.builder`. It
/// provides the [MyTheme] (selected from [theme] and [darkTheme] by
/// [themeMode]), the translations, a [MyOverlayScope] with the toast and
/// loading controllers, the component [MyUIDefaults], and scroll behavior for
/// the subtree.
class MyUILayer extends StatelessWidget {
  /// Creates a UI layer that applies [theme] to [child] or to the result of
  /// [builder].
  const MyUILayer({
    required this.theme,
    super.key,
    this.child,
    this.builder,
    this.darkTheme,
    this.themeMode = ThemeMode.system,
    this.typography,
    this.enableThemeAnimation = true,
    this.enableFocusOutline = true,
    this.duration,
    this.translationsResolver,
    this.platform,
    this.defaults,
  });

  /// The widget below the layer.
  ///
  /// Ignored if [builder] is given, which receives it.
  final Widget? child;

  /// The color scheme used in light mode, and in dark mode when [darkTheme] is
  /// `null`.
  final MyColorScheme theme;

  /// The color scheme used in dark mode.
  final MyColorScheme? darkTheme;

  /// The text styles of the theme, or `null` for [MyTypography.geist].
  final MyTypography? typography;

  /// Whether to use [theme] or [darkTheme], or follow the system brightness.
  final ThemeMode themeMode;

  /// Builds the content of the layer, receiving [child].
  final Widget Function(BuildContext context, Widget? child)? builder;

  /// Whether theme changes are animated.
  ///
  /// Animations are skipped when the system disables them.
  final bool enableThemeAnimation;

  /// Whether focusable widgets draw a focus outline.
  final bool enableFocusOutline;

  /// How long theme changes animate, or `null` for [kDefaultDuration].
  final Duration? duration;

  /// Provides custom [MyTranslations] for a locale, or `null` to use English.
  final MyTranslationsResolver? translationsResolver;

  /// Platform services (opening links, picking files) for components such as
  /// `MyLinkText` and `MyUpload`. Use `MyPlatformServices` from nexa_services,
  /// or your own [MyPlatformDelegate].
  final MyPlatformDelegate? platform;

  /// Defaults for components in the subtree, such as the loading widget of
  /// `MyDataHandler` or the delay of `MyDelayedBuilder`.
  ///
  /// When `null`, the defaults of an enclosing [MyUIDefaultsScope] are kept,
  /// or `const MyUIDefaults()` is used.
  final MyUIDefaults? defaults;

  @override
  Widget build(BuildContext context) {
    final animationsEnabled =
        enableThemeAnimation && !MediaQuery.disableAnimationsOf(context);
    final platformBrightness = MediaQuery.platformBrightnessOf(context);
    final myTheme =
        themeMode == ThemeMode.dark ||
            (themeMode == ThemeMode.system &&
                platformBrightness == Brightness.dark)
        ? darkTheme ?? theme
        : theme;

    final Widget layer = Localizations.override(
      context: context,
      delegates: [MyLocalizationsDelegate(resolver: translationsResolver)],
      child: MyOverlayScopeHost(
        child: MyAnimatedTheme(
          enableThemeAnimation: animationsEnabled,
          duration: duration ?? kDefaultDuration,
          data: MyThemeData(
            colorScheme: myTheme,
            enableFocusOutline: enableFocusOutline,
            typography: typography ?? MyTypography.geist(),
          ),
          child: Builder(
            builder: (context) {
              final theme = MyTheme.of(context);
              return MyScrollWrapper(
                scrollbars: MyPlatform.isDesktopOrWeb,
                child: IconTheme.merge(
                  data: IconThemeData(color: theme.colorScheme.foreground),
                  child: builder != null
                      ? Builder(builder: (context) => builder!(context, child))
                      : child ?? const SizedBox.shrink(),
                ),
              );
            },
          ),
        ),
      ),
    );
    // Always insert the scope (inheriting the enclosing delegate when
    // [platform] is null) so switching [platform] keeps the app mounted.
    return buildStableMyPlatformScope(
      context: context,
      delegate: platform,
      // Always insert the scope so switching [defaults] keeps the app mounted.
      child: MyUIDefaultsScope(
        defaults: defaults ?? MyUIDefaults.of(context),
        child: layer,
      ),
    );
  }
}

/// Provides a [MyThemeData], optionally animating changes to it.
class MyAnimatedTheme extends StatelessWidget {
  /// Creates a widget that provides [data] to [child].
  const MyAnimatedTheme({
    required this.data,
    required this.duration,
    required this.child,
    super.key,
    this.curve = Curves.linear,
    this.onEnd,
    this.enableThemeAnimation = true,
  });

  /// The widget below this one.
  final Widget child;

  /// The theme data to provide.
  final MyThemeData data;

  /// How long a change of [data] animates.
  final Duration duration;

  /// The curve of the animation.
  final Curve curve;

  /// Not used by this widget.
  final VoidCallback? onEnd;

  /// Whether changes of [data] are animated.
  ///
  /// When `false` or when [duration] is zero, the data is applied immediately.
  final bool enableThemeAnimation;

  @override
  Widget build(BuildContext context) {
    // Always return the same widget type so toggling animations (for example
    // the OS reduce-motion setting) keeps the subtree, and its state, mounted.
    // A zero duration applies changes immediately.
    return MyThemeAnimation(
      data: data,
      duration: enableThemeAnimation ? duration : Duration.zero,
      curve: curve,
      child: child,
    );
  }
}
