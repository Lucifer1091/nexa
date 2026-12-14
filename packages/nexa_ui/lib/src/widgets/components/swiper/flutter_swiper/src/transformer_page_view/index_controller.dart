import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// A controller that moves a swiper or page view to another page.
///
/// Call [move], [next] or [previous]; the returned futures complete when the
/// animation ends.
class IndexController extends ChangeNotifier {
  /// Event code for moving to the next page.
  static const int NEXT = 1;

  /// Event code for moving to the previous page.
  static const int PREVIOUS = -1;

  /// Event code for moving to the page at [index].
  static const int MOVE = 0;

  Completer<void>? _completer;

  /// The target page of the last [move] call.
  int index = 0;

  /// Whether the last request is animated.
  bool animation = false;

  /// The code of the last requested event, one of [NEXT], [PREVIOUS] or [MOVE].
  int event = 0;

  /// Moves to page [index], animating the change when [animation] is true.
  ///
  /// The returned future completes once the move is finished.
  Future<void> move(int index, {bool animation = true}) {
    this.animation = animation;
    this.index = index;
    event = MOVE;
    _restart();
    final Future<void> future = _completer!.future;
    notifyListeners();
    return future;
  }

  /// Moves to the next page, animating the change when [animation] is true.
  ///
  /// The returned future completes once the move is finished.
  Future<void> next({bool animation = true}) {
    event = NEXT;
    this.animation = animation;
    _restart();
    final Future<void> future = _completer!.future;
    notifyListeners();
    return future;
  }

  /// Moves to the previous page, animating the change when [animation] is true.
  ///
  /// The returned future completes once the move is finished.
  Future<void> previous({bool animation = true}) {
    event = PREVIOUS;
    this.animation = animation;
    _restart();
    final Future<void> future = _completer!.future;
    notifyListeners();
    return future;
  }

  /// Completes the pending request, if any, and starts a new one, so a
  /// superseded request's future does not hang.
  void _restart() {
    complete();
    _completer = Completer<void>();
  }

  /// Marks the pending request as completed, completing the future returned by
  /// [move], [next] or [previous].
  void complete() {
    final Completer<void>? completer = _completer;
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
  }
}
