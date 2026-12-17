import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../../../utilities/my_platform.dart';
import '../../common/a11y.dart';
import '../../common/my_gesture_detector.dart';
import '../../form/focusable.dart';

/// The size of a [MyStepper].
enum MyStepperSize {
  /// The smallest size.
  small,

  /// The default size.
  medium,

  /// The largest size.
  large,
}

/// The visual style of a [MyStepper].
enum MyStepperTheme {
  /// Plain icons and number without background or border.
  normal,

  /// The buttons and the number sit on a filled background.
  filled,

  /// The buttons and the number are surrounded by a border.
  outline,
}

/// The kind of button of a [MyStepper].
enum MyStepperIconType {
  /// The button that decreases the value.
  remove,

  /// The button that increases the value.
  add,
}

/// The limit that a [MyStepper] value went past.
enum MyStepperOverlimitType {
  /// The value went below the minimum.
  minus,

  /// The value went above the maximum.
  plus,
}

/// An event that can be sent to a [MyStepper] through its
/// `eventController`.
enum MyStepperEventType {
  /// Resets the value to 0, or to the nearest of `min` and `max` when 0 is
  /// outside them, and unfocuses the input.
  cleanValue,
}

/// Signature of the callback invoked when a [MyStepper] value goes past its
/// limit; [type] tells which one.
typedef MyStepperOverlimitFunction = void Function(MyStepperOverlimitType type);

/// Reads and sets the value of a [MyStepper] from outside the widget.
///
/// Pass it as [MyStepper.controller]. While it is attached, the stepper shows
/// and updates [value].
class MyStepperController {
  _MyStepperState? _state;

  int _value = 0;

  /// The current value of the stepper.
  int get value => _value;

  /// Sets the value and updates the attached [MyStepper].
  ///
  /// The value is not clamped to the stepper's limits and `onChange` is not
  /// called.
  set value(int value) {
    _value = value;
    _state?.updateUI();
  }

  // ignore: use_setters_to_change_properties
  void _bindState(_MyStepperState tdStepperState) {
    _state = tdStepperState;
  }
}

/// A numeric stepper: an input field between a button that decreases the
/// value and a button that increases it.
///
/// The value changes by [step] per tap and is kept between [min] and [max]; the
/// user can also type a number unless [disableInput] is true.
///
/// For screen readers the stepper is an adjustable value (labelled by
/// [semanticLabel]) that swiping up or down changes by [step]; the buttons
/// are labelled "Decrease" and "Increase" (see [decreaseSemanticLabel] and
/// [increaseSemanticLabel]), and the new value is announced after a button
/// press. The buttons can be focused and pressed with Enter or Space. On
/// touch platforms their tap area grows to at least 48x48 logical pixels (see
/// [tapTargetSize]).
///
/// ```dart
/// MyStepper(
///   min: 1,
///   max: 10,
///   defaultValue: 1,
///   onChange: (value) => debugPrint('value: $value'),
/// )
/// ```
class MyStepper extends StatefulWidget {
  /// Creates a [MyStepper].
  const MyStepper({
    super.key,
    this.disableInput = false,
    this.disabled = false,
    this.inputWidth,
    this.eventController,
    this.max = 100,
    this.min = 0,
    this.size = MyStepperSize.medium,
    this.step = 1,
    this.theme = MyStepperTheme.normal,
    this.value = 0,
    this.defaultValue = 0,
    this.onBlur,
    this.onChange,
    this.onOverlimit,
    this.controller,
    this.semanticLabel,
    this.decreaseSemanticLabel = 'Decrease',
    this.increaseSemanticLabel = 'Increase',
    this.tapTargetSize,
  });

  /// The label read by screen readers for the value, such as what is being
  /// counted.
  final String? semanticLabel;

  /// The label read by screen readers for the button that decreases the
  /// value. Defaults to `'Decrease'`.
  final String decreaseSemanticLabel;

  /// The label read by screen readers for the button that increases the
  /// value. Defaults to `'Increase'`.
  final String increaseSemanticLabel;

  /// Whether the buttons' tap area grows to at least 48x48 logical pixels,
  /// which takes the space in the layout.
  ///
  /// Defaults to the ambient [ThemeData.materialTapTargetSize]: padded on
  /// Android, iOS and Fuchsia, shrink-wrapped on desktop.
  final MaterialTapTargetSize? tapTargetSize;

  /// Whether typing a number is disabled, leaving only the buttons.
  final bool disableInput;

  /// Whether the whole stepper is disabled.
  final bool disabled;

  /// The width of the input field; defaults to 34, 38 or 45 for the small,
  /// medium and large [size].
  final double? inputWidth;

  /// The maximum value; defaults to 100.
  final int max;

  /// The minimum value; defaults to 0.
  final int min;

  /// The size of the stepper.
  final MyStepperSize size;

