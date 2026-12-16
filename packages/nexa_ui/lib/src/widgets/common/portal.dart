import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The position of the [MyPortal] in the global coordinate system.
sealed class MyAnchorBase {
  const MyAnchorBase();
}

/// Automatically infers the position of the [MyPortal] from the position of
/// its child, adjusting according to the [offset], [followerAnchor] and
/// [targetAnchor] properties.
///
/// The overlay is laid out against the child's current position every frame,
/// so it follows the child while it is visible (when it scrolls, the window
/// resizes or the layout changes). It is flipped and clamped to stay within
/// the safe viewport: the overlay bounds minus the keyboard (`viewInsets`),
/// the system padding (`viewPadding`) and [viewportPadding].
///
/// [followerAnchor], [targetAnchor] and [viewportPadding] may be directional
/// ([AlignmentDirectional], [EdgeInsetsDirectional]); they are resolved with
/// the ambient [Directionality] of the portal. [offset] is physical (a
/// positive `dx` always moves the overlay to the right).
@immutable
class MyAnchorAuto extends MyAnchorBase {
  /// Creates a [MyAnchorAuto].
  const MyAnchorAuto({
    this.offset = Offset.zero,
    this.followerAnchor = Alignment.topCenter,
    this.targetAnchor = Alignment.bottomCenter,
    this.allowHorizontalFlip = true,
    this.allowVerticalFlip = true,
    this.viewportPadding = const EdgeInsets.all(8),
  });

  /// The offset of the overlay from the target widget, in physical pixels.
  final Offset offset;

  /// The coordinates of the overlay from which the overlay starts, which
  /// is calculated from the initial [targetAnchor].
  final AlignmentGeometry followerAnchor;

  /// The coordinates of the target from which the overlay starts.
  final AlignmentGeometry targetAnchor;

  /// Whether the overlay may be mirrored horizontally to remain on screen.
  final bool allowHorizontalFlip;

  /// Whether the overlay may be mirrored vertically to remain on screen.
  final bool allowVerticalFlip;

  /// Minimum distance kept between the overlay and the viewport edge.
  final EdgeInsetsGeometry viewportPadding;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is MyAnchorAuto &&
        other.offset == offset &&
        other.followerAnchor == followerAnchor &&
        other.targetAnchor == targetAnchor &&
        other.allowHorizontalFlip == allowHorizontalFlip &&
        other.allowVerticalFlip == allowVerticalFlip &&
        other.viewportPadding == viewportPadding;
  }

  @override
  int get hashCode =>
      offset.hashCode ^
      followerAnchor.hashCode ^
      targetAnchor.hashCode ^
      allowHorizontalFlip.hashCode ^
      allowVerticalFlip.hashCode ^
      viewportPadding.hashCode;
}

/// Manually specifies the position of the [MyPortal] in the global
/// coordinate system.
///
/// By default the top start corner of the overlay content is placed on the
/// bottom start corner of the portal child: the left corners in left-to-right
/// text and the right corners in right-to-left text. Directional alignments
/// are resolved with the ambient [Directionality]; [offset] is physical.
@immutable
class MyAnchor extends MyAnchorBase {
  /// Creates a [MyAnchor].
  const MyAnchor({
    this.childAlignment = AlignmentDirectional.topStart,
    this.overlayAlignment = AlignmentDirectional.bottomStart,
    this.offset = Offset.zero,
  });

  /// The alignment of the overlay content that is placed on [overlayAlignment].
  final AlignmentGeometry childAlignment;

  /// The alignment of the portal child to which [childAlignment] is attached.
  final AlignmentGeometry overlayAlignment;

  /// The offset of the overlay from the aligned position, in physical pixels.
  final Offset offset;

  /// An anchor that places the top center of the overlay content on the bottom
  /// center of the portal child.
  static const center = MyAnchor(
    childAlignment: Alignment.topCenter,
    overlayAlignment: Alignment.bottomCenter,
  );

