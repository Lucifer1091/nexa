// Derived from flutter_swiper (https://github.com/best-flutter/flutter_swiper),
// MIT License. See the LICENSE file of this package.

import 'package:flutter/widgets.dart';

import 'my_swiper_controller.dart';

/// The built-in layouts of a `MySwiper`.
enum MySwiperLayout {
  /// Slides are laid out side by side in a page view.
  defaultLayout,

  /// Slides are stacked on top of each other.
  stack,

  /// Slides are stacked like cards that can be swiped away.
  tinder,

  /// Slides are laid out by a `MySwiperCustomLayout`.
  custom,
}

/// The animation of the dot pagination of a `MySwiper` in the
/// [MySwiperLayout.defaultLayout] layout.
enum MyPageIndicatorLayout {
  /// Plain dots; the active dot jumps to the next one once the page is
  /// halfway.
  none,

  /// A single active dot slides between the dots.
  slide,

  /// The active dot stretches towards the next dot like a worm and then
  /// shrinks back.
  worm,

  /// The active and next dot cross-fade between the active and normal color.
  color,

  /// Inactive dots are smaller, and the active and next dot scale and
  /// cross-fade between sizes and colors.
  scale,

  /// The active dot drops and rises while it moves to the next dot.
  drop,
}

/// Builds an additional widget, such as pagination or controls, that is shown
/// over or beside a `MySwiper`.
///
/// Pass plugins to `MySwiper.pagination`, `MySwiper.control` or
/// `MySwiper.plugins`. Use `MySwiperCustomPagination` for a one-off builder
/// function.
abstract class MySwiperPlugin {
  /// Creates a [MySwiperPlugin].
  const MySwiperPlugin();

  /// Builds the plugin widget for the swiper state described by [config].
  Widget build(BuildContext context, MySwiperPluginConfig config);
}

/// Describes the swiper state that is passed to a [MySwiperPlugin].
class MySwiperPluginConfig {
  /// Creates a [MySwiperPluginConfig].
  const MySwiperPluginConfig({
    required this.scrollDirection,
    required this.controller,
    this.activeIndex = 0,
    this.itemCount = 0,
    this.indicatorLayout,
    this.outer = false,
    this.pageController,
    this.layout,
    this.loop = false,
  });

  /// The index of the active slide.
  final int activeIndex;

  /// The number of slides.
  final int itemCount;

  /// The animation of the dot pagination.
  final MyPageIndicatorLayout? indicatorLayout;

  /// The axis along which the swiper scrolls.
  final Axis scrollDirection;

  /// Whether the swiper loops.
  final bool loop;

  /// Whether the plugin is placed outside of the swiper instead of over it.
  final bool outer;

  /// The controller of the underlying page view, in the
  /// [MySwiperLayout.defaultLayout] layout.
  final PageController? pageController;

  /// The controller of the swiper; call its `next` and `previous` to move.
  final MySwiperController controller;

  /// The layout of the swiper.
  final MySwiperLayout? layout;
}
