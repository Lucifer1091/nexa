import 'package:material_ui/material_ui.dart';

/// Builds a widget from the current [value] and a function that updates it.
///
/// [setValue] stores the new value and schedules a rebuild after the current
/// frame. It returns the value it was given.
typedef ValueBuilderCallback<T> = Widget Function(
  BuildContext context,
  T? Function(T? value) setValue,
  T? value,
);

/// Owns a small local value and exposes a setter to [builder].
class ValueBuilder<T> extends StatefulWidget {
  /// Creates a [ValueBuilder].
  const ValueBuilder({required this.builder, super.key, this.initialValue});

  /// The value used on first build and whenever it changes.
  final T? initialValue;

  /// Builds the content from the stored value and its setter.
  final ValueBuilderCallback<T> builder;

  @override
  State<ValueBuilder<T>> createState() => _ValueBuilderState<T>();
}

class _ValueBuilderState<T> extends State<ValueBuilder<T>> {
  T? _value;
  bool _rebuildScheduled = false;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
  }

  @override
  void didUpdateWidget(covariant ValueBuilder<T> oldWidget) {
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
    _rebuildScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _rebuildScheduled = false;
      if (!mounted) return;
      setState(() {});
    });
  }
}