  /// The amount by which the buttons change the value; defaults to 1.
  final int step;

  /// The visual style of the stepper.
  final MyStepperTheme theme;

  /// The initial value.
  ///
  /// It is only read when the widget's state is created, and ignored when a
  /// [controller] is given. When null, [defaultValue] is used.
  final int? value;

  /// The initial value when [value] is null.
  final int? defaultValue;

  /// Called when the input field loses focus.
  final VoidCallback? onBlur;

  /// Called with the new value when it changes, whether through the buttons,
  /// a [MyStepperEventType.cleanValue] event or by typing.
  ///
  /// A typed number is applied when the input is submitted or loses focus, or
  /// when a button is tapped, not on every keystroke.
  final ValueChanged<int>? onChange;

  /// Called when the value goes below [min] or above [max].
  ///
  /// The value is clamped to the limit. A typed number is checked when it is
  /// applied, see [onChange].
  final MyStepperOverlimitFunction? onOverlimit;

  /// A stream through which events such as [MyStepperEventType.cleanValue] can
  /// be sent to the stepper.
  final StreamController<MyStepperEventType>? eventController;

  /// A controller to read and set the value from outside.
  final MyStepperController? controller;

  @override
  State<MyStepper> createState() => _MyStepperState();
}

class _MyStepperState extends State<MyStepper> {
  late int value;
  late MyStepperController _controller;
  late TextEditingController _textController;
  final FocusNode _focusNode = FocusNode();
  StreamSubscription<MyStepperEventType>? _eventSubscription;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _controller = widget.controller!;
    } else {
      _controller = MyStepperController()
        ..value = widget.value ?? widget.defaultValue ?? 0;
    }
    _controller._bindState(this);

    _subscribe(widget.eventController);
    _textController = TextEditingController(
      text: _controller._value.toString(),
    );

    _focusNode.addListener(() {
      if (!mounted || _focusNode.hasFocus) return;
      _commitText();
      widget.onBlur?.call();
    });
  }

  void _subscribe(StreamController<MyStepperEventType>? eventController) {
    _eventSubscription = eventController?.stream.listen((event) {
      if (event == MyStepperEventType.cleanValue) cleanValue();
    });
  }

  @override
  void didUpdateWidget(covariant MyStepper oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.eventController != widget.eventController) {
      unawaited(_eventSubscription?.cancel());
      _eventSubscription = null;
      _subscribe(widget.eventController);
    }

    var textChanged = false;
    if (oldWidget.controller != widget.controller) {
      if (_controller._state == this) _controller._state = null;
      if (widget.controller != null) {
        // An external controller is the source of truth for the value.
        _controller = widget.controller!;
      } else {
        // Back to an internal controller: keep the current value.
        _controller = MyStepperController().._value = _controller._value;
      }
      _controller._bindState(this);
      textChanged = true;
    }

    if (oldWidget.min != widget.min || oldWidget.max != widget.max) {
      // Keep the value inside the new limits. This happens silently, without
      // onChange or onOverlimit, because it is not a user action.
      final clamped = widget.min <= widget.max
          ? _controller._value.clamp(widget.min, widget.max)
          : _controller._value;
      if (clamped != _controller._value) {
        _controller._value = clamped;
        textChanged = true;
      }
    }

    if (textChanged) _setText(_controller._value);
  }

  @override
  void dispose() {
    unawaited(_eventSubscription?.cancel());
    if (_controller._state == this) _controller._state = null;
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  double _getWidth() {
    if (widget.inputWidth != null && widget.inputWidth! > 0) {
      return widget.inputWidth!;
    }

    return switch (widget.size) {
      MyStepperSize.small => 34,
      MyStepperSize.medium => 38,
      MyStepperSize.large => 45,
    };
  }

  double _getTextWidth() {
    final textLength = _controller._value.toString().length;
    return textLength < 4 ? 0 : (textLength - 4) * _getFontSize();
  }

  double _getHeight() {
    return switch (widget.size) {
      MyStepperSize.small => 20,
      MyStepperSize.medium => 24,
      MyStepperSize.large => 28,
    };
  }

  Color? _getBackgroundColor(BuildContext context) {
    switch (widget.theme) {
      case MyStepperTheme.filled:
        return widget.disabled
            ? context.colorScheme.muted
            : context.colorScheme.secondary;
      case MyStepperTheme.outline:
        return Colors.transparent;
      case MyStepperTheme.normal:
    }

    return null;
  }

  double _getFontSize() {
    return switch (widget.size) {
      MyStepperSize.small => 10,
      MyStepperSize.medium => 12,
      MyStepperSize.large => 16,
    };
  }

  /// Applies the typed number: clamps it to [MyStepper.min] and
  /// [MyStepper.max], calling [MyStepper.onOverlimit] when it was outside, and
  /// calls [MyStepper.onChange] when the value changed.
  ///
  /// Text that is not a number, such as an empty field, restores the current
  /// value.
  void _commitText() {
    final parsed = int.tryParse(_textController.text);
    final previous = _controller._value;
    var next = parsed ?? previous;
    MyStepperOverlimitType? overlimit;
    if (parsed != null && parsed < widget.min) {
      next = widget.min;
      overlimit = MyStepperOverlimitType.minus;
    } else if (parsed != null && parsed > widget.max) {
      next = widget.max;
      overlimit = MyStepperOverlimitType.plus;
    }

    if (next != previous) setState(() => _controller._value = next);
    if (_textController.text != next.toString()) _setText(next);
    if (overlimit != null) widget.onOverlimit?.call(overlimit);
    if (next != previous) widget.onChange?.call(next);
  }

  void _setText(int value) {
    final text = value.toString();
    _textController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void onAdd() {
    _commitText();
    if (_controller._value >= widget.max) return;

    if (_controller._value + widget.step > widget.max) {
      setState(() => _controller._value = widget.max);

      widget.onOverlimit?.call(MyStepperOverlimitType.plus);

      renderNumber();

      return;
    }

    setState(() => _controller._value += widget.step);

    renderNumber();
  }

  void onReduce() {
    _commitText();
    if (_controller._value <= widget.min) return;

    if (_controller._value - widget.step < widget.min) {
      setState(() => _controller._value = widget.min);

      widget.onOverlimit?.call(MyStepperOverlimitType.minus);

      renderNumber();

      return;
    }

    setState(() => _controller._value -= widget.step);

    renderNumber();
  }

  void cleanValue() {
    final previous = _controller._value;
    final next = 0.clamp(widget.min, widget.max);
    setState(() => _controller._value = next);
    // Set the text before unfocusing so the blur does not apply stale text.
    _setText(next);
    _focusNode.unfocus();
    if (next != previous) widget.onChange?.call(next);
  }

  void renderNumber() {
    _textController.value = TextEditingValue(
      text: _controller._value.toString(),
      selection: TextSelection.fromPosition(
        TextPosition(offset: _controller._value.toString().length),
      ),
    );
    _focusNode.unfocus();

    widget.onChange?.call(_controller._value);
  }

  /// Announces the current value to screen readers after a button press.
  void _announceValue() {
    if (!mounted) return;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        '${_controller._value}',
        Directionality.maybeOf(context) ?? TextDirection.ltr,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final value = _controller._value;
    final canDecrease = !widget.disabled && value > widget.min;
    final canIncrease = !widget.disabled && value < widget.max;
    return Semantics(
      container: true,
      label: widget.semanticLabel,
      value: '$value',
      increasedValue: canIncrease
          ? '${(value + widget.step).clamp(widget.min, widget.max)}'
          : null,
      decreasedValue: canDecrease
          ? '${(value - widget.step).clamp(widget.min, widget.max)}'
          : null,
      onIncrease: canIncrease ? onAdd : null,
      onDecrease: canDecrease ? onReduce : null,
      child: _buildRow(context),
    );
  }

  Widget _buildRow(BuildContext context) {
    return Row(
      children: [
        MyStepperIconButton(
          type: MyStepperIconType.remove,
          disabled: widget.disabled || _controller._value <= widget.min,
          theme: widget.theme,
          size: widget.size,
          semanticLabel: widget.decreaseSemanticLabel,
          tapTargetSize: widget.tapTargetSize,
          onTap: () {
            onReduce();
            _announceValue();
          },
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            border: widget.theme == MyStepperTheme.outline
                ? Border(
                    top: BorderSide(color: context.colorScheme.border),
                    bottom: BorderSide(color: context.colorScheme.border),
                  )
                : null,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: widget.theme == MyStepperTheme.normal ? 0 : 4,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: _getWidth(),
                maxWidth: _getWidth() + _getTextWidth(),
              ),
              child: Container(
                // A minimum, so large text is not clipped.
                constraints: BoxConstraints(minHeight: _getHeight()),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: _getBackgroundColor(context)),
                child: Container(
                  height: MyPlatform.isWeb ? _getFontSize() : null,
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: TextField(
                    controller: _textController,
                    enabled: !widget.disabled && !widget.disableInput,
                    focusNode: _focusNode,
                    style: context.textTheme.bodyMedium.copyWith(
                      fontSize: _getFontSize(),
                      color: widget.disabled
                          ? context.colorScheme.mutedForeground
                          : context.colorScheme.secondaryForeground,
                    ),
                    textAlign: TextAlign.center,
                    textAlignVertical: TextAlignVertical.top,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                    ),
                    inputFormatters: [
                      // Only an integer, with a leading minus sign when the
                      // minimum is negative. The value is clamped when it is
                      // applied, not while typing.
                      TextInputFormatter.withFunction((oldValue, newValue) {
                        final pattern = widget.min < 0
                            ? RegExp(r'^-?\d*$')
                            : RegExp(r'^\d*$');
                        return pattern.hasMatch(newValue.text)
                            ? newValue
                            : oldValue;
                      }),
                    ],
                    onSubmitted: (_) => _commitText(),
                  ),
                ),
              ),
            ),
          ),
        ),
        MyStepperIconButton(
          type: MyStepperIconType.add,
          disabled: widget.disabled || _controller._value >= widget.max,
          theme: widget.theme,
          size: widget.size,
          semanticLabel: widget.increaseSemanticLabel,
          tapTargetSize: widget.tapTargetSize,
          onTap: () {
            onAdd();
            _announceValue();
          },
        ),
      ],
    );
  }

  void updateUI() {
    if (mounted) {
      // Rebuild too, so the +/- buttons follow the new value.
      setState(() {});
      _textController.value = TextEditingValue(
        text: _controller._value.toString(),
        selection: TextSelection.fromPosition(
          TextPosition(offset: _controller._value.toString().length),
        ),
      );
    }
  }
}

