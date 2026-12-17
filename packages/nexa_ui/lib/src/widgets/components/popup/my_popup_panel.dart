import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../text/my_text.dart';

/// Signature of the tap callbacks used by the popup panels.
typedef MyPopupClick = VoidCallback;

abstract class _MyPopupBasePanel extends StatefulWidget {
  const _MyPopupBasePanel({
    required this.child,
    super.key,
    this.title,
    this.titleColor,
    this.backgroundColor,
    this.radius,
    this.draggable = false,
    this.maxHeightRatio = 0.9,
    this.minHeightRatio = 0.3,
  });

  final Widget child;

  final String? title;

  final Color? titleColor;

  final Color? backgroundColor;

  final double? radius;

  final bool draggable;

  final double maxHeightRatio;

  final double minHeightRatio;

  @override
  State<_MyPopupBasePanel> createState();
}

abstract class _MyPopupBaseState<T extends _MyPopupBasePanel> extends State<T>
    with SingleTickerProviderStateMixin {
  final GlobalKey _childKey = GlobalKey();
  static const _dragHandleHeight = 24.0;
  static const _headerHeight = 58.0;

  /// The height of the drag handle: [_dragHandleHeight] when the panel is
  /// draggable (and the handle is shown), else 0.
  double get _shownDragHandleHeight => widget.draggable ? _dragHandleHeight : 0;

  /// The height of the header below the drag handle, so that the handle and
  /// the header together are [_headerHeight] tall.
  double get _headerBoxHeight => _headerHeight - _shownDragHandleHeight;

  late AnimationController _controller;
  double _maxHeight = 0;
  double _minHeight = 0;
  double _currentHeight = 0;
  bool _isFullscreen = false;
  bool _isAnimating = false;
  bool _isDragging = false;
  // The sizes seen by the last _measureChildHeight, to measure only on change.
  double? _measuredChildHeight;
  double? _measuredScreenHeight;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    )..addListener(_updateHeight);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureChildHeight());
  }

  @override
  void didUpdateWidget(T oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.maxHeightRatio != widget.maxHeightRatio ||
        oldWidget.minHeightRatio != widget.minHeightRatio ||
        oldWidget.draggable != widget.draggable) {
      // Force the next measurement to recompute the bounds.
      _measuredChildHeight = null;
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_updateHeight)
      ..dispose();
    super.dispose();
  }

  /// Measures the content and, when its height or the screen height changed
  /// since the last measurement, updates the height bounds and resets the
  /// panel to the content height.
  ///
  /// The bounds are [_MyPopupBasePanel.minHeightRatio] and
  /// [_MyPopupBasePanel.maxHeightRatio] of the screen height, with the upper
  /// bound capped by the content height. Measuring again with unchanged sizes
  /// does nothing, so a height set by dragging, snapping or toggling full
  /// screen is kept until the content (or the screen) actually changes size.
  void _measureChildHeight() {
    final context = _childKey.currentContext;
    if (context == null) return;
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.hasSize) return;

    final screenHeight = MediaQuery.of(context).size.height;
    final childHeight = renderBox.size.height;
    if (childHeight == _measuredChildHeight &&
        screenHeight == _measuredScreenHeight) {
      return;
    }
    _measuredChildHeight = childHeight;
    _measuredScreenHeight = screenHeight;

    // The drag handle and the header box together are _headerHeight tall;
    // the handle takes its share only when it is shown.
    final baseHeight = _shownDragHandleHeight + _headerBoxHeight + childHeight;

    // Content height and proportion constraints.
    _maxHeight = min(baseHeight, screenHeight * widget.maxHeightRatio);
    _minHeight = max(baseHeight * 0.5, screenHeight * widget.minHeightRatio);
    if (_minHeight > _maxHeight) {
      _minHeight = _maxHeight;
    }
    _isFullscreen = false;

    final previousHeight = _currentHeight;
    _currentHeight = baseHeight.clamp(_minHeight, _maxHeight);
    // Keep the animation controller in sync. Setting its value notifies (and
    // rebuilds), so only set it when it changes.
    final value =
        ((_currentHeight - _minHeight) / max(_maxHeight - _minHeight, 0.1))
            .clamp(0.0, 1.0);
    if (value != _controller.value) {
      _controller.value = value;
    } else if (previousHeight != _currentHeight) {
      setState(() {});
    }
  }

  void _updateHeight() => setState(() {
    _currentHeight = _minHeight + (_maxHeight - _minHeight) * _controller.value;
  });

  void _toggleFullscreen(bool fullscreen) {
    if (_isAnimating || _isFullscreen == fullscreen) return;

    setState(() {
      _isFullscreen = fullscreen;
      _maxHeight = fullscreen
          ? MediaQuery.of(context).size.height
          : MediaQuery.of(context).size.height * widget.maxHeightRatio;
    });

    unawaited(
      _controller.animateTo(
        fullscreen ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 350),
        curve: Curves.fastOutSlowIn,
      ),
    );
  }

  void _animateTo(double height) {
    if (_isAnimating) return;
    _isAnimating = true;

    final value = (height - _minHeight) / (_maxHeight - _minHeight);
    unawaited(
      _controller
          .animateTo(
            value.clamp(0.0, 1.0),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutBack,
          )
          .whenComplete(() => _isAnimating = false),
    );
  }

  Widget _buildDragHandle() {
    if (!widget.draggable) return const SizedBox.shrink();

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // Decorative for screen readers: the content and the header actions
      // are reachable without dragging.
      excludeFromSemantics: true,
      onVerticalDragUpdate: _handleDragUpdate,
      onVerticalDragEnd: _handleDragEnd,
      onDoubleTap: () => _toggleFullscreen(!_isFullscreen),
      child: Container(
        height: _dragHandleHeight,
        alignment: Alignment.center,
        child: Container(
          width: 48,
          height: 4,
          decoration: BoxDecoration(
            color: MyColors.neutral.shade200,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Follow content size changes (this does nothing while the measured
      // sizes are unchanged, so a dragged height sticks). Not while dragging.
      if (mounted && !_isDragging) {
        _measureChildHeight();
      }
    });

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => RepaintBoundary(
        child: Container(
          height: _currentHeight,
          decoration: BoxDecoration(
            color: widget.backgroundColor ?? Colors.white,
            borderRadius: _isFullscreen
                ? null
                : BorderRadius.vertical(
                    top: Radius.circular(widget.radius ?? 12),
                  ),
          ),
          child: Column(
            children: [
              _buildDragHandle(),
              buildHeader(context),
              // The content keeps its natural height (so it can be
              // measured) and is clipped, not overflowed, while the panel is
              // dragged smaller than it.
              Flexible(
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: _buildContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() => NotificationListener<ScrollNotification>(
    onNotification: (notification) {
      // Only the content's own vertical scrollable resizes the panel, not a
      // nested one or a horizontal carousel.
      if (notification.depth != 0 ||
          notification.metrics.axis != Axis.vertical) {
        return false;
      }
      if (notification is ScrollUpdateNotification) {
        final metrics = notification.metrics;
        if ((metrics.pixels <= 0 ||
                metrics.pixels >= metrics.maxScrollExtent) &&
            notification.dragDetails != null) {
          _handleDragUpdate(notification.dragDetails!);
        }
      } else if (notification is ScrollEndNotification) {
        // The drag handle's end callback never runs for a content drag, so
        // end the drag here; otherwise the content is never measured again.
        _isDragging = false;
      }
      return false;
    },
    child: Container(key: _childKey, child: widget.child),
  );

  @protected
  void _handleDragUpdate(DragUpdateDetails details);

  @protected
  void _handleDragEnd(DragEndDetails details);

  @protected
  Widget buildHeader(BuildContext context);

  void _baseHandleDragUpdate(DragUpdateDetails details) {
    _isDragging = true;
    if (_isAnimating || !widget.draggable) return;

    final newHeight = _currentHeight - details.primaryDelta! * 1.2;
    _currentHeight = newHeight.clamp(_minHeight, _maxHeight);
    _controller.value =
        (_currentHeight - _minHeight) / (_maxHeight - _minHeight);
  }

  void _baseHandleDragEnd(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond.dy;
    // A downward fling (positive velocity) predicts a smaller panel.
    final predictedHeight = _currentHeight - velocity * 0.15;

    if (predictedHeight > _maxHeight * 0.7 || velocity < -800) {
      _animateTo(_maxHeight);
    } else if (predictedHeight < _minHeight * 1.3 || velocity > 800) {
      _animateTo(_minHeight);
    }
    _isDragging = false;
  }
}

/// Bottom floating panel with a close button in the top end corner
///
/// The panel is as tall as its content, capped by `maxHeightRatio` of the
/// screen height. When `draggable` is true it can be dragged between
/// `minHeightRatio` of the screen height (or half the content height, if
/// larger) and that cap, and double-tapped to expand to full screen. A dragged
/// height is kept until the content or the screen changes size, which resets
/// the panel to the content height.
class MyPopupBottomDisplayPanel extends _MyPopupBasePanel {
  /// Creates a [MyPopupBottomDisplayPanel] showing [child] under a header.
  ///
  /// The header shows `title` and, unless [hideClose] is true, a close button.
  const MyPopupBottomDisplayPanel({
    required super.child,
    super.key,
    super.title,
    super.titleColor,
    this.titleFontSize,
    this.titleAtStart = false,
    this.hideClose = false,
    this.closeColor,
    this.closeSize,
    this.closeClick,
    super.backgroundColor,
    super.radius,
    super.draggable,
    super.maxHeightRatio,
    super.minHeightRatio,
  });

  /// Font size of the title; falls back to the theme's `titleLarge` size.
  final double? titleFontSize;

  /// Whether the title is aligned to the reading start (the left in a
  /// left-to-right layout) instead of centered.
  final bool titleAtStart;

  /// Whether the close button in the top end corner (the upper right in a
  /// left-to-right layout) is hidden.
  final bool hideClose;

  /// Color of the close icon; defaults to the icon theme color.
  final Color? closeColor;

  /// Size of the close icon; defaults to the icon theme size.
  final double? closeSize;

  /// Called when the close button is tapped.
  ///
  /// The panel does not pop itself, so this callback must close the popup.
  final MyPopupClick? closeClick;

  @override
  State<MyPopupBottomDisplayPanel> createState() =>
      _MyPopupBottomDisplayPanelState();
}

class _MyPopupBottomDisplayPanelState
    extends _MyPopupBaseState<MyPopupBottomDisplayPanel> {
  @override
  Widget buildHeader(BuildContext context) {
    Widget header = Container(
      alignment: widget.titleAtStart
          ? AlignmentDirectional.centerStart
          : Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: _PopupTitle(
        title: widget.title,
        child: MyText(
          widget.title ?? '',
          textColor: widget.titleColor ?? MyColors.neutral.shade900,
          style: context.textTheme.titleLarge.copyWith(
            fontSize: widget.titleFontSize,
          ),
          fontWeight: FontWeight.w700,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );

    if (!widget.hideClose) {
      header = Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(
              end: 40,
              start: widget.titleAtStart ? 0 : 40,
            ),
            child: header,
          ),
          PositionedDirectional(
            end: 0,
            child: IconButton(
              icon: Icon(
                Icons.close_rounded,
                semanticLabel: MaterialLocalizations.of(context)
                    .closeButtonTooltip,
                color: widget.closeColor,
                size: widget.closeSize,
              ),
              onPressed: widget.closeClick,
            ),
          ),
        ],
      );
    }

    return SizedBox(height: _headerBoxHeight, child: header);
  }

  @override
  void _handleDragUpdate(DragUpdateDetails details) {
    super._baseHandleDragUpdate(details);

    final progress = (_currentHeight - _minHeight) / (_maxHeight - _minHeight);
    if (progress > 0.85 && !_isFullscreen) {
      _toggleFullscreen(true);
    } else if (progress < 0.75 && _isFullscreen) {
      _toggleFullscreen(false);
    }
  }

  @override
  void _handleDragEnd(DragEndDetails details) =>
      super._baseHandleDragEnd(details);
}

/// A bottom panel with a cancel action at the reading start, a confirm action
/// at the reading end and a title in between.
///
/// In a left-to-right layout the leading action is on the left; under a
/// right-to-left [Directionality] the two actions swap sides.
///
/// The panel is as tall as its content, capped by `maxHeightRatio` of the
/// screen height. When `draggable` is true it can be dragged between
/// `minHeightRatio` of the screen height (or half the content height, if
/// larger) and that cap, and double-tapped to expand to full screen. A dragged
/// height is kept until the content or the screen changes size, which resets
/// the panel to the content height.
class MyPopupBottomConfirmPanel extends _MyPopupBasePanel {
  /// Creates a [MyPopupBottomConfirmPanel] showing [child] under a header.
  const MyPopupBottomConfirmPanel({
    required super.child,
    super.key,
    super.title,
    super.titleColor,
    this.leadingText,
    this.leadingTextColor,
    this.leadingClick,
    this.trailingText,
    this.trailingTextColor,
    this.trailingClick,
    this.titleFontSize,
    this.leadingTextFontSize,
    this.trailingTextFontSize,
    super.backgroundColor,
    super.radius,
    super.draggable,
    super.maxHeightRatio,
    super.minHeightRatio,
  });

  /// Font size of the title; falls back to the theme's `titleLarge` size.
  final double? titleFontSize;

  /// Label of the leading (reading-start) button; defaults to
  /// [MyTranslations.cancel].
  final String? leadingText;

  /// Font size of the leading button label; defaults to the `bodyLarge` size.
  final double? leadingTextFontSize;

  /// Color of the leading button label; defaults to a dark neutral color.
  final Color? leadingTextColor;

  /// Called when the leading button is tapped.
  ///
  /// The panel does not pop itself, so this callback must close the popup.
  final MyPopupClick? leadingClick;

  /// Label of the trailing (reading-end) button; defaults to
  /// [MyTranslations.confirm].
  final String? trailingText;

  /// Font size of the trailing button label; defaults to the `titleMedium`
  /// size.
  final double? trailingTextFontSize;

  /// Color of the trailing button label; defaults to a blue.
  final Color? trailingTextColor;

  /// Called when the trailing button is tapped.
  ///
  /// The panel does not pop itself, so this callback must close the popup.
  final MyPopupClick? trailingClick;

  @override
  State<MyPopupBottomConfirmPanel> createState() =>
      _MyPopupBottomConfirmPanelState();
}

class _MyPopupBottomConfirmPanelState
    extends _MyPopupBaseState<MyPopupBottomConfirmPanel> {
  @override
  Widget buildHeader(BuildContext context) {
    return SizedBox(
      height: _headerBoxHeight,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildActionButton(
            text: widget.leadingText ?? MyTranslations.of(context).cancel,
            color: widget.leadingTextColor ?? MyColors.neutral.shade800,
            onTap: widget.leadingClick,
            leading: true,
          ),
          Expanded(
            child: Center(
              child: _PopupTitle(
                title: widget.title,
                child: MyText(
                  widget.title ?? '',
                  textColor: widget.titleColor ?? MyColors.neutral.shade900,
                  style: context.textTheme.titleLarge.copyWith(
                    fontSize: widget.titleFontSize,
                  ),
                  fontWeight: FontWeight.w700,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          _buildActionButton(
            text: widget.trailingText ?? MyTranslations.of(context).confirm,
            color: widget.trailingTextColor ?? MyColors.blue.shade600,
            onTap: widget.trailingClick,
            leading: false,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String text,
    required Color color,
    required VoidCallback? onTap,
    required bool leading,
  }) => Semantics(
    button: true,
    child: InkWell(
      onTap: onTap,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      child: Container(
        // A tap target of at least 48 by 48 logical pixels.
        constraints: const BoxConstraints(
          minWidth: kMinInteractiveDimension,
          minHeight: kMinInteractiveDimension,
        ),
        alignment: Alignment.center,
        padding: EdgeInsetsDirectional.only(
          start: leading ? 16 : 0,
          end: leading ? 0 : 16,
        ),
        child: MyText(
          text,
          textColor: color,
          style:
              (leading
                      ? context.textTheme.bodyLarge
                      : context.textTheme.titleMedium)
                  .copyWith(
                    color: color,
                    fontSize: leading
                        ? widget.leadingTextFontSize ??
                              context.textTheme.bodyLarge.fontSize
                        : widget.trailingTextFontSize ??
                              context.textTheme.titleMedium.fontSize,
                  ),
          fontWeight: leading ? FontWeight.w400 : FontWeight.w600,
        ),
      ),
    ),
  );

  @override
  void _handleDragUpdate(DragUpdateDetails details) {
    super._baseHandleDragUpdate(details);

    const threshold = 0.15;
    final progress = (_currentHeight - _minHeight) / (_maxHeight - _minHeight);
    if (progress > (1 - threshold) && !_isFullscreen) {
      _toggleFullscreen(true);
    } else if (progress < threshold && _isFullscreen) {
      _toggleFullscreen(false);
    }
  }

  @override
  void _handleDragEnd(DragEndDetails details) =>
      super._baseHandleDragEnd(details);
}

/// A rounded panel with a close button, meant to be shown in the middle of
/// the screen.
///
/// By default the close button overlays the top end corner of [child] (the
/// upper right in a left-to-right layout, the upper left in right-to-left). With
/// [closeUnderBottom] it is placed below the panel instead.
class MyPopupCenterPanel extends StatelessWidget {
  /// Creates a [MyPopupCenterPanel] around [child].
  const MyPopupCenterPanel({
    required this.child,
    super.key,
    this.closeUnderBottom = false,
    this.closeColor,
    this.closeClick,
    this.backgroundColor,
    this.radius,
    this.closeSize,
  });

  /// The content of the panel.
  final Widget child;

  /// Whether the close button is placed below the panel instead of over its
  /// top end corner.
  final bool closeUnderBottom;

  /// Color of the close icon.
  ///
  /// Defaults to the icon theme color, or to white when [closeUnderBottom] is
  /// true.
  final Color? closeColor;

  /// Size of the close icon; defaults to the icon theme size.
  final double? closeSize;

  /// Called when the close button is tapped.
  ///
  /// The panel does not pop itself, so this callback must close the popup.
  final MyPopupClick? closeClick;

  /// Background color of the panel; defaults to white.
  final Color? backgroundColor;

  /// Corner radius of the panel; defaults to 12.
  final double? radius;

  @override
  Widget build(BuildContext context) {
    if (closeUnderBottom) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 40),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              color: backgroundColor ?? Colors.white,
              borderRadius: BorderRadius.circular(radius ?? 12),
            ),
            child: child,
          ),
          IconButton(
            icon: Icon(
              Icons.cancel_outlined,
              semanticLabel: MaterialLocalizations.of(context)
                  .closeButtonTooltip,
              color: closeColor ?? Colors.white,
              size: closeSize,
            ),
            onPressed: closeClick,
          ),
        ],
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white,
        borderRadius: BorderRadius.circular(radius ?? 12),
      ),
      child: Stack(
        children: [
          child,
          PositionedDirectional(
            top: 8,
            end: 8,
            child: IconButton(
              icon: Icon(
                Icons.close_rounded,
                semanticLabel: MaterialLocalizations.of(context)
                    .closeButtonTooltip,
                color: closeColor,
                size: closeSize,
              ),
              onPressed: closeClick,
            ),
          ),
        ],
      ),
    );
  }
}

/// The title of a popup panel: a heading that also names the popup route for
/// screen readers. An empty title is hidden from them.
class _PopupTitle extends StatelessWidget {
  const _PopupTitle({required this.title, required this.child});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final String? title = this.title;
    if (title == null || title.isEmpty) return ExcludeSemantics(child: child);
    return Semantics(
      header: true,
      namesRoute: true,
      container: true,
      child: child,
    );
  }
}
