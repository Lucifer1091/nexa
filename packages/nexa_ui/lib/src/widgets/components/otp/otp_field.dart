import 'package:flutter/foundation.dart' show mergeSort;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../../common/my_border.dart';
import '../../common/my_decoration.dart';
import '../../common/my_disabled.dart';
import '../../common/my_provider.dart';
import '../input/controllers/text_edit_controller.dart';
import '../input/my_input.dart';

/// A zero-width space that marks an empty OTP slot.
///
/// Each slot holds this character while it has no digit, so that backspace can
/// still be detected in an empty slot.
const kInvisibleCharCode = '\u200b';

/// A customizable one-time password (OTP) input widget with multiple fields.
///
/// The [MyOtp] widget provides a series of input fields for entering an
/// OTP, managing focus and input across multiple single-character inputs. It
/// integrates with [MyTheme] for consistent styling and supports custom
/// formatting and behavior.
///
/// Screen readers announce each slot as a text field labelled by its position,
/// "Digit 1 of 6" by default (see [slotSemanticLabel]). The left and right
/// arrow keys move between slots.
class MyOtp extends StatefulWidget {
  /// Creates an OTP input widget with the specified number of fields and
  /// children.
  const MyOtp({
    required this.maxLength,
    required this.children,
    super.key,
    this.enabled = true,
    this.readOnly = false,
    this.gap,
    this.jumpToNextWhenFilled = true,
    this.onChanged,
    this.inputFormatters,
    this.keyboardType,
    this.initialValue,
    this.slotSemanticLabel,
  });

  /// Builds the label screen readers read for the slot at [index] (from 0) of
  /// [count] slots.
  ///
  /// Defaults to "Digit `index + 1` of `count`".
  final String Function(int index, int count)? slotSemanticLabel;

  /// {@template MyOtp.maxLength}
  /// The maximum length of the OTP
  /// {@endtemplate}
  final int maxLength;

  /// {@template MyOtp.enabled}
  /// Whether the input is enabled, defaults to true
  /// {@endtemplate}
  final bool enabled;

  /// {@template MyOtp.readOnly}
  /// Whether the slots are read-only, defaults to false
  /// {@endtemplate}
  final bool readOnly;

  /// {@template MyOtp.gap}
  /// The gap between each slot, defaults to 8
  /// {@endtemplate}
  final double? gap;

  /// {@template MyOtp.children}
  /// The children of the input otp
  /// {@endtemplate}
  final List<Widget> children;

  /// {@template MyOtp.jumpToNextWhenFilled}
  /// Whether to jump to the next slot when the current slot is filled,
  /// defaults to true
  /// {@endtemplate}
  final bool jumpToNextWhenFilled;

  /// {@template MyOtp.onChanged}
  /// Called when the value of the OTP changes
  /// {@endtemplate}
  final ValueChanged<String>? onChanged;

  /// {@template MyOtp.inputFormatters}
  /// The input formatters for the input of each slot, unless overridden in the
  /// slot
  /// {@endtemplate}
  final List<TextInputFormatter>? inputFormatters;

  /// {@template MyOtp.keyboardType}
  /// The keyboard type for the input of each slot, unless overridden in the
  /// slot
  /// {@endtemplate}
  final TextInputType? keyboardType;

  /// {@template MyOtp.initialValue}
  /// The initial value of the OTP, to skip one slot pass an empty space
  /// {@endtemplate}
  final String? initialValue;

  @override
  State<MyOtp> createState() => MyOtpState();
}

/// The state of a [MyOtp].
///
/// Slots and groups register themselves here so the OTP can move focus between
/// slots and combine their text into a single value. It is exposed to
/// descendants through a provider and is mostly meant for [MyOtpSlot] and
/// [MyOtpGroup].
class MyOtpState extends State<MyOtp> {
  final _slots = <({FocusNode focusNode, TextEditingController controller})>[];

