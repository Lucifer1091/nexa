// Internal: not exported from package:nexa_ui.
// ignore_for_file: public_member_api_docs

import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../reorderable_grid_view.dart';
import 'reorderable_item.dart';

typedef DragItemUpdate = void Function(
  DragInfo item,
  Offset position,
  Offset delta,
);

typedef DragItemCallback = void Function(DragInfo item);

/// callback that draw widget ready build(most time take a screenshot)
typedef DragWidgetReadyCallback = void Function();

// Strange that you are create at onStart?
// It's boring that pass you so many params
class DragInfo extends Drag {
  DragInfo({
    required this.readyCallback,
    required this.item,
    required this.tickerProvider,
    required this.onStart,
    required this.dragPosition,
    required this.context,
    this.overlay,
    this.scrollSpeedController,
    this.dragWidgetBuilder,
    this.onUpdate,
    this.onCancel,
    this.onEnd,
  }) {
    index = item.index;
    child = item.widget.child;
    itemSize = item.context.size!;
    // screenshotKey = item.repaintKey;

    // why global to is is zero??
    final overlayRenderObject = _getOverlay().context.findRenderObject();
    if (overlayRenderObject is RenderBox) {
      zeroOffset = overlayRenderObject.globalToLocal(Offset.zero);
    }

    final RenderBox renderBox = item.context.findRenderObject()! as RenderBox;
    dragOffset = renderBox.globalToLocal(dragPosition);
    dragSize = renderBox.size;

    // you can not delete !, because in some flutter version is option.
    scrollable = Scrollable.of(item.context);
    dragExtent = _mainAxisOf(dragSize);
  }
  late int index;
  final DragItemUpdate? onUpdate;
  final DragItemCallback? onCancel;
  final DragItemCallback? onEnd;
  final MyScrollSpeedController? scrollSpeedController;
  final DragWidgetReadyCallback readyCallback;

  final TickerProvider tickerProvider;
  final GestureMultiDragStartCallback onStart;

  final MyDragWidgetBuilder? dragWidgetBuilder;
  late Size itemSize;
  late Widget child;
  late ScrollableState scrollable;

  // Drag position always is the finger position in global
  Offset dragPosition;

  // dragOffset is the position finger pointer in local(renderObject's left top is (0, 0))
  // how to get the center of dragInfo in global.
  late Offset dragOffset;

  /// The size of the dragged item along the scroll axis.
  late double dragExtent;
  late Size dragSize;
  late ReorderableItemViewState item;

  AnimationController? _proxyAnimationController;

  // Give to _Drag?? You want more control of the drag??
  OverlayEntry? _overlayEntry;
  BuildContext context;
  OverlayState? overlay;
  bool hasEnd = false;

  // zero pos in global, offset to navigation.
  // Fix issue #49
  Offset? zeroOffset;

  /// The screenshot handed to [MyDragWidgetBuilder.builder], when one was
  /// taken. It shows [_screenshot] directly, without encoding it.
  ImageProvider? dragWidgetScreenShot;

  // Owned by this drag; disposed in [dispose].
  ui.Image? _screenshot;

  NavigatorState? findNavigator(BuildContext context) {
    NavigatorState? navigator;
    if (context is StatefulElement && context.state is NavigatorState) {
      navigator = context.state as NavigatorState;
    }
    navigator = navigator ?? context.findAncestorStateOfType<NavigatorState>();
    return navigator;
  }

  Offset getCenterInGlobal() {
    return getPosInGlobal() + dragSize.center(Offset.zero);
  }

  Offset getPosInGlobal() {
    return dragPosition - dragOffset;
  }

  void dispose() {
    // Stops the auto-scroll loop.
    hasEnd = true;
    _overlayEntry
      ?..remove()
      ..dispose();
    _overlayEntry = null;

    _proxyAnimationController?.dispose();
    _proxyAnimationController = null;

    _screenshot?.dispose();
    _screenshot = null;
    dragWidgetScreenShot = null;
  }

  Widget createProxy(BuildContext context) {
    var position = dragPosition - dragOffset;
    if (zeroOffset != null) {
      position = position + zeroOffset!;
    }
    return Positioned(
      top: position.dy,
      left: position.dx,
      child: SizedBox(
        width: itemSize.width,
        height: itemSize.height,
        child: dragWidgetBuilder != null
            ? dragWidgetBuilder!.builder(index, child, dragWidgetScreenShot)
            : Material(elevation: 3, child: _defaultDragWidget(context)),
      ),
    );
  }

  Widget _defaultDragWidget(BuildContext context) {
    return child;
  }

  OverlayState _getOverlay() {
    // you can not delete !, because in some flutter version is option.
    return overlay ?? Overlay.of(context);
  }

  /// Shows the drag proxy.
  ///
  /// [screenshot], when given, becomes owned by this drag and is disposed in
  /// [dispose]. [pixelRatio] is the ratio it was captured with.
  void startDrag(ui.Image? screenshot, {double pixelRatio = 1}) {
    readyCallback();
    if (screenshot != null) {
      _screenshot = screenshot;
      dragWidgetScreenShot = DragScreenshotImage(screenshot, scale: pixelRatio);
    }
    _overlayEntry = OverlayEntry(builder: createProxy);

    // Can you give the overlay to _Drag?
    _getOverlay().insert(_overlayEntry!);
    unawaited(_scrollIfNeed());
  }

