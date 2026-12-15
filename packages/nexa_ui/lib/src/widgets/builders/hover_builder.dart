import 'package:material_ui/material_ui.dart';

/// Builds a widget for the current hover state.
///
/// [isHovering] is true while a pointer is over the widget.
typedef MyBoolWidgetBuilder = Widget Function(
  BuildContext context,
  bool isHovering,
);

/// Rebuilds its content when a pointer enters or leaves its area.
///
/// Mainly useful on platforms with a mouse, such as web and desktop.
class MyHoverBuilder extends StatefulWidget {
  /// Creates a [MyHoverBuilder].
  const MyHoverBuilder({
    required this.builder,
    this.opaque,
    this.cursor,
    super.key,
  });

  /// Builds the content for the current hover state.
  final MyBoolWidgetBuilder builder;

  /// Whether the region absorbs hit tests, passed to [MouseRegion.opaque].
  ///
  /// Defaults to true when null.
  final bool? opaque;

  /// The mouse cursor shown while hovering.
  ///
  /// When null, the cursor is deferred to widgets behind this one.
  final MouseCursor? cursor;

  @override
  State<MyHoverBuilder> createState() => _HoverBuilderState();
}

class _HoverBuilderState extends State<MyHoverBuilder> {
  bool isHovering = false;

  void onEvent(bool value) {
    // Pointer moves inside the region report hover again: only a change of
    // the hovered state rebuilds.
    if (isHovering == value) return;
    setState(() => isHovering = value);
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.cursor ?? MouseCursor.defer,
      onEnter: (event) => onEvent(true),
      onExit: (event) => onEvent(false),
      onHover: (event) => onEvent(true),
      opaque: widget.opaque ?? true,
      child: widget.builder.call(context, isHovering),
    );
  }
}
