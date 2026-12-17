import 'dart:async';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../../common/mouse_area.dart';
import '../../common/my_border.dart';
import '../../common/my_decoration.dart';
import '../../common/my_decorator.dart';
import '../../common/portal.dart';

/// Controls the visibility of a [MyPopover].
class MyPopoverController extends ChangeNotifier {
  /// Creates a [MyPopoverController], initially open when `isOpen` is true.
  MyPopoverController({this._isOpen = false});

  bool _isOpen = false;

  /// Indicates if the popover is visible.
  bool get isOpen => _isOpen;

  /// Displays the popover.
  void show() {
    if (_isOpen) return;
    _isOpen = true;
    notifyListeners();
  }

  /// Hides the popover.
  void hide() {
    if (!_isOpen) return;
    _isOpen = false;
    notifyListeners();
  }

  /// Shows the popover when [open] is true and hides it otherwise.
  void setOpen(bool open) {
    if (_isOpen == open) return;
    _isOpen = open;
    notifyListeners();
  }

  /// Toggles the visibility of the popover.
  void toggle() => _isOpen ? hide() : show();
}

/// Shows a [popover] next to [child], above the other content.
///
/// Visibility is driven either by a [controller] or by the [visible] flag; one
/// of them must be given. By default the popover closes when the user taps
/// outside of it.
///
/// ```dart
/// MyPopover(
///   controller: controller,
///   popover: (context) => const Text('Hello'),
///   child: ElevatedButton(
///     onPressed: controller.toggle,
///     child: const Text('Toggle'),
///   ),
/// )
/// ```
class MyPopover extends StatefulWidget {
  /// Creates a [MyPopover].
  ///
  /// Exactly one of [controller] and [visible] must be provided.
  const MyPopover({
    required this.child,
    required this.popover,
    super.key,
    this.controller,
    this.visible,
    this.closeOnTapOutside = true,
    this.focusNode,
    this.anchor,
    this.reverseDuration,
    this.shadows,
    this.padding,
    this.decoration,
    this.filter,
    this.groupId,
    this.areaGroupId,
    this.useSameGroupIdForChild = true,
    this.requestFocusOnOpen = true,
  }) : assert(
         (controller != null) ^ (visible != null),
         'Either controller or visible must be provided',
       );

  /// {@template MyPopover.popover}
  /// The widget displayed as a popover.
  /// {@endtemplate}
  final WidgetBuilder popover;

  /// {@template MyPopover.child}
  /// The child widget.
  /// {@endtemplate}
  final Widget child;

  /// {@template MyPopover.controller}
  /// The controller that controls the visibility of the [popover].
  /// {@endtemplate}
  final MyPopoverController? controller;

  /// {@template MyPopover.visible}
  /// Indicates if the popover should be visible.
  /// {@endtemplate}
  final bool? visible;

  /// {@template MyPopover.closeOnTapOutside}
  /// Closes the popover when the user taps outside, defaults to true.
  /// {@endtemplate}
  final bool closeOnTapOutside;

  /// {@template MyPopover.focusNode}
  /// The focus node of the child, the [popover] will be shown when
  /// focused.
  /// {@endtemplate}
  final FocusNode? focusNode;

  ///{@template MyPopover.anchor}
  /// The position of the [popover] in the global coordinate system.
  ///
  /// Defaults to `MyAnchorAuto(offset: Offset(0, 4))`.
  /// {@endtemplate}
  final MyAnchorBase? anchor;

  /// {@template MyPopover.shadows}
  /// The shadows applied to the [popover], defaults to
  /// [MyBoxShadows.md].
  /// {@endtemplate}
  final List<BoxShadow>? shadows;

  /// {@template MyPopover.padding}
  /// The padding of the [popover], defaults to
  /// `EdgeInsets.symmetric(horizontal: 12, vertical: 6)`.
  /// {@endtemplate}
  final EdgeInsetsGeometry? padding;

  /// {@template MyPopover.decoration}
  /// The decoration of the [popover].
  /// {@endtemplate}
  final MyDecoration? decoration;

