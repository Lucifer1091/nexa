import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'a11y.dart';

/// Defines which gestures switch the hover state of a [MyGestureDetector] on
/// and off on devices without a mouse.
@immutable
class MyHoverStrategies {
  /// Creates [MyHoverStrategies] from the [hover] and [unhover] gesture sets.
  const MyHoverStrategies({this.hover = const {}, this.unhover = const {}});

  /// The gestures that report a hover state of true.
  final Set<MyHoverStrategy> hover;

  /// The gestures that report a hover state of false.
  final Set<MyHoverStrategy> unhover;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is MyHoverStrategies &&
        setEquals(other.hover, hover) &&
        setEquals(other.unhover, unhover);
  }

  @override
  int get hashCode => hover.hashCode ^ unhover.hashCode;

  /// Returns a copy with the given sets replaced.
  MyHoverStrategies copyWith({
    Set<MyHoverStrategy>? hover,
    Set<MyHoverStrategy>? unhover,
  }) {
    return MyHoverStrategies(
      hover: hover ?? this.hover,
      unhover: unhover ?? this.unhover,
    );
  }
}

/// A gesture event that can change the hover state in [MyHoverStrategies].
enum MyHoverStrategy {
  /// A tap pointer going down.
  onTapDown,

  /// A tap pointer being released.
  onTapUp,

  /// A tap being cancelled.
  onTapCancel,

  /// A long press starting.
  onLongPressStart,

  /// A long press being cancelled.
  onLongPressCancel,

  /// A long press being released.
  onLongPressUp,

  /// A pointer going down that may become a long press.
  onLongPressDown,

  /// A long press ending.
  onLongPressEnd,

  /// A double tap pointer going down.
  onDoubleTapDown,

  /// A double tap being cancelled.
  onDoubleTapCancel,

  /// A force press starting.
  onForcePressStart,

  /// A force press ending.
  onForcePressEnd,
}

/// A special [GestureDetector] that handles the hovering state of the [child]
/// on devices where the hover is not supported (eg mobile) with the help of
/// [hoverStrategies].
///
/// If the device supports mouse, the [hoverStrategies] will be ignored and
/// [MouseRegion] will be used instead.
///
/// ## Accessibility
///
/// A plain detector is reachable by screen readers (its tap is exposed as a
/// semantics action) but not by the keyboard. Set [focusable] to make it take
/// keyboard focus, show a focus ring and call [onTap] on Enter or Space
/// ([ActivateIntent]). Set [semanticsButton] and [semanticsLabel] to describe
/// it to assistive technology when [child] does not already.
class MyGestureDetector extends StatelessWidget {
  /// Creates a [MyGestureDetector].
  const MyGestureDetector({
    this.child,
    super.key,
    this.cursor = SystemMouseCursors.click,
    this.hoverStrategies,
    this.behavior,
    this.onHover,
    this.onTap,
    this.onTapDown,
    this.onTapUp,
    this.onTapCancel,
    this.onSecondaryTap,
    this.onSecondaryTapDown,
    this.onSecondaryTapUp,
    this.onSecondaryTapCancel,
    this.onLongPress,
    this.onLongPressStart,
    this.onLongPressCancel,
    this.onLongPressMoveUpdate,
    this.onLongPressUp,
    this.onLongPressDown,
    this.onLongPressEnd,
    this.onDoubleTap,
    this.onDoubleTapDown,
    this.onDoubleTapCancel,
    this.longPressDuration,
    this.supportedDevices,
    this.onForcePressStart,
    this.onForcePressPeak,
    this.onForcePressUpdate,
    this.onForcePressEnd,
    this.forceStartPressure = 0.4,
    this.forcePeakPressure = 0.85,
    this.excludeFromSemantics = false,
    this.focusable = false,
    this.focusNode,
    this.autofocus = false,
    this.onFocusChange,
    this.showFocusRing = true,
    this.focusRingBorderRadius,
    this.semanticsButton = false,
    this.semanticsLabel,
  });

