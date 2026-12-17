// Derived from flutter_swiper (https://github.com/best-flutter/flutter_swiper),
// MIT License. See the LICENSE file of this package.

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../../common/my_gesture_detector.dart';
import 'my_swiper_plugin.dart';
import 'src/page_indicator.dart';
import 'src/tap_target.dart';

const _kAnimatedDurationMs = 100;

/// Pagination for a `MySwiper` that positions one of the built-in styles
/// ([dots], [dotsBar], [fraction], [controls]), or any other
/// [MySwiperPlugin], over or beside the swiper.
///
/// ```dart
/// MySwiper(
///   itemCount: 3,
///   itemBuilder: (context, index) => Center(child: Text('\$index')),
///   pagination: const MySwiperPagination(),
/// )
/// ```
class MySwiperPagination extends MySwiperPlugin {
  /// Creates a [MySwiperPagination] that shows [builder].
  const MySwiperPagination({
    this.alignment,
    this.key,
    this.margin = const EdgeInsets.all(10),
    this.builder = MySwiperPagination.dots,
  });

  /// Dot Style
  static const MySwiperPlugin dots = MySwiperDotsPagination();

  /// Rounded rectangle + dot style default width 20, height 6
  static const MySwiperPlugin dotsBar = MySwiperDotsPagination(
    roundedRectangleWidth: 20,
  );

  /// Number style
  static const MySwiperPlugin fraction = MyFractionPagination();

  /// Arrow style
  static const MySwiperPlugin controls = MySwiperArrowPagination();

  /// Where the pagination sits inside the swiper.
  ///
  /// When [MySwiper.scrollDirection] == [Axis.horizontal], the default is
  /// [Alignment.bottomCenter]. When [MySwiper.scrollDirection] ==
  /// [Axis.vertical], the default is [AlignmentDirectional.centerEnd] (the
  /// right in a left-to-right layout, the left in right-to-left).
  final AlignmentGeometry? alignment;

  /// The distance between the indicator and the container
  final EdgeInsetsGeometry margin;

  /// The plugin that builds the indicator, [dots] by default.
  final MySwiperPlugin builder;

  /// The key given to the widget that aligns the pagination.
  final Key? key;

  @override
  Widget build(BuildContext context, MySwiperPluginConfig config) {
    final alignment =
        this.alignment ??
        (config.scrollDirection == Axis.horizontal
            ? Alignment.bottomCenter
            : AlignmentDirectional.centerEnd);

    Widget child = Padding(
      padding: margin,
      child: builder.build(context, config),
    );

    if (!config.outer) {
      child = Align(key: key, alignment: alignment, child: child);
    }

    return child;
  }
}

/// A row or column of dots that shows the active slide.
///
/// When the swiper's `indicatorLayout` is not [MyPageIndicatorLayout.none]
/// and it uses [MySwiperLayout.defaultLayout], the dots are animated by that
/// indicator layout instead.
class MySwiperDotsPagination extends MySwiperPlugin {
  /// Creates a [MySwiperDotsPagination].
  ///
  /// When [roundedRectangleWidth] is set, the active dot is drawn as a rounded
  /// rectangle of that width.
  const MySwiperDotsPagination({
    this.activeColor,
    this.color,
    this.key,
    this.size = 6.0,
    this.activeSize = 6.0,
    this.space = 4.0,
    this.roundedRectangleWidth,
    this.animationDuration,
  });

  /// The color of the active dot.
  ///
  /// Defaults to [MyColorScheme.primary] when the pagination is outside the
  /// swiper and to white otherwise.
  final Color? activeColor;

  /// The color of the inactive dots.
  ///
  /// Defaults to [MyColorScheme.secondary] when the pagination is outside the
  /// swiper and to translucent white otherwise.
  final Color? color;

  /// The height of the active dot in logical pixels.
  final double activeSize;

  /// The size of inactive dots in logical pixels.
  final double size;

  /// The margin around each dot in logical pixels.
  final double space;

  /// The length of the active dot along the scroll axis, which turns it into a
  /// rounded rectangle.
  ///
  /// Ignored when null or not positive.
  final double? roundedRectangleWidth;

  /// The duration, in milliseconds, of the size animation of the dots.
  ///
  /// Defaults to 100.
  final int? animationDuration;

  /// The key given to the root widget of the pagination.
  final Key? key;