/// A button of a [MyStepper] that decreases or increases the value.
class MyStepperIconButton extends StatelessWidget {
  /// Creates a [MyStepperIconButton] of the given [type].
  const MyStepperIconButton({
    required this.type,
    super.key,
    this.onTap,
    this.size = MyStepperSize.medium,
    this.disabled = false,
    this.theme = MyStepperTheme.normal,
    this.semanticLabel,
    this.tapTargetSize,
  });

  /// The label read by screen readers; defaults to `'Decrease'` or
  /// `'Increase'` depending on [type].
  final String? semanticLabel;

  /// See [MyStepper.tapTargetSize].
  final MaterialTapTargetSize? tapTargetSize;

  /// Called when the button is tapped; ignored while [disabled] is true.
  final VoidCallback? onTap;

  /// The size of the button icon.
  final MyStepperSize size;

  /// Whether this is the decrease or the increase button.
  final MyStepperIconType type;

  /// Whether the button is disabled and drawn muted.
  final bool disabled;

  /// The visual style of the button.
  final MyStepperTheme theme;

  double _getIconSize() {
    return switch (size) {
      MyStepperSize.small => 12,
      MyStepperSize.medium => 16,
      MyStepperSize.large => 20,
    };
  }

  Icon _getIcon(BuildContext context) {
    final iconType = type == MyStepperIconType.add ? Icons.add : Icons.remove;

    return Icon(
      iconType,
      size: _getIconSize(),
      color: disabled
          ? context.colorScheme.mutedForeground
          : context.colorScheme.secondaryForeground,
    );
  }

