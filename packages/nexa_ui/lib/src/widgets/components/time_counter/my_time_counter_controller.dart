import 'package:cupertino_ui/cupertino_ui.dart';

/// The last command given to a [MyTimeCounterController].
enum MyTimeCounterStatus {
  /// The counter was started.
  start,

  /// The counter was paused.
  pause,

  /// The counter was resumed after a pause.
  resume,

  /// The counter was reset, possibly to a new time.
  reset,

  /// No command has been given yet.
  idle,
}

/// Countdown controller, can control [start], [pause], [reset] & [resume]
///
/// Every command notifies the listeners, even when it repeats the previous
/// one (for example [start] again after the counter finished).
class MyTimeCounterController extends ValueNotifier<MyTimeCounterStatus> {
  /// Creates a [MyTimeCounterController] in the [MyTimeCounterStatus.idle]
  /// state.
  MyTimeCounterController() : super(MyTimeCounterStatus.idle);

  int? _time;

  /// The time in milliseconds given to the last [reset], or null.
  int? get time => _time;

  /// Starts the timer.
  void start() => _command(MyTimeCounterStatus.start);

  /// Pauses the timer.
  void pause() => _command(MyTimeCounterStatus.pause);

  /// Resumes a paused timer.
  void resume() => _command(MyTimeCounterStatus.resume);

  /// Resets the timer to [time] milliseconds, or to the time of the counter
  /// when null.
  ///
  /// The counter restarts by itself when [MyTimeCounter.autoStart] is true.
  void reset([int? time]) {
    _time = time;
    _command(MyTimeCounterStatus.reset);
  }

  // Delivers [status] to the listeners even when it equals the current value,
  // which [ValueNotifier] would otherwise swallow.
  void _command(MyTimeCounterStatus status) {
    if (value == status) {
      notifyListeners();
    } else {
      value = status;
    }
  }
}