  /// Returns a copy with the given fields replaced.
  MyAnchor copyWith({
    AlignmentGeometry? childAlignment,
    AlignmentGeometry? overlayAlignment,
    Offset? offset,
  }) {
    return MyAnchor(
      childAlignment: childAlignment ?? this.childAlignment,
      overlayAlignment: overlayAlignment ?? this.overlayAlignment,
      offset: offset ?? this.offset,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is MyAnchor &&
        other.childAlignment == childAlignment &&
        other.overlayAlignment == overlayAlignment &&
        other.offset == offset;
  }

  @override
  int get hashCode {
    return childAlignment.hashCode ^
        overlayAlignment.hashCode ^
        offset.hashCode;
  }
}

/// Positions the [MyPortal] overlay at a fixed point in the global coordinate
/// system.
@immutable
class MyGlobalAnchor extends MyAnchorBase {
  /// Creates a [MyGlobalAnchor] at the global [offset].
  const MyGlobalAnchor(
    this.offset, {
    this.followerAnchor = AlignmentDirectional.topStart,
    this.allowHorizontalFlip = true,
    this.allowVerticalFlip = true,
    this.viewportPadding = const EdgeInsets.all(8),
  });

  /// The position where the overlay is placed, in global (screen)
  /// coordinates, e.g. `PointerEvent.position` / `TapDownDetails.globalPosition`
  /// of a plain [GestureDetector].
  ///
  /// It is converted into the coordinate space of the [Overlay] the portal is
  /// shown in, so it stays correct when that overlay is not at the screen
  /// origin (e.g. a nested navigator next to a side bar).
  final Offset offset;

  /// The point of the overlay placed on [offset].
  ///
  /// Defaults to the top start corner: the overlay opens towards the reading
  /// end of [offset] (to the right in left-to-right text, to the left in
  /// right-to-left text).
  final AlignmentGeometry followerAnchor;

  /// Whether the overlay may be mirrored horizontally to remain on screen.
  final bool allowHorizontalFlip;

  /// Whether the overlay may be mirrored vertically to remain on screen.
  final bool allowVerticalFlip;

  /// Minimum distance kept between the overlay and the viewport edge.
  final EdgeInsetsGeometry viewportPadding;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is MyGlobalAnchor &&
        other.offset == offset &&
        other.followerAnchor == followerAnchor &&
        other.allowHorizontalFlip == allowHorizontalFlip &&
        other.allowVerticalFlip == allowVerticalFlip &&
        other.viewportPadding == viewportPadding;
  }

  @override
  int get hashCode =>
      offset.hashCode ^
      followerAnchor.hashCode ^
      allowHorizontalFlip.hashCode ^
      allowVerticalFlip.hashCode ^
      viewportPadding.hashCode;
}

/// Shows an overlay next to [child], positioned according to [anchor].
///
/// The overlay is built by [portalBuilder] and rendered in the nearest
/// [Overlay] while [visible] is true.
class MyPortal extends StatefulWidget {
  /// Creates a [MyPortal].
  const MyPortal({
    required this.child,
    required this.portalBuilder,
    required this.visible,
    required this.anchor,
    super.key,
  });

  /// The widget the overlay is anchored to.
  final Widget child;

  /// Builds the overlay content.
  final WidgetBuilder portalBuilder;

  /// Whether the overlay is shown.
  final bool visible;

  /// How the overlay is positioned.
  final MyAnchorBase anchor;

  @override
  State<MyPortal> createState() => _MyPortalState();
}

