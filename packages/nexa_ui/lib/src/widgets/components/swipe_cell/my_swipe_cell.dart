import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_core/nexa_core.dart';

import '../cell/my_cell.dart';
import './my_swipe_cell_action.dart';
import './my_swipe_cell_inherited.dart';
import './my_swipe_cell_panel.dart';

/// The side of a [MySwipeCell] whose action panel is open.
enum MySwipeDirection {
  /// The panel on the right side ([MySwipeCell.right]).
  right,

  /// The panel on the left side ([MySwipeCell.left]).
  left,
}

/// Package-owned controller for a swipe cell.
class MySwipeCellController {
  SlidableController? _delegate;

  /// Whether the controller is attached to a [MySwipeCell].
  bool get isAttached => _delegate != null;

  /// Closes the open action panel over [duration].
  ///
  /// Completes immediately when the controller is not attached.
  Future<void> close({Duration duration = const Duration(milliseconds: 200)}) {
    return _delegate?.close(duration: duration) ?? Future<void>.value();
  }

  /// Opens the left (start) action panel over [duration].
  ///
  /// Completes immediately when the controller is not attached.
  Future<void> openStart({
    Duration duration = const Duration(milliseconds: 200),
  }) {
    return _delegate?.openStartActionPane(duration: duration) ??
        Future<void>.value();
  }

  /// Opens the right (end) action panel over [duration].
  ///
  /// Completes immediately when the controller is not attached.
  Future<void> openEnd({
    Duration duration = const Duration(milliseconds: 200),
  }) {
    return _delegate?.openEndActionPane(duration: duration) ??
        Future<void>.value();
  }
}

/// A list item that reveals action buttons when swiped sideways.
///
/// Show the swipe actions with [left] and [right], each a
/// [MySwipeCellPanel] of [MySwipeCellAction]s. Use a
/// [MySwipeCellController] to open or close the panels from code.
///
/// ```dart
/// MySwipeCell(
///   cell: const ListTile(title: Text('Swipe me')),
///   right: MySwipeCellPanel(
///     children: [
///       MySwipeCellAction(
///         label: 'Delete',
///         backgroundColor: Colors.red,
///         onPressed: (context) => debugPrint('deleted'),
///       ),
///     ],
///   ),
/// )
/// ```
class MySwipeCell extends StatefulWidget {
  /// Creates a [MySwipeCell] that shows [cell] and, when swiped, the actions
  /// of [left] or [right].
  const MySwipeCell({
    required this.cell,
    super.key,
    this.slidableKey,
    this.disabled = false,
    this.opened = const [false, false],
    this.right,
    this.left,
    this.onChange,
    this.controller,
    this.groupTag,
    this.closeWhenOpened = true,
    this.closeWhenTapped = true,
    this.dragStartBehavior = DragStartBehavior.start,
    this.direction = Axis.horizontal,
    this.duration = const Duration(milliseconds: 200),
  });

  /// The key given to the underlying slidable widget; a unique key is used
  /// when null.
  final Key? slidableKey;

  /// Cell [MyCell]
  final Widget cell;

  /// Whether swiping is disabled; defaults to false.
  final bool? disabled;

  /// Which panels are open initially, as `[left, right]`.
  ///
  /// Missing entries count as closed; defaults to both closed.
  final List<bool>? opened;

  /// The action panel revealed by swiping towards the left.
  final MySwipeCellPanel? right;

  /// The action panel revealed by swiping towards the right.
  final MySwipeCellPanel? left;

  /// Called when an action panel opens or closes.
  ///
  /// `direction` tells which panel changed and `open` whether it is now open.
  final void Function(MySwipeDirection direction, bool open)? onChange;

  /// The controller that opens and closes the panels from code.
  ///
  /// When null, the widget creates its own, which is reachable through
  /// [MySwipeCell.of].
  final MySwipeCellController? controller;

