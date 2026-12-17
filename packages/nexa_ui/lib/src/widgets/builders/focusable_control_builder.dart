import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Builds a focusable, hoverable and pressable control.
///
/// Wraps the widget returned by [builder] with a [FocusableActionDetector] and
/// a gesture detector, and passes the current [MyFocusableControlState] so the
/// content can react to hover, focus and press changes. Pressing is also
/// triggered by the keyboard through [ActivateIntent] (usually space and
/// enter).
class MyFocusableControlBuilder extends StatefulWidget {
  /// Creates a [MyFocusableControlBuilder].
  const MyFocusableControlBuilder({
    required this.builder,
    super.key,
    this.onPressed,
    this.onLongPressed,
    this.onHoverChanged,
    this.onFocusChanged,
    this.semanticButtonLabel,
    this.enabled = true,
    this.requestFocusOnPress = true,
    this.cursor,
    this.actions,
    this.shortcuts,
    this.hitTestBehavior,
    this.autoFocus = false,
    this.descendantsAreFocusable = true,
    this.descendantsAreTraversable = true,
  });

  /// Return a widget representing the control based on the current [MyFocusableControlState]
  final Widget Function(BuildContext context, MyFocusableControlState control)
  builder;

  /// Called when the control is pressed.
  final VoidCallback? onPressed;

  /// Called when the control is long pressed.
  final VoidCallback? onLongPressed;

  /// Called after the hover state has changed.
  final void Function(BuildContext context, MyFocusableControlState control)?
  onHoverChanged;

  /// Called after the focus state has changed.
  final void Function(BuildContext context, MyFocusableControlState control)?
  onFocusChanged;

  /// Optional: If not null, the control will be marked as a semantic button and given a label.
  ///
  /// The button is reported disabled while [enabled] is false or [onPressed]
  /// is null.
  final String? semanticButtonLabel;

  /// Passed to [FocusableActionDetector]. Controls whether this widget will accept focus or input of any kind.
  final bool enabled;

  /// Whether this control should request focus when it is pressed, defaults to true.
  final bool requestFocusOnPress;

  /// Use a custom cursor. By default, [SystemMouseCursors.click] is used.
  final SystemMouseCursor? cursor;

  /// Optional. Passed to the [FocusableActionDetector]. Defines a set of actions which can bind to shortcuts.
  final Map<Type, Action<Intent>>? actions;

  /// Optional. Passed to the [FocusableActionDetector]. Defines a set of shortcuts, that will trigger associated actions.
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// Passed along to the [GestureDetector] that handles onPress and onLongPress
  final HitTestBehavior? hitTestBehavior;

  /// Passed along to the [FocusableActionDetector]
  final bool autoFocus;

  /// Passed along to the [FocusableActionDetector]
  final bool descendantsAreFocusable;

  /// Passed along to the [FocusableActionDetector]
  final bool descendantsAreTraversable;

  @override
  State<MyFocusableControlBuilder> createState() => MyFocusableControlState();
}

/// The state of a [MyFocusableControlBuilder] widget.
/// This is passed to the builder function, and can be used to determine the current state of the control.
class MyFocusableControlState extends State<MyFocusableControlBuilder> {
  final FocusNode _focusNode = FocusNode();

  /// The focus node of the control.
  FocusNode get focusNode => _focusNode;

  bool _isHovered = false;

  /// Whether a pointer is currently hovering over the control.
  bool get isHovered => _isHovered;

  bool _isFocused = false;

  /// Whether the control currently has focus.
  bool get isFocused => _isFocused;

  bool _showFocusHighlight = false;

  /// Whether the control has focus and the focus highlight should be shown
  /// (usually when focus came from the keyboard rather than a pointer).
  bool get showFocusHighlight => _showFocusHighlight;

  bool _isPressed = false;

  /// Whether the control is currently being pressed.
  bool get isPressed => _isPressed;

  /// Whether [MyFocusableControlBuilder.onPressed] is set.
  bool get hasPressHandler => widget.onPressed != null;

  bool _wasHovered = false;

  /// Whether the control was hovered before the latest hover change.
  ///
  /// The value is updated after [MyFocusableControlBuilder.onHoverChanged] runs,
  /// so inside that callback it still holds the previous state.
  bool get wasHovered => _wasHovered;

  bool _wasFocused = false;

  /// Whether the control was focused before the latest focus change.
  ///
  /// The value is updated after [MyFocusableControlBuilder.onFocusChanged] runs,
  /// so inside that callback it still holds the previous state.
  bool get wasFocused => _wasFocused;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _handleHoverChanged(bool v) {
    setState(() => _isHovered = v);
    widget.onHoverChanged?.call(context, this);
    _wasHovered = v;
  }

  void _handleFocusChanged(bool v) {
    setState(() => _isFocused = v);
    widget.onFocusChanged?.call(context, this);

    _wasFocused = v;
  }

  void _handleFocusHighlightChanged(bool v) {
    if (_showFocusHighlight == v) return;
    setState(() => _showFocusHighlight = v);
  }

  void _handlePressed() {
    if (widget.requestFocusOnPress) {
      _focusNode.requestFocus();
    }
    widget.onPressed?.call();
  }

  void _handleTapDown(bool isDown) {
    setState(() => _isPressed = isDown);
  }

  /// By default, will bind the [ActivateIntent] from the flutter SDK to the onPressed callback.
  /// This will enable SPACE and ENTER keys on most platforms.
  /// Also accepts additional actions provided externally.
  Map<Type, Action<Intent>> _getKeyboardActions() {
    return {
      if (hasPressHandler) ...{
        ActivateIntent: CallbackAction<Intent>(
          onInvoke: (_) => _handlePressed(),
        ),
      },
      ...(widget.actions ?? {}),
    };
  }

  @override
  Widget build(BuildContext context) {
    final MouseCursor defaultCursor = hasPressHandler
        ? SystemMouseCursors.click
        : MouseCursor.defer;
    final MouseCursor cursor = widget.cursor ?? defaultCursor;

    // Create the core FocusableActionDetector
    Widget content = FocusableActionDetector(
      enabled: widget.enabled,
      focusNode: _focusNode,
      autofocus: widget.autoFocus,
      descendantsAreFocusable: widget.descendantsAreFocusable,
      descendantsAreTraversable: widget.descendantsAreTraversable,
      onFocusChange: _handleFocusChanged,
      onShowFocusHighlight: _handleFocusHighlightChanged,
      onShowHoverHighlight: _handleHoverChanged,
      shortcuts: widget.shortcuts,
      mouseCursor: cursor,
      actions: _getKeyboardActions(),
      child: widget.builder(context, this),
    );

    // Wrap semantics
    if (widget.semanticButtonLabel != null) {
      content = Semantics(
        button: true,
        enabled: widget.enabled && hasPressHandler,
        label: widget.semanticButtonLabel,
        child: content,
      );
    }

    // Wrap gestures
    return GestureDetector(
      behavior: widget.hitTestBehavior,
      // A disabled control must not react to pointer presses either.
      onTap: !widget.enabled || widget.onPressed == null
          ? null
          : _handlePressed,
      onTapDown: (_) => _handleTapDown(true),
      onTapUp: (_) => _handleTapDown(false),
      onTapCancel: () => _handleTapDown(false),
      onLongPress: widget.enabled ? widget.onLongPressed : null,
      child: content,
    );
  }
}
