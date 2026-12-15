import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// A registry that tracks [MyMouseAreaRenderBox]es so they can be treated as
/// one
/// hover region.
abstract class MyMouseAreaRegistry {
  /// Register the given [MyMouseAreaRenderBox] with the registry.
  void registerMouseArea(MyMouseAreaRenderBox region);

  /// Unregister the given [MyMouseAreaRenderBox] with the registry.
  void unregisterMouseArea(MyMouseAreaRenderBox region);

  /// Allows finding of the nearest [MyMouseAreaRegistry], such as a
  /// [MouseAreaSurfaceRenderBox].
  static MyMouseAreaRegistry? maybeOf(BuildContext context) {
    return context.findAncestorRenderObjectOfType<MouseAreaSurfaceRenderBox>();
  }

  /// Allows finding of the nearest [MyMouseAreaRegistry], such as a
  /// [MouseAreaSurfaceRenderBox].
  ///
  /// Will throw if a [MyMouseAreaRegistry] isn't found.
  static MyMouseAreaRegistry of(BuildContext context) {
    final registry = maybeOf(context);
    assert(() {
      if (registry == null) {
        throw FlutterError('''
MouseRegionRegistry.of() was called with a context that does not contain a MouseRegionSurface widget.\n
  No MouseRegionSurface widget ancestor could be found starting from the context that was passed to 
  MouseRegionRegistry.of().\n
  The context used was:\n
    $context
''');
      }
      return true;
    }(), '');
    return registry!;
  }
}

