import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../flutter_swiper.dart';

/// Navigation arrows for a swiper that move to the previous or next slide.
///
/// When the swiper does not loop, the arrow that cannot be used is drawn in
/// [disableColor].
class MySwiperControl extends SwiperPlugin {
  /// Creates a [MySwiperControl].
  const MySwiperControl({
    this.iconPrevious = Icons.arrow_back_ios,
    this.iconNext = Icons.arrow_forward_ios,
    this.color,
    this.disableColor,
    this.key,
    this.size = 30.0,
    this.padding = const EdgeInsets.all(5),
  });

  /// The icon of the previous button.
  final IconData iconPrevious;

  /// The icon of the next button.
  final IconData iconNext;

  /// The size of the arrow icons in logical pixels.
  final double size;

  /// The color of the arrows.
  ///
  /// Defaults to [ThemeData.primaryColor].
  final Color? color;

  /// The color of an arrow that cannot be used because the swiper is at its
  /// first or last slide and does not loop.
  ///
  /// Defaults to [ThemeData.disabledColor].
  final Color? disableColor;

  /// The padding around each arrow icon.
  final EdgeInsetsGeometry padding;

  /// The key given to the row or column that lays out the arrows.
  final Key? key;

  /// Builds one tappable arrow button.
  ///
  /// Tapping calls [IndexController.previous] when [previous] is true and
  /// [IndexController.next] otherwise. [quarterTurns] rotates the icon. The
  /// icon's semantic label is [MyTranslations.previous] or [MyTranslations.next].
  Widget buildButton(
    BuildContext context,
    SwiperPluginConfig config,
    Color color,
    IconData iconDaga,
    int quarterTurns,
    bool previous,
  ) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (previous) {
          unawaited(config.controller.previous());
        } else {
          unawaited(config.controller.next());
        }
      },
      child: Padding(
        padding: padding,
        child: RotatedBox(
          quarterTurns: quarterTurns,
          child: Icon(
            iconDaga,
            semanticLabel: previous
                ? MyTranslations.of(context).previous
                : MyTranslations.of(context).next,
            size: size,
            color: color,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, SwiperPluginConfig config) {
    final ThemeData themeData = Theme.of(context);

    final Color color = this.color ?? themeData.primaryColor;
    final Color disableColor = this.disableColor ?? themeData.disabledColor;
    Color prevColor;
    Color nextColor;

    if (config.loop) {
      prevColor = nextColor = color;
    } else {
      final bool next = config.activeIndex < config.itemCount - 1;
      final bool prev = config.activeIndex > 0;
      prevColor = prev ? color : disableColor;
      nextColor = next ? color : disableColor;
    }

    Widget child;
    if (config.scrollDirection == Axis.horizontal) {
      child = Row(
        key: key,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          buildButton(context, config, prevColor, iconPrevious, 0, true),
          buildButton(context, config, nextColor, iconNext, 0, false),
        ],
      );
    } else {
      child = Column(
        key: key,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          buildButton(context, config, prevColor, iconPrevious, -3, true),
          buildButton(context, config, nextColor, iconNext, -3, false),
        ],
      );
    }

    return SizedBox.expand(child: child);
  }
}
