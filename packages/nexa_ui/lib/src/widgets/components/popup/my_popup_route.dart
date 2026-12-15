import 'dart:math';

import 'package:material_ui/material_ui.dart';

const Duration _bottomSheetEnterDuration = Duration(milliseconds: 250);
const Duration _bottomSheetExitDuration = Duration(milliseconds: 200);

/// The edge from which a [MySlidePopupRoute] slides in.
enum MySlideFrom {
  /// Slides down from the top.
  top,

  /// Slides in from the right.
  right,

  /// Slides in from the left.
  left,

  /// Slides up from the bottom.
  bottom,

  /// Scales up from the center.
  center,
}

/// A popup route whose page slides in from an edge of the screen (top,
/// bottom, left or right) or scales up from the center.
class MySlidePopupRoute<T> extends PopupRoute<T> {
  /// Creates a [MySlidePopupRoute] that shows the page built by [builder].
  MySlidePopupRoute({
    required this.builder,
    this.barrierLabel,
    this.modalBarrierColor = Colors.black54,
    this.isDismissible = true,
    this.modalBarrierFull = false,
    this.slideTransitionFrom = MySlideFrom.bottom,
    this.modalWidth,
    this.modalHeight,
    this.modalTop = 0,
    this.modalLeft = 0,
    this.open,
    this.opened,
    this.close,
    this.barrierClick,
    this.focusMove = false,
  });

  /// Builds the content of the popup page.
  final WidgetBuilder builder;

  /// Color of the barrier behind the popup; defaults to `Colors.black54`.
  ///
  /// It is only painted when [modalBarrierFull] is true, otherwise a mask of
  /// this color is faded in behind the popup instead.
  final Color? modalBarrierColor;

  /// Whether tapping the barrier dismisses the popup.
  final bool isDismissible;

  /// Whether the barrier covers the whole screen.
  ///
  /// When false, the barrier is laid out over the same area as the popup
  /// (see [modalTop], [modalLeft], [modalWidth] and [modalHeight]).
  final bool modalBarrierFull;

  /// The edge the popup slides in from.
  final MySlideFrom slideTransitionFrom;

  /// Width of the area the popup occupies; defaults to the screen width.
  final double? modalWidth;

  /// Height of the area the popup occupies; defaults to the screen height.
  final double? modalHeight;

  /// Distance in logical pixels from the top of the screen to the area the
  /// popup occupies.
  final double? modalTop;

  /// Distance in logical pixels from the left of the screen to the area the
  /// popup occupies.
  final double? modalLeft;

  /// Called when the route is pushed, before the transition starts.
  final VoidCallback? open;

  /// Called once the enter transition has completed.
  final VoidCallback? opened;

  /// Called when the route is popped.
  final VoidCallback? close;

  /// Mask click event, triggered only when [modalBarrierFull] is false
  final VoidCallback? barrierClick;

  /// Is there an input box that gets the focus and moves as a whole to avoid
  /// the input box being blocked?
  final bool focusMove;

  Color get _barrierColor => modalBarrierColor ?? Colors.black54;

  @override
  Duration get transitionDuration => _bottomSheetEnterDuration;

  @override
  Duration get reverseTransitionDuration => _bottomSheetExitDuration;

  @override
  bool get barrierDismissible => isDismissible;

  @override
  final String? barrierLabel;

  @override
  Color get barrierColor =>
      modalBarrierFull ? _barrierColor : Colors.transparent;

  var _focusY = 0.0;

  var _focusHeight = 0.0;

