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
class MyTimeCounterController extends ValueNotifier<MyTimeCounterStatus> {
  /// Creates a [MyTimeCounterController] in the [MyTimeCounterStatus.idle]
  /// state.
  MyTimeCounterController() : super(MyTimeCounterStatus.idle);

  int? _time;

  /// The time in milliseconds given to the last [reset], or null.
  int? get time => _time;

  /// Starts the timer.
  void start() {
    value = MyTimeCounterStatus.start;
  }

  /// Pauses the timer.
  void pause() {
    value = MyTimeCounterStatus.pause;
  }

  /// Resumes a paused timer.
  void resume() {
    value = MyTimeCounterStatus.resume;
  }

  /// Resets the timer to [time] milliseconds, or to the time of the counter
  /// when null.
  ///
  /// The counter restarts by itself when [MyTimeCounter.autoStart] is true.
  void reset([int? time]) {
    if (value == MyTimeCounterStatus.reset) {
      _time = time;
      notifyListeners();
    } else {
      _time = time;
      value = MyTimeCounterStatus.reset;
    }
  }
}