  /// Cells with the same tag form a group.
  ///
  /// [closeWhenOpened] and [closeWhenTapped] only take effect when a tag is
  /// set.
  final Object? groupTag;

  /// When a [MySwipeCell] in the same group ([groupTag]) is opened, should all
  /// other [MySwipeCell] in the group be closed?
  final bool? closeWhenOpened;

  /// When a [MySwipeCell] in the same group ([groupTag]) is clicked, should all
  /// [MySwipeCell] in the group be closed?
  ///
  /// For this to work, the [cell] must call
  /// `MySwipeCellInherited.of(context)?.onTap()` when it is tapped.
  final bool? closeWhenTapped;

  /// How to handle drag start behavior [GestureDetector.dragStartBehavior]
  final DragStartBehavior? dragStartBehavior;

  /// The axis along which the cell can be swiped; defaults to
  /// [Axis.horizontal].
  final Axis? direction;

  /// The duration of the open and close animations; defaults to 200
  /// milliseconds.
  final Duration? duration;

  /// The effective animation duration: [duration], or 200 milliseconds when
  /// null.
  Duration get getDuration => duration ?? const Duration(milliseconds: 200);

  static final Map<Object, List<SlidableController>> _controllers = {};

  static void _pushController(
    SlidableController controller,
    Object? tag, {
    bool del = false,
  }) {
    if (tag == null) return;

    if (del) {
      if (_controllers.keys.contains(tag)) {
        _controllers[tag]!.remove(controller);
      }
    } else {
      if (_controllers.keys.contains(tag)) {
        if (!_controllers[tag]!.contains(controller)) {
          _controllers[tag]!.add(controller);
        }
      } else {
        _controllers[tag] = [controller];
      }
    }
  }

  /// Close [MySwipeCell] according to [groupTag]
  ///
  /// current: keep the current state
  static void close(Object? tag, {MySwipeCellController? current}) {
    if (tag == null || !_controllers.keys.contains(tag)) return;

    for (final element in _controllers[tag]!) {
      if (element != current?._delegate) {
        unawaited(element.close());
      }
    }
  }

  /// Get the context's nearest [controller]
  static MySwipeCellController? of(BuildContext context) {
    return MySwipeCellInherited.of(context)?.controller;
  }

  @override
  State<MySwipeCell> createState() => _MySwipeCellState();
}