  /// Whether the detector takes keyboard focus while [onTap] is set.
  ///
  /// When true, Enter and Space (the platform [ActivateIntent] shortcuts) call
  /// [onTap], and a focus ring is painted around [child] while focus came from
  /// the keyboard (see [showFocusRing]). Defaults to false, so existing
  /// detectors used inside other focusable widgets do not add a tab stop.
  final bool focusable;

  /// The focus node used when [focusable] is true.
  ///
  /// When null, the detector creates and disposes its own.
  final FocusNode? focusNode;

  /// Whether to request focus when first built, if [focusable] is true.
  final bool autofocus;

  /// Called with true when the detector gains focus and false when it loses
  /// it. Only used when [focusable] is true.
  final ValueChanged<bool>? onFocusChange;

  /// Whether to paint a focus ring around [child] while it has keyboard
  /// focus. Only used when [focusable] is true. The ring follows the theme's
  /// `enableFocusOutline` setting.
  final bool showFocusRing;

  /// The corner radius of the focus ring. Defaults to a small rounding.
  final BorderRadiusGeometry? focusRingBorderRadius;

  /// Whether to mark [child] as a button for assistive technology.
  ///
  /// The button is reported disabled while [onTap] is null.
  final bool semanticsButton;

  /// A label read by screen readers for the tappable area, for example when
  /// [child] is only an icon. Null keeps the child's own semantics.
  final String? semanticsLabel;

  /// The gestures that set the hover state on devices without a mouse.
  ///
  /// When null, a tap or long press going down hovers and releasing or
  /// cancelling it unhovers. Ignored on platforms that support a mouse.
  final MyHoverStrategies? hoverStrategies;

  /// Called with true when the pointer enters (or a hover strategy hovers) and
  /// with false when it leaves (or a strategy unhovers).
  final ValueChanged<bool>? onHover;

  /// The mouse cursor shown while a pointer hovers over [child].
  final MouseCursor cursor;

  /// The widget below this detector in the tree.
  final Widget? child;

  /// Called when a tap with a primary button has occurred.
  final VoidCallback? onTap;

  /// Called when a pointer that might cause a tap has contacted the screen.
  final ValueChanged<TapDownDetails>? onTapDown;

  /// Called when a pointer that triggers a tap has stopped contacting the
  /// screen.
  final ValueChanged<TapUpDetails>? onTapUp;

  /// Called when the pointer that previously triggered [onTapDown] will not end
  /// up causing a tap.
  final VoidCallback? onTapCancel;

  /// Called when a tap with a secondary button has occurred.
  final VoidCallback? onSecondaryTap;

  /// Called when a pointer that might cause a secondary tap has contacted the
  /// screen.
  final ValueChanged<TapDownDetails>? onSecondaryTapDown;

  /// Called when a pointer that triggers a secondary tap has stopped contacting
  /// the screen.
  final ValueChanged<TapUpDetails>? onSecondaryTapUp;

  /// Called when the pointer that previously triggered [onSecondaryTapDown]
  /// will not end up causing a tap.
  final VoidCallback? onSecondaryTapCancel;

  /// Called when a long press gesture with a primary button has been
  /// recognized.
  final VoidCallback? onLongPress;

  /// Called when a long press gesture with a primary button has been
  /// recognized, with the position of the press.
  final ValueChanged<LongPressStartDetails>? onLongPressStart;

  /// Called when the pointer that previously triggered [onLongPressDown] will
  /// not end up causing a long press.
  final VoidCallback? onLongPressCancel;

  /// Called when the pointer is released after a long press with a primary
  /// button.
  final VoidCallback? onLongPressUp;

  /// Called when the pointer moves after a long press has been recognized.
  final ValueChanged<LongPressMoveUpdateDetails>? onLongPressMoveUpdate;

