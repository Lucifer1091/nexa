import '../flutter_swiper.dart';

/// A [IndexController] that can also start and stop autoplay.
///
/// The swiper shares it with its plugins through [SwiperPluginConfig].
class MySwiperController extends IndexController {
  /// Creates a [MySwiperController].
  MySwiperController();

  /// Event code set on [event] when autoplay is started.
  static const int START_AUTOPLAY = 2;

  /// Event code set on [event] when autoplay is stopped.
  static const int STOP_AUTOPLAY = 3;

  /// Event code that indicates the user is swiping.
  static const int SWIPE = 4;

  /// Event code that indicates the swiper changed its index and is building its
  /// UI, so that [config] is available.
  static const int BUILD = 5;

  /// The current plugin configuration.
  ///
  /// Available when [event] is [BUILD].
  SwiperPluginConfig? config;

  /// The current page position of the underlying page view.
  ///
  /// Available when [event] is [SWIPE].
  double? pos;

  /// Whether autoplay is currently requested, or null if it was never set.
  bool? autoplay;

  /// Starts autoplay and notifies listeners with [START_AUTOPLAY].
  void startAutoplay() {
    event = MySwiperController.START_AUTOPLAY;
    autoplay = true;
    notifyListeners();
  }

  /// Stops autoplay and notifies listeners with [STOP_AUTOPLAY].
  void stopAutoplay() {
    event = MySwiperController.STOP_AUTOPLAY;
    autoplay = false;
    notifyListeners();
  }
}