  /// {@template MyPopover.filter}
  /// The filter of the [popover]. If `null`, falls back to `MyPopoverTheme`.
  /// {@endtemplate}
  final ImageFilter? filter;

  /// {@template MyPopover.groupId}
  /// The group id of the [popover], defaults to `UniqueKey()`.
  ///
  /// Used to determine it the tap is inside the [popover] or not.
  /// {@endtemplate}
  final Object? groupId;

  /// {@macro MyMouseArea.groupId}
  final Object? areaGroupId;

  /// {@template MyPopover.useSameGroupIdForChild}
  /// Whether the [groupId] should be used for the child widget, defaults to
  /// `true`. This teams that taps on the child widget will be handled as inside
  /// the popover.
  /// {@endtemplate}
  final bool useSameGroupIdForChild;

  /// Whether the popover should take focus when it opens.
  ///
  /// Defaults to `true`. Set this to `false` for overlays such as autocomplete
  /// suggestions where the trigger must keep receiving keyboard input.
  final bool requestFocusOnOpen;

  /// {@template MyPopover.reverseDuration}
  /// The duration of the popover's exit animation.
  ///
  /// Defaults to [Duration(milliseconds: 150)].
  ///
  /// {@endtemplate}
  final Duration? reverseDuration;

  @override
  State<MyPopover> createState() => _MyPopoverState();
}