  /// Called when a pointer that might cause a long press has contacted the
  /// screen.
  final ValueChanged<LongPressDownDetails>? onLongPressDown;

  /// Called when the pointer stops contacting the screen after a long press,
  /// with the position and velocity.
  final ValueChanged<LongPressEndDetails>? onLongPressEnd;

  /// Called when the user taps the screen at the same location twice in quick
  /// succession.
  final VoidCallback? onDoubleTap;

  /// Called when a pointer that might cause a double tap has contacted the
  /// screen.
  final ValueChanged<TapDownDetails>? onDoubleTapDown;

  /// Called when the pointer that previously triggered [onDoubleTapDown] will
  /// not end up causing a double tap.
  final VoidCallback? onDoubleTapCancel;

  /// The time a pointer must stay down to count as a long press.
  ///
  /// Defaults to [kLongPressTimeout] when null.
  final Duration? longPressDuration;

  /// The kind of devices that are allowed to be recognized.
  ///
  /// If set to null, events from all device types will be recognized. Defaults
  /// to null.
  final Set<PointerDeviceKind>? supportedDevices;

  /// The pointer is in contact with the screen and has pressed with sufficient
  /// force to initiate a force press. The amount of force is at least
  /// [ForcePressGestureRecognizer.startPressure].
  ///
  /// This callback will only be fired on devices with pressure
  /// detecting screens.
  final GestureForcePressStartCallback? onForcePressStart;

  /// The pointer is in contact with the screen and has pressed with the maximum
  /// force. The amount of force is at least
  /// [ForcePressGestureRecognizer.peakPressure].
  ///
  /// This callback will only be fired on devices with pressure
  /// detecting screens.
  final GestureForcePressPeakCallback? onForcePressPeak;

  /// A pointer is in contact with the screen, has previously passed the
  /// [ForcePressGestureRecognizer.startPressure] and is either moving on the
  /// plane of the screen, pressing the screen with varying forces or both
  /// simultaneously.
  ///
  /// This callback will only be fired on devices with pressure
  /// detecting screens.
  final GestureForcePressUpdateCallback? onForcePressUpdate;

  /// The pointer tracked by [onForcePressStart] is no longer in contact with
  /// the screen.
  ///
  /// This callback will only be fired on devices with pressure
  /// detecting screens.
  final GestureForcePressEndCallback? onForcePressEnd;

  /// The pressure, from 0 to 1, at which a force press starts.
  final double forceStartPressure;

  /// The pressure, from 0 to 1, at which a force press peaks.
  final double forcePeakPressure;

  /// How this detector behaves during hit testing.
  ///
  /// When null, [RawGestureDetector] chooses based on [child].
  final HitTestBehavior? behavior;

  /// Whether to exclude these gestures from the semantics tree. For
  /// example, the long-press gesture for showing a tooltip is
  /// excluded because the tooltip itself is included in the semantics
  /// tree directly and so having a gesture to show it would result in
  /// duplication of information.
  final bool excludeFromSemantics;

