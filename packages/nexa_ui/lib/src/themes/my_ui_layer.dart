import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../overlays/my_overlay_scope.dart';
import '../utilities/my_platform.dart';
import '../widgets/common/my_platform_scope.dart';

const kDefaultDuration = Duration(milliseconds: 150);

class MyUILayer extends StatelessWidget {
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
  });

  final Widget? child;
  final MyColorScheme theme;
  final MyColorScheme? darkTheme;
  final MyTypography? typography;
  final ThemeMode themeMode;
  final Widget Function(BuildContext context, Widget? child)? builder;
  final bool enableThemeAnimation;
  final bool enableFocusOutline;
  final Duration? duration;
  final MyTranslationsResolver? translationsResolver;

  /// Platform services (opening links, picking files) for components such as
  /// `MyLinkText` and `MyUpload`. Use `PlatformServices` from nexa_services,
  /// or your own [MyPlatformDelegate].
  final MyPlatformDelegate? platform;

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
    final delegate = platform;
    return delegate == null
        ? layer
        : MyPlatformScope(delegate: delegate, child: layer);
  }
}

class MyAnimatedTheme extends StatelessWidget {
  const MyAnimatedTheme({
    required this.data,
    required this.duration,
    required this.child,
    super.key,
    this.curve = Curves.linear,
    this.onEnd,
    this.enableThemeAnimation = true,
  });

  final Widget child;
  final MyThemeData data;
  final Duration duration;
  final Curve curve;
  final VoidCallback? onEnd;
  final bool enableThemeAnimation;

  @override
  Widget build(BuildContext context) {
    if (!enableThemeAnimation || duration == Duration.zero) {
      return MyTheme(data: data, child: child);
    }

    return MyThemeAnimation(
      data: data,
      duration: duration,
      curve: curve,
      child: child,
    );
  }
}
