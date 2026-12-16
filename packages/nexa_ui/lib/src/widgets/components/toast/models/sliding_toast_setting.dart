import 'package:material_ui/material_ui.dart';

import '../enums/toast_position.dart';

/// The settings of the sliding animation and the behavior of a toast.
///
/// Pass it to `MyToast.show` or configure it for the whole app with
/// `MyToast.init`.
class MySlidingToastSetting {
  /// Creates a [MySlidingToastSetting].
  ///
  /// The [animationDuration] and [displayDuration] must not be zero.
  const MySlidingToastSetting({
    this.maxWidth,
    this.maxHeight,
    this.curve = Curves.easeOutCubic,
    this.animationDuration = const Duration(milliseconds: 500),
    this.displayDuration = const Duration(seconds: 3),
    this.showReverseAnimation = true,
    this.showProgressBar = true,
    this.progressBarHeight = 3,
    this.disableMultiTapping = false,
    this.pauseOnHover = false,
    this.dismissible = true,
    this.expandOnHover = false,
    this.toastStartPosition = MyToastPosition.bottom,
    this.toastAlignment = Alignment.bottomCenter,
    this.padding = const EdgeInsets.all(10),
    this.maxVisible = defaultMaxVisible,
  }) : assert(
         maxVisible == null || maxVisible > 0,
         'maxVisible must be null or greater than zero.',
       ),
       assert(
         !identical(animationDuration, Duration.zero),
         'animationDuration must be greater than zero.',
       ),
       assert(
         !identical(displayDuration, Duration.zero),
         'displayDuration must be greater than zero.',
       );

  /// The maximum width of the toast in logical pixels.
  ///
  /// Defaults to 320 when null.
  final double? maxWidth;

  /// The maximum height of the toast in logical pixels.
  ///
  /// Defaults to 40% of the screen height when null.
  final double? maxHeight;

  /// The curve of the sliding animation.
  ///
  /// Defaults to [Curves.easeOutCubic].
  final Curve curve;

  /// How long the sliding animation takes.
  ///
  /// Defaults to 500 milliseconds.
  final Duration animationDuration;

  /// How long the toast is displayed after the sliding animation has finished.
  ///
  /// Defaults to 3 seconds.
  final Duration displayDuration;

  /// Whether the toast slides back out when it is dismissed after its display
  /// duration.
  ///
  /// Defaults to true.
  final bool showReverseAnimation;

  /// The height of the progress bar in logical pixels.
  ///
  /// The value is clamped between 2 and 8. Defaults to 3.
  final double progressBarHeight;

  /// Whether a progress bar shows the time that is left until the toast is
  /// dismissed.
  ///
  /// Defaults to true.
  final bool showProgressBar;

  /// Whether the tap callback is called only for the first tap on the toast.
  ///
  /// Defaults to false.
  final bool disableMultiTapping;

  /// Whether the dismissal timer is paused while the pointer hovers over the
  /// toast.
  ///
  /// Defaults to false.
  final bool pauseOnHover;

  /// Whether the toast can be dismissed with a swipe gesture.
  ///
  /// Defaults to true.
  final bool dismissible;

  /// Whether the whole toast stack expands while the pointer hovers over this
  /// toast.
  ///
  /// Defaults to false.
  final bool expandOnHover;

  /// The edge the toast slides in from.
  ///
  /// Defaults to [MyToastPosition.bottom].
  final MyToastPosition toastStartPosition;

  /// The alignment on the screen where the toast comes to rest.
  ///
  /// It should match [toastStartPosition], for example a top center
  /// alignment for a toast that slides in from the top. Defaults to
  /// [Alignment.bottomCenter].
  ///
  /// An [AlignmentDirectional] is resolved against the ambient
  /// [Directionality], so `AlignmentDirectional.centerEnd` pairs with
  /// [MyToastPosition.end] in either reading direction.
  final AlignmentGeometry toastAlignment;

  /// The padding around the toast.
  ///
  /// Choose it to match [toastStartPosition] and [toastAlignment]. Defaults to
  /// 10 pixels on all sides.
  final EdgeInsetsGeometry padding;

  /// The default of [maxVisible].
  static const int defaultMaxVisible = 5;

  /// The most toasts that stay on screen at [toastAlignment] once this toast
  /// is shown.
  ///
  /// When showing this toast makes the stack at the same alignment (in the
  /// same overlay) longer than this, the oldest toasts of that stack are
  /// closed right away, as if their handle was closed. Null means no limit.
  /// Defaults to [defaultMaxVisible] (5). Must be null or greater than zero.
  final int? maxVisible;

  /// Returns a copy of this setting with the given fields replaced.
  MySlidingToastSetting copyWith({
    double? maxWidth,
    double? maxHeight,
    Curve? curve,
    Duration? animationDuration,
    Duration? displayDuration,
    bool? showReverseAnimation,
    double? progressBarHeight,
    bool? showProgressBar,
    bool? disableMultiTapping,
    bool? pauseOnHover,
    bool? dismissible,
    bool? expandOnHover,
    MyToastPosition? toastStartPosition,
    AlignmentGeometry? toastAlignment,
    EdgeInsetsGeometry? padding,
    int? maxVisible,
  }) {
    return MySlidingToastSetting(
      maxWidth: maxWidth ?? this.maxWidth,
      maxHeight: maxHeight ?? this.maxHeight,
      curve: curve ?? this.curve,
      animationDuration: animationDuration ?? this.animationDuration,
      displayDuration: displayDuration ?? this.displayDuration,
      showReverseAnimation: showReverseAnimation ?? this.showReverseAnimation,
      progressBarHeight: progressBarHeight ?? this.progressBarHeight,
      showProgressBar: showProgressBar ?? this.showProgressBar,
      disableMultiTapping: disableMultiTapping ?? this.disableMultiTapping,
      pauseOnHover: pauseOnHover ?? this.pauseOnHover,
      dismissible: dismissible ?? this.dismissible,
      expandOnHover: expandOnHover ?? this.expandOnHover,
      toastStartPosition: toastStartPosition ?? this.toastStartPosition,
      toastAlignment: toastAlignment ?? this.toastAlignment,
      padding: padding ?? this.padding,
      maxVisible: maxVisible ?? this.maxVisible,
    );
  }
}
