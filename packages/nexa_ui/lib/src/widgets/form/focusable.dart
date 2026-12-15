import 'package:flutter/widgets.dart';

/// Configuration shared by focusable widgets such as [MyFocusable].
class MyFocusableParams {
  /// Creates a [MyFocusableParams].
  const MyFocusableParams({
    this.autofocus = false,
    this.canRequestFocus = true,
    this.focusOutline = true,
    this.enableFeedback = true,
    this.focusNode,
    this.onFocusChange,
  });

  /// Whether the widget requests focus when it is first built.
  final bool autofocus;

  /// Whether the widget can take focus.
  final bool canRequestFocus;

  /// Whether a focus outline is drawn while the widget has focus.
  final bool focusOutline;

  /// Whether the widget gives acoustic or haptic feedback on interaction.
  final bool enableFeedback;

  /// The focus node to use.
  ///
  /// When null, the widget creates and disposes its own.
  final FocusNode? focusNode;

  /// Called when the focus state changes, with true when focus is gained.
  final ValueChanged<bool>? onFocusChange;

  /// Returns a copy with the given fields replaced.
  MyFocusableParams copyWith({
    bool? autofocus,
    bool? canRequestFocus,
    bool? focusOutline,
    bool? enableFeedback,
    FocusNode? focusNode,
    ValueChanged<bool>? onFocusChange,
  }) {
    return MyFocusableParams(
      autofocus: autofocus ?? this.autofocus,
      canRequestFocus: canRequestFocus ?? this.canRequestFocus,
      focusOutline: focusOutline ?? this.focusOutline,
      enableFeedback: enableFeedback ?? this.enableFeedback,
      focusNode: focusNode ?? this.focusNode,
      onFocusChange: onFocusChange ?? this.onFocusChange,
    );
  }
}

/// Builds a widget for the current focus state.
///
/// [focused] is true while the widget has focus. [child] is the optional
/// subtree passed to the builder.
typedef MyFocusWidgetBuilder = Widget Function(
  BuildContext context,
  bool focused,
  Widget? child,
);

/// Tracks the focus state of a [FocusNode] and rebuilds with it.
///
/// Wraps [child] in a [Focus] widget configured by [params] and calls [builder]
/// with whether it is focused.
class MyFocusable extends StatefulWidget {
  /// Creates a [MyFocusable].
  const MyFocusable({
    required this.builder,
    super.key,
    this.params = const MyFocusableParams(),
    this.child,
    this.onKeyEvent,
    this.skipTraversal,
    this.descendantsAreFocusable,
    this.descendantsAreTraversable,
    this.includeSemantics = true,
    this.debugLabel,
  });

  /// The focus configuration.
  final MyFocusableParams params;

  /// Builds the content for the current focus state.
  final MyFocusWidgetBuilder builder;

  /// A subtree that does not depend on the focus state and is passed to
  /// [builder].
  final Widget? child;

  /// Called when a key event is received while the widget has focus.
  final FocusOnKeyEventCallback? onKeyEvent;

  /// Whether the widget is skipped during focus traversal.
  final bool? skipTraversal;

  /// Whether the widget's descendants can take focus.
  final bool? descendantsAreFocusable;

  /// Whether the widget's descendants take part in focus traversal.
  final bool? descendantsAreTraversable;

  /// Whether the [Focus] widget includes its own semantics node.
  final bool includeSemantics;

  /// A label for the focus node, shown in debug output.
  final String? debugLabel;

  @override
  State<MyFocusable> createState() => _MyFocusableState();
}

class _MyFocusableState extends State<MyFocusable> {
  FocusNode? _internal;

  final isFocused = ValueNotifier(false);

  // The internal node is created on first use (including when an external
  // node is removed) and kept until dispose, so swapping between external
  // nodes and none never leaves the getter without a node.
  FocusNode get focusNode =>
      widget.params.focusNode ?? (_internal ??= FocusNode());

  @override
  void initState() {
    super.initState();
    isFocused
      ..value = focusNode.hasFocus
      ..addListener(onFocusChange);
  }

  @override
  void didUpdateWidget(covariant MyFocusable oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldNode = oldWidget.params.focusNode ?? _internal;
    if (!identical(oldNode, focusNode)) {
      // Focus reports changes of its new node only, so resync the state now.
      isFocused.value = focusNode.hasFocus;
    }
  }

  @override
  void dispose() {
    isFocused.removeListener(onFocusChange);
    _internal?.dispose();
    isFocused.dispose();
    super.dispose();
  }

  void onFocusChange() {
    widget.params.onFocusChange?.call(isFocused.value);
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: widget.params.autofocus,
      canRequestFocus: widget.params.canRequestFocus,
      onFocusChange: (value) => isFocused.value = value,
      focusNode: focusNode,
      onKeyEvent: widget.onKeyEvent,
      skipTraversal: widget.skipTraversal,
      descendantsAreFocusable: widget.descendantsAreFocusable,
      descendantsAreTraversable: widget.descendantsAreTraversable,
      includeSemantics: widget.includeSemantics,
      debugLabel: widget.debugLabel,
      child: ValueListenableBuilder(
        valueListenable: isFocused,
        builder: (context, value, child) {
          return widget.builder(context, value, child);
        },
        child: widget.child,
      ),
    );
  }
}
