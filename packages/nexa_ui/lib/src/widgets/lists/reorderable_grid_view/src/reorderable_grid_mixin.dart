// Internal: not exported from package:nexa_ui.
// ignore_for_file: public_member_api_docs

import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui show Image;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../reorderable_grid_view.dart';
import 'drag_info.dart';
import 'reorderable_item.dart';
import 'util.dart';

abstract class ReorderableChildPosDelegate {
  const ReorderableChildPosDelegate();

  Offset getPos(
    int index,
    Map<int, ReorderableItemViewState> items,
    BuildContext context,
  );
}

mixin ReorderableGridWidgetMixin on StatefulWidget {
  MyDragEnableConfig? get dragEnableConfig;
  ReorderCallback get onReorder;
  MyDragWidgetBuilder? get dragWidgetBuilder;
  MyScrollSpeedController? get scrollSpeedController;
  MyPlaceholderBuilder? get placeholderBuilder;
  MyOnDragStart? get onDragStart;
  MyOnDragUpdate? get onDragUpdate;

  Widget get child;
  Duration? get dragStartDelay;
  bool? get dragEnabled;

  bool? get isSliver;

  bool? get restrictDragScope;

  // every time an animation occurs begin
  MyOnDropIndexChange? get onDropIndexChange;
}