  /// The focus nodes and controllers of the registered slots, in the order
  /// they appear in the tree.
  ///
  /// Slots unregister themselves when they are disposed.
  List<({FocusNode focusNode, TextEditingController controller})>
  get registeredOTPs => List.unmodifiable(_slots);

  /// The current character of each slot, with an empty string for an empty
  /// slot.
  ///
  /// Always holds [MyOtp.maxLength] entries.
  late List<String> values = List<String>.filled(widget.maxLength, '');

  /// The whole OTP value, with a space for each empty slot.
  ///
  /// Listeners are notified on every change, which also calls
  /// [MyOtp.onChanged].
  late final ValueNotifier<String> result;

  /// The number of [MyOtpGroup]s registered so far.
  int groups = 0;

  bool _mounted = false;
  bool _reorderScheduled = false;

  @override
  void initState() {
    super.initState();
    result = ValueNotifier(
      (widget.initialValue ?? '').padRight(widget.maxLength),
    );
    result.addListener(() {
      widget.onChanged?.call(result.value);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _mounted = true);
  }

  @override
  void dispose() {
    for (final slot in _slots) {
      slot.controller.removeListener(_handleSlotChanged);
    }
    _slots.clear();
    result.dispose();
    super.dispose();
  }

  /// Registers a slot and returns its zero-based index.
  ///
  /// The slot is filled from the OTP's initial value if it is still empty.
  /// The slot must call [unregisterSlot] when it is disposed.
  int registerSlot({
    required FocusNode focusNode,
    required TextEditingController controller,
  }) {
    _slots.add((focusNode: focusNode, controller: controller));

    final index = _slots.length - 1;

    // Set the initial value of the slot
    if (controller.text == kInvisibleCharCode &&
        index < result.value.length &&
        result.value[index] != ' ') {
      controller.text = result.value[index];
    }

    listenToSlot(index);
    // A slot added after the first frame (for example a remounted one) is
    // appended; move it to its position in the tree.
    if (_mounted) _scheduleReorder();
    return index;
  }

  /// Unregisters the slot that uses [controller] and stops listening to it.
  void unregisterSlot({required TextEditingController controller}) {
    final index = _slots.indexWhere(
      (slot) => identical(slot.controller, controller),
    );
    if (index == -1) return;
    _slots.removeAt(index);
    // A remounted slot may already use the same controller again.
    if (indexOfSlot(controller) == -1) {
      controller.removeListener(_handleSlotChanged);
    }
    if (mounted) _scheduleReorder();
  }

  /// The index of the slot that uses [controller], or -1 if it is not
  /// registered.
  int indexOfSlot(TextEditingController controller) {
    return _slots.indexWhere((slot) => identical(slot.controller, controller));
  }

  void _scheduleReorder() {
    if (_reorderScheduled) return;
    _reorderScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _reorderScheduled = false;
      if (!mounted) return;

      // Collect the slots of this OTP in tree order.
      final ordered = <TextEditingController>[];
      void visit(Element element) {
        if (element is StatefulElement) {
          final state = element.state;
          if (state is _MyOtpSlotState) {
            final controller = state._registeredController;
            if (controller != null) ordered.add(controller);
          }
          // Slots of a nested OTP belong to that OTP.
          if (state is MyOtpState) return;
        }
        element.visitChildElements(visit);
      }

      context.visitChildElements(visit);
      int position(TextEditingController controller) {
        final index = ordered.indexOf(controller);
        return index == -1 ? ordered.length : index;
      }

      mergeSort(
        _slots,
        compare: (a, b) =>
            position(a.controller).compareTo(position(b.controller)),
      );
      setState(() {});
      _updateResult();
    });
  }

  @override
  void didUpdateWidget(covariant MyOtp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.maxLength != widget.maxLength) {
      values = List<String>.filled(widget.maxLength, '');
      // Updating the result notifies MyOtp.onChanged, which must not run
      // during build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _updateResult();
      });
    }
    if (oldWidget.initialValue != widget.initialValue) {
      final value = (widget.initialValue ?? '').padRight(widget.maxLength);
      for (var index = 0; index < _slots.length; index++) {
        if (index >= value.length) break;
        final slot = _slots[index];
        // Set the initial value of the slot
        if (slot.controller.text == kInvisibleCharCode && value[index] != ' ') {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            slot.controller.text = value[index];
          });
        }
      }
    }
  }

  /// Registers a group and returns its zero-based index.
  int registerGroup() {
    groups++;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
    return groups - 1;
  }

  /// Unregisters a group registered with [registerGroup].
  void unregisterGroup() {
    if (groups > 0) groups--;
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  /// Starts updating [values] and [result] when the slot at [index] changes.
  void listenToSlot(int index) {
    // Removing first avoids listening twice to the same controller.
    _slots[index].controller
      ..removeListener(_handleSlotChanged)
      ..addListener(_handleSlotChanged);
  }

  void _handleSlotChanged() => _updateResult();

  /// Rebuilds [values] and [result] from the text of the slots, by position.
  void _updateResult() {
    final next = List<String>.filled(widget.maxLength, '');
    for (var i = 0; i < _slots.length && i < next.length; i++) {
      final text = _slots[i].controller.text;
      next[i] = (text.split('').lastOrNull ?? kInvisibleCharCode).replaceAll(
        kInvisibleCharCode,
        ' ',
      );
    }
    values = next;
    result.value = next.map((value) => value.isEmpty ? ' ' : value).join();
  }

  /// Moves focus to the slot at [index] if it exists.
  ///
  /// If [clear] is true the slot's text is reset to empty. Does nothing when
  /// [MyOtp.jumpToNextWhenFilled] is false.
  void jumpToSlot(int index, {bool clear = false}) {
    if (!widget.jumpToNextWhenFilled) return;
    if (index >= 0 && index < _slots.length) {
      final nextSlot = _slots[index];
      nextSlot.focusNode.requestFocus();
      if (clear) nextSlot.controller.text = kInvisibleCharCode;
    }
  }

  /// Moves focus to the slot after the focused one, unless it is the last.
  void jumpToNextSlot() {
    final focusedSlotIndex = _slots.indexWhere(
      (slot) => slot.focusNode.hasFocus,
    );
    if (focusedSlotIndex == _slots.length - 1) return;
    jumpToSlot(focusedSlotIndex + 1);
  }

  /// Moves focus to the slot before the focused one, unless it is the first.
  ///
  /// If [clear] is true that slot is emptied.
  void jumpToPreviousSlot({bool clear = false}) {
    final focusedSlotIndex = _slots.indexWhere(
      (slot) => slot.focusNode.hasFocus,
    );
    if (focusedSlotIndex == 0) return;
    jumpToSlot(focusedSlotIndex - 1, clear: clear);
  }

  /// Writes each character of [values] into the slot with the same index.
  ///
  /// Characters past the last slot, or past [MyOtp.maxLength], are ignored.
  void setValues(String values) {
    final count = [
      values.length,
      _slots.length,
      widget.maxLength,
    ].reduce((a, b) => a < b ? a : b);
    for (var i = 0; i < count; i++) {
      _slots[i].controller.text = values[i];
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveGap = widget.gap ?? 8;

    return MyProvider(
      data: this,
      child: MyDisabled(
        disabled: !widget.enabled,
        child: Row(
          spacing: effectiveGap,
          mainAxisSize: MainAxisSize.min,
          children: widget.children,
        ),
      ),
      notifyUpdate: (_) => true,
    );
  }
}

/// A group of consecutive [MyOtpSlot]s inside a [MyOtp].
///
/// Slots of one group share rounded corners: the first and last slot of a group
/// get the outer radius.
class MyOtpGroup extends StatefulWidget {
  /// Creates a group that lays out [children] in a row.
  const MyOtpGroup({required this.children, super.key});

  /// The slots, and any other widgets, of the group.
  final List<Widget> children;

  @override
  State<MyOtpGroup> createState() => _MyOtpGroupState();
}

class _MyOtpGroupState extends State<MyOtpGroup> {
  late final otpProvider = context.readMy<MyOtpState>();

  @override
  void initState() {
    super.initState();
    otpProvider.registerGroup();
  }

  @override
  void dispose() {
    otpProvider.unregisterGroup();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: widget.children);
  }
}

