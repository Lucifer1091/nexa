// Derived from flutter_swiper (https://github.com/best-flutter/flutter_swiper),
// MIT License. See the LICENSE file of this package.

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import 'my_swiper_plugin.dart';
import 'src/tap_target.dart';

/// Navigation arrows for a `MySwiper` that move to the previous or next
/// slide.
///
/// Pass it to `MySwiper.control`. The arrows are announced as "Previous" and
/// "Next" buttons (from [MyTranslations]) and take at least a 48 by 48 tap
/// area. When the swiper does not loop, the arrow that cannot be used is
/// drawn in [disableColor].
///
/// In a horizontal swiper under a right-to-left [Directionality] the previous
/// arrow sits on the right and both arrows are mirrored, matching the swipe
/// direction. Vertical arrows never mirror.
class MySwiperControl extends MySwiperPlugin {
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
  /// Defaults to [MyColorScheme.primary].
  final Color? color;

  /// The color of an arrow that cannot be used because the swiper is at its
  /// first or last slide and does not loop.
  ///
  /// Defaults to [MyColorScheme.mutedForeground].
  final Color? disableColor;

  /// The padding around each arrow icon.
  final EdgeInsetsGeometry padding;

  /// The key given to the row or column that lays out the arrows.
  final Key? key;

  Widget _buildButton({
    required MySwiperPluginConfig config,
    required Color color,
    required IconData icon,
    required int quarterTurns,
    required bool previous,
    required bool enabled,
    required String label,
    required TextDirection textDirection,
  }) {
    final vertical = config.scrollDirection == Axis.vertical;
    Widget iconWidget = Icon(icon, size: size, color: color);
    if (vertical) {
      // Up and down arrows are geometry, not reading order: keep icons that
      // match the text direction from flipping before they are rotated.
      iconWidget = Directionality(
        textDirection: TextDirection.ltr,
        child: iconWidget,
      );
    } else if (textDirection == TextDirection.rtl && !icon.matchTextDirection) {
      iconWidget = Transform.flip(flipX: true, child: iconWidget);
    }

    void onTap() {
      unawaited(
        previous ? config.controller.previous() : config.controller.next(),
      );
    }

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SwiperTapTarget(
          child: Padding(
            padding: padding,
            child: RotatedBox(quarterTurns: quarterTurns, child: iconWidget),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, MySwiperPluginConfig config) {
    final MyColorScheme colors = context.colorScheme;
    final MyTranslations translations = MyTranslations.of(context);
    final Color color = this.color ?? colors.primary;
    final Color disableColor = this.disableColor ?? colors.mutedForeground;

    final bool canGoBack = config.loop || config.activeIndex > 0;
    final bool canGoForward =
        config.loop || config.activeIndex < config.itemCount - 1;
    final int quarterTurns = config.scrollDirection == Axis.horizontal ? 0 : -3;
    final TextDirection textDirection =
        Directionality.maybeOf(context) ?? TextDirection.ltr;

    final List<Widget> buttons = [
      _buildButton(
        config: config,
        color: canGoBack ? color : disableColor,
        icon: iconPrevious,
        quarterTurns: quarterTurns,
        previous: true,
        enabled: canGoBack,
        label: translations.previous,
        textDirection: textDirection,
      ),
      _buildButton(
        config: config,
        color: canGoForward ? color : disableColor,
        icon: iconNext,
        quarterTurns: quarterTurns,
        previous: false,
        enabled: canGoForward,
        label: translations.next,
        textDirection: textDirection,
      ),
    ];

    return SizedBox.expand(
      child: config.scrollDirection == Axis.horizontal
          ? Row(
              key: key,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: buttons,
            )
          : Column(
              key: key,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: buttons,
            ),
    );
  }
}
