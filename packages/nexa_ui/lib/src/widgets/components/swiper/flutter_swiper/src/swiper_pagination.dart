import 'package:material_ui/material_ui.dart';

import '../flutter_swiper.dart';

/// Shows the active slide number and the total as a fraction, such as `2 / 5`.
class FractionPaginationBuilder extends SwiperPlugin {
  /// Creates a [FractionPaginationBuilder].
  const FractionPaginationBuilder({
    this.color,
    this.fontSize = 20.0,
    this.key,
    this.activeColor,
    this.activeFontSize = 35.0,
  });

  /// The color of the total count.
  ///
  /// Defaults to [ThemeData.scaffoldBackgroundColor].
  final Color? color;

  /// The color of the active slide number.
  ///
  /// Defaults to [ThemeData.primaryColor].
  final Color? activeColor;

  /// The font size of the total count.
  final double fontSize;

  /// The font size of the active slide number.
  final double activeFontSize;

  /// The key given to the root widget of the pagination.
  final Key? key;

  @override
  Widget build(BuildContext context, SwiperPluginConfig config) {
    final ThemeData themeData = Theme.of(context);
    final Color activeColor = this.activeColor ?? themeData.primaryColor;
    final Color color = this.color ?? themeData.scaffoldBackgroundColor;

    if (Axis.vertical == config.scrollDirection) {
      return Column(
        key: key,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            '${config.activeIndex + 1}',
            style: TextStyle(color: activeColor, fontSize: activeFontSize),
          ),
          Text(
            '/',
            style: TextStyle(color: color, fontSize: fontSize),
          ),
          Text(
            '${config.itemCount}',
            style: TextStyle(color: color, fontSize: fontSize),
          ),
        ],
      );
    } else {
      return Row(
        key: key,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            '${config.activeIndex + 1}',
            style: TextStyle(color: activeColor, fontSize: activeFontSize),
          ),
          Text(
            ' / ${config.itemCount}',
            style: TextStyle(color: color, fontSize: fontSize),
          ),
        ],
      );
    }
  }
}

/// Shows one small rectangle per slide, with the active one highlighted.
class RectSwiperPaginationBuilder extends SwiperPlugin {
  /// Creates a [RectSwiperPaginationBuilder].
  const RectSwiperPaginationBuilder({
    this.activeColor,
    this.color,
    this.key,
    this.size = const Size(10, 2),
    this.activeSize = const Size(10, 2),
    this.space = 3.0,
  });

  /// The color of the active rectangle.
  ///
  /// Defaults to [ThemeData.primaryColor].
  final Color? activeColor;

  /// The color of the inactive rectangles.
  ///
  /// Defaults to [ThemeData.scaffoldBackgroundColor].
  final Color? color;

  /// The size of the active rectangle.
  final Size activeSize;

  /// The size of inactive rectangles.
  final Size size;

  /// The margin around each rectangle.
  final double space;

  /// The key given to the root widget of the pagination.
  final Key? key;

