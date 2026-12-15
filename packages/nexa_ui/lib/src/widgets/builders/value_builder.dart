import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Builds a widget from the current [value] and a function that updates it.
///
/// [setValue] stores the new value and rebuilds; when called during a build,
/// the rebuild happens once the current frame ends. It returns the value it
/// was given.
typedef MyValueBuilderCallback<T> = Widget Function(
  BuildContext context,
  T? Function(T? value) setValue,
  T? value,
);

/// Owns a small local value and exposes a setter to [builder].
class MyValueBuilder<T> extends StatefulWidget {
  /// Creates a [MyValueBuilder].
  const MyValueBuilder({required this.builder, super.key, this.initialValue});

  /// The value used on first build and whenever it changes.
  final T? initialValue;

  /// Builds the content from the stored value and its setter.
  final MyValueBuilderCallback<T> builder;

  @override
  State<MyValueBuilder<T>> createState() => _ValueBuilderState<T>();
}

class _ValueBuilderState<T> extends State<MyValueBuilder<T>> {
  T? _value;
  bool _rebuildScheduled = false;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
  }

  @override
  void didUpdateWidget(covariant MyValueBuilder<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue) {
      _value = widget.initialValue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, _setValue, _value);
  }

  T? _setValue(T? value) {
    if (_value == value) return value;

    _value = value;
    _scheduleRebuild();
    return value;
  }

  void _scheduleRebuild() {
    if (_rebuildScheduled) return;

    // Outside build/layout/paint, rebuild right away (this also schedules a
    // frame when the app is idle). During a build, wait for the frame to end.
    if (SchedulerBinding.instance.schedulerPhase !=
        SchedulerPhase.persistentCallbacks) {
      setState(() {});
      return;
    }

    _rebuildScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _rebuildScheduled = false;
      if (!mounted) return;
      setState(() {});
    });
  }
}