  // See https://github.com/nank1ro/flutter-shadcn-ui/issues/319
  /// Maps a screen [globalPosition] into the coordinate space of the nearest
  /// [Navigator]'s [Overlay] when that navigator is nested.
  ///
  /// Every position-carrying callback of [MyGestureDetector] ([onTapDown],
  /// [onTapUp], [onSecondaryTapDown], [onSecondaryTapUp], [onDoubleTapDown],
  /// [onLongPressDown], [onLongPressStart], [onLongPressEnd]) receives details
  /// whose `globalPosition` went through this method:
  ///
  /// * inside a nested navigator (e.g. a shell route next to a side bar) it is
  ///   **local to that navigator's overlay**, not a screen position;
  /// * otherwise it is the unchanged screen (global) position.
  ///
  /// `localPosition` is never changed and is always local to this detector.
  /// To obtain a real screen position regardless of nesting, convert
  /// `localPosition` with the detector's [RenderBox.localToGlobal].
  ///
  /// The mapping uses [RenderBox.globalToLocal] of the overlay, so it also
  /// accounts for transforms (scale, rotation) between the screen and the
  /// overlay.
  Offset overlayLocalPosition(BuildContext context, Offset globalPosition) {
    // Get the root navigator's overlay (screen coordinates)
    final rootNavigator = Navigator.maybeOf(context, rootNavigator: true);
    final rootOverlay = rootNavigator?.overlay;
    if (rootOverlay == null) return globalPosition;

    // Get the shell navigator's overlay (nearest Navigator)
    final shellNavigator = Navigator.maybeOf(context);
    final shellOverlay = shellNavigator?.overlay;
    if (shellOverlay == null || shellOverlay == rootOverlay) {
      return globalPosition;
    }

    final shellRenderObject = shellOverlay.context.findRenderObject();
    if (shellRenderObject is! RenderBox || !shellRenderObject.attached) {
      return globalPosition;
    }

    return shellRenderObject.globalToLocal(globalPosition);
  }