  var _lastBottom = 0.0;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final animValue = Easing.standardDecelerate.transform(animation.value);
    return Stack(
      children: [
        if (!modalBarrierFull)
          _getPositionWidget(
            context,
            // Not wrapped in IgnorePointer: the mask must receive taps so
            // barrierClick fires (the ModalRoute barrier never calls it).
            ColoredBox(
              color: _barrierColor.withAlpha(
                (animValue * (_barrierColor.a * 255.0).round()).toInt(),
              ),
              child: GestureDetector(
                onTap: () {
                  barrierClick?.call();
                  if (isDismissible) {
                    Navigator.pop(context);
                  }
                },
              ),
            ),
          ),
        _getPositionWidget(
          context,
          Align(
            alignment: slideTransitionFromToAlignment(slideTransitionFrom),
            child: slideTransitionFrom != MySlideFrom.center
                ? FractionalTranslation(
                    translation: _getOffset(animValue, slideTransitionFrom),
                    child: ClipRect(
                      clipper: _RectClipper(animValue, slideTransitionFrom),
                      child: child,
                    ),
                  )
                : Transform(
                    transform: Matrix4.diagonal3Values(animValue, animValue, 1),
                    alignment: Alignment.center,
                    child: child,
                  ),
          ),
        ),
      ],
    );
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return Material(
      color: Colors.transparent,
      // An inert focus node that marks this route's subtree, so focus changes
      // elsewhere are ignored by [focusMove].
      child: Focus(
        focusNode: _pageFocusNode,
        includeSemantics: false,
        child: builder(context),
      ),
    );
  }

  final FocusNode _pageFocusNode = FocusNode(
    debugLabel: 'MySlidePopupRoute page',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  TickerFuture didPush() {
    startFocusListener();
    open?.call();
    animation?.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        opened?.call();
      }
    });
    return super.didPush();
  }

  @override
  void dispose() {
    stopFocusListener();
    _pageFocusNode.dispose();
    super.dispose();
  }

  bool _listeningToFocus = false;

  /// Starts listening for focus changes so the popup can move out of the way
  /// of the focused input when [focusMove] is true.
  ///
  /// Does nothing when [focusMove] is false. Only focus changes inside this
  /// route's own subtree are tracked; [context] is unused and kept for
  /// compatibility.
  void startFocusListener([BuildContext? context]) {
    if (!focusMove || _listeningToFocus) return;
    _listeningToFocus = true;
    FocusManager.instance.addListener(_handleFocusChange);
  }

  /// Stops listening for the focus changes started by [startFocusListener].
  ///
  /// [context] is unused and kept for compatibility.
  void stopFocusListener([BuildContext? context]) {
    if (!_listeningToFocus) return;
    _listeningToFocus = false;
    FocusManager.instance.removeListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (!isActive) return;
    final focusNode = FocusManager.instance.primaryFocus;
    final focusContext = focusNode?.context;
    // Ignore focus outside this route (for example in a route below or a
    // dialog above it).
    if (focusNode == null ||
        focusContext == null ||
        !focusNode.ancestors.contains(_pageFocusNode)) {
      return;
    }
    final renderObject = focusContext.findRenderObject();
    if (renderObject is! RenderBox ||
        !renderObject.attached ||
        !renderObject.hasSize) {
      return;
    }
    final focusY = renderObject.localToGlobal(Offset.zero).dy;
    final focusHeight = renderObject.size.height;
    if (focusY == _focusY && focusHeight == _focusHeight) return;
    _focusY = focusY;
    _focusHeight = focusHeight;
    // Rebuild this route's transitions (which position the popup above the
    // keyboard) rather than whatever element happens to hold focus.
    changedInternalState();
  }

  @override
  bool didPop(T? result) {
    close?.call();
    return super.didPop(result);
  }

  Widget _getPositionWidget(BuildContext context, Widget child) {
    var bottom = 0.0;
    final mediaQuery = MediaQuery.of(context);
    if (slideTransitionFrom == MySlideFrom.bottom) {
      bottom = mediaQuery.viewInsets.bottom;
    } else {
      if ((_focusY + mediaQuery.viewInsets.bottom + _focusHeight) >
          mediaQuery.size.height) {
        bottom =
            -(mediaQuery.size.height -
                (_focusY + mediaQuery.viewInsets.bottom + _focusHeight + 10));
        _lastBottom = bottom;
      } else {
        if (_lastBottom > 0.0) {
          bottom = max(_lastBottom -= 5, 0).toDouble();
        }
      }
    }

    final screenSize = mediaQuery.size;
    final modalTop0 =
        (modalTop ?? 0).clamp(0, screenSize.height).toDouble() -
        (focusMove ? bottom : 0);
    final modalLeft0 = (modalLeft ?? 0).clamp(0, screenSize.width).toDouble();
    final modalHeight0 = (modalHeight ?? screenSize.height)
        .clamp(0, screenSize.height - modalTop0)
        .toDouble();
    final modalWidth0 = (modalWidth ?? screenSize.width)
        .clamp(0, screenSize.width - modalLeft0)
        .toDouble();

    return Positioned(
      top: modalTop0,
      bottom: screenSize.height - modalTop0 - modalHeight0,
      left: modalLeft0,
      right: screenSize.width - modalLeft0 - modalWidth0,
      child: child,
    );
  }

  Offset _getOffset(double animValue, MySlideFrom slideTransitionFrom) {
    switch (slideTransitionFrom) {
      case MySlideFrom.top:
        return Offset(0, animValue - 1);
      case MySlideFrom.right:
        return Offset(1 - animValue, 0);
      case MySlideFrom.left:
        return Offset(animValue - 1, 0);
      case MySlideFrom.bottom:
        return Offset(0, 1 - animValue);
      case MySlideFrom.center:
        return Offset.zero;
    }
  }
}

/// Returns the [Alignment] at which a popup that slides in from [from] is
/// placed.
Alignment slideTransitionFromToAlignment(MySlideFrom from) {
  switch (from) {
    case MySlideFrom.top:
      return Alignment.topCenter;
    case MySlideFrom.right:
      return Alignment.centerRight;
    case MySlideFrom.left:
      return Alignment.centerLeft;
    case MySlideFrom.bottom:
      return Alignment.bottomCenter;
    case MySlideFrom.center:
      return Alignment.center;
  }
}

class _RectClipper extends CustomClipper<Rect> {
  _RectClipper(this.animValue, this.slideTransitionFrom);

  final double animValue;
  final MySlideFrom slideTransitionFrom;

  @override
  Rect getClip(Size size) {
    switch (slideTransitionFrom) {
      case MySlideFrom.top:
        return Rect.fromLTWH(
          0,
          size.height * (1 - animValue),
          size.width,
          size.height,
        );
      case MySlideFrom.right:
        return Rect.fromLTWH(0, 0, size.width * animValue, size.height);
      case MySlideFrom.left:
        return Rect.fromLTWH(
          size.width * (1 - animValue),
          0,
          size.width,
          size.height,
        );
      case MySlideFrom.bottom:
        return Rect.fromLTWH(0, 0, size.width, size.height * animValue);
      case MySlideFrom.center:
        return Rect.fromLTWH(0, 0, size.width, size.height);
    }
  }

  @override
  bool shouldReclip(covariant CustomClipper<Rect> oldClipper) {
    return oldClipper != this;
  }
}
