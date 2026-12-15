// Internal: not exported from package:nexa_ui.
// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import 'reorderable_grid_mixin.dart';

/// A child wrapper.
class ReorderableItemView extends StatefulWidget {
  const ReorderableItemView({
    required Key key,
    required this.child,
    required this.index,
    this.indexInAll,
    this.itemCount,
  }) : super(key: key);

  final Widget child;
  final int index;

  /// The number of reorderable items, or null when unknown (an unbounded
  /// builder). Used by the semantics move actions.
  final int? itemCount;
  // not good!!
  final int? indexInAll;

  static List<Widget> wrapMeList(
    List<Widget>? header,
    List<Widget> children,
    List<Widget>? footer,
  ) {
    final rst = <Widget>[...?header];
    for (var i = 0; i < children.length; i++) {
      final child = children[i];

      assert(() {
        if (child.key == null) {
          throw FlutterError(
            'Every item of MyReorderableGridView must have a key.',
          );
        }
        return true;
      }());

      rst.add(
        ReorderableItemView(
          key: child.key!,
          index: i,
          indexInAll: i + (header?.length ?? 0),
          itemCount: children.length,
          child: child,
        ),
      );
    }

    rst.addAll(footer ?? []);

    return rst;
  }

  @override
  State<ReorderableItemView> createState() => ReorderableItemViewState();
}

