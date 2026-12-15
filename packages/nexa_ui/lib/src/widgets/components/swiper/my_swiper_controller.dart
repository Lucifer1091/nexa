// Derived from flutter_swiper (https://github.com/best-flutter/flutter_swiper),
// MIT License. See the LICENSE file of this package.

import 'dart:async';

import 'package:flutter/foundation.dart';

/// What a [MySwiperController] asked the swiper to do.
///
/// Used by the swiper internals only; the swiper index file does not export
/// it.
enum SwiperCommand {
  /// Move to [SwiperRequest.index].
  move,

  /// Move to the next slide.
  next,

  /// Move to the previous slide.
  previous,

  /// Start changing slides automatically.
  startAutoplay,

  /// Stop changing slides automatically.
  stopAutoplay,
}

/// The last request of a [MySwiperController].
///
/// Used by the swiper internals only; the swiper index file does not export
/// it.
@immutable
class SwiperRequest {
  /// Creates a [SwiperRequest].
  const SwiperRequest(this.command, {this.index = 0, this.animate = true});

  /// What is requested.
  final SwiperCommand command;

  /// The target slide of a [SwiperCommand.move].
  final int index;

  /// Whether a move is animated.
  final bool animate;
}

/// Moves a `MySwiper` to another slide and starts or stops its autoplay.
///
/// Pass it to `MySwiper.controller`; the swiper also hands it to its plugins
/// through `MySwiperPluginConfig.controller`. Dispose a controller you
/// created when you no longer need it.
///
/// ```dart
/// final controller = MySwiperController();
/// // ...
/// await controller.next();
/// controller.stopAutoplay();
/// ```
class MySwiperController extends ChangeNotifier {
  /// Creates a [MySwiperController].
  MySwiperController();

  SwiperRequest? _request;
  Completer<void>? _completer;
  bool? _autoplay;

  /// Whether autoplay was last started (true) or stopped (false) through this
  /// controller, or null when neither [startAutoplay] nor [stopAutoplay] was
  /// called.
  ///
  /// When set it overrides `MySwiper.autoplay`.
  bool? get autoplay => _autoplay;

  /// Moves to slide [index], animating the change when [animation] is true.
  ///
  /// The returned future completes once the move is finished, or when a
  /// later request supersedes it.
  Future<void> move(int index, {bool animation = true}) => _send(
    SwiperRequest(SwiperCommand.move, index: index, animate: animation),
  );

  /// Moves to the next slide, animating the change when [animation] is true.
  ///
  /// The returned future completes once the move is finished, or when a
  /// later request supersedes it.
  Future<void> next({bool animation = true}) =>
      _send(SwiperRequest(SwiperCommand.next, animate: animation));

  /// Moves to the previous slide, animating the change when [animation] is
  /// true.
  ///
  /// The returned future completes once the move is finished, or when a
  /// later request supersedes it.
  Future<void> previous({bool animation = true}) =>
      _send(SwiperRequest(SwiperCommand.previous, animate: animation));

  /// Starts autoplay, even when `MySwiper.autoplay` is false.
  ///
  /// The swiper still pauses while it cannot be seen; see `MySwiper.autoplay`.
  void startAutoplay() {
    _autoplay = true;
    _request = const SwiperRequest(SwiperCommand.startAutoplay);
    notifyListeners();
  }

  /// Stops autoplay, even when `MySwiper.autoplay` is true.
  void stopAutoplay() {
    _autoplay = false;
    _request = const SwiperRequest(SwiperCommand.stopAutoplay);
    notifyListeners();
  }

  Future<void> _send(SwiperRequest request) {
    // Complete a superseded move so its future does not hang.
    _complete();
    final completer = _completer = Completer<void>();
    _request = request;
    notifyListeners();
    return completer.future;
  }

  void _complete() {
    final completer = _completer;
    if (completer != null && !completer.isCompleted) completer.complete();
  }
}

/// The last request sent through [controller], for the swiper internals.
SwiperRequest? swiperRequestOf(MySwiperController controller) =>
    controller._request;

/// Completes the future of the pending move of [controller], for the swiper
/// internals.
void completeSwiperRequest(MySwiperController controller) =>
    controller._complete();