/// The render box that dispatches enter and exit events to the registered
/// [MyMouseAreaRenderBox]es below it.
///
/// Regions in the same group are treated as a single region. Each region is
/// told only about transitions: `onEnter` when a pointer starts being over it
/// (or its group), `onExit` when it stops, including when the pointer leaves
/// the surface altogether.
class MouseAreaSurfaceRenderBox extends RenderProxyBoxWithHitTestBehavior
    implements MyMouseAreaRegistry, MouseTrackerAnnotation {
  final Expando<BoxHitTestResult> _cachedResults = Expando<BoxHitTestResult>();
  final Set<MyMouseAreaRenderBox> _registeredRegions = <MyMouseAreaRenderBox>{};
  final Map<Object?, Set<MyMouseAreaRenderBox>> _groupIdToRegions =
      <Object?, Set<MyMouseAreaRenderBox>>{};

  /// The regions each pointer device is currently inside of.
  final Map<int, Set<MyMouseAreaRenderBox>> _insideByDevice = {};

  bool _validForMouseTracker = false;

  @override
  MouseCursor get cursor => MouseCursor.defer;

  @override
  PointerEnterEventListener? get onEnter => null;

  /// Called by the mouse tracker when a pointer leaves the surface: exits
  /// every region the pointer was inside of.
  @override
  PointerExitEventListener? get onExit => _handleSurfaceExit;

  @override
  bool get validForMouseTracker => _validForMouseTracker;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _validForMouseTracker = true;
  }

  @override
  void detach() {
    _validForMouseTracker = false;
    _insideByDevice.clear();
    super.detach();
  }

  void _handleSurfaceExit(PointerExitEvent event) {
    final inside = _insideByDevice.remove(event.device);
    if (inside == null) return;
    for (final region in inside) {
      if (_registeredRegions.contains(region)) region.onExit?.call(event);
    }
  }

  @override
  void handleEvent(PointerEvent event, HitTestEntry entry) {
    assert(debugHandleEvent(event, entry), '');
    assert(() {
      for (final region in _registeredRegions) {
        if (!region.enabled) {
          return false;
        }
      }
      return true;
    }(), 'A MouseAreaRegion was registered when it was disabled.');

    final result = _cachedResults[entry];

    if (result == null) {
      return;
    }

    final previous = _insideByDevice[event.device] ?? const {};
    if (_registeredRegions.isEmpty && previous.isEmpty) {
      return;
    }

    final hitRegions = _getRegionsHit(
      _registeredRegions,
      result.path,
    ).cast<MyMouseAreaRenderBox>().toSet();

    final insideRegions = <MyMouseAreaRenderBox>{
      for (final MyMouseAreaRenderBox region in hitRegions)
        if (region.groupId == null)
          region
        // Adding all grouped regions, so they act as a single region.
        else
          ..._groupIdToRegions[region.groupId]!,
    };

    if (insideRegions.isEmpty) {
      _insideByDevice.remove(event.device);
    } else {
      _insideByDevice[event.device] = insideRegions;
    }

    // Only transitions are reported. Regions that were unregistered (disposed
    // or disabled) since the last event are dropped silently.
    PointerExitEvent? exitEvent;
    for (final region in previous) {
      if (insideRegions.contains(region)) continue;
      if (!_registeredRegions.contains(region)) continue;
      region.onExit?.call(exitEvent ??= PointerExitEvent.fromMouseEvent(event));
    }
    PointerEnterEvent? enterEvent;
    for (final region in insideRegions) {
      if (previous.contains(region)) continue;
      region.onEnter?.call(
        enterEvent ??= PointerEnterEvent.fromMouseEvent(event),
      );
    }
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) {
      return false;
    }

    final hitTarget =
        hitTestChildren(result, position: position) || hitTestSelf(position);

    if (hitTarget) {
      final entry = BoxHitTestEntry(this, position);
      _cachedResults[entry] = result;
      result.add(entry);
    }

    return hitTarget;
  }

  @override
  void registerMouseArea(MyMouseAreaRenderBox region) {
    assert(!_registeredRegions.contains(region), '');
    _registeredRegions.add(region);
    if (region.groupId != null) {
      _groupIdToRegions[region.groupId] ??= <MyMouseAreaRenderBox>{};
      _groupIdToRegions[region.groupId]!.add(region);
    }
  }

  @override
  void unregisterMouseArea(MyMouseAreaRenderBox region) {
    assert(_registeredRegions.contains(region), '');
    _registeredRegions.remove(region);
    if (region.groupId != null) {
      assert(_groupIdToRegions.containsKey(region.groupId), '');
      _groupIdToRegions[region.groupId]!.remove(region);
      if (_groupIdToRegions[region.groupId]!.isEmpty) {
        _groupIdToRegions.remove(region.groupId);
      }
    }
  }

  // Returns the registered regions that are in the hit path.
  Set<HitTestTarget> _getRegionsHit(
    Set<MyMouseAreaRenderBox> detectors,
    Iterable<HitTestEntry> hitTestPath,
  ) {
    return <HitTestTarget>{
      for (final HitTestEntry<HitTestTarget> entry in hitTestPath)
        if (entry.target case final HitTestTarget target)
          if (_registeredRegions.contains(target)) target,
    };
  }
}

/// A region that reports pointer enter and exit events, optionally grouped
/// with other regions.
///
/// It must be below a surface that implements [MyMouseAreaRegistry] to be
/// notified.
class MyMouseArea extends SingleChildRenderObjectWidget {
  /// Creates a const [MyMouseArea].
  ///
  /// The [child] argument is required.
  const MyMouseArea({
    super.key,
    super.child,
    this.enabled = true,
    this.behavior = HitTestBehavior.deferToChild,
    this.groupId,
    this.onEnter,
    this.onExit,
    this.cursor = MouseCursor.defer,
    String? debugLabel,
  }) : debugLabel = kReleaseMode ? null : debugLabel;

  /// Whether or not this [MyMouseArea] is enabled as part of the composite
  /// region.
  final bool enabled;

  /// How to behave during hit testing when deciding how the hit test propagates
  /// to children and whether to consider targets behind this [MyMouseArea].
  ///
  /// Defaults to [HitTestBehavior.deferToChild].
  ///
  /// See [HitTestBehavior] for the allowed values and their meanings.
  final HitTestBehavior behavior;

  /// {@template MyMouseArea.groupId}
  /// An optional group ID that groups [MyMouseArea]s together so that they
  /// operate as one region. If any member of a group is hit by a particular
  /// hover, then all members will have their `onEnter` or `onExit` called.
  ///
  /// If the group id is null, then only this region is hit tested.
  /// {@endtemplate}
  final Object? groupId;