class _MyPopoverState extends State<MyPopover>
    with SingleTickerProviderStateMixin {
  MyPopoverController? _controller;
  MyPopoverController get controller => widget.controller ?? _controller!;

  late final AnimationController animationController;
  late final CurvedAnimation popoverAnimation;

  late final _popoverKey = UniqueKey();

  // The focus node of the popover.
  // It's used to be able to focus the popover and receive key events.
  final _popoverFocusNode = FocusNode();

  Object get groupId => widget.groupId ?? _popoverKey;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _controller = MyPopoverController(isOpen: widget.visible ?? false);
    }
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    // Created once (not in build) so it is disposed with the state.
    popoverAnimation = CurvedAnimation(
      parent: animationController,
      curve: Curves.easeInOut,
      reverseCurve: Curves.easeInOut,
    );
    controller.addListener(_onPopoverToggle);
    widget.focusNode?.addListener(_onChildFocusChange);

    _onChildFocusChange();
    _onPopoverToggle();
  }

  @override
  void didUpdateWidget(covariant MyPopover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      final MyPopoverController? previous = oldWidget.controller ?? _controller;
      final bool wasOpen = previous?.isOpen ?? false;
      previous?.removeListener(_onPopoverToggle);
      if (widget.controller == null) {
        // Switched to `visible` (or nothing): own a controller again.
        _controller ??= MyPopoverController(isOpen: widget.visible ?? wasOpen);
      } else {
        _controller?.dispose();
        _controller = null;
      }
      controller.addListener(_onPopoverToggle);
      if (controller.isOpen != wasOpen) _onPopoverToggle();
    }

    if (widget.focusNode != oldWidget.focusNode) {
      oldWidget.focusNode?.removeListener(_onChildFocusChange);
      widget.focusNode?.addListener(_onChildFocusChange);
      _onChildFocusChange();
    }

    if (widget.visible != null) {
      if (widget.visible! && !controller.isOpen) {
        controller.show();
      } else if (!widget.visible! && controller.isOpen) {
        controller.hide();
      }
    }
  }

  @override
  void dispose() {
    // Remove the listener from the provided `MyPopoverController`
    // or our internal controller.
    controller.removeListener(_onPopoverToggle);
    widget.focusNode?.removeListener(_onChildFocusChange);

    popoverAnimation.dispose();
    animationController.dispose();
    _popoverFocusNode.dispose();
    _controller?.dispose();
    super.dispose();
  }

  // The node that had focus before the popover took it, restored on close.
  FocusNode? _focusBeforeOpen;

  void _onPopoverToggle() {
    if (controller.isOpen) {
      unawaited(animationController.forward(from: 0));
      if (widget.requestFocusOnOpen) {
        final previous = FocusManager.instance.primaryFocus;
        if (previous != null && previous != _popoverFocusNode) {
          _focusBeforeOpen = previous;
        }
        _popoverFocusNode.requestFocus();
      }
    } else {
      unawaited(animationController.reverse());
      _restoreFocus();
    }
  }

  /// Returns focus to the node that was focused before the popover opened,
  /// if focus is still inside the popover (so a click that focused something
  /// else is not overridden) and that node is still in the tree.
  void _restoreFocus() {
    final previous = _focusBeforeOpen;
    _focusBeforeOpen = null;
    if (previous == null || !_popoverFocusNode.hasFocus) return;
    final previousContext = previous.context;
    if (previousContext == null ||
        !previousContext.mounted ||
        !previous.canRequestFocus) {
      return;
    }
    previous.requestFocus();
  }

  void _onChildFocusChange() {
    if (widget.focusNode?.hasFocus ?? false) {
      controller.show();
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveReverseDuration =
        widget.reverseDuration ?? const Duration(milliseconds: 150);

    // With reduced motion the popover appears and disappears at once.
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    animationController.duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 150);
    animationController.reverseDuration = reduceMotion
        ? Duration.zero
        : effectiveReverseDuration;

    final effectivePadding =
        widget.padding ??
        const EdgeInsets.symmetric(horizontal: 12, vertical: 6);

    final effectiveMyows = widget.shadows;
    var effectiveDecoration = MyDecoration(
      color: context.colorScheme.popover,
      shadows: MyBoxShadows.md,
      border: MyBorder.all(
        radius: MyBorderRadius.medium,
        color: context.colorScheme.border,
        width: 1,
      ),
    ).merge(widget.decoration).copyWith(shadows: effectiveMyows);
    // remove the top padding of the popover
    effectiveDecoration = effectiveDecoration.copyWith(
      secondaryBorder: MyBorder(
        padding: MyDecoration().secondaryBorder?.padding
            ?.resolve(Directionality.of(context))
            .copyWith(top: 0),
      ),
    );

    final effectiveAnchor =
        widget.anchor ?? const MyAnchorAuto(offset: Offset(0, 4));

    final effectiveFilter = widget.filter;

    final effectiveFilterRadius =
        effectiveDecoration.border?.radius ?? BorderRadius.zero;

    Widget popover = MyMouseArea(
      groupId: widget.areaGroupId,
      child: MyDecorator(
        decoration: effectiveDecoration,
        child: Padding(
          padding: effectivePadding,
          child: DefaultTextStyle(
            style: TextStyle(color: context.colorScheme.popoverForeground),
            textAlign: TextAlign.center,
            child: Builder(builder: widget.popover),
          ),
        ),
      ),
    );

    if (effectiveFilter != null) {
      popover = ClipRRect(
        borderRadius: effectiveFilterRadius,
        child: BackdropFilter(filter: effectiveFilter, child: popover),
      );
    }

    popover = FadeTransition(opacity: popoverAnimation, child: popover);
    popover = ScaleTransition(
      scale: Tween<double>(begin: 0.92, end: 1).animate(popoverAnimation),
      child: popover,
    );

    if (widget.closeOnTapOutside) {
      popover = TapRegion(
        groupId: groupId,
        behavior: HitTestBehavior.opaque,
        onTapOutside: (_) => controller.hide(),
        child: popover,
      );
    }

    Widget child = CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () {
          controller.hide();
        },
      },
      child: AnimatedBuilder(
        animation: animationController,
        builder: (context, _) {
          return MyPortal(
            portalBuilder: (_) {
              // used to trap the focus inside the popover.
              return FocusScope(
                canRequestFocus: true,
                child: Focus(
                  skipTraversal: true,
                  canRequestFocus: widget.requestFocusOnOpen,
                  focusNode: _popoverFocusNode,
                  child: popover,
                ),
              );
            },
            visible: !animationController.isDismissed,
            anchor: effectiveAnchor,
            child: widget.child,
          );
        },
      ),
    );
    if (widget.useSameGroupIdForChild) {
      child = TapRegion(groupId: groupId, child: child);
    }
    return child;
  }
}
