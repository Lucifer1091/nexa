import 'package:flutter/widgets.dart';

import '../flutter_swiper.dart';

/// Builds an additional widget, such as pagination or controls, that is shown
/// over or beside the swiper.
///
/// Implemented by pagination and control builders.
abstract class SwiperPlugin {
  /// Creates a [SwiperPlugin].
  const SwiperPlugin();

  /// Builds the plugin widget for the swiper state described by [config].
  Widget build(BuildContext context, SwiperPluginConfig config);
}

/// Describes the swiper state that is passed to a [SwiperPlugin].
class SwiperPluginConfig {
  /// Creates a [SwiperPluginConfig].
  const SwiperPluginConfig({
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

  /// The layout of the page indicator, used by the dot pagination.
  final PageIndicatorLayout? indicatorLayout;

  /// The axis along which the swiper scrolls.
  final Axis scrollDirection;

  /// Whether the swiper loops.
  final bool loop;

  /// Whether the plugin is placed outside of the swiper instead of over it.
  final bool outer;

  /// The controller of the underlying page view, if any.
  final PageController? pageController;

  /// The controller of the swiper.
  final MySwiperController controller;

  /// The layout of the swiper.
  final SwiperLayout? layout;
}