  MyHoverStrategies _hoverStrategies() {
    return const MyHoverStrategies(
      hover: {
        MyHoverStrategy.onTapDown,
        MyHoverStrategy.onLongPressDown,
        MyHoverStrategy.onLongPressStart,
      },
      unhover: {
        MyHoverStrategy.onTapUp,
        MyHoverStrategy.onTapCancel,
        MyHoverStrategy.onLongPressUp,
        MyHoverStrategy.onLongPressEnd,
        MyHoverStrategy.onLongPressCancel,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final supportsMouse = switch (Theme.of(context).platform) {
      TargetPlatform.android ||
      TargetPlatform.iOS ||
      TargetPlatform.fuchsia => false,
      TargetPlatform.windows ||
      TargetPlatform.macOS ||
      TargetPlatform.linux => true,
    };

    final effectiveHoverStrategies = hoverStrategies ?? _hoverStrategies();

    final gestures = <Type, GestureRecognizerFactory>{};
    final gestureSettings = MediaQuery.maybeGestureSettingsOf(context);

    void setHover(MyHoverStrategy strategy) {
      // If the device supports mouse, we don't need to use any hover strategy.
      if (supportsMouse) return;

      if (effectiveHoverStrategies.hover.contains(strategy)) {
        onHover?.call(true);
      } else if (effectiveHoverStrategies.unhover.contains(strategy)) {
        onHover?.call(false);
      }
    }

    void effectiveOnTapDown(TapDownDetails d) {
      setHover(MyHoverStrategy.onTapDown);
      final overlayPosition = overlayLocalPosition(context, d.globalPosition);
      onTapDown?.call(d.copyWith(globalPosition: overlayPosition));
    }

    void effectiveOnSecondaryTapDown(TapDownDetails d) {
      final overlayPosition = overlayLocalPosition(context, d.globalPosition);
      onSecondaryTapDown?.call(d.copyWith(globalPosition: overlayPosition));
    }

    void effectiveOnSecondaryTapUp(TapUpDetails d) {
      final overlayPosition = overlayLocalPosition(context, d.globalPosition);
      onSecondaryTapUp?.call(d.copyWith(globalPosition: overlayPosition));
    }

    void effectiveOnSecondaryTapCancel() {
      onSecondaryTapCancel?.call();
    }

    void effectiveOnSecondaryTap() {
      onSecondaryTap?.call();
    }

    void effectiveOnTapUp(TapUpDetails d) {
      setHover(MyHoverStrategy.onTapUp);
      final overlayPosition = overlayLocalPosition(context, d.globalPosition);
      onTapUp?.call(d.copyWith(globalPosition: overlayPosition));
    }

    void effectiveOnTapCancel() {
      setHover(MyHoverStrategy.onTapCancel);
      onTapCancel?.call();
    }

    void effectiveOnDoubleTapDown(TapDownDetails d) {
      setHover(MyHoverStrategy.onDoubleTapDown);
      final overlayPosition = overlayLocalPosition(context, d.globalPosition);
      onDoubleTapDown?.call(d.copyWith(globalPosition: overlayPosition));
    }

    void effectiveOnDoubleTapCancel() {
      setHover(MyHoverStrategy.onDoubleTapCancel);
      onDoubleTapCancel?.call();
    }

    void effectiveOnLongPressStart(LongPressStartDetails d) {
      setHover(MyHoverStrategy.onLongPressStart);
      final overlayPosition = overlayLocalPosition(context, d.globalPosition);
      onLongPressStart?.call(d.copyWith(globalPosition: overlayPosition));
    }

    void effectiveOnLongPressCancel() {
      setHover(MyHoverStrategy.onLongPressCancel);
      onLongPressCancel?.call();
    }

    void effectiveOnLongPressUp() {
      setHover(MyHoverStrategy.onLongPressUp);
      onLongPressUp?.call();
    }

    void effectiveOnLongPressDown(LongPressDownDetails d) {
      setHover(MyHoverStrategy.onLongPressDown);
      final overlayPosition = overlayLocalPosition(context, d.globalPosition);
      onLongPressDown?.call(d.copyWith(globalPosition: overlayPosition));
    }

    void effectiveOnLongPressEnd(LongPressEndDetails d) {
      setHover(MyHoverStrategy.onLongPressEnd);
      final overlayPosition = overlayLocalPosition(context, d.globalPosition);
      onLongPressEnd?.call(d.copyWith(globalPosition: overlayPosition));
    }

    // Only join the gesture arena for taps when a tap callback is set;
    // otherwise a detector used just for hover / long press would win taps
    // meant for an ancestor InkWell or GestureDetector.
    final hasPrimaryTap =
        onTap != null ||
        onTapDown != null ||
        onTapUp != null ||
        onTapCancel != null;
    final hasSecondaryTap =
        onSecondaryTap != null ||
        onSecondaryTapDown != null ||
        onSecondaryTapUp != null ||
        onSecondaryTapCancel != null;
    if (hasPrimaryTap || hasSecondaryTap) {
      gestures[TapGestureRecognizer] =
          GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
            () => TapGestureRecognizer(
              debugOwner: this,
              supportedDevices: supportedDevices,
            ),
            (TapGestureRecognizer instance) {
              instance
                ..onTapDown = hasPrimaryTap ? effectiveOnTapDown : null
                ..onTapUp = hasPrimaryTap ? effectiveOnTapUp : null
                ..onTap = onTap
                ..onTapCancel = hasPrimaryTap ? effectiveOnTapCancel : null
                ..onSecondaryTapDown = hasSecondaryTap
                    ? effectiveOnSecondaryTapDown
                    : null
                ..onSecondaryTapUp = hasSecondaryTap
                    ? effectiveOnSecondaryTapUp
                    : null
                ..onSecondaryTap = hasSecondaryTap
                    ? effectiveOnSecondaryTap
                    : null
                ..onSecondaryTapCancel = hasSecondaryTap
                    ? effectiveOnSecondaryTapCancel
                    : null
                ..gestureSettings = gestureSettings
                ..supportedDevices = supportedDevices;
            },
          );
    }

    if (onDoubleTap != null ||
        onDoubleTapDown != null ||
        onDoubleTapCancel != null) {
      gestures[DoubleTapGestureRecognizer] =
          GestureRecognizerFactoryWithHandlers<DoubleTapGestureRecognizer>(
            () => DoubleTapGestureRecognizer(
              debugOwner: this,
              supportedDevices: supportedDevices,
            ),
            (DoubleTapGestureRecognizer instance) {
              instance
                ..onDoubleTapDown = effectiveOnDoubleTapDown
                ..onDoubleTap = onDoubleTap
                ..onDoubleTapCancel = effectiveOnDoubleTapCancel
                ..gestureSettings = gestureSettings
                ..supportedDevices = supportedDevices;
            },
          );
    }

    if (onLongPressDown != null ||
        onLongPressCancel != null ||
        onLongPress != null ||
        onLongPressStart != null ||
        onLongPressMoveUpdate != null ||
        onLongPressUp != null ||
        onLongPressEnd != null) {
      gestures[LongPressGestureRecognizer] =
          GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
            () => LongPressGestureRecognizer(
              duration: longPressDuration ?? kLongPressTimeout,
              debugOwner: this,
              supportedDevices: supportedDevices,
            ),
            (LongPressGestureRecognizer instance) {
              instance
                ..onLongPressDown = effectiveOnLongPressDown
                ..onLongPressCancel = effectiveOnLongPressCancel
                ..onLongPress = onLongPress
                ..onLongPressStart = effectiveOnLongPressStart
                ..onLongPressMoveUpdate = onLongPressMoveUpdate
                ..onLongPressUp = effectiveOnLongPressUp
                ..onLongPressEnd = effectiveOnLongPressEnd
                ..gestureSettings = gestureSettings
                ..supportedDevices = supportedDevices;
            },
          );
    }

    if (onForcePressStart != null ||
        onForcePressPeak != null ||
        onForcePressUpdate != null ||
        onForcePressEnd != null) {
      gestures[ForcePressGestureRecognizer] =
          GestureRecognizerFactoryWithHandlers<ForcePressGestureRecognizer>(
            () => ForcePressGestureRecognizer(
              debugOwner: this,
              supportedDevices: supportedDevices,
              startPressure: forceStartPressure,
              peakPressure: forcePeakPressure,
            ),
            (ForcePressGestureRecognizer instance) {
              instance
                ..onStart = onForcePressStart
                ..onPeak = onForcePressPeak
                ..onUpdate = onForcePressUpdate
                ..onEnd = onForcePressEnd
                ..gestureSettings = gestureSettings
                ..supportedDevices = supportedDevices;
            },
          );
    }

    Widget result = RawGestureDetector(
      gestures: gestures,
      behavior: behavior,
      excludeFromSemantics: excludeFromSemantics,
      child: child,
    );

    if (focusable) {
      result = _MyGestureFocus(
        enabled: onTap != null,
        onActivate: onTap,
        focusNode: focusNode,
        autofocus: autofocus,
        onFocusChange: onFocusChange,
        showFocusRing: showFocusRing,
        focusRingBorderRadius: focusRingBorderRadius,
        child: result,
      );
    }

    if (semanticsButton || semanticsLabel != null) {
      result = Semantics(
        button: semanticsButton ? true : null,
        enabled: semanticsButton ? onTap != null : null,
        label: semanticsLabel,
        child: result,
      );
    }

    return MouseRegion(
      cursor: cursor,
      onEnter: (_) {
        onHover?.call(true);
      },
      onExit: (_) {
        onHover?.call(false);
      },
      child: result,
    );
  }
}

