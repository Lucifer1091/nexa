import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../../packages/gap/src/widgets/gap.dart';
import '../text/my_text.dart';
import './indicators/my_loader_icon.dart';
import './indicators/my_loader_options.dart';

/// A loading indicator with an optional text label.
///
/// Shows [icon] (a circular indicator by default) and, when [text] is set, the
/// text below or next to it depending on [axis]. The [size] controls the
/// indicator size, the gap and the text style.
///
/// ```dart
/// const MyLoader(text: 'Loading', icon: MyLoaderIcon.dots)
/// ```
class MyLoader extends StatelessWidget {
  /// Creates a [MyLoader].
  const MyLoader({
    super.key,
    this.icon,
    this.gap,
    this.axis = Axis.vertical,
    this.text,
    this.style,
    this.textColor,
    this.refreshWidget,
    this.size = MyLoaderSize.medium,
    this.options,
    this.semanticsLabel,
  });

  /// What screen readers announce; defaults to [text], or to the translated
  /// "Loading…" when there is no text.
  ///
  /// The loader is a live region, so the label is announced when it appears.
  /// The animated indicator itself is not read, and it is drawn still when
  /// the platform asks for reduced motion
  /// ([MediaQueryData.disableAnimations]).
  final String? semanticsLabel;

  /// The indicator to show.
  ///
  /// If null, a [MyCircleLoader] is used.
  final MyLoaderIcon? icon;

  /// The space between the indicator and the text.
  ///
  /// If null, it depends on [size]: 6 for extra small, 8 for small and 12
  /// otherwise.
  final double? gap;

  /// The label shown next to the indicator, or null to show only the indicator.
  final String? text;

  /// The color of [text].
  ///
  /// If null, the theme's foreground color is used.
  final Color? textColor;

  /// The text style of [text].
  ///
  /// If null, a theme style that matches [size] is used.
  final TextStyle? style;

  /// A widget shown after [text], for example a refresh button.
  ///
  /// Only shown when [text] is set.
  final Widget? refreshWidget;

  /// The direction in which the indicator and the text are laid out.
  ///
  /// Defaults to [Axis.vertical].
  final Axis axis;

  /// The size of the indicator when [options] does not set one.
  ///
  /// Defaults to [MyLoaderSize.medium].
  final MyLoaderSize size;

  /// Options passed to the indicator, such as its color and duration.
  ///
  /// If null, only [size] is set.
  final MyLoaderOptions? options;

  @override
  Widget build(BuildContext context) {
    final Widget content = text == null
        ? _contentWidget(context)
        : Wrap(children: [_contentWidget(context)]);
    return Semantics(
      container: true,
      liveRegion: true,
      label: semanticsLabel ?? text ?? MyTranslations.of(context).loading,
      child: content,
    );
  }

  Widget _contentWidget(BuildContext context) {
    MyLoaderOptions options0 = options ?? MyLoaderOptions(size: size);
    if (options0.size == null) {
      options0 = options0.copyWith(size: size);
    }

    final MyLoaderIcon icon0 = icon ?? MyCircleLoader(options: options0);
    // Decorative: the label is on the loader. Reduced motion freezes it.
    final Widget indicator = ExcludeSemantics(
      child: TickerMode(
        enabled: !(MediaQuery.maybeDisableAnimationsOf(context) ?? false),
        child: icon0.buildIcon(context, options0),
      ),
    );

    if (text == null) {
      return indicator;
    } else if (axis == Axis.vertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [indicator, MyGap(_gap()), textWidget(context)],
      );
    } else {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [indicator, MyGap(_gap()), textWidget(context)],
      );
    }
  }

  double _gap() {
    return gap ??
        switch (size) {
          MyLoaderSize.extraLarge => 12,
          MyLoaderSize.large => 12,
          MyLoaderSize.medium => 12,
          MyLoaderSize.small => 8,
          MyLoaderSize.extraSmall => 6,
        };
  }

  TextStyle _getStyle(BuildContext context) {
    return style ??
        switch (size) {
          MyLoaderSize.extraLarge => context.textTheme.titleLarge,
          MyLoaderSize.large => context.textTheme.bodyLarge,
          MyLoaderSize.medium => context.textTheme.bodyMedium,
          MyLoaderSize.small => context.textTheme.bodySmall,
          MyLoaderSize.extraSmall => context.textTheme.labelSmall,
        };
  }

  /// Builds the [text] label, followed by [refreshWidget] if it is set.
  Widget textWidget(BuildContext context) {
    // Read as the loader's label, so not again here.
    Widget result = ExcludeSemantics(
      child: MyText(
        text,
        fontWeight: FontWeight.w400,
        style: _getStyle(context).copyWith(
          color: textColor ?? context.colorScheme.foreground,
          fontWeight: FontWeight.w400,
        ),
        textAlign: TextAlign.center,
      ),
    );

    if (refreshWidget != null) {
      result = Row(
        mainAxisSize: MainAxisSize.min,
        children: [result, const MyGap(4), refreshWidget!],
      );
    }

    return result;
  }
}
