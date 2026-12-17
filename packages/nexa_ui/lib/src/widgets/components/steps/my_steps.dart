library;

import 'package:flutter/foundation.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../../packages/gap/src/widgets/gap.dart';
import '../text/my_text.dart';

part 'my_steps_item.dart';

/// The visual style of a [MySteps].
enum MyStepType {
  /// Numbered circles; completed steps show a check mark.
  indexed,

  /// Step icons without a circle; completed steps show a check mark.
  icon,

  /// Small dots; the current step is a filled dot.
  simple,

  /// Line segments instead of markers.
  line,

  /// Vertical numbered steps on a muted background.
  steps,

  /// A vertical timeline with a time column before the dots.
  timeline,
}

/// The progress of a step, as announced by screen readers.
///
/// Passed to [MySteps.stepSemanticsLabel].
enum MyStepStatus {
  /// A step after the current one.
  upcoming,

  /// The current step.
  current,

  /// A step before the current one, or one marked [MyStepState.success].
  completed,

  /// A step marked [MyStepState.error].
  error,
}

/// The default [MySteps.stepSemanticsLabel]: "Step 2 of 4, completed".
String _defaultStepSemanticsLabel(int index, int count, MyStepStatus? status) {
  final position = 'Step ${index + 1} of $count';
  return switch (status) {
    null => position,
    MyStepStatus.upcoming => position,
    MyStepStatus.current => '$position, current',
    MyStepStatus.completed => '$position, completed',
    MyStepStatus.error => '$position, error',
  };
}

/// A state that can be assigned to a step of a [MySteps].
enum MyStepState {
  /// The step completed successfully.
  success,

  /// The step failed; drawn with the destructive color and an error icon.
  error,
}

/// The size of a [MySteps].
enum MyStepSize {
  /// The largest size.
  large,

  /// A medium size.
  medium,

  /// A small size.
  small,

  /// The smallest size; the default.
  extraSmall,
}

/// A step indicator that shows the progress through a sequence of steps.
///
/// The steps before the current one are shown as completed. Change the current
/// step with a [MyStepController]; without one, the first step is current.
/// [MyStepType.steps] and [MyStepType.timeline] are always laid out
/// vertically.
///
/// ```dart
/// final controller = MyStepController(total: 3);
///
/// MySteps(
///   controller: controller,
///   steps: [
///     MyStepItem(title: 'Cart'),
///     MyStepItem(title: 'Payment'),
///     MyStepItem(title: 'Done'),
///   ],
/// )
/// ```
class MySteps extends StatefulWidget {
  /// Creates a [MySteps] showing [steps].
  const MySteps({
    required this.steps,
    this.controller,
    super.key,
    this.direction = Axis.horizontal,
    this.size = MyStepSize.extraSmall,
    this.type = MyStepType.indexed,
    this.readOnly = false,
    this.clickable = false,
    this.stepSemanticsLabel,
  });

  /// The steps to show, in order.
  final List<MyStepItem> steps;

  /// The controller that holds the current step and the step states.
  ///
  /// When null, the widget creates its own with the first step current.
  final MyStepController? controller;

  /// The direction in which the steps are laid out; ignored for
  /// [MyStepType.steps] and [MyStepType.timeline], which are vertical.
  final Axis direction;

  /// The size of the markers and text; defaults to [MyStepSize.extraSmall].
  final MyStepSize size;

  /// The visual style of the steps; defaults to [MyStepType.indexed].
  final MyStepType type;

  /// Whether the steps are shown in a neutral color without a highlighted
  /// current step; also disables taps.
  final bool readOnly;

  /// Whether tapping a step makes it the current step.
  ///
  /// Has no effect when [readOnly] is true.
  final bool clickable;

  /// Builds the text screen readers announce before each step's title and
  /// content, from the zero-based `index`, the step `count` and the step's
  /// `status`.
  ///
  /// `status` is null for the [MyStepType.steps] and [MyStepType.timeline]
  /// types, which do not show progress. Defaults to an English label such
  /// as "Step 2 of 4, completed". The current step is also marked selected.
  final String Function(int index, int count, MyStepStatus? status)?
  stepSemanticsLabel;

  @override
  State<MySteps> createState() => _MyStepsState();
}

class _MyStepsState extends State<MySteps> {
  /// The controller this state created because none was passed in.
  MyStepController? _ownedController;

  MyStepController get _controller =>
      widget.controller ??
      (_ownedController ??= MyStepController(total: widget.steps.length));

