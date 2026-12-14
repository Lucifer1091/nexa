import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// A widget that detects multiple taps on its child within a specified
/// duration.
///
/// The [onTap] callback is triggered when the specified number of taps
/// ([tapCount])
/// occurs within the given [duration].
///
/// This widget can detect gestures where the user taps multiple times on the
/// child
/// widget within a configurable time interval. It handles both rapid tapping
/// and accidental taps where the user pauses or performs other gestures.
class MyMultiTapDetector extends StatefulWidget {
  /// Creates a detector that calls [onTap] after [tapCount] taps on [child].
  const MyMultiTapDetector({
    required this.child,
    required this.onTap,
    this.tapCount = 2,
    this.duration = const Duration(milliseconds: 500),
    this.onTapProgress,
    super.key,
  }) : assert(tapCount > 1, 'tapCount must be greater than 1');

  /// The widget to which the multi-tap detection will be applied.
  final Widget child;

  /// The callback function to be executed when the multi-tap gesture is
  /// detected.
  final VoidCallback onTap;

  /// Optional callback that reports the progress of tapping sequence.
  /// The integer parameter represents the current tap count.
  final void Function(int currentCount)? onTapProgress;

  /// The number of taps required to trigger the [onTap] callback; at least
  /// 2, and 2 by default.
  final int tapCount;

  /// The maximum duration allowed between consecutive taps within a multi-tap
  /// sequence.
  final Duration duration;

  @override
  State<MyMultiTapDetector> createState() => _MyMultiTapDetectorState();
}

class _MyMultiTapDetectorState extends State<MyMultiTapDetector> {
  Timer? _resetTimer;

  /// The taps counted in the current sequence.
  int _count = 0;

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  void _reset() {
    _resetTimer?.cancel();
    _resetTimer = null;
    final hadTaps = _count > 0;
    _count = 0;
    if (hadTaps) widget.onTapProgress?.call(0);
  }

  void _handleTapUp(TapUpDetails details) {
    _resetTimer?.cancel();
    _count++;
    widget.onTapProgress?.call(_count);
    if (_count >= widget.tapCount) {
      // The sequence is complete; the next tap starts a new one.
      _count = 0;
      _resetTimer = null;
      widget.onTap();
      widget.onTapProgress?.call(0);
      return;
    }
    // Each tap must follow the previous one within [duration].
    _resetTimer = Timer(widget.duration, _reset);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapUp: _handleTapUp,
      onTapCancel: _reset,
      child: widget.child,
    );
  }
}