  /// Triggered when a pointer enters the region.
  final PointerEnterEventListener? onEnter;

  /// Triggered when a pointer exits the region.
  final PointerExitEventListener? onExit;

  /// The mouse cursor for mouse pointers that are hovering over the region.
  ///
  /// When a mouse enters the region, its cursor will be changed to the [cursor]
  /// When the mouse leaves the region, the cursor will be decided by the region
  /// found at the new location.
  ///
  /// The [cursor] defaults to [MouseCursor.defer], deferring the choice of
  /// cursor to the next region behind it in hit-test order.
  final MouseCursor cursor;

  /// An optional debug label to help with debugging in debug mode.
  ///
  /// Will be null in release mode.
  final String? debugLabel;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return MyMouseAreaRenderBox(
      registry: MyMouseAreaRegistry.maybeOf(context),
      enabled: enabled,
      behavior: behavior,
      groupId: groupId,
      debugLabel: debugLabel,
      onEnter: onEnter,
      onExit: onExit,
      cursor: cursor,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'DISABLED',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<HitTestBehavior>(
          'behavior',
          behavior,
          defaultValue: HitTestBehavior.deferToChild,
        ),
      )
      ..add(
        DiagnosticsProperty<Object?>(
          'debugLabel',
          debugLabel,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Object?>('groupId', groupId, defaultValue: null),
      );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant MyMouseAreaRenderBox renderObject,
  ) {
    renderObject
      ..registry = MyMouseAreaRegistry.maybeOf(context)
      ..enabled = enabled
      ..behavior = behavior
      ..groupId = groupId
      ..onEnter = onEnter
      ..onExit = onExit
      ..cursor = cursor;
    if (!kReleaseMode) {
      renderObject.debugLabel = debugLabel;
    }
  }
}

/// The render box of a [MyMouseArea].
class MyMouseAreaRenderBox extends RenderProxyBoxWithHitTestBehavior {
  /// Creates a [MyMouseAreaRenderBox].
  MyMouseAreaRenderBox({
    this.onEnter,
    this.onExit,
    this._registry,
    this._enabled = true,
    super.behavior = HitTestBehavior.deferToChild,
    this._validForMouseTracker = true,
    this._groupId,
    String? debugLabel,
    this._cursor = MouseCursor.defer,
  }) : debugLabel = kReleaseMode ? null : debugLabel;

  bool _isRegistered = false;

  /// A label used in debug builds. Will be null in release builds.
  String? debugLabel;

  bool _enabled;

  Object? _groupId;
  MyMouseAreaRegistry? _registry;
  bool _validForMouseTracker;

  MouseCursor _cursor;

  /// Called when a pointer enters the region or any region of its group.
  PointerEnterEventListener? onEnter;

  /// Called when a pointer leaves the region and all regions of its group.
  PointerExitEventListener? onExit;

  /// The mouse cursor shown over the region.
  ///
  /// [MouseCursor.defer] leaves the choice to the regions behind it.
  MouseCursor get cursor => _cursor;
  set cursor(MouseCursor value) {
    if (_cursor != value) {
      _cursor = value;
      _cursorAnnotation.cursor = value;
      // A repaint is needed in order to trigger a device update of
      // [MouseTracker] so that this new value can be found.
      markNeedsPaint();
    }
  }

