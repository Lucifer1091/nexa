part of 'my_toast.dart';

class _MyToastImpl {
  const _MyToastImpl._();

  /// The toasts currently shown, kept per [OverlayState] so that a torn-down
  /// overlay (and every entry in it) can be garbage collected with its list.
  static final Expando<List<_ActiveToastOverlay>> _activeToastsByOverlay =
      Expando<List<_ActiveToastOverlay>>('activeToasts');
  static const double _stackGap = 14;
  static const double _expandedStackGap = 10;
  static const double _stackScaleStep = .03;
  static const double _minStackScale = .82;
  static const double _estimatedToastHeight = 72;

  static List<_ActiveToastOverlay> _activeToasts(OverlayState overlayState) =>
      _activeToastsByOverlay[overlayState] ??= <_ActiveToastOverlay>[];

  static int _activeToastCount(OverlayState overlayState) =>
      _activeToastsByOverlay[overlayState]?.length ?? 0;

  static OverlayState? _resolveOverlayState({
    BuildContext? context,
    OverlayState? overlayState,
  }) {
    if (overlayState?.mounted ?? false) return overlayState;

    if (context?.mounted != true) return null;

    final BuildContext safeContext = context!;
    final OverlayState? navigatorOverlay = Navigator.maybeOf(
      safeContext,
      rootNavigator: true,
    )?.overlay;
    if (navigatorOverlay?.mounted ?? false) return navigatorOverlay;

    final OverlayState? contextOverlay = Overlay.maybeOf(
      safeContext,
      rootOverlay: true,
    );
    if (contextOverlay?.mounted ?? false) return contextOverlay;

    return null;
  }

  static List<_ActiveToastOverlay> _alignedToasts(_ActiveToastOverlay toast) {
    return _activeToasts(toast.overlayState)
        .where((other) => other.alignment == toast.alignment)
        .toList();
  }

  static _ToastStackTransform _resolveStackTransform(
    _ActiveToastOverlay toast,
  ) {
    final alignedToasts = _alignedToasts(toast);
    final int toastIndex = alignedToasts.indexOf(toast);
    if (toastIndex == -1) return const _ToastStackTransform();

    final bool isExpanded = _isStackExpanded(alignedToasts);
    final double direction = toast.alignment.y < 0 ? 1 : -1;
    final double offsetY =
        direction *
        (isExpanded
            ? _resolveExpandedOffset(alignedToasts, toastIndex)
            : _resolveCollapsedOffset(alignedToasts.length, toastIndex));
    final double scale = isExpanded
        ? 1
        : (1 - ((alignedToasts.length - toastIndex - 1) * _stackScaleStep))
              .clamp(_minStackScale, 1)
              .toDouble();

    return _ToastStackTransform(offsetY: offsetY, scale: scale);
  }

  static double _resolveCollapsedOffset(int totalToasts, int toastIndex) {
    final int indexFromLast = totalToasts - toastIndex - 1;
    return indexFromLast * _stackGap;
  }

  static double _resolveExpandedOffset(
    List<_ActiveToastOverlay> alignedToasts,
    int toastIndex,
  ) {
    double offset = 0;
    for (int index = toastIndex + 1; index < alignedToasts.length; index++) {
      final toast = alignedToasts[index];
      final double toastHeight = toast.height > 0
          ? toast.height
          : _estimatedToastHeight;
      offset += toastHeight + _expandedStackGap;
    }
    return offset;
  }

  static bool _isStackExpanded(List<_ActiveToastOverlay> alignedToasts) {
    return alignedToasts.any(
      (toast) => toast.expandOnHover && toast.isHovering,
    );
  }

  static void _rebuildAlignedToasts(_ActiveToastOverlay toast) {
    for (final other in _alignedToasts(toast)) {
      if (other.overlayEntry.mounted) other.overlayEntry.markNeedsBuild();
    }
  }

  static void _updateToastHover(_ActiveToastOverlay toast, bool isHovering) {
    if (toast.isHovering == isHovering) return;

    toast.isHovering = isHovering;
    _rebuildAlignedToasts(toast);
  }

  static void _updateToastHeight(_ActiveToastOverlay toast, double height) {
    final double nextHeight = height <= 0 ? 0 : height;
    if ((toast.height - nextHeight).abs() < .5) return;

    toast.height = nextHeight;
    if (_isStackExpanded(_alignedToasts(toast))) _rebuildAlignedToasts(toast);
  }

