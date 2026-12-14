import 'dart:async';
import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_core/nexa_core.dart';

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

  /// Called with the current time in milliseconds on every tick.
  final void Function(int time)? onChange;

  /// Called when the timer reaches its end.
  final VoidCallback? onFinish;

  /// Whether the timer counts down or up.
  ///
  /// Defaults to [MyTimeCounterDirection.down].
  final MyTimeCounterDirection direction;

  /// Controls the timer from outside.
  final MyTimeCounterController? controller;

  @override
  State<MyTimeCounter> createState() => _MyTimeCounterState();
}

class _MyTimeCounterState extends State<MyTimeCounter>
    with SingleTickerProviderStateMixin {
  late MyTimeCounterStyle _style;
  late Map<String, String> timeUnitMap;
  Ticker? _ticker;
  int _time = 0;
  int _tempMilliseconds = 0;
  int _maxTime = 0;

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
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    widget.controller?.removeListener(_onControllerChanged);
    super.dispose();
  }

  void startTimer() {
    if (_ticker?.isActive ?? false) return;

    _tempMilliseconds = 0;
    _ticker ??= createTicker((Duration elapsed) {
      if ((widget.direction == MyTimeCounterDirection.down && _time > 0) ||
          widget.direction == MyTimeCounterDirection.up && _time < _maxTime) {
        setState(() {
          if (widget.direction == MyTimeCounterDirection.down) {
            _time = max(
              _time - (elapsed.inMilliseconds - _tempMilliseconds),
              0,
            );
          } else {
            _time = min(
              _time + (elapsed.inMilliseconds - _tempMilliseconds),
              _maxTime,
            );
          }
        });
        _tempMilliseconds = elapsed.inMilliseconds;
        widget.onChange?.call(_time);
      } else {
        pauseTimer();
        widget.onFinish?.call();
      }
      setState(() {});
    });

    unawaited(_ticker!.start());
  }

  void pauseTimer() {
    _ticker?.stop();
  }

  void resumeTimer() {
    startTimer();
  }

  void resetTimer([int? time, bool update = true]) {
    _ticker?.stop();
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
    if (widget.content == null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: _buildTimeWidget(context),
      );
    }

    return widget.content!.call(_time);
  }

  List<Widget> _buildTimeWidget(BuildContext context) {
    final format = widget.millisecond
        ? '${widget.format.replaceAll(RegExp(r':S+$'), '')}:SSS'
        : widget.format;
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