class ReorderableItemViewState extends State<ReorderableItemView>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late ReorderableGridStateMixin _listState;
  bool _dragging = false;
  // final repaintKey = GlobalKey();

  // ths is strange thing.
  Offset _startOffset = Offset.zero;
  Offset _targetOffset = Offset.zero;

  // Ok, how can we calculate the _offsetAnimation
  AnimationController? _offsetAnimation;
  Offset _placeholderOffset = Offset.zero;

  Key get key => widget.key!;

  Widget get child => widget.child;

  /// This is the index in [ReorderableItem]
  int get index => widget.index;

  /// This is the index in [AllChild]
  int? get indexInAll => widget.indexInAll;

  final Key childKey = GlobalKey();

  set dragging(bool dragging) {
    if (mounted) {
      setState(() {
        _dragging = dragging;
      });
      // The dragged item stays alive while it is scrolled out of view, so
      // its disposal always means it was removed from the grid.
      updateKeepAlive();
    }
  }

  @override
  bool get wantKeepAlive => _dragging;

  Offset getRelativePos(Offset dragPosition) {
    final parentRenderBox = _listState.context.findRenderObject() as RenderBox;
    final parentOffset = parentRenderBox.localToGlobal(dragPosition);

    final renderBox = context.findRenderObject() as RenderBox;
    return renderBox.localToGlobal(parentOffset);
  }

  RenderBox get parentRenderBox {
    return _listState.context.findRenderObject() as RenderBox;
  }

  /// We can only check the items between startIndex and the targetIndex,
  /// but for simply, we check all <= targetDropIndex
  void updateForGap(int dropIndex) {
    if (!mounted) return;
    if (!_listState.containsByIndex(index)) {
      return;
    }
    // How can I calculate the target?
    _checkPlaceHolder();

    if (_dragging) {
      return;
    }

    // debug("called getOffsetInDrag index $index");
    final Offset newOffset = _listState.getOffsetInDrag(index);
    if (newOffset != _targetOffset) {
      _targetOffset = newOffset;

      if (_offsetAnimation == null) {
        final controller = AnimationController(vsync: _listState)
          ..duration = const Duration(milliseconds: 250)
          ..addListener(rebuild)
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) {
              _startOffset = _targetOffset;
              _offsetAnimation?.dispose();
              _offsetAnimation = null;
            }
          });
        _offsetAnimation = controller;
        unawaited(controller.forward(from: 0));
      } else {
        _startOffset = offset;
        unawaited(_offsetAnimation?.forward(from: 0));
      }
    }
  }

  void _checkPlaceHolder() {
    if (!_dragging) {
      return;
    }

    final selfPos = index;
    final targetPos = _listState.dropIndex;

    if (targetPos < 0) {
      // not dragging?
      return;
    }

    if (selfPos == targetPos) {
      setState(() {
        _placeholderOffset = Offset.zero;
      });
    }

    if (selfPos != targetPos) {
      // any better idea?
      setState(() {
        // debugPrint(
        //     "_buildPlaceHolder for index $index, _offset: $_placeholderOffset, _targetPos: $targetPos");

        _placeholderOffset =
            _listState.getPosByIndex(targetPos) -
            _listState.getPosByIndex(selfPos);
      });
    }
  }

  void resetGap() {
    setState(() {
      if (_offsetAnimation != null) {
        _offsetAnimation!.dispose();
        _offsetAnimation = null;
      }

      _startOffset = Offset.zero;
      _targetOffset = Offset.zero;
      _placeholderOffset = Offset.zero;
    });
  }

  // Ok, for now we use multiDragRecognizer
  MultiDragGestureRecognizer _createDragRecognizer() {
    final dragStartDelay = _listState.dragStartDelay;
    if (dragStartDelay.inMilliseconds == 0) {
      return ImmediateMultiDragGestureRecognizer(debugOwner: this);
    }
    return DelayedMultiDragGestureRecognizer(
      debugOwner: this,
      delay: dragStartDelay,
    );
  }

  @override
  void initState() {
    super.initState();
    _listState = ReorderableGridStateMixin.of(context);
    _listState.registerItem(this);
  }

  Offset get offset {
    if (_offsetAnimation != null) {
      return Offset.lerp(
        _startOffset,
        _targetOffset,
        Curves.easeInOut.transform(_offsetAnimation!.value),
      )!;
    }

    return _targetOffset;
  }

  @override
  void dispose() {
    _offsetAnimation?.dispose();
    _offsetAnimation = null;
    _listState.itemDisposed(this);
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ReorderableItemView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      _listState.itemIndexChanged(oldWidget.index, this);
    }
  }

  Widget _buildPlaceHolder() {
    // why you are not right?
    if (_listState.placeholderBuilder == null) {
      return const SizedBox();
    }

    return Transform(
      transform: Matrix4.translationValues(
        _placeholderOffset.dx,
        _placeholderOffset.dy,
        0,
      ),
      child: _listState.placeholderBuilder!(index, _listState.dropIndex, child),
    );
  }

  bool _canDrag() {
    return _listState.dragEnableConfig(index);
  }

  /// The nearest index before ([step] < 0) or after ([step] > 0) [index]
  /// whose item can be dragged, or null.
  int? _nearestMovable(int from, int step) {
    final count = widget.itemCount;
    for (var i = from; i >= 0 && (count == null || i < count); i += step) {
      if (i != index && _listState.dragEnableConfig(i)) return i;
      // Without a known count only the next item is offered after [index].
      if (count == null && step > 0 && i > index) return null;
    }
    return null;
  }

  /// "Move …" semantics actions, so the grid can be reordered without
  /// dragging (screen readers, switch access).
  Map<CustomSemanticsAction, VoidCallback> _moveActions(BuildContext context) {
    if (!_listState.dragEnabled || !_canDrag()) return const {};
    final l10n =
        Localizations.of<WidgetsLocalizations>(context, WidgetsLocalizations) ??
        const DefaultWidgetsLocalizations();
    final axisDirection =
        Scrollable.maybeOf(context)?.axisDirection ?? AxisDirection.down;
    final rtl = Directionality.maybeOf(context) == TextDirection.rtl;
    // Items fill the cross axis first, so the previous item is beside this
    // one in a vertical grid and above it in a horizontal one.
    final String before;
    final String after;
    if (axisDirectionToAxis(axisDirection) == Axis.vertical) {
      before = rtl ? l10n.reorderItemRight : l10n.reorderItemLeft;
      after = rtl ? l10n.reorderItemLeft : l10n.reorderItemRight;
    } else {
      before = l10n.reorderItemUp;
      after = l10n.reorderItemDown;
    }

    final actions = <CustomSemanticsAction, VoidCallback>{};
    void add(String label, int? target) {
      if (target == null || target == index) return;
      actions[CustomSemanticsAction(label: label)] = () =>
          _listState.moveItem(index, target);
    }

    final first = _nearestMovable(0, 1);
    if (first != null && first < index) {
      add(l10n.reorderItemToStart, first);
    }
    add(before, index > 0 ? _nearestMovable(index - 1, -1) : null);
    add(after, _nearestMovable(index + 1, 1));
    final count = widget.itemCount;
    if (count != null) {
      final last = _nearestMovable(count - 1, -1);
      if (last != null && last > index) add(l10n.reorderItemToEnd, last);
    }
    return actions;
  }

  // what do you think of this?
  @override
  Widget build(BuildContext context) {
    super.build(context);
    final actions = _moveActions(context);
    // The RepaintBoundary stays the outermost render object: screenshots are
    // taken from it.
    return RepaintBoundary(
      child: Semantics(
        container: actions.isNotEmpty,
        customSemanticsActions: actions.isEmpty ? null : actions,
        child: Listener(
          onPointerDown: (PointerDownEvent e) {
            final listState = ReorderableGridStateMixin.of(context);
            if (_listState.dragEnabled && _canDrag()) {
              listState.startDragRecognizer(index, e, _createDragRecognizer());
            }
          },
          child: LayoutBuilder(
            builder: (context, constraint) {
              return Transform(
                transform: _canDrag()
                    ? Matrix4.translationValues(offset.dx, offset.dy, 0)
                    : Matrix4.identity(),
                child: Stack(
                  children: [
                    Offstage(
                      offstage: !_dragging,
                      child: Container(
                        constraints: constraint,
                        child: _buildPlaceHolder(),
                      ),
                    ),
                    Offstage(
                      offstage: _dragging,
                      child: Container(constraints: constraint, child: child),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void rebuild() {
    if (mounted) {
      setState(() {});
    }
  }
}