  @override
  void didUpdateWidget(MySteps oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != null) {
      // The owned controller is no longer used; one is created again on
      // demand if the external controller is removed later.
      _ownedController?.dispose();
      _ownedController = null;
      return;
    }
    final owned = _ownedController;
    final total = widget.steps.length;
    if (owned != null && owned.value.total != total) {
      // Keep the progress: resize the owned controller and clamp the current
      // step instead of recreating it.
      final value = owned.value;
      owned.value = MyStepValue(
        states: {
          for (final entry in value.states.entries)
            if (entry.key < total) entry.key: entry.value,
        },
        current: value.current.clamp(0, total),
        total: total,
      );
    }
  }

  @override
  void dispose() {
    _ownedController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final steps = widget.steps;
    final type = widget.type;
    final size = widget.size;
    final readOnly = widget.readOnly;
    final clickable = widget.clickable;
    final direction = widget.direction;
    final controller0 = _controller;

    final direction0 = type == MyStepType.steps || type == MyStepType.timeline
        ? Axis.vertical
        : direction;

    final List<Widget> stepItems = steps.asMap().entries.map((item) {
      final listener = ValueListenableBuilder<MyStepValue>(
        valueListenable: controller0,
        builder: (context, value, child) {
          return _MyStepsItems(
            direction: direction0,
            index: item.key,
            data: item.value,
            current: value.current,
            stepsCount: steps.length,
            state: value.states[item.key],
            type: type,
            size: size,
            readOnly: readOnly,
            onTap: readOnly || !clickable ? null : controller0.jumpTo,
            semanticsLabel:
                widget.stepSemanticsLabel ?? _defaultStepSemanticsLabel,
          );
        },
      );

      if (direction0 == Axis.horizontal) {
        return Expanded(child: listener);
      }

      return listener;
    }).toList();

    if (direction0 == Axis.horizontal) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: stepItems,
      );
    }

    return Column(children: stepItems);
  }
}

/// Holds and changes the current step and the step states of a [MySteps].
///
/// The value is a [MyStepValue]; listeners are notified whenever it changes.
class MyStepController extends ValueNotifier<MyStepValue> {
  /// Creates a [MyStepController] for [total] steps.
  ///
  /// `current` is the index of the initially current step (default 0) and
  /// `states` assigns initial [MyStepState]s to step indexes.
  MyStepController({
    required int total,
    Map<int, MyStepState>? states,
    int? current,
  }) : super(
         MyStepValue(total: total, states: states ?? {}, current: current ?? 0),
       );

  /// Advances to the next step.
  ///
  /// The current index can reach [MyStepValue.total], which marks every step as
  /// completed; it does not go beyond that.
  void next() {
    if (value.current < value.total) {
      value = MyStepValue(
        states: value.states,
        current: value.current + 1,
        total: value.total,
      );
    }
  }

  /// Goes back to the previous step; does nothing at the first step.
  void previous() {
    if (value.current != 0) {
      value = MyStepValue(
        states: value.states,
        current: value.current - 1,
        total: value.total,
      );
    }
  }

  /// Sets the [MyStepState] of the step at index [step], or clears it when
  /// [state] is null.
  ///
  /// The state is shown on that step whether or not it is the current one.
  void setState(int step, MyStepState? state) {
    final Map<int, MyStepState> newStates = Map.from(value.states);
    if (state == null) {
      newStates.remove(step);
    } else {
      newStates[step] = state;
    }
    value = MyStepValue(
      states: newStates,
      current: value.current,
      total: value.total,
    );
  }

  /// Makes the step at index [step] the current step.
  ///
  /// [step] is clamped to the range 0 to [MyStepValue.total], where `total`
  /// marks every step as completed, like [next].
  void jumpTo(int step) {
    value = MyStepValue(
      states: value.states,
      current: step.clamp(0, value.total),
      total: value.total,
    );
  }
}

/// The value of a [MyStepController]: the current step, the number of steps
/// and the states of the steps.
class MyStepValue {
  /// Creates a [MyStepValue].
  MyStepValue({
    required this.states,
    required this.current,
    required this.total,
  });

  /// The states assigned to step indexes; steps without an entry have no state.
  final Map<int, MyStepState> states;

  /// The index of the current step.
  ///
  /// Steps with a lower index are shown as completed.
  final int current;

  /// The total number of steps.
  final int total;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MyStepValue &&
        mapEquals(other.states, states) &&
        other.current == current &&
        other.total == total;
  }

  @override
  int get hashCode => Object.hash(
    // Hash the entries, not the map identity, to match `==`'s mapEquals.
    Object.hashAllUnordered(
      states.entries.map((entry) => Object.hash(entry.key, entry.value)),
    ),
    current,
    total,
  );

  @override
  String toString() {
    return 'MyStepValue{states: $states, current: $current, total: $total}';
  }
}

/// The content of one step in a [MySteps].
///
/// At least one of [title], [customTitle], [content] or [customContent] must
/// be given.
class MyStepItem {
  /// Creates a [MyStepItem].
  MyStepItem({
    this.title,
    this.content,
    this.successIcon,
    this.errorIcon,
    this.customContent,
    this.customTitle,
    this.time,
    this.customTime,
  }) : assert(
         title != null ||
             customTitle != null ||
             content != null ||
             customContent != null,
         'At least one of title, customTitle, content, or customContent must be non-null',
       );

  /// The title of the step.
  final String? title;

  /// The description shown below the title.
  final String? content;

  /// An icon that replaces the default marker of a completed step.
  final IconData? successIcon;

  /// An icon that replaces the default marker when the step is in the
  /// [MyStepState.error] state.
  final IconData? errorIcon;

  /// A widget shown below the title in place of [content].
  final Widget? customContent;

  /// A widget shown in place of [title].
  final Widget? customTitle;

  /// The time shown beside the step in [MyStepType.timeline].
  final String? time;

  /// A widget shown in place of [time].
  final Widget? customTime;
}