  @override
  void update(DragUpdateDetails details) {
    dragPosition += details.delta;
    onUpdate?.call(this, dragPosition, details.delta);

    _overlayEntry?.markNeedsBuild();
    unawaited(_scrollIfNeed());
  }

  var _autoScrolling = false;

  var _scrollBeginTime = 0;

  static const defaultScrollDuration = 14;

  Future<void> _scrollIfNeed() async {
    if (hasEnd) {
      _scrollBeginTime = 0;
      return;
    }
    if (hasEnd) return;

    if (!_autoScrolling) {
      if (!scrollable.mounted) return;
      double? newOffset;
      bool needScroll = false;
      final ScrollPosition position = scrollable.position;
      final RenderObject? renderObject = scrollable.context.findRenderObject();
      if (renderObject is! RenderBox || !renderObject.attached) {
        return;
      }
      final RenderBox scrollRenderBox = renderObject;

      // Everything below is measured along the scroll axis, in global
      // coordinates, so "start" is the top (vertical) or left (horizontal)
      // edge on screen.
      final scrollStart = _mainAxisOf(
        scrollRenderBox.localToGlobal(Offset.zero),
      );
      final scrollEnd = scrollStart + _mainAxisOf(scrollRenderBox.size);

      final dragInfoStart = _mainAxisOf(getPosInGlobal());
      final dragInfoEnd = dragInfoStart + dragExtent;

      final overScreenEnd = dragInfoEnd > scrollEnd;
      final overScreenStart = dragInfoStart < scrollStart;

      // When the axis is reversed (up / left) growing pixels reveal content
      // at the screen start instead of the screen end.
      final reversed = axisDirectionIsReversed(scrollable.axisDirection);
      final overForward = reversed ? overScreenStart : overScreenEnd;
      final overBackward = reversed ? overScreenEnd : overScreenStart;

      final needScrollForward =
          overForward && position.pixels < position.maxScrollExtent;
      final needScrollBackward =
          overBackward && position.pixels > position.minScrollExtent;

      const double oneStepMax = 5;
      double scroll = oneStepMax;

      double overSize = 0;

      if (needScrollForward || needScrollBackward) {
        overSize = overScreenEnd
            ? dragInfoEnd - scrollEnd
            : scrollStart - dragInfoStart;
        scroll = min(overSize, oneStepMax);
      }

      void calcOffset() {
        if (needScrollForward) {
          newOffset = min(position.maxScrollExtent, position.pixels + scroll);
        } else if (needScrollBackward) {
          newOffset = max(position.minScrollExtent, position.pixels - scroll);
        }
        needScroll =
            newOffset != null && (newOffset! - position.pixels).abs() >= 1.0;
      }

      calcOffset();

      if (needScroll && scrollSpeedController != null) {
        if (_scrollBeginTime <= 0) {
          _scrollBeginTime = DateTime.now().millisecondsSinceEpoch;
        }

        scroll = scrollSpeedController!(
          DateTime.now().millisecondsSinceEpoch - _scrollBeginTime,
          overSize,
          dragExtent,
        );

        calcOffset();
      }

      if (needScroll) {
        _autoScrolling = true;

        await position.animateTo(
          newOffset!,
          duration: const Duration(milliseconds: defaultScrollDuration),
          curve: Curves.linear,
        );

        _autoScrolling = false;

        // Stops here once the drag ended or the grid was disposed.
        unawaited(_scrollIfNeed());
      } else {
        // don't need scroll
        _scrollBeginTime = 0;
      }
    }
  }

  double _mainAxisOf(Object value) {
    final vertical =
        axisDirectionToAxis(scrollable.axisDirection) == Axis.vertical;
    return switch (value) {
      final Offset o => vertical ? o.dy : o.dx,
      final Size s => vertical ? s.height : s.width,
      _ => throw ArgumentError.value(value),
    };
  }

  @override
  void end(DragEndDetails details) {
    _endOrCancel();
    onEnd?.call(this);
  }

  @override
  void cancel() {
    _endOrCancel();
    onCancel?.call(this);
  }

  void _endOrCancel() {
    hasEnd = true;
  }
}

/// Shows an already captured [ui.Image] as an [ImageProvider].
///
/// Unlike a [MemoryImage] of PNG bytes nothing is encoded or decoded, and the
/// image bypasses the global [ImageCache]: every stream gets a clone of
/// [image] that is released together with that stream. [image] itself stays
/// owned by whoever created this provider.
@visibleForTesting
class DragScreenshotImage extends ImageProvider<DragScreenshotImage> {
  DragScreenshotImage(this.image, {this.scale = 1});

  final ui.Image image;
  final double scale;

  @override
  Future<DragScreenshotImage> obtainKey(ImageConfiguration configuration) {
    return SynchronousFuture<DragScreenshotImage>(this);
  }

  @override
  void resolveStreamForKey(
    ImageConfiguration configuration,
    ImageStream stream,
    DragScreenshotImage key,
    ImageErrorListener handleError,
  ) {
    if (stream.completer != null) return;
    stream.setCompleter(
      loadImage(key, (buffer, {getTargetSize}) {
        throw UnsupportedError('DragScreenshotImage never decodes.');
      }),
    );
  }

  @override
  ImageStreamCompleter loadImage(
    DragScreenshotImage key,
    ImageDecoderCallback decode,
  ) {
    return OneFrameImageStreamCompleter(
      SynchronousFuture<ImageInfo>(
        ImageInfo(image: key.image.clone(), scale: key.scale),
      ),
    );
  }
}