  Color? _getBackgroundColor(BuildContext context) {
    switch (theme) {
      case MyStepperTheme.filled:
        return disabled
            ? context.colorScheme.muted
            : context.colorScheme.secondary;
      case MyStepperTheme.outline:
        return disabled ? context.colorScheme.muted : null;
      case MyStepperTheme.normal:
    }
    return null;
  }

  BorderRadiusGeometry? _getBorderRadius(BuildContext context) {
    if (theme == MyStepperTheme.normal) return null;

    // The remove button sits at the reading start, the add button at the end;
    // round their outer corners.
    return type == MyStepperIconType.remove
        ? const BorderRadiusDirectional.only(
            topStart: MyRadi.small,
            bottomStart: MyRadi.small,
          )
        : const BorderRadiusDirectional.only(
            topEnd: MyRadi.small,
            bottomEnd: MyRadi.small,
          );
  }

  BoxBorder? _getBoxBorder(BuildContext context) {
    if (theme == MyStepperTheme.outline) {
      return Border.all(color: context.colorScheme.border);
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final enabled = !disabled && onTap != null;
    // The keyboard focus ring replaces the border while focused.
    Widget buildBox(bool focused) => DecoratedBox(
      decoration: BoxDecoration(
        color: _getBackgroundColor(context),
        borderRadius: _getBorderRadius(context),
        border: focused
            ? Border.all(color: context.colorScheme.primary, width: 2)
            : _getBoxBorder(context),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: _getIcon(context),
      ),
    );
    var button = buildBox(false);
    if (enabled) {
      button = CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.enter): onTap!,
          const SingleActivator(LogicalKeyboardKey.space): onTap!,
        },
        child: MyFocusable(builder: (context, focused, _) => buildBox(focused)),
      );
    }
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label:
          semanticLabel ??
          (type == MyStepperIconType.add ? 'Increase' : 'Decrease'),
      child: MyGestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: MyMinTapTarget(
          enabled: padsTapTarget(context, tapTargetSize),
          child: button,
        ),
      ),
    );
  }
}