/// A single-character input of a [MyOtp].
///
/// Must be placed inside a [MyOtp]. Typing a character moves focus to the next
/// slot, deleting one moves it to the previous slot, and pasting a full code
/// into the first slot fills all slots.
class MyOtpSlot extends StatefulWidget {
  /// Creates a slot.
  const MyOtpSlot({
    super.key,
    this.focusNode,
    this.controller,
    this.inputFormatters,
    this.keyboardType,
    this.style,
    this.width,
    this.height,
    this.decoration,
    this.firstRadius,
    this.lastRadius,
    this.singleRadius,
    this.middleRadius,
    this.initialValue,
    this.textInputAction,
    this.keyboardToolbarBuilder,
  });

  /// {@template MyOtpSlot.focusNode}
  /// The focus node for the input of the slot
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@template MyOtpSlot.controller}
  /// The controller for the input of the slot
  /// {@endtemplate}
  final MyTextEditController? controller;

  /// {@template MyOtpSlot.inputFormatters}
  /// The input formatters for the input of the slot
  /// {@endtemplate}
  final List<TextInputFormatter>? inputFormatters;

  /// {@template MyOtpSlot.keyboardType}
  /// The keyboard type for the input of the slot
  /// {@endtemplate}
  final TextInputType? keyboardType;

  /// {@template MyOtpSlot.style}
  /// The style for the input of the slot, defaults to
  /// ```dart
  /// textTheme.muted.copyWith(
  ///    color: theme.colorScheme.foreground,
  ///    fontFamily: kDefaultFontFamilyMono,
  ///  )
  /// ```
  /// {@endtemplate}
  final TextStyle? style;

  /// {@template MyOtpSlot.width}
  /// The width of the slot, defaults to 40
  /// {@endtemplate}
  final double? width;

  /// {@template MyOtpSlot.height}
  /// The height of the slot, defaults to 40
  /// {@endtemplate}
  final double? height;

  /// {@template MyOtpSlot.decoration}
  /// The decoration of the slot
  /// {@endtemplate}
  final MyDecoration? decoration;

  /// {@template MyOtpSlot.firstRadius}
  /// The radius applied to the first slot of each group
  /// {@endtemplate}
  final BorderRadiusGeometry? firstRadius;

  /// {@template MyOtpSlot.lastRadius}
  /// The radius applied to the last slot of each group
  /// {@endtemplate}
  final BorderRadiusGeometry? lastRadius;

  /// {@template MyOtpSlot.singleRadius}
  /// The radius applied to the single slot of each group.
  /// Used only if the group has only one slot
  /// {@endtemplate}
  final BorderRadiusGeometry? singleRadius;

  /// {@template MyOtpSlot.middleRadius}
  /// The radius applied to the middle slots of each group.
  /// If there are 4 slots in a group, the middle slots are the 2nd and 3rd
  /// {@endtemplate}
  final BorderRadiusGeometry? middleRadius;

  /// {@template MyOtpSlot.initialValue}
  /// The initial value of the slot.
  /// {@endtemplate}
  final String? initialValue;

  /// {@template MyOtpSlot.textInputAction}
  /// The text input action for the slot, defaults to null
  /// {@endtemplate}
  final TextInputAction? textInputAction;

  /// {@macro MyKeyboardToolbar.toolbarBuilder}
  final WidgetBuilder? keyboardToolbarBuilder;

  @override
  State<MyOtpSlot> createState() => _MyOtpSlotState();
}