class _MyPortalState extends State<MyPortal> with WidgetsBindingObserver {
  final overlayPortalController = OverlayPortalController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    updateVisibility();
  }

  @override
  void didUpdateWidget(covariant MyPortal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.visible != widget.visible) {
      updateVisibility();
    }
  }

  @override
  void didChangeMetrics() {
    // The safe viewport depends on the view's insets and padding (keyboard,
    // notches), which are read from the overlay's MediaQuery without a
    // dependency; rebuild the overlay child when they change.
    if (mounted && overlayPortalController.isShowing) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    hide();
    super.dispose();
  }

  void updateVisibility() {
    final shouldShow = widget.visible;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (shouldShow) {
        show();
      } else {
        hide();
      }
    });
  }

  void hide() {
    if (overlayPortalController.isShowing) {
      overlayPortalController.hide();
    }
  }

  void show() {
    if (!overlayPortalController.isShowing) {
      overlayPortalController.show();
    }
  }

  /// Builds the overlay child during the layout of the [Overlay], once the
  /// paint transform of [MyPortal.child] is known for the current frame.
  ///
  /// Because [OverlayPortal.overlayChildLayoutBuilder] re-runs this whenever
  /// the target's transform or the overlay size changes, the overlay follows
  /// its target when it scrolls, moves or the window resizes.
  Widget _buildOverlayChild(BuildContext context, OverlayChildLayoutInfo info) {
    final anchor = widget.anchor;
    final overlayState = Overlay.maybeOf(context);
    final overlayBox = overlayState?.context.findRenderObject();
    final overlayRenderBox = overlayBox is RenderBox && overlayBox.attached
        ? overlayBox
        : null;

    final targetRect = switch (anchor) {
      MyGlobalAnchor(:final offset) =>
        // MyGlobalAnchor.offset is a global (screen) position; the overlay
        // child is laid out in the coordinate space of the Overlay, which is
        // not at the screen origin for nested navigators / overlays.
        (overlayRenderBox?.globalToLocal(offset) ?? offset) & Size.zero,
      _ => MatrixUtils.transformRect(
        info.childPaintTransform,
        Offset.zero & info.childSize,
      ),
    };

    final textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final viewportPadding = switch (anchor) {
      MyAnchorAuto(:final viewportPadding) => viewportPadding,
      MyGlobalAnchor(:final viewportPadding) => viewportPadding,
      MyAnchor() => EdgeInsets.zero,
    }.resolve(textDirection);

    return CustomSingleChildLayout(
      delegate: _MyPortalLayoutDelegate(
        anchor: anchor,
        textDirection: textDirection,
        target: targetRect,
        viewport: _safeViewport(
          context: context,
          overlayContext: overlayState?.context,
          overlayBox: overlayRenderBox,
          overlaySize: info.overlaySize,
          viewportPadding: viewportPadding,
        ),
      ),
      child: widget.portalBuilder(context),
    );
  }

  /// The part of the overlay the portal content may occupy, in the overlay's
  /// coordinate space.
  ///
  /// Starts from the overlay bounds, removes the parts covered by system UI
  /// (the keyboard via `viewInsets`, notches and system bars via
  /// `viewPadding`) and finally deflates the result by [viewportPadding].
  Rect _safeViewport({
    required BuildContext context,
    required BuildContext? overlayContext,
    required RenderBox? overlayBox,
    required Size overlaySize,
    required EdgeInsets viewportPadding,
  }) {
    var viewport = Offset.zero & overlaySize;

    // The MediaQuery around the portal registers a dependency (rebuilds when
    // it changes); the one around the overlay is usually the app-level one and
    // still carries the insets that e.g. a Scaffold strips for its body. It is
    // read without a dependency, didChangeMetrics triggers the rebuild.
    final local = MediaQuery.maybeOf(context);
    final app = overlayContext
        ?.getInheritedWidgetOfExactType<MediaQuery>()
        ?.data;
    final screen = app?.size ?? local?.size;
    if (screen != null) {
      EdgeInsets insetsOf(MediaQueryData? data) {
        if (data == null) return EdgeInsets.zero;
        final insets = data.viewInsets;
        final padding = data.viewPadding;
        return EdgeInsets.fromLTRB(
          math.max(insets.left, padding.left),
          math.max(insets.top, padding.top),
          math.max(insets.right, padding.right),
          math.max(insets.bottom, padding.bottom),
        );
      }

      final a = insetsOf(local);
      final b = insetsOf(app);
      final insets = EdgeInsets.fromLTRB(
        math.max(a.left, b.left),
        math.max(a.top, b.top),
        math.max(a.right, b.right),
        math.max(a.bottom, b.bottom),
      );
      if (insets != EdgeInsets.zero) {
        // MediaQuery insets are relative to the screen; map the safe area into
        // the overlay's coordinate space before intersecting.
        final safeGlobal = insets.deflateRect(Offset.zero & screen);
        final safeLocal = overlayBox == null
            ? safeGlobal
            : Rect.fromPoints(
                overlayBox.globalToLocal(safeGlobal.topLeft),
                overlayBox.globalToLocal(safeGlobal.bottomRight),
              );
        viewport = Rect.fromLTRB(
          math.max(viewport.left, safeLocal.left),
          math.max(viewport.top, safeLocal.top),
          math.min(viewport.right, safeLocal.right),
          math.min(viewport.bottom, safeLocal.bottom),
        );
      }
    }

    final left = viewport.left + viewportPadding.left;
    final top = viewport.top + viewportPadding.top;
    return Rect.fromLTRB(
      left,
      top,
      math.max(left, viewport.right - viewportPadding.right),
      math.max(top, viewport.bottom - viewportPadding.bottom),
    );
  }

  @override
  Widget build(BuildContext context) {
    return OverlayPortal.overlayChildLayoutBuilder(
      controller: overlayPortalController,
      overlayChildBuilder: _buildOverlayChild,
      child: widget.child,
    );
  }
}