// What I want is I can call setState and get those properties.
// So I want my widget to on The ReorderableGridWidgetMixin
mixin ReorderableGridStateMixin<T extends ReorderableGridWidgetMixin>
    on State<T>, TickerProviderStateMixin<T> {
  MyDragEnableConfig get dragEnableConfig =>
      widget.dragEnableConfig ?? (index) => true;
  MultiDragGestureRecognizer? _recognizer;
  GlobalKey<OverlayState> overlayKey = GlobalKey<OverlayState>();
  // late Overlay overlay = Overlay(key: overlayKey);

  Duration get dragStartDelay => widget.dragStartDelay ?? kLongPressTimeout;
  bool get dragEnabled => widget.dragEnabled ?? true;
  // it's not as drag start?
  void startDragRecognizer(
    int index,
    PointerDownEvent event,
    MultiDragGestureRecognizer recognizer,
  ) {
    // how to fix enter this twice?
    if (_dragIndex != null) {
      _dragReset();
    }

    _dragIndex = index;
    _recognizer = recognizer
      ..onStart = _onDragStart
      ..addPointer(event);
  }

  int? _dragIndex;

  int? _dropIndex;

  int get dropIndex => _dropIndex ?? -1;

  MyPlaceholderBuilder? get placeholderBuilder => widget.placeholderBuilder;

  OverlayState? getOverlay() {
    return overlayKey.currentState;
  }

  bool containsByIndex(int index) {
    return __items.containsKey(index);
  }

  Offset getPosByOffset(int index, int dIndex) {
    // how to do to this?
    final keys = __items.keys.toList();
    var keyIndex = keys.indexOf(index);
    keyIndex = keyIndex + dIndex;
    if (keyIndex < 0) {
      keyIndex = 0;
    }
    if (keyIndex > keys.length - 1) {
      keyIndex = keys.length - 1;
    }

    return getPosByIndex(keys[keyIndex]);
  }

  // The pos is relate to the container's 0, 0
  Offset getPosByIndex(int index, {bool safe = true}) {
    if (safe) {
      if (index < 0) {
        index = 0;
      }
    }

    if (index < 0) {
      return Offset.zero;
    }

    final child = __items[index];

    // how to do?
    final thisRenderObject = context.findRenderObject();
    // RenderSliverGrid

    if (thisRenderObject is RenderSliverGrid) {
      final renderObject = thisRenderObject;

      final SliverConstraints constraints = renderObject.constraints;
      final SliverGridLayout layout = renderObject.gridDelegate.getLayout(
        constraints,
      );

      // SliverGridGeometry(scrollOffset: 0.0, crossAxisOffset: 0.0, mainAxisExtent: 217.46031746031747, crossAxisExtent: 130.47619047619048), index: 0
      // SliverGridGeometry(scrollOffset: 0.0, crossAxisOffset: 140.47619047619048, mainAxisExtent: 217.46031746031747, crossAxisExtent: 130.47619047619048), index: 1
      // SliverGridGeometry(scrollOffset: 227.46031746031747, crossAxisOffset: 0.0, mainAxisExtent: 217.46031746031747, crossAxisExtent: 130.47619047619048), index: 3
      // index is not the right index!!!
      final fixedIndex = child!.indexInAll ?? child.index;
      final SliverGridGeometry gridGeometry = layout.getGeometryForChildIndex(
        fixedIndex,
      );
      return switch (constraints.axis) {
        Axis.vertical => Offset(
          gridGeometry.crossAxisOffset,
          gridGeometry.scrollOffset,
        ),
        Axis.horizontal => Offset(
          gridGeometry.scrollOffset,
          gridGeometry.crossAxisOffset,
        ),
      };
    }

    final renderObject = child?.context.findRenderObject();
    if (renderObject == null) {
      return Offset.zero;
    }
    final RenderBox box = renderObject as RenderBox;

    final parentRenderObject = context.findRenderObject() as RenderBox;
    final pos = parentRenderObject.globalToLocal(
      box.localToGlobal(Offset.zero),
    );
    return pos;
  }

  // Ok, let's no calc the dropIndex
  // Check the dragInfo before you call this function.
  int _calcDropIndex(int defaultIndex) {
    if (_dragInfo == null) {
      // _debug("_dragInfo is null, so return: $defaultIndex");
      return defaultIndex;
    }

    for (final item in __items.values) {
      final RenderBox box = item.context.findRenderObject() as RenderBox;
      final Offset pos = box.globalToLocal(_dragInfo!.getCenterInGlobal());
      if (pos.dx > 0 &&
          pos.dy > 0 &&
          pos.dx < box.size.width &&
          pos.dy < box.size.height) {
        if (dragEnableConfig(item.index)) {
          return item.index;
        }
      }
    }
    return defaultIndex;
  }

  Offset getOffsetInDrag(int index) {
    if (_dragInfo == null || _dropIndex == null || _dragIndex == _dropIndex) {
      return Offset.zero;
    }

    // ok now we check.
    bool inDragRange = false;
    final bool isMoveLeft = _dropIndex! > _dragIndex!;

    final int minPos = min(_dragIndex!, _dropIndex!);
    final int maxPos = max(_dragIndex!, _dropIndex!);

    if (index >= minPos && index <= maxPos) {
      inDragRange = true;
    }

    if (!inDragRange) {
      return Offset.zero;
    } else {
      final preIndex = _findPreviousCanDrag(index);
      final nextIndex = _findNextCanDrag(index);
      if (isMoveLeft) {
        if (!containsByIndex(preIndex) || !containsByIndex(index)) {
          return Offset.zero;
        }
        return getPosByIndex(preIndex) - getPosByIndex(index);
      } else {
        if (!containsByIndex(nextIndex) || !containsByIndex(index)) {
          return Offset.zero;
        }
        return getPosByIndex(nextIndex) - getPosByIndex(index);
      }
    }
  }

  int _findPreviousCanDrag(int start) {
    for (var i = start - 1; i >= 0; i--) {
      if (dragEnableConfig(i)) {
        return i;
      }
    }
    return -1;
  }

  int _findNextCanDrag(int start) {
    if (__items.isEmpty) return -1;
    final max = __items.keys.reduce((a, b) => a > b ? a : b);
    for (var i = start + 1; i <= max; i++) {
      if (dragEnableConfig(i)) {
        return i;
      }
    }
    return -1;
  }

  @override
  Widget build(BuildContext context) {
    if ((widget.isSliver ?? false) || !(widget.restrictDragScope ?? false)) {
      return widget.child;
    }
    return Stack(
      children: [
        widget.child,
        Overlay(key: overlayKey),
      ],
    );
  }

  // position is the global position
  Drag? _onDragStart(Offset position) {
    // how can I delay for take snapshot?
    assert(_dragInfo == null);
    final ReorderableItemViewState? item = __items[_dragIndex];
    if (item == null || !item.mounted) {
      // The pressed item went away before the drag started.
      _dragIndex = null;
      return null;
    }
    widget.onDragStart?.call(_dragIndex!);

    _dropIndex = _dragIndex;

    if (_dropIndex != null) {
      widget.onDropIndexChange?.call(_dropIndex!, null);
    }

    _dragInfo = DragInfo(
      item: item,
      tickerProvider: this,
      overlay: getOverlay(),
      context: context,
      dragWidgetBuilder: widget.dragWidgetBuilder,
      scrollSpeedController: widget.scrollSpeedController,
      onStart: _onDragStart,
      dragPosition: position,
      onUpdate: _onDragUpdate,
      onCancel: _onDragCancel,
      onEnd: _onDragEnd,
      readyCallback: () {
        item
          ..dragging = true
          ..rebuild();
        unawaited(updateDragTarget());
      },
    );

    // ok, how about at here, do a capture?
    // _dragInfo!.startDrag();
    unawaited(_startDrag(item));

    return _dragInfo!;
  }

  Future<void> _startDrag(ReorderableItemViewState item) async {
    final DragInfo? info = _dragInfo;
    if (info == null) return;

    // Only capture when the builder asked for a screenshot; otherwise the
    // proxy is built from the item's widget. The captured image is shown
    // as is (no PNG round trip) and disposed with the drag.
    if (widget.dragWidgetBuilder?.takeScreenshot ?? false) {
      final double pixelRatio = MediaQuery.devicePixelRatioOf(item.context);
      final ui.Image? screenshot = await takeScreenShot(
        item,
        pixelRatio: pixelRatio,
      );
      if (!mounted || !identical(_dragInfo, info) || info.hasEnd) {
        // The drag ended (or the grid went away) while capturing.
        screenshot?.dispose();
        return;
      }
      info.startDrag(screenshot, pixelRatio: pixelRatio);
      return;
    }

    info.startDrag(null);
  }

  void _onDragUpdate(DragInfo item, Offset position, Offset delta) {
    widget.onDragUpdate?.call(_dragIndex!, position, delta);
    unawaited(updateDragTarget());
  }

  void _onDragCancel(DragInfo item) {
    _dragReset();
    setState(() {});
  }

  void _onDragEnd(DragInfo item) {
    final int? from = _dragIndex;
    int? to = _dropIndex;
    if (from != null && to != null && __items.isNotEmpty) {
      // The children may have changed during the drag; never report an
      // index that no longer exists.
      final int maxIndex = __items.keys.reduce(max);
      to = to.clamp(0, max(maxIndex, from));
      widget.onReorder(from, to);
    }
    _dragReset();
  }

  // ok, drag is end.
  void _dragReset() {
    if (_dragIndex != null) {
      if (__items.containsKey(_dragIndex!)) {
        final ReorderableItemViewState _ = __items[_dragIndex!]!
          ..dragging = false
          ..rebuild();
      }

      _dragIndex = null;
      _dropIndex = null;

      for (final item in __items.values) {
        item.resetGap();
      }
    }

    _recognizer?.dispose();
    _recognizer = null;

    _dragInfo?.dispose();
    _dragInfo = null;
  }

  @override
  void dispose() {
    // Leaving mid-drag (for example when the route is popped) must still
    // remove the drag proxy from the overlay and stop the gesture.
    _recognizer?.dispose();
    _recognizer = null;
    _dragInfo?.dispose();
    _dragInfo = null;
    super.dispose();
  }

  // stock at here.
  static ReorderableGridStateMixin of(BuildContext context) {
    return context.findAncestorStateOfType<ReorderableGridStateMixin>()!;
  }

  // Places the value from startIndex one space before the element at endIndex.
  void reorder(int startIndex, int endIndex) {
    // what to do??
    setState(() {
      if (startIndex != endIndex) widget.onReorder(startIndex, endIndex);
      // Animates leftover space in the drop area closed.
    });
  }

  final Map<int, ReorderableItemViewState> __items =
      <int, ReorderableItemViewState>{};

  DragInfo? _dragInfo;

  /// Whether [item] is the item being dragged right now.
  bool isDragged(ReorderableItemViewState item) =>
      identical(_dragInfo?.item, item);

  void registerItem(ReorderableItemViewState item) {
    __items[item.index] = item;
  }

  void unRegisterItem(int index, ReorderableItemViewState item) {
    // why you check the item?
    final current = __items[index];
    if (current == item) {
      __items.remove(index);
    }
  }

  /// Called when the index of [item] changed, for example because an item
  /// before it was removed while dragging.
  void itemIndexChanged(int oldIndex, ReorderableItemViewState item) {
    unRegisterItem(oldIndex, item);
    registerItem(item);
    final info = _dragInfo;
    if (info != null && identical(info.item, item)) {
      if (_dropIndex == _dragIndex) _dropIndex = item.index;
      _dragIndex = item.index;
      info.index = item.index;
    }
  }

  /// Called when [item] is disposed.
  ///
  /// The dragged item is kept alive while it is dragged, so it is only
  /// disposed when it was removed from the grid: the drag is cancelled then.
  void itemDisposed(ReorderableItemViewState item) {
    unRegisterItem(item.index, item);
    final info = _dragInfo;
    if (info == null || !identical(info.item, item)) return;
    // Disposal runs while the tree is locked; cancel after this frame.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted && identical(_dragInfo, info)) {
        _dragReset();
        setState(() {});
      }
    });
  }

  /// Moves the item at [from] to [to] without dragging, as the semantics
  /// actions do. [to] is clamped by the caller.
  void moveItem(int from, int to) {
    if (_dragInfo != null || from == to) return;
    widget.onReorder(from, to);
  }

  Future<void> updateDragTarget() async {
    final int newTargetIndex = _calcDropIndex(_dropIndex!);
    if (newTargetIndex != _dropIndex) {
      widget.onDropIndexChange?.call(newTargetIndex, _dropIndex);
      _dropIndex = newTargetIndex;
      for (final item in __items.values) {
        item.updateForGap(_dropIndex!);
      }
    }
  }
}
