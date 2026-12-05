import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/my_decoration.dart';
import '../../common/portal.dart';
import '../popover/popover.dart';

/// Shows a card next to [child] while the pointer hovers over it.
///
/// The card stays open while the pointer moves from [child] onto the card.
/// On touch devices a long press on [child] opens it.
///
/// ```dart
/// MyHoverCard(
///   hoverBuilder: (context) => const Text('Details'),
///   child: const Text('Hover me'),
/// )
/// ```
class MyHoverCard extends StatefulWidget {
  /// Creates a [MyHoverCard].
  const MyHoverCard({
    required this.child,
    required this.hoverBuilder,
    super.key,
    this.controller,
    this.wait,
    this.debounce,
    this.anchor,
    this.behavior,
    this.closeOnTapOutside = true,
    this.padding,
    this.decoration,
    this.shadows,
    this.requestFocusOnOpen = false,
  });

  /// The widget that triggers the card.
  final Widget child;

  /// Builds the content of the card.
  final WidgetBuilder hoverBuilder;

  /// Controls whether the card is open.
  ///
  /// When `null`, the card creates and owns a controller.
  final MyPopoverController? controller;

  /// How long the pointer must hover before the card opens.
  ///
  /// Defaults to 200 milliseconds.
  final Duration? wait;

  /// How long the card stays open after the pointer has left it.
  ///
  /// Defaults to 500 milliseconds.
  final Duration? debounce;

  /// Where the card is placed relative to [child].
  ///
  /// Defaults to centered below [child], 8 logical pixels away.
  final MyAnchorBase? anchor;

  /// How hover and long press are hit tested on [child].
  final HitTestBehavior? behavior;

  /// Whether tapping outside the card closes it, defaults to `true`.
  final bool closeOnTapOutside;

  /// The padding around the card content.
  final EdgeInsetsGeometry? padding;

  /// The decoration of the card surface.
  final MyDecoration? decoration;

  /// The shadows of the card surface.
  final List<BoxShadow>? shadows;

  /// Whether the card takes focus when it opens, defaults to `false`.
  final bool requestFocusOnOpen;

  @override
  State<MyHoverCard> createState() => _MyHoverCardState();
}

class _MyHoverCardState extends State<MyHoverCard> {
  MyPopoverController? _controller;
  bool _triggerHovered = false;
  bool _contentHovered = false;
  int _hoverRevision = 0;
  Timer? _showTimer;
  Timer? _hideTimer;

  MyPopoverController get _effectiveController =>
      widget.controller ?? _controller!;

  Duration get _wait => widget.wait ?? const Duration(milliseconds: 200);

  Duration get _debounce =>
      widget.debounce ?? const Duration(milliseconds: 500);

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) _controller = MyPopoverController();
  }

  @override
  void didUpdateWidget(covariant MyHoverCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;

    if (widget.controller == null) {
      _controller = MyPopoverController(
        isOpen: oldWidget.controller?.isOpen ?? false,
      );
    } else {
      _controller?.dispose();
      _controller = null;
    }
  }

  @override
  void dispose() {
    _hoverRevision++;
    _showTimer?.cancel();
    _hideTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  void _handleTriggerEnter(PointerEnterEvent event) {
    _triggerHovered = true;
    _scheduleShow();
  }

  void _handleTriggerExit(PointerExitEvent event) {
    _triggerHovered = false;
    _scheduleHide();
  }

  void _handleContentEnter(PointerEnterEvent event) {
    _contentHovered = true;
    _hideTimer?.cancel();
    _hoverRevision++;
  }

  void _handleContentExit(PointerExitEvent event) {
    _contentHovered = false;
    _scheduleHide();
  }

  void _scheduleShow() {
    final revision = ++_hoverRevision;
    _hideTimer?.cancel();
    _showTimer?.cancel();
    _showTimer = Timer(_wait, () {
      if (!mounted || revision != _hoverRevision) return;
      if (_triggerHovered || _contentHovered) _effectiveController.show();
    });
  }

  void _scheduleHide() {
    final revision = ++_hoverRevision;
    _showTimer?.cancel();
    _hideTimer?.cancel();
    _hideTimer = Timer(_debounce, () {
      if (!mounted || revision != _hoverRevision) return;
      if (!_triggerHovered && !_contentHovered) _effectiveController.hide();
    });
  }

  void _showFromLongPress() {
    _hoverRevision++;
    _showTimer?.cancel();
    _hideTimer?.cancel();
    _effectiveController.show();
  }

  @override
  Widget build(BuildContext context) {
    return MyPopover(
      controller: _effectiveController,
      anchor:
          widget.anchor ??
          const MyAnchorAuto(
            offset: Offset(0, 8),
            targetAnchor: Alignment.bottomCenter,
            followerAnchor: Alignment.topCenter,
          ),
      closeOnTapOutside: widget.closeOnTapOutside,
      padding: widget.padding,
      decoration: widget.decoration,
      shadows: widget.shadows,
      requestFocusOnOpen: widget.requestFocusOnOpen,
      popover: (context) {
        return MouseRegion(
          onEnter: _handleContentEnter,
          onExit: _handleContentExit,
          child: widget.hoverBuilder(context),
        );
      },
      child: MouseRegion(
        hitTestBehavior: widget.behavior ?? HitTestBehavior.deferToChild,
        onEnter: _handleTriggerEnter,
        onExit: _handleTriggerExit,
        child: GestureDetector(
          behavior: widget.behavior,
          onLongPress: _showFromLongPress,
          child: widget.child,
        ),
      ),
    );
  }
}