  /// Carries [cursor] to the [MouseTracker]. A separate object, so the
  /// tracker does not call [onEnter] and [onExit] itself: those follow the
  /// group semantics of the surface.
  late final _cursorAnnotation = _MouseAreaCursorAnnotation(this, _cursor);

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final hit = super.hitTest(result, position: position);
    if (hit && _cursor != MouseCursor.defer) {
      result.add(HitTestEntry(_cursorAnnotation));
    }
    return hit;
  }

  /// Whether or not this region should participate in the composite region.
  bool get enabled => _enabled;

  set enabled(bool value) {
    if (_enabled != value) {
      _enabled = value;
      markNeedsLayout();
    }
  }

  /// An optional group ID that groups [MyMouseAreaRenderBox]s together so
  /// that they operate as one region. If any member of a group is hit by a
  /// particular hover, then all members will have their
  /// [onEnter] or [onExit] called.
  ///
  /// If the group id is null, then only this region is hit tested.
  Object? get groupId => _groupId;

  set groupId(Object? value) {
    if (_groupId != value) {
      // If the group changes, we need to unregister and re-register under the
      // new group. The re-registration happens automatically in layout().
      if (_isRegistered) {
        _registry!.unregisterMouseArea(this);
        _isRegistered = false;
      }
      _groupId = value;
      markNeedsLayout();
    }
  }

  /// The registry that this [MyMouseAreaRenderBox] should register with.
  ///
  /// If the [registry] is null, then this region will not be registered
  /// anywhere, and will not do any tap detection.
  ///
  /// A [MouseAreaSurfaceRenderBox] is a [MyMouseAreaRegistry].
  MyMouseAreaRegistry? get registry => _registry;

  set registry(MyMouseAreaRegistry? value) {
    if (_registry != value) {
      if (_isRegistered) {
        _registry!.unregisterMouseArea(this);
        _isRegistered = false;
      }
      _registry = value;
      markNeedsLayout();
    }
  }

  /// Whether this region is valid for the mouse tracker.
  bool get validForMouseTracker => _validForMouseTracker;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _validForMouseTracker = true;
  }

  @override
  Size computeSizeForNoChild(BoxConstraints constraints) {
    return constraints.biggest;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<String?>(
          'debugLabel',
          debugLabel,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Object?>('groupId', groupId, defaultValue: null),
      )
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'DISABLED',
          defaultValue: true,
        ),
      );
  }

  @override
  void detach() {
    // It's possible that the renderObject be detached during mouse events
    // dispatching, set the [MouseTrackerAnnotation.validForMouseTracker] false
    // to prevent the callbacks from being called.
    _validForMouseTracker = false;
    super.detach();
  }

  @override
  void dispose() {
    if (_isRegistered) {
      _registry!.unregisterMouseArea(this);
    }
    super.dispose();
  }

  @override
  void layout(Constraints constraints, {bool parentUsesSize = false}) {
    super.layout(constraints, parentUsesSize: parentUsesSize);
    if (_registry == null) {
      return;
    }
    if (_isRegistered) {
      _registry!.unregisterMouseArea(this);
    }
    final shouldBeRegistered = _enabled && _registry != null;
    if (shouldBeRegistered) {
      _registry!.registerMouseArea(this);
    }
    _isRegistered = shouldBeRegistered;
  }
}

/// A widget that provides notification of a hover inside or outside of a set of
/// registered regions, grouped by [MyMouseArea.groupId], without
/// participating in the [gesture disambiguation](https://flutter.dev/to/gesture-disambiguation) system.
class MyMouseAreaSurface extends SingleChildRenderObjectWidget {
  /// Creates a const [RenderTapRegionSurface].
  ///
  /// The [child] attribute is required.
  const MyMouseAreaSurface({required Widget super.child, super.key});

  @override
  RenderObject createRenderObject(BuildContext context) {
    return MouseAreaSurfaceRenderBox();
  }

  @override
  void updateRenderObject(
    BuildContext context,
    RenderProxyBoxWithHitTestBehavior renderObject,
  ) {}
}

/// The [MouseTrackerAnnotation] that makes [MyMouseArea.cursor] take effect.
class _MouseAreaCursorAnnotation
    with Diagnosticable
    implements MouseTrackerAnnotation, HitTestTarget {
  _MouseAreaCursorAnnotation(this._owner, this.cursor);

  final MyMouseAreaRenderBox _owner;

  @override
  MouseCursor cursor;

  @override
  PointerEnterEventListener? get onEnter => null;

  @override
  PointerExitEventListener? get onExit => null;

  @override
  bool get validForMouseTracker => _owner.validForMouseTracker;

  @override
  void handleEvent(PointerEvent event, HitTestEntry entry) {}
}