  @override
  Widget build(BuildContext context, SwiperPluginConfig config) {
    final ThemeData themeData = Theme.of(context);
    final Color activeColor = this.activeColor ?? themeData.primaryColor;
    final Color color = this.color ?? themeData.scaffoldBackgroundColor;

    final List<Widget> list = [];

    assert(() {
      if (config.itemCount > 20) {
        debugPrint(
          '[DotSwiperPaginationBuilder] ${config.itemCount} items is a lot of '
          'dots; consider FractionPaginationBuilder.',
        );
      }
      return true;
    }());

    final int itemCount = config.itemCount;
    final int activeIndex = config.activeIndex;

    for (int i = 0; i < itemCount; ++i) {
      final bool active = i == activeIndex;
      final Size size = active ? activeSize : this.size;
      list.add(
        SizedBox(
          width: size.width,
          height: size.height,
          child: Container(
            color: active ? activeColor : color,
            key: Key('pagination_$i'),
            margin: EdgeInsets.all(space),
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

/// Shows one dot per slide, with the active one highlighted.
///
/// When a page indicator layout other than [PageIndicatorLayout.NONE] is set
/// and the swiper uses [SwiperLayout.DEFAULT], a [PageIndicator] is built
/// instead.
class DotSwiperPaginationBuilder extends SwiperPlugin {
  /// Creates a [DotSwiperPaginationBuilder].
  const DotSwiperPaginationBuilder({
    this.activeColor,
    this.color,
    this.key,
    this.size = 10.0,
    this.activeSize = 10.0,
    this.space = 3.0,
  });

  /// The color of the active dot.
  ///
  /// Defaults to [ThemeData.primaryColor].
  final Color? activeColor;

  /// The color of the inactive dots.
  ///
  /// Defaults to [ThemeData.scaffoldBackgroundColor].
  final Color? color;

  /// The diameter of the active dot.
  final double activeSize;

  /// The diameter of inactive dots.
  final double size;

  /// The margin around each dot.
  final double space;

  /// The key given to the root widget of the pagination.
  final Key? key;

  @override
  Widget build(BuildContext context, SwiperPluginConfig config) {
    assert(() {
      if (config.itemCount > 20) {
        debugPrint(
          '[DotSwiperPaginationBuilder] ${config.itemCount} items is a lot of '
          'dots; consider FractionPaginationBuilder.',
        );
      }
      return true;
    }());
    Color? activeColor = this.activeColor;
    Color? color = this.color;

    if (activeColor == null || color == null) {
      final ThemeData themeData = Theme.of(context);
      activeColor = this.activeColor ?? themeData.primaryColor;
      color = this.color ?? themeData.scaffoldBackgroundColor;
    }

    if (config.indicatorLayout != PageIndicatorLayout.NONE &&
        config.layout == SwiperLayout.DEFAULT) {
      return PageIndicator(
        count: config.itemCount,
        controller: config.pageController,
        layout: config.indicatorLayout,
        size: size,
        activeSize: activeSize,
        activeColor: activeColor,
        color: color,
        space: space,
      );
    }

    final List<Widget> list = [];

    final int itemCount = config.itemCount;
    final int activeIndex = config.activeIndex;

    for (int i = 0; i < itemCount; ++i) {
      final bool active = i == activeIndex;
      list.add(
        Container(
          key: Key('pagination_$i'),
          margin: EdgeInsets.all(space),
          child: ClipOval(
            child: Container(
              color: active ? activeColor : color,
              width: active ? activeSize : size,
              height: active ? activeSize : size,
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

/// Signature of a function that builds a custom pagination widget for [config].
typedef SwiperPaginationBuilder = Widget Function(
  BuildContext context,
  SwiperPluginConfig config,
);

/// A pagination that delegates building to a [builder] function.
class SwiperCustomPagination extends SwiperPlugin {
  /// Creates a [SwiperCustomPagination] that builds with [builder].
  SwiperCustomPagination({required this.builder});

  /// The function that builds the pagination widget.
  final SwiperPaginationBuilder builder;

  @override
  Widget build(BuildContext context, SwiperPluginConfig config) {
    return builder(context, config);
  }
}

/// Positions a pagination widget over, or outside of, a swiper.
///
/// Use [dots], [fraction] or [rect] for the built-in styles.
class SwiperPagination extends SwiperPlugin {
  /// Creates a [SwiperPagination].
  const SwiperPagination({
    this.alignment,
    this.key,
    this.margin = const EdgeInsets.all(10),
    this.builder = SwiperPagination.dots,
  });

  /// A pagination that shows one dot per slide.
  static const SwiperPlugin dots = DotSwiperPaginationBuilder();

  /// A pagination that shows the position as a fraction.
  static const SwiperPlugin fraction = FractionPaginationBuilder();

  /// A pagination that shows one small rectangle per slide.
  static const SwiperPlugin rect = RectSwiperPaginationBuilder();

  /// The alignment of the pagination.
  ///
  /// Defaults to [Alignment.bottomCenter] when scrolling horizontally and
  /// [Alignment.centerRight] when scrolling vertically.
  final Alignment? alignment;

  /// The distance between the pagination and the edge of the swiper.
  final EdgeInsetsGeometry margin;

  /// The plugin that builds the pagination widget.
  final SwiperPlugin builder;

  /// The key given to the alignment widget that positions the pagination.
  final Key? key;

  @override
  Widget build(BuildContext context, SwiperPluginConfig config) {
    final Alignment alignment =
        this.alignment ??
        (config.scrollDirection == Axis.horizontal
            ? Alignment.bottomCenter
            : Alignment.centerRight);

    Widget child = Container(
      margin: margin,
      child: builder.build(context, config),
    );

    if (!config.outer) {
      child = Align(key: key, alignment: alignment, child: child);
    }

    return child;
  }
}