  @override
  Widget build(BuildContext context, MySwiperPluginConfig config) {
    assert(() {
      if (config.itemCount > 20) {
        debugPrint(
          '[MySwiperDotsPagination] ${config.itemCount} items is a lot of '
          'dots; consider MyFractionPagination.',
        );
      }
      return true;
    }());
    final activeColor =
        this.activeColor ??
        (config.outer ? context.colorScheme.primary : Colors.white);

    final color =
        this.color ??
        (config.outer
            ? context.colorScheme.secondary
            : Colors.white.withValues(alpha: 0.55));

    final MyPageIndicatorLayout? indicatorLayout = config.indicatorLayout;
    if (indicatorLayout != null &&
        indicatorLayout != MyPageIndicatorLayout.none &&
        (config.layout ?? MySwiperLayout.defaultLayout) ==
            MySwiperLayout.defaultLayout) {
      return SwiperPageIndicator(
        count: config.itemCount,
        controller: config.pageController,
        layout: indicatorLayout,
        size: size,
        activeSize: activeSize,
        activeColor: activeColor,
        color: color,
        space: space,
      );
    }

    final list = <Widget>[];

    final itemCount = config.itemCount;
    final activeIndex = config.activeIndex;

    for (var i = 0; i < itemCount; ++i) {
      final active = i == activeIndex;
      final isActiveRectangle =
          roundedRectangleWidth != null && roundedRectangleWidth! > 0 && active;
      double? scalableLen;
      double? fixedLen;

      scalableLen = isActiveRectangle
          ? roundedRectangleWidth
          : (active ? activeSize : size);
      fixedLen = active ? activeSize : size;

      list.add(
        Container(
          key: Key('pagination_$i'),
          margin: EdgeInsets.all(space),
          child: AnimatedContainer(
            duration: Duration(
              milliseconds: animationDuration ?? _kAnimatedDurationMs,
            ),
            width: config.scrollDirection == Axis.horizontal
                ? scalableLen
                : fixedLen,
            height: config.scrollDirection == Axis.horizontal
                ? fixedLen
                : scalableLen,
            decoration: BoxDecoration(
              color: active ? activeColor : color,
              borderRadius: BorderRadius.circular(activeSize / 2),
            ),
          ),
        ),
      );
    }

    if (config.scrollDirection == Axis.vertical) {
      return Column(key: key, mainAxisSize: MainAxisSize.min, children: list);
    } else {
      return Row(key: key, mainAxisSize: MainAxisSize.min, children: list);
    }
  }
}

/// A pagination that shows the active slide and the total as text, such as
/// `2 / 5`, on a rounded translucent background.
class MyFractionPagination extends MySwiperPlugin {
  /// Creates a [MyFractionPagination].
  const MyFractionPagination({
    this.width,
    this.height,
    this.borderRadius,
    this.backgroundColor,
    this.color,
    this.textStyle,
    this.activeTextStyle,
    this.key,
    this.activeColor,
  });

  static const TextStyle _defaultTextStyle = TextStyle(
    fontSize: 12,
    color: Colors.white,
    fontFamily: MyTypography.kDefaultFontFamily,
  );

  /// The width of the background.
  ///
  /// Defaults to at least 20 when the swiper scrolls vertically and 40
  /// otherwise, wider when large text needs it.
  final double? width;

  /// The height of the background.
  ///
  /// Defaults to at least 56 when the swiper scrolls vertically and 20
  /// otherwise, taller when large text needs it.
  final double? height;

  /// The corner radius of the background.
  ///
  /// Defaults to 10.
  final double? borderRadius;

  /// The color of the background.
  ///
  /// Defaults to a translucent black.
  final Color? backgroundColor;

  /// The color of the separator and the total count.
  ///
  /// When set it overrides the color of [textStyle]; otherwise the color of
  /// [textStyle] is used, or white.
  final Color? color;

  /// The color of the active slide number.
  ///
  /// When set it overrides the color of [activeTextStyle]; otherwise the color
  /// of [activeTextStyle] is used, or white.
  final Color? activeColor;

  /// The text style of the separator and the total count.
  ///
  /// It is merged onto the default style: white text of size 12 in the
  /// default font family.
  final TextStyle? textStyle;

  /// The text style of the active slide number.
  ///
  /// It is merged onto the same default style as [textStyle].
  final TextStyle? activeTextStyle;

  /// The key given to the row or column that lays out the text.
  final Key? key;

  @override
  Widget build(BuildContext context, MySwiperPluginConfig config) {
    final textStyle = _defaultTextStyle
        .merge(this.textStyle)
        .copyWith(color: color);
    final activeTextStyle = _defaultTextStyle
        .merge(this.activeTextStyle)
        .copyWith(color: activeColor);
    Widget child;
    if (Axis.vertical == config.scrollDirection) {
      child = Column(
        key: key,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text('${config.activeIndex + 1}', style: activeTextStyle),
          Text('/', style: textStyle),
          Text('${config.itemCount}', style: textStyle),
        ],
      );
    } else {
      child = Row(
        key: key,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text('${config.activeIndex + 1}', style: activeTextStyle),
          Text(' / ${config.itemCount}', style: textStyle),
        ],
      );
    }

    // A vertical fraction stacks three lines, so it needs a taller box.
    final vertical = Axis.vertical == config.scrollDirection;
    // A given width or height is exact; the default size is a minimum, so
    // large text is not clipped.
    final minWidth = width ?? (vertical ? 20.0 : 40.0);
    final minHeight = height ?? (vertical ? 56.0 : 20.0);
    return Container(
      constraints: BoxConstraints(
        minWidth: minWidth,
        maxWidth: width ?? double.infinity,
        minHeight: minHeight,
        maxHeight: height ?? double.infinity,
      ),
      padding: width == null && height == null
          ? const EdgeInsets.symmetric(horizontal: 4)
          : null,
      decoration: BoxDecoration(
        color: backgroundColor ?? const Color(0x66000000),
        borderRadius: BorderRadius.circular(borderRadius ?? 10),
      ),
      child: Center(widthFactor: 1, heightFactor: 1, child: child),
    );
  }
}