class _MySwipeCellState extends State<MySwipeCell>
    with TickerProviderStateMixin {
  late SlidableController controller;
  late MySwipeCellController exposedController;
  final confirmListenable = ValueNotifier<MySwipeCellAction?>(null);
  MySwipeDirection? openDirection;

  @override
  void initState() {
    super.initState();
    exposedController = widget.controller ?? MySwipeCellController();
    controller = SlidableController(this)
      ..actionPaneType.addListener(_handleActionPanelTypeChanged)
      ..animation.addStatusListener((status) {
        confirmListenable.value = null;
      });
    exposedController._delegate = controller;
    MySwipeCell._pushController(controller, widget.groupTag);
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if ((widget.opened?.length ?? 0) > 0 && widget.opened![0]) {
        unawaited(controller.openStartActionPane(duration: widget.getDuration));
      }
      if ((widget.opened?.length ?? 0) > 1 && widget.opened![1]) {
        unawaited(controller.openEndActionPane(duration: widget.getDuration));
      }
    });
  }

  @override
  void didUpdateWidget(covariant MySwipeCell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      // Keep the internal SlidableController (the Slidable still listens to
      // it); only re-point the public controller at it.
      exposedController._delegate = null;
      exposedController = widget.controller ?? MySwipeCellController();
      exposedController._delegate = controller;
    }
    if (oldWidget.groupTag != widget.groupTag) {
      MySwipeCell._pushController(controller, oldWidget.groupTag, del: true);
      MySwipeCell._pushController(controller, widget.groupTag);
    }
  }

  @override
  void dispose() {
    controller.actionPaneType.removeListener(_handleActionPanelTypeChanged);
    controller.dispose();
    // flutter_slidable 5.2's SlidableController.dispose() leaves these
    // notifiers undisposed. The Slidable child is already disposed here, so
    // nothing listens to them any more.
    controller.endGesture.dispose();
    controller.dismissGesture.dispose();
    controller.resizeRequest.dispose();
    controller.actionPaneType.dispose();
    confirmListenable.dispose();
    exposedController._delegate = null;
    MySwipeCell._pushController(controller, widget.groupTag, del: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rightConfirmLength = widget.right?.confirms?.length ?? 0;
    final leftConfirmLength = widget.left?.confirms?.length ?? 0;

    final slidable = Slidable(
      // A key created per build would remount the Slidable (closing an open
      // pane) on every parent rebuild.
      key: widget.slidableKey,
      closeOnScroll: false,
      controller: controller,
      enabled: !(widget.disabled ?? false),
      groupTag: widget.groupTag,
      startActionPane: widget.left?.build(context) as ActionPane?,
      endActionPane: widget.right?.build(context) as ActionPane?,
      dragStartBehavior: widget.dragStartBehavior ?? DragStartBehavior.start,
      direction: widget.direction ?? Axis.horizontal,
      child: widget.cell,
    );
    return MySwipeCellInherited(
      duration: widget.getDuration,
      controller: exposedController,
      onTap: () {
        if (widget.closeWhenTapped == true) {
          MySwipeCell.close(widget.groupTag);
        }
      },
      onAction: (MySwipeCellAction action) {
        final isLeft = openDirection == MySwipeDirection.left;
        final panel = isLeft ? widget.left! : widget.right!;
        final index = panel.children.indexOf(action);
        final confirm = panel.confirms?.find(
          (element) => element.confirmIndex?.contains(index) ?? false,
        );
        confirmListenable.value = confirm;
        return confirm != null;
      },
      child: rightConfirmLength > 0 || leftConfirmLength > 0
          ? ValueListenableBuilder(
              valueListenable: confirmListenable,
              builder: (BuildContext context, value, Widget? child) {
                return Stack(children: [slidable, _confirmWidget()]);
              },
            )
          : slidable,
    );
  }

  Widget _confirmWidget() {
    final isHorizontal = widget.direction == Axis.horizontal;
    final isLeft = openDirection == MySwipeDirection.left;
    final pane = isLeft ? widget.left : widget.right;
    final extentRatio = pane?.extentRatio ?? 0.3;
    return Positioned.fill(
      child: FractionallySizedBox(
        alignment: isHorizontal
            ? (isLeft ? Alignment.centerLeft : Alignment.centerRight)
            : (isLeft ? Alignment.topCenter : Alignment.bottomCenter),
        widthFactor: isHorizontal ? extentRatio : null,
        heightFactor: isHorizontal ? null : extentRatio,
        child: AnimatedSwitcher(
          duration: widget.getDuration,
          transitionBuilder: (child, animation) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: isLeft ? const Offset(-1, 0) : const Offset(1, 0),
                end: isLeft ? Offset.zero : Offset.zero,
              ).animate(animation),
              child: child,
            );
          },
          child: confirmListenable.value ?? const SizedBox.shrink(),
        ),
      ),
    );
  }

  void _handleActionPanelTypeChanged() {
    switch (controller.actionPaneType.value) {
      case ActionPaneType.none:
        widget.onChange?.call(openDirection!, false);
        openDirection = null;
      case ActionPaneType.start:
        if (widget.closeWhenOpened == true) {
          MySwipeCell.close(widget.groupTag, current: exposedController);
        }
        openDirection = MySwipeDirection.left;
        widget.onChange?.call(openDirection!, true);
      case ActionPaneType.end:
        if (widget.closeWhenOpened == true) {
          MySwipeCell.close(widget.groupTag, current: exposedController);
        }
        openDirection = MySwipeDirection.right;
        widget.onChange?.call(openDirection!, true);
    }
  }
}