/// Positions the portal content inside the overlay according to an anchor.
///
/// Runs during layout with the final size of the content, so the flip and
/// clamp-to-viewport logic uses real sizes without an invisible first frame.
class _MyPortalLayoutDelegate extends SingleChildLayoutDelegate {
  _MyPortalLayoutDelegate({
    required this.anchor,
    required this.textDirection,
    required this.target,
    required this.viewport,
  });

  final MyAnchorBase anchor;

  /// Resolves the directional alignments of [anchor].
  final TextDirection textDirection;

  /// The target rect in the overlay's coordinate space. For a
  /// [MyGlobalAnchor] this is an empty rect at the anchor point.
  final Rect target;

  /// The safe area of the overlay in its own coordinate space.
  final Rect viewport;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    return switch (anchor) {
      final MyAnchorAuto anchor => _resolveAutoPosition(childSize, anchor),
      final MyGlobalAnchor anchor => _resolveGlobalPosition(childSize, anchor),
      final MyAnchor anchor =>
        target.topLeft +
            _alignmentOffset(
              target.size,
              anchor.overlayAlignment.resolve(textDirection),
            ) -
            _alignmentOffset(
              childSize,
              anchor.childAlignment.resolve(textDirection),
            ) +
            anchor.offset,
    };
  }

  Offset _resolveAutoPosition(Size overlaySize, MyAnchorAuto anchor) {
    final anchorTarget = anchor.targetAnchor.resolve(textDirection);
    final anchorFollower = anchor.followerAnchor.resolve(textDirection);
    final horizontalFirst =
        (anchorTarget.x - anchorFollower.x).abs() >
        (anchorTarget.y - anchorFollower.y).abs();
    final candidates = <({bool flipX, bool flipY})>[
      (flipX: false, flipY: false),
      if (horizontalFirst && anchor.allowHorizontalFlip)
        (flipX: true, flipY: false),
      if (!horizontalFirst && anchor.allowVerticalFlip)
        (flipX: false, flipY: true),
      if (horizontalFirst && anchor.allowVerticalFlip)
        (flipX: false, flipY: true),
      if (!horizontalFirst && anchor.allowHorizontalFlip)
        (flipX: true, flipY: false),
      if (anchor.allowHorizontalFlip && anchor.allowVerticalFlip)
        (flipX: true, flipY: true),
    ];

    Offset? preferred;
    for (final candidate in candidates) {
      final targetAnchor = _flipAlignment(
        anchorTarget,
        flipX: candidate.flipX,
        flipY: candidate.flipY,
      );
      final followerAnchor = _flipAlignment(
        anchorFollower,
        flipX: candidate.flipX,
        flipY: candidate.flipY,
      );
      final offset = Offset(
        candidate.flipX ? -anchor.offset.dx : anchor.offset.dx,
        candidate.flipY ? -anchor.offset.dy : anchor.offset.dy,
      );
      final targetPoint =
          target.topLeft + _alignmentOffset(target.size, targetAnchor);
      final origin =
          targetPoint - _alignmentOffset(overlaySize, followerAnchor) + offset;
      preferred ??= origin;
      if (_fits(origin & overlaySize)) return origin;
    }

    return _clamp(preferred ?? target.topLeft, overlaySize);
  }

  Offset _resolveGlobalPosition(Size overlaySize, MyGlobalAnchor anchor) {
    final candidates = <({bool flipX, bool flipY})>[
      (flipX: false, flipY: false),
      if (anchor.allowHorizontalFlip) (flipX: true, flipY: false),
      if (anchor.allowVerticalFlip) (flipX: false, flipY: true),
      if (anchor.allowHorizontalFlip && anchor.allowVerticalFlip)
        (flipX: true, flipY: true),
    ];

    final anchorFollower = anchor.followerAnchor.resolve(textDirection);
    Offset? preferred;
    for (final candidate in candidates) {
      final followerAnchor = _flipAlignment(
        anchorFollower,
        flipX: candidate.flipX,
        flipY: candidate.flipY,
      );
      final origin =
          target.topLeft - _alignmentOffset(overlaySize, followerAnchor);
      preferred ??= origin;
      if (_fits(origin & overlaySize)) return origin;
    }

    return _clamp(preferred ?? target.topLeft, overlaySize);
  }

  bool _fits(Rect bounds) =>
      viewport.contains(bounds.topLeft) &&
      viewport.contains(bounds.bottomRight);

  Offset _clamp(Offset value, Size overlaySize) {
    final maxX = math.max(viewport.left, viewport.right - overlaySize.width);
    final maxY = math.max(viewport.top, viewport.bottom - overlaySize.height);
    return Offset(
      value.dx.clamp(viewport.left, maxX),
      value.dy.clamp(viewport.top, maxY),
    );
  }

  static Alignment _flipAlignment(
    Alignment alignment, {
    required bool flipX,
    required bool flipY,
  }) {
    return Alignment(
      flipX ? -alignment.x : alignment.x,
      flipY ? -alignment.y : alignment.y,
    );
  }

  static Offset _alignmentOffset(Size size, Alignment alignment) {
    return Offset(
      (alignment.x + 1) * size.width / 2,
      (alignment.y + 1) * size.height / 2,
    );
  }

  @override
  bool shouldRelayout(_MyPortalLayoutDelegate oldDelegate) {
    return anchor != oldDelegate.anchor ||
        textDirection != oldDelegate.textDirection ||
        target != oldDelegate.target ||
        viewport != oldDelegate.viewport;
  }
}