/// Adds keyboard focus, Enter/Space activation and a focus ring to a
/// [MyGestureDetector] whose `focusable` is true.
class _MyGestureFocus extends StatefulWidget {
  const _MyGestureFocus({
    required this.enabled,
    required this.onActivate,
    required this.focusNode,
    required this.autofocus,
    required this.onFocusChange,
    required this.showFocusRing,
    required this.focusRingBorderRadius,
    required this.child,
  });

  final bool enabled;
  final VoidCallback? onActivate;
  final FocusNode? focusNode;
  final bool autofocus;
  final ValueChanged<bool>? onFocusChange;
  final bool showFocusRing;
  final BorderRadiusGeometry? focusRingBorderRadius;
  final Widget child;

  @override
  State<_MyGestureFocus> createState() => _MyGestureFocusState();
}

class _MyGestureFocusState extends State<_MyGestureFocus> {
  bool _showRing = false;

  @override
  Widget build(BuildContext context) {
    return FocusableActionDetector(
      enabled: widget.enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      onFocusChange: widget.onFocusChange,
      onShowFocusHighlight: (value) {
        if (value != _showRing) setState(() => _showRing = value);
      },
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onActivate?.call();
            return null;
          },
        ),
      },
      child: MyFocusRing(
        visible: widget.showFocusRing && _showRing && widget.enabled,
        borderRadius: widget.focusRingBorderRadius,
        child: widget.child,
      ),
    );
  }
}