class _MyOtpSlotState extends State<MyOtpSlot> {
  late final otpProvider = context.readMy<MyOtpState>();

  FocusNode? _focusNode;
  FocusNode get focusNode => widget.focusNode ?? _focusNode!;
  MyTextEditController? _controller;
  MyTextEditController get controller => widget.controller ?? _controller!;

  /// The controller this slot registered with, used to unregister it.
  MyTextEditController? _registeredController;

  /// The position of this slot in its OTP.
  int get index {
    final registered = _registeredController;
    if (registered == null) return 0;
    final index = otpProvider.indexOfSlot(registered);
    return index == -1 ? 0 : index;
  }

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) {
      _focusNode = FocusNode(
        onKeyEvent: (node, event) {
          // Handle the arrow keys
          if (event is KeyUpEvent) return KeyEventResult.ignored;
          // Slots follow the reading direction, so in RTL the left arrow
          // moves to the next slot and the right arrow to the previous one.
          final isRtl =
              mounted && Directionality.maybeOf(context) == TextDirection.rtl;
          if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
            isRtl
                ? otpProvider.jumpToNextSlot()
                : otpProvider.jumpToPreviousSlot();
            return KeyEventResult.handled;
          }
          if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
            isRtl
                ? otpProvider.jumpToPreviousSlot()
                : otpProvider.jumpToNextSlot();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
      );
    }
    if (widget.controller == null) {
      _controller = MyTextEditController();
    }

    controller.text = widget.initialValue ?? kInvisibleCharCode;
    _registeredController = controller;
    otpProvider.registerSlot(focusNode: focusNode, controller: controller);
  }

  @override
  void dispose() {
    final registered = _registeredController;
    if (registered != null) {
      otpProvider.unregisterSlot(controller: registered);
    }
    _focusNode?.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = MyTheme.of(context);

    // Watching the OTP provider for changes
    final otpProvider = context.watchMy<MyOtpState>();

    final defaultStyle =
        widget.style ??
        context.textTheme.bodyMedium
            .merge(MyTypography.geistMonoStyle)
            .copyWith(color: theme.colorScheme.foreground);

    final firstRadius =
        widget.firstRadius ??
        BorderRadiusDirectional.only(
          topStart: MyBorderRadius.medium.topLeft,
          bottomStart: MyBorderRadius.medium.bottomLeft,
        );

    final lastRadius =
        widget.lastRadius ??
        BorderRadiusDirectional.only(
          topEnd: MyBorderRadius.medium.topRight,
          bottomEnd: MyBorderRadius.medium.bottomRight,
        );

    final singleRadius = widget.singleRadius ?? MyBorderRadius.medium;

    final middleRadius = widget.middleRadius ?? BorderRadius.zero;

    final lastIndexForGroup = otpProvider.widget.maxLength / otpProvider.groups;
    final isLastInGroup = (index + 1) % lastIndexForGroup == 0;

    final isFirstInGroup = index % lastIndexForGroup == 0;

    final BorderRadiusGeometry effectiveRadius;

    if (isFirstInGroup && isLastInGroup) {
      // Radius on all the sides
      effectiveRadius = singleRadius;
    } else {
      if (isFirstInGroup) {
        // only first side radius
        effectiveRadius = firstRadius;
      } else if (isLastInGroup) {
        // only last side radius
        effectiveRadius = lastRadius;
      } else {
        // middle radius
        effectiveRadius = middleRadius;
      }
    }
    final effectiveInputFormatters =
        widget.inputFormatters ?? otpProvider.widget.inputFormatters ?? [];

    final effectiveKeyboardType =
        widget.keyboardType ?? otpProvider.widget.keyboardType;

    final effectiveWidth = widget.width ?? 40.0;
    final effectiveHeight = widget.height ?? 40.0;

    // Every slot draws its end side; the first slot of a group also draws its
    // start side, so neighbouring slots never double up.
    final endSide = MyBorderSide(color: theme.colorScheme.border, width: 1);
    final startSide = isFirstInGroup
        ? MyBorderSide(color: theme.colorScheme.border, width: 1)
        : MyBorderSide.none;

    final defaultDecoration = MyDecoration(
      disableSecondaryBorder: true,
      focusedBorder: MyBorder.all(color: theme.colorScheme.primary, width: 2),
      border: MyBorder(
        top: MyBorderSide(color: theme.colorScheme.border, width: 1),
        bottom: MyBorderSide(color: theme.colorScheme.border, width: 1),
        end: endSide,
        padding: const EdgeInsets.all(1),
      ),
    );
    final effectiveDecoration = defaultDecoration
        .merge(widget.decoration)
        .merge(
          MyDecoration(
            border: MyBorder(radius: effectiveRadius, start: startSide),
            focusedBorder: MyBorder(radius: effectiveRadius),
          ),
        );

    return SizedBox(
      width: effectiveWidth,
      height: effectiveHeight,
      child: Align(
        child: MyInput(
          focusNode: focusNode,
          controller: controller,
          decoration: effectiveDecoration,
          textAlign: TextAlign.center,
          textInputAction: widget.textInputAction,
          readOnly: otpProvider.widget.readOnly,
          // The first slot receives a pasted or autofilled code and spreads
          // it over the other slots.
          autofillHints: index == 0
              ? const [AutofillHints.oneTimeCode]
              : const <String>[],
          onChanged: (v) {
            // sanitize the text and format it
            var sanitizedV = v.replaceAll(kInvisibleCharCode, '');
            final result = TextEditingValue(text: sanitizedV);
            final formattedValue = effectiveInputFormatters
                .fold<TextEditingValue>(
                  result,
                  (TextEditingValue newValue, TextInputFormatter formatter) =>
                      formatter.formatEditUpdate(result, newValue),
                );

            final hasBeenFormatted = formattedValue.text != sanitizedV;
            sanitizedV = formattedValue.text;

            // if the value is more than 1 and the slot is not the first
            // get the last character from the value
            if (index != 0 && sanitizedV.length > 1) {
              sanitizedV = sanitizedV[sanitizedV.length - 1];
            }
            // if the max length is entered, set the values
            // to all the slots
            // this condition happens only for the first slot
            if (sanitizedV.length > 1) {
              final filled = [
                sanitizedV.length,
                otpProvider.widget.maxLength,
                otpProvider.registeredOTPs.length,
              ].reduce((a, b) => a < b ? a : b);
              otpProvider
                ..setValues(sanitizedV)
                ..jumpToSlot(filled - 1);
            } else {
              if (sanitizedV.isEmpty) {
                final previousText = controller.previous?.text ?? '';
                controller.text = kInvisibleCharCode;
                // Jump to the previous slot only if the formatter was not
                // applied
                if (!hasBeenFormatted) {
                  otpProvider.jumpToPreviousSlot(
                    clear: previousText == kInvisibleCharCode,
                  );
                }
              } else {
                final newText = sanitizedV[sanitizedV.length - 1];
                controller.value = controller.value.copyWith(
                  text: newText,
                  selection: TextSelection.collapsed(offset: newText.length),
                  composing: TextRange.empty,
                );
                otpProvider.jumpToNextSlot();
              }
            }
          },
          maxLength: otpProvider.widget.maxLength + 1,
          maxLengthEnforcement:
              MaxLengthEnforcement.truncateAfterCompositionEnds,
          style: defaultStyle,
          keyboardType: effectiveKeyboardType,
          keyboardToolbarBuilder: widget.keyboardToolbarBuilder,
          buildCounter: MyInput.noCounter,
          semanticLabel:
              (otpProvider.widget.slotSemanticLabel ?? _defaultSlotLabel)(
                index,
                otpProvider.widget.maxLength,
              ),
        ),
      ),
    );
  }
}

String _defaultSlotLabel(int index, int count) =>
    'Digit ${index + 1} of $count';
