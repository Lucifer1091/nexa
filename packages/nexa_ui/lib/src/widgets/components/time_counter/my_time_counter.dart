import 'dart:async';
import 'dart:math';

import 'package:clock/clock.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_core/nexa_core.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../text/my_text.dart';
import './my_time_counter_controller.dart';
import './my_time_counter_style.dart';

RegExp _timeReg = RegExp('D+|H+|m+|s+|S+');

String _toDigits(int n, int l) => n.toString().padLeft(l, '0');

String _getMark(String format, String? type) {
  final part = format.split(type ?? '')[1];
  if (part.isEmpty) return '';

  return part.split('')[0];
}

/// Shows a count down or count up timer, formatted into days, hours, minutes,
/// seconds and milliseconds.
///
/// All times are in milliseconds. Use a [MyTimeCounterController] to start,
/// pause, resume or reset the timer.
///
/// Screen readers read the counter as one value, such as `1 hr. 2 min. 3 sec.`
/// (see [semanticsLabel]), without milliseconds, so its semantics change at
/// most once a second. The counter is not a live region: it is read when the
/// user moves to it, not on every tick.
///
/// ```dart
/// MyTimeCounter(
///   time: 60 * 1000,
///   format: 'mm:ss',
///   onFinish: () {},
/// )
/// ```
class MyTimeCounter extends StatefulWidget {
  /// Creates a [MyTimeCounter] for the given [time] in milliseconds.
  const MyTimeCounter({
    required this.time,
    super.key,
    this.autoStart = true,
    this.content,
    this.format = 'HH:mm:ss',
    this.millisecond = false,
    this.size = MyTimeCounterSize.medium,
    this.splitWithUnit = false,
    this.theme = MyTimeCounterTheme.defaultTheme,
    this.style,
    this.onChange,
    this.onFinish,
    this.direction = MyTimeCounterDirection.down,
    this.controller,
    this.updateInterval,
    this.semanticsLabel,
  });

  /// Whether the timer starts on its own once it is built or reset.
  ///
  /// Defaults to true.
  final bool autoStart;

  /// Builds the counter display from the remaining (or elapsed) time in
  /// milliseconds, instead of the default formatted text.
  final Widget Function(int time)? content;

  /// The format of the displayed time.
  ///
  /// `D` is days, `H` hours, `m` minutes, `s` seconds and `S` milliseconds.
  /// Repeat a letter to pad the number, for example `HH:mm:ss`. The separator
  /// after a number must be a single non-space character.
  ///
  /// Defaults to `HH:mm:ss`.
  final String format;

  /// Whether milliseconds are appended to the format.
  ///
  /// Defaults to false.
  final bool millisecond;

  /// The size of the counter.
  ///
  /// Defaults to [MyTimeCounterSize.medium].
  final MyTimeCounterSize size;

  /// Whether the separators are replaced with unit names such as `hour`.
  ///
  /// With separators the boxes always read left to right, like a clock, even
  /// in right-to-left text; with unit names they follow the reading direction.
  ///
  /// Defaults to false.
  final bool splitWithUnit;

  /// The look of the time boxes.
  ///
  /// Defaults to [MyTimeCounterTheme.defaultTheme].
  final MyTimeCounterTheme theme;

  /// The duration of the timer in milliseconds.
  ///
  /// The timer is reset when this value changes.
  final int time;

  /// A style that replaces the one generated from [size], [theme] and
  /// [splitWithUnit].
  final MyTimeCounterStyle? style;

  /// Called with the current time in milliseconds on every update, see
  /// [updateInterval].
  final void Function(int time)? onChange;

  /// Called when the timer reaches its end.
  final VoidCallback? onFinish;

  /// Whether the timer counts down or up.
  ///
  /// Defaults to [MyTimeCounterDirection.down].
  final MyTimeCounterDirection direction;

  /// Controls the timer from outside.
  final MyTimeCounterController? controller;