  static ToastController _showToast({
    required Alignment alignment,
    required bool expandOnHover,
    required Widget Function({
      required ToastController controller,
      required _ActiveToastOverlay toast,
    })
    builder,
    BuildContext? context,
    OverlayState? overlayState,
    void Function()? onDisposed,
  }) {
    final OverlayState? resolvedOverlayState = _resolveOverlayState(
      context: context,
      overlayState: overlayState,
    );

    if (resolvedOverlayState == null) return ToastController.empty();

    final CapturedThemes? capturedThemes = (context?.mounted ?? false)
        ? InheritedTheme.capture(
            from: context!,
            to: resolvedOverlayState.context,
          )
        : null;

    final String toastId = MyGuid.uuid();
    late final OverlayEntry overlayEntry;
    late final _ActiveToastOverlay activeToast;
    var closed = false;

    final toastController = ToastController(
      id: toastId,
      close: () {
        if (closed) return;
        // Remove and dispose exactly once, even when the Overlay was torn
        // down first (the entry is then unmounted but still owned by us).
        closed = true;
        overlayEntry
          ..remove()
          ..dispose();

        final toasts = _activeToastsByOverlay[resolvedOverlayState];
        if (toasts != null && toasts.remove(activeToast)) {
          if (toasts.isEmpty) {
            _activeToastsByOverlay[resolvedOverlayState] = null;
          } else if (resolvedOverlayState.mounted) {
            _rebuildAlignedToasts(activeToast);
          }
        }
        onDisposed?.call();
      },
    );

    overlayEntry = OverlayEntry(
      builder: (overlayContext) {
        Widget child = builder(controller: toastController, toast: activeToast);

        if (capturedThemes != null) {
          child = capturedThemes.wrap(child);
        }

        return _ToastEntryLifecycle(
          // The toast widget can be disposed without close() running, when
          // the Overlay itself is torn down before the toast times out.
          // Release the entry then instead of keeping it registered forever.
          onDisposed: () {
            if (!closed && !resolvedOverlayState.mounted) {
              toastController.close();
            }
          },
          child: child,
        );
      },
    );

    activeToast = _ActiveToastOverlay(
      alignment: alignment,
      overlayState: resolvedOverlayState,
      overlayEntry: overlayEntry,
      expandOnHover: expandOnHover,
    );
    _activeToasts(resolvedOverlayState).add(activeToast);

    resolvedOverlayState.insert(overlayEntry);
    _rebuildAlignedToasts(activeToast);

    return toastController;
  }

  /// If [overlayState] is provided, then [context] will not be used.
  static ToastController slide({
    required Widget title,
    BuildContext? context,
    OverlayState? overlayState,
    Widget? leading,
    Widget? trailing,
    SlidingToastSetting toastSetting = const SlidingToastSetting(),
    ToastStyle toastStyle = const ToastStyle(),
    void Function()? onDisposed,
    void Function()? onTapped,
  }) {
    return _showToast(
      context: context,
      overlayState: overlayState,
      alignment: toastSetting.toastAlignment,
      expandOnHover: toastSetting.expandOnHover,
      onDisposed: onDisposed,
      builder: ({required controller, required toast}) {
        final stackTransform = _resolveStackTransform(toast);
        return ToastSlider(
          toastController: controller,
          leading: leading,
          title: title,
          trailing: trailing,
          toastSetting: toastSetting,
          toastStyle: toastStyle,
          stackOffsetY: stackTransform.offsetY,
          stackScale: stackTransform.scale,
          onHeightChanged: (height) => _updateToastHeight(toast, height),
          onHoverChanged: (isHovering) => _updateToastHover(toast, isHovering),
          onTapped: onTapped,
        );
      },
    );
  }
}

class _ActiveToastOverlay {
  _ActiveToastOverlay({
    required this.alignment,
    required this.overlayState,
    required this.overlayEntry,
    required this.expandOnHover,
  });

  final Alignment alignment;
  final OverlayState overlayState;
  final OverlayEntry overlayEntry;
  final bool expandOnHover;
  bool isHovering = false;
  double height = 0;
}

class _ToastStackTransform {
  const _ToastStackTransform({this.offsetY = 0, this.scale = 1});

  final double offsetY;
  final double scale;
}

/// Calls [onDisposed] after the frame in which this widget is disposed, so
/// the caller can check whether the surrounding Overlay is gone as well.
class _ToastEntryLifecycle extends StatefulWidget {
  const _ToastEntryLifecycle({required this.onDisposed, required this.child});

  final VoidCallback onDisposed;
  final Widget child;

  @override
  State<_ToastEntryLifecycle> createState() => _ToastEntryLifecycleState();
}

class _ToastEntryLifecycleState extends State<_ToastEntryLifecycle> {
  @override
  void dispose() {
    final VoidCallback onDisposed = widget.onDisposed;
    SchedulerBinding.instance
      ..addPostFrameCallback(
        (_) => onDisposed(),
        debugLabel: 'MyToast.releaseEntry',
      )
      ..ensureVisualUpdate();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