/// A pagination that shows previous and next arrow buttons.
///
/// The buttons call `previous` and `next` on the swiper controller. When the
/// swiper does not loop, the previous button is hidden (or disabled, see
/// [autoHideWhenAtBoundary]) on the first slide and the next button on the
/// last slide.
///
/// The buttons are announced as "Previous" and "Next" (from
/// [MyTranslations]) and take at least a 48 by 48 tap area around their
/// visible circle.
///
/// The previous button comes first in reading order, so it is on the right in
/// a right-to-left layout, and the default arrows point the mirrored way. A
/// custom [backArrow] or [forwardArrow] is shown as given.
class MySwiperArrowPagination extends MySwiperPlugin {
  /// Creates a [MySwiperArrowPagination].
  const MySwiperArrowPagination({
    this.radius,
    this.backgroundColor,
    this.backArrow,
    this.forwardArrow,
    this.autoHideWhenAtBoundary = true,
  });

  /// What happens to an arrow that cannot be used because a swiper that does
  /// not loop is at its first or last slide.
  ///
  /// When true (the default) the arrow is hidden; when false it stays visible,
  /// dimmed and not tappable. Both arrows are always usable when the swiper
  /// loops.
  final bool autoHideWhenAtBoundary;

  /// The widget shown in the previous button.
  ///
  /// Defaults to a small back arrow icon.
  final Widget? backArrow;

  /// The widget shown in the next button.
  ///
  /// Defaults to a small forward arrow icon.
  final Widget? forwardArrow;

  /// The radius of the circular buttons.
  ///
  /// Defaults to 10.
  final double? radius;

  /// The background color of the buttons.
  ///
  /// Defaults to translucent black.
  final Color? backgroundColor;

  Widget _button({
    required bool enabled,
    required String label,
    required Widget child,
    required VoidCallback onTap,
  }) {
    if (!enabled && autoHideWhenAtBoundary) return const SizedBox.shrink();
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      onTap: enabled ? onTap : null,
      child: MyGestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: SwiperTapTarget(
          child: Opacity(
            opacity: enabled ? 1 : 0.4,
            child: CircleAvatar(
              radius: radius ?? 10.0,
              backgroundColor: backgroundColor ?? Colors.black54,
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, MySwiperPluginConfig config) {
    final MyTranslations translations = MyTranslations.of(context);
    final bool canGoBack = config.loop || config.activeIndex > 0;
    final bool canGoForward =
        config.loop || config.activeIndex < config.itemCount - 1;

    return Row(
      children: [
        _button(
          enabled: canGoBack,
          label: translations.previous,
          onTap: () => unawaited(config.controller.previous()),
          child:
              backArrow ??
              const Icon(
                Icons.arrow_back_ios_outlined,
                color: Colors.white,
                size: 9,
              ),
        ),
        const Spacer(),
        _button(
          enabled: canGoForward,
          label: translations.next,
          onTap: () => unawaited(config.controller.next()),
          child:
              forwardArrow ??
              const Icon(
                Icons.arrow_forward_ios_outlined,
                color: Colors.white,
                size: 9,
              ),
        ),
      ],
    );
  }
}

/// Signature of a function that builds a custom pagination widget for
/// [config].
typedef MySwiperPaginationBuilder = Widget Function(
  BuildContext context,
  MySwiperPluginConfig config,
);

/// A pagination that delegates building to a [builder] function.
///
/// ```dart
/// MySwiper(
///   itemCount: 3,
///   itemBuilder: (context, index) => Text('\$index'),
///   pagination: MySwiperCustomPagination(
///     builder: (context, config) => Text('\${config.activeIndex + 1}'),
///   ),
/// )
/// ```
class MySwiperCustomPagination extends MySwiperPlugin {
  /// Creates a [MySwiperCustomPagination] that builds with [builder].
  const MySwiperCustomPagination({required this.builder});

  /// The function that builds the pagination widget.
  final MySwiperPaginationBuilder builder;

  @override
  Widget build(BuildContext context, MySwiperPluginConfig config) {
    return builder(context, config);
  }
}