/// Adds [copyWith] to [TapDownDetails].
extension MyTapDownDetailsExtension on TapDownDetails {
  /// Returns a copy of these details with the given fields replaced.
  TapDownDetails copyWith({
    Offset? globalPosition,
    Offset? localPosition,
    PointerDeviceKind? kind,
  }) {
    return TapDownDetails(
      globalPosition: globalPosition ?? this.globalPosition,
      localPosition: localPosition ?? this.localPosition,
      kind: kind ?? this.kind,
    );
  }
}

/// Adds [copyWith] to [TapUpDetails].
extension MyTapUpDetailsExtension on TapUpDetails {
  /// Returns a copy of these details with the given fields replaced.
  TapUpDetails copyWith({
    Offset? globalPosition,
    Offset? localPosition,
    PointerDeviceKind? kind,
  }) {
    return TapUpDetails(
      globalPosition: globalPosition ?? this.globalPosition,
      localPosition: localPosition ?? this.localPosition,
      kind: kind ?? this.kind,
    );
  }
}

/// Adds [copyWith] to [LongPressStartDetails].
extension MyLongPressStartDetailsExtension on LongPressStartDetails {
  /// Returns a copy of these details with the given fields replaced.
  LongPressStartDetails copyWith({
    Offset? globalPosition,
    Offset? localPosition,
  }) {
    return LongPressStartDetails(
      globalPosition: globalPosition ?? this.globalPosition,
      localPosition: localPosition ?? this.localPosition,
    );
  }
}

/// Adds [copyWith] to [LongPressMoveUpdateDetails].
extension MyLongPressMoveUpdateDetailsExtension on LongPressMoveUpdateDetails {
  /// Returns a copy of these details with the given fields replaced.
  LongPressMoveUpdateDetails copyWith({
    Offset? globalPosition,
    Offset? localPosition,
    Offset? offsetFromOrigin,
    Offset? localOffsetFromOrigin,
  }) {
    return LongPressMoveUpdateDetails(
      globalPosition: globalPosition ?? this.globalPosition,
      localPosition: localPosition ?? this.localPosition,
      offsetFromOrigin: offsetFromOrigin ?? this.offsetFromOrigin,
      localOffsetFromOrigin:
          localOffsetFromOrigin ?? this.localOffsetFromOrigin,
    );
  }
}

/// Adds [copyWith] to [LongPressEndDetails].
extension MyLongPressEndDetailsExtension on LongPressEndDetails {
  /// Returns a copy of these details with the given fields replaced.
  LongPressEndDetails copyWith({
    Velocity? velocity,
    Offset? globalPosition,
    Offset? localPosition,
  }) {
    return LongPressEndDetails(
      velocity: velocity ?? this.velocity,
      globalPosition: globalPosition ?? this.globalPosition,
      localPosition: localPosition ?? this.localPosition,
    );
  }
}

/// Adds [copyWith] to [LongPressDownDetails].
extension MyLongPressDownDetailsExtension on LongPressDownDetails {
  /// Returns a copy of these details with the given fields replaced.
  LongPressDownDetails copyWith({
    Offset? globalPosition,
    Offset? localPosition,
    PointerDeviceKind? kind,
  }) {
    return LongPressDownDetails(
      globalPosition: globalPosition ?? this.globalPosition,
      localPosition: localPosition ?? this.localPosition,
      kind: kind ?? this.kind,
    );
  }
}