/// A delegate for computing the layout of an overlay to be displayed above or
/// below a target specified in the global coordinate system.
class MyPositionDelegate extends SingleChildLayoutDelegate {
  /// Creates a delegate for computing the layout of an overlay.
  MyPositionDelegate({
    required this.target,
    required this.verticalOffset,
    required this.preferBelow,
    this.exactPosition = false,
  });

  /// The offset of the target the overlay is positioned near in the global
  /// coordinate system.
  final Offset target;

  /// The amount of vertical distance between the target and the displayed
  /// overlay.
  final double verticalOffset;

  /// Whether the overlay is displayed below its widget by default.
  ///
  /// If there is insufficient space to display the tooltip in the preferred
  /// direction, the tooltip will be displayed in the opposite direction.
  final bool preferBelow;

  /// Whether [target] is the exact top-left position of the overlay.
  final bool exactPosition;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    if (exactPosition) return target;
    return positionDependentBox(
      size: size,
      childSize: childSize,
      target: target,
      verticalOffset: verticalOffset,
      preferBelow: preferBelow,
      margin: 0,
    );
  }

  @override
  bool shouldRelayout(MyPositionDelegate oldDelegate) {
    return target != oldDelegate.target ||
        verticalOffset != oldDelegate.verticalOffset ||
        preferBelow != oldDelegate.preferBelow ||
        exactPosition != oldDelegate.exactPosition;
  }
}