  /// How often the counter rebuilds and calls [onChange] while it runs.
  ///
  /// By default it updates when the displayed text changes: every second for
  /// `HH:mm:ss`, every minute for `HH:mm`, and every frame when milliseconds
  /// are shown or [content] is set (its resolution is unknown). Updates are
  /// aligned to the displayed unit, so a value changes exactly when the time
  /// crosses it. A duration under a millisecond updates every frame.
  ///
  /// The time is measured against the wall clock, so it stays right when
  /// updates are delayed, for example while the app is suspended.
  final Duration? updateInterval;

  /// Builds what screen readers announce from the time in milliseconds.
  ///
  /// Defaults to the units of [format] above milliseconds, each with its
  /// [MyTranslations] unit, such as `1 hr. 2 min. 3 sec.`. With [content] the
  /// built widget is read as it is unless this is set.
  final String Function(int time)? semanticsLabel;

  @override
  State<MyTimeCounter> createState() => _MyTimeCounterState();
}

class _MyTimeCounterState extends State<MyTimeCounter>
    with SingleTickerProviderStateMixin {
  late MyTimeCounterStyle _style;
  late Map<String, String> timeUnitMap;

  // Drives per-frame updates; [_timer] drives the others.
  Ticker? _ticker;
  Timer? _timer;

  // The time shown, in milliseconds.
  int _time = 0;
  int _maxTime = 0;

  // When the current run started (wall clock) and [_time] at that moment;
  // null while stopped.
  DateTime? _runStart;
  int _runStartTime = 0;

  bool get _running => _runStart != null;

  bool get _isDown => widget.direction == MyTimeCounterDirection.down;

  bool get _finished => _isDown ? _time <= 0 : _time >= _maxTime;

  String get _format => widget.millisecond
      ? '${widget.format.replaceAll(RegExp(r':S+$'), '')}:SSS'
      : widget.format;

  /// The time between updates in milliseconds, or null to update every
  /// frame.
  int? get _unit {
    final Duration? interval = widget.updateInterval;
    if (interval != null) {
      return interval.inMilliseconds > 0 ? interval.inMilliseconds : null;
    }
    if (widget.content != null) return null;
    final String format = _format;
    if (format.contains('S')) return null;
    if (format.contains('s')) return Duration.millisecondsPerSecond;
    if (format.contains('m')) return Duration.millisecondsPerMinute;
    if (format.contains('H')) return Duration.millisecondsPerHour;
    if (format.contains('D')) return Duration.millisecondsPerDay;
    return Duration.millisecondsPerSecond;
  }

  @override
  void initState() {
    super.initState();
    resetTimer(widget.time, false);
    widget.controller?.addListener(_onControllerChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateStyle();

    timeUnitMap = {
      'D': 'day',
      'H': 'hour',
      'm': 'minute',
      's': 'second',
      'S': 'millisecond',
    };
  }

  void _updateStyle() {
    _style =
        widget.style ??
        MyTimeCounterStyle.generateStyle(
          context,
          size: widget.size,
          theme: widget.theme,
          splitWithUnit: widget.splitWithUnit,
        );
  }

  @override
  void didUpdateWidget(MyTimeCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.style != oldWidget.style ||
        widget.size != oldWidget.size ||
        widget.theme != oldWidget.theme ||
        widget.splitWithUnit != oldWidget.splitWithUnit) {
      _updateStyle();
    }
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_onControllerChanged);
      widget.controller?.addListener(_onControllerChanged);
    }
    if (widget.time != oldWidget.time) {
      resetTimer(widget.time, false);
    } else if (_running &&
        (widget.format != oldWidget.format ||
            widget.millisecond != oldWidget.millisecond ||
            (widget.content == null) != (oldWidget.content == null) ||
            widget.updateInterval != oldWidget.updateInterval)) {
      // The update rate may have changed.
      _cancelUpdates();
      _scheduleUpdate();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ticker?.dispose();
    widget.controller?.removeListener(_onControllerChanged);
    super.dispose();
  }

  /// The time now, measured from the wall clock while running.
  int _currentTime() {
    final DateTime? runStart = _runStart;
    if (runStart == null) return _time;
    // A wall clock set backwards must not run the counter backwards.
    final int elapsed = max(0, clock.now().difference(runStart).inMilliseconds);
    return _isDown
        ? max(_runStartTime - elapsed, 0)
        : min(_runStartTime + elapsed, _maxTime);
  }

  /// Whether [a] and [b] are shown the same.
  bool _sameDisplay(int a, int b) {
    final int? unit = _unit;
    return unit == null ? a == b : a ~/ unit == b ~/ unit;
  }

  void _cancelUpdates() {
    _timer?.cancel();
    _timer = null;
    _ticker?.stop();
  }

  /// Schedules the next update: the next frame, or the moment the shown
  /// value changes (or the counter finishes).
  void _scheduleUpdate() {
    final int? unit = _unit;
    if (unit == null) {
      _ticker ??= createTicker((_) => _update());
      if (!_ticker!.isActive) unawaited(_ticker!.start());
      return;
    }
    final int delay;
    if (_isDown) {
      // The display truncates, so it changes once the time drops below the
      // current multiple of [unit].
      delay = min(_time % unit + 1, _time);
    } else {
      delay = min(unit - _time % unit, _maxTime - _time);
    }
    _timer = Timer(Duration(milliseconds: max(delay, 0)), _update);
  }

  void _update() {
    _timer = null;
    if (!mounted || !_running) return;
    final int time = _currentTime();
    if (!_sameDisplay(time, _time) || _unit == null) {
      setState(() => _time = time);
      widget.onChange?.call(time);
    } else {
      _time = time;
    }
    if (_finished) {
      pauseTimer();
      widget.onFinish?.call();
      return;
    }
    if (_timer == null && !(_ticker?.isActive ?? false)) _scheduleUpdate();
  }

  void startTimer() {
    if (_running) return;
    _runStart = clock.now();
    _runStartTime = _time;
    _scheduleUpdate();
  }

  void pauseTimer() {
    if (!_running) return;
    final int time = _currentTime();
    _runStart = null;
    _cancelUpdates();
    if (!_sameDisplay(time, _time)) {
      setState(() => _time = time);
    } else {
      _time = time;
    }
  }

  void resumeTimer() {
    startTimer();
  }

  void resetTimer([int? time, bool update = true]) {
    _runStart = null;
    _cancelUpdates();
    if (widget.direction == MyTimeCounterDirection.down) {
      _time = time ?? widget.time;
    } else {
      _time = 0;
      _maxTime = time ?? widget.time;
    }
    if (update) setState(() {});

    if (widget.autoStart) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        if (mounted) startTimer();
      });
    }
  }

  void _onControllerChanged() {
    switch (widget.controller?.value) {
      case MyTimeCounterStatus.start:
        startTimer();
      case MyTimeCounterStatus.pause:
        pauseTimer();
      case MyTimeCounterStatus.resume:
        resumeTimer();
      case MyTimeCounterStatus.reset:
        resetTimer(widget.controller?.time);
      case MyTimeCounterStatus.idle:
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final String Function(int time)? labelBuilder = widget.semanticsLabel;
    if (widget.content == null) {
      return Semantics(
        container: true,
        label: labelBuilder?.call(_time) ?? _spokenTime(context),
        excludeSemantics: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          // A clock reading such as 01:02:03 keeps its order in right-to-left
          // text; with unit names the largest unit comes first in reading
          // order.
          textDirection: widget.splitWithUnit ? null : TextDirection.ltr,
          children: _buildTimeWidget(context),
        ),
      );
    }

    final Widget content = widget.content!.call(_time);
    if (labelBuilder == null) return content;
    return Semantics(
      container: true,
      label: labelBuilder(_time),
      excludeSemantics: true,
      child: content,
    );
  }

  /// The time as screen readers read it: each unit of the format above
  /// milliseconds with its unit name, largest first.
  String _spokenTime(BuildContext context) {
    final t = MyTranslations.of(context);
    final matches = _timeReg
        .allMatches(_format)
        .map((e) => e.group(0) ?? '')
        .where((type) => !type.startsWith('S'))
        .toList();
    final timeMap = _getTimeMap(matches);
    final parts = <String>[];
    for (final type in matches) {
      final value = int.tryParse(timeMap[type] ?? '') ?? 0;
      parts.add(switch (type[0]) {
        'D' => '$value${t.daysSymbol}',
        'H' => '$value ${t.hoursUnit}',
        'm' => '$value ${t.minutesUnit}',
        _ => '$value ${t.secondsUnit}',
      });
    }
    return parts.join(' ');
  }

  List<Widget> _buildTimeWidget(BuildContext context) {
    final format = _format;
    final matches = _timeReg.allMatches(format);
    final timeMap = _getTimeMap(matches.map((e) => e.group(0) ?? '').toList());
    return matches
        .map((match) {
          final timeType = match.group(0) ?? '';
          return _buildTextWidget(
            timeMap[timeType] ?? '0',
            widget.splitWithUnit
                ? timeUnitMap[timeType[0]] ?? ''
                : _getMark(format, timeType),
          );
        })
        .expand((element) => element)
        .toList();
  }

  List<Widget> _buildTextWidget(String time, String split) {
    final children = <Widget>[
      Container(
        width: _style.width,
        height: _style.height,
        padding: _style.padding,
        margin: _style.margin,
        decoration: _style.decoration,
        child: Center(
          child: MyText(
            time,
            style: TextStyle(
              fontSize: _style.fontSize,
              height: _style.fontHeight,
              fontWeight: _style.fontWeight,
              color: _style.color,
            ),
          ),
        ),
      ),
    ];
    if (split.isNotEmpty) {
      children.addAll([
        SizedBox(width: _style.space),
        MyText(
          split,
          style: TextStyle(
            fontSize: _style.splitFontSize,
            height: _style.splitFontHeight,
            fontWeight: _style.splitFontWeight,
            color: _style.splitColor,
          ),
        ),
        SizedBox(width: _style.space),
      ]);
    }
    return children;
  }

  Map<String, String> _getTimeMap(List<String> timeType) {
    var duration = Duration(milliseconds: _time);
    final map = <String, String>{};

    final dayKey = timeType.find((item) => item.startsWith('D'));
    final hourKey = timeType.find((item) => item.startsWith('H'));
    final minuteKey = timeType.find((item) => item.startsWith('m'));
    final secondKey = timeType.find((item) => item.startsWith('s'));
    final millisecondKey = timeType.find((item) => item.startsWith('S'));

    if (dayKey != null) {
      final length = dayKey.length;
      map[dayKey] = _toDigits(duration.inDays, length);
      duration = duration - Duration(days: duration.inDays);
    }
    // Each unit takes what the larger units in the format left over, so the
    // largest unit present carries the total (`mm:ss` with 2h left shows
    // 120:00, `HH:mm:ss` with 30h left shows 30:00:00).
    if (hourKey != null) {
      final time = duration.inHours;
      map[hourKey] = _toDigits(time, hourKey.length);
      duration = duration - Duration(hours: time);
    }
    if (minuteKey != null) {
      final time = duration.inMinutes;
      map[minuteKey] = _toDigits(time, minuteKey.length);
      duration = duration - Duration(minutes: time);
    }
    if (secondKey != null) {
      final time = duration.inSeconds;
      map[secondKey] = _toDigits(time, secondKey.length);
      duration = duration - Duration(seconds: time);
    }
    if (millisecondKey != null) {
      final length = millisecondKey.length;
      map[millisecondKey] = _toDigits(duration.inMilliseconds, length);
    }
    return map;
  }
}
