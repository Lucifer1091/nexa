import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../utilities/my_platform.dart';

/// The size classes of the Material 3 adaptive layout guidelines.
enum MyBreakpointType {
  /// Widths below 600 logical pixels, such as phones.
  compact,

  /// Widths from 600 to 840 logical pixels.
  medium,

  /// Widths from 840 to 1200 logical pixels.
  expanded,

  /// Widths from 1200 to 1600 logical pixels.
  large,

  /// Widths of 1600 logical pixels and more.
  extraLarge,
}

/// Material 3 adaptive layout breakpoint.
///
/// Breakpoints are selected by the highest [start] value that is less than or
/// equal to the current logical screen width.
@immutable
class MyBreakpoint {
  /// Creates an instance of [MyBreakpoint] with a specific width and type.
  const MyBreakpoint({required this.start, required this.type, this.end});

  /// Creates the compact [MyBreakpoint], from 0 to 600 logical pixels by default.
  const MyBreakpoint.compact({
    this.start = 0,
    this.end = 600,
    this.type = MyBreakpointType.compact,
  });

  /// Creates the medium [MyBreakpoint], from 600 to 840 logical pixels by
  /// default.
  const MyBreakpoint.medium({
    this.start = 600,
    this.end = 840,
    this.type = MyBreakpointType.medium,
  });

  /// Creates the expanded [MyBreakpoint], from 840 to 1200 logical pixels by
  /// default.
  const MyBreakpoint.expanded({
    this.start = 840,
    this.end = 1200,
    this.type = MyBreakpointType.expanded,
  });

  /// Creates the large [MyBreakpoint], from 1200 to 1600 logical pixels by
  /// default.
  const MyBreakpoint.large({
    this.start = 1200,
    this.end = 1600,
    this.type = MyBreakpointType.large,
  });

  /// Creates the extra-large [MyBreakpoint], from 1600 logical pixels by default.
  const MyBreakpoint.extraLarge({
    this.start = 1600,
    this.end = double.maxFinite,
    this.type = MyBreakpointType.extraLarge,
  });

  /// The starting width for this breakpoint.
  final double start;

  /// The ending width for this breakpoint.
  final double? end;

  /// The breakpoint category.
  final MyBreakpointType type;

  /// Whether this is the [MyBreakpointType.compact] breakpoint.
  bool get isCompact => type == MyBreakpointType.compact;

  /// Whether this is the [MyBreakpointType.medium] breakpoint.
  bool get isMedium => type == MyBreakpointType.medium;

  /// Whether this is the [MyBreakpointType.expanded] breakpoint.
  bool get isExpanded => type == MyBreakpointType.expanded;

  /// Whether this is the [MyBreakpointType.large] breakpoint.
  bool get isLarge => type == MyBreakpointType.large;

  /// Whether this is the [MyBreakpointType.extraLarge] breakpoint.
  bool get isExtraLarge => type == MyBreakpointType.extraLarge;

  /// Returns true if the breakpoint matches the provided [name].
  bool match(String name) => type.name == name.toLowerCase();

  /// Returns true if this breakpoint is larger than the [other] breakpoint.
  bool isLargerThan(MyBreakpoint other) => start > other.start;

  /// Returns true if this breakpoint is larger than or equal to [other].
  bool isLargerThanOrEqual(MyBreakpoint other) => start >= other.start;

  /// Returns true if this breakpoint is smaller than the [other] breakpoint.
  bool isSmallerThan(MyBreakpoint other) => start < other.start;

  /// Returns true if this breakpoint is smaller than or equal to [other].
  bool isSmallerThanOrEqual(MyBreakpoint other) => start <= other.start;

  /// Returns true if this breakpoint starts at the same width as [other].
  bool isEqualTo(MyBreakpoint other) => start == other.start;

  /// Returns true if this breakpoint does not start at the same width as [other].
  bool isNotEqualTo(MyBreakpoint other) => !isEqualTo(other);

  /// Returns true if this breakpoint is between [lower] and [upper].
  bool isBetween(MyBreakpoint lower, MyBreakpoint upper) {
    return isLargerThanOrEqual(lower) && isSmallerThanOrEqual(upper);
  }

  /// Returns true if this breakpoint's type is at least [type].
  bool isAtLeast(MyBreakpointType type) => this.type.index >= type.index;

  /// Returns true if this breakpoint's type is at most [type].
  bool isAtMost(MyBreakpointType type) => this.type.index <= type.index;

  /// Returns true if this breakpoint's type is between [lower] and [upper].
  bool isBetweenTypes(MyBreakpointType lower, MyBreakpointType upper) {
    return isAtLeast(lower) && isAtMost(upper);
  }

  /// Compares this breakpoint with [other] to check if it is larger.
  bool operator >(MyBreakpoint other) => isLargerThan(other);

  /// Compares this breakpoint with [other] to check if it is larger or equal.
  bool operator >=(MyBreakpoint other) => isLargerThanOrEqual(other);

  /// Compares this breakpoint with [other] to check if it is smaller.
  bool operator <(MyBreakpoint other) => isSmallerThan(other);

  /// Compares this breakpoint with [other] to check if it is smaller or equal.
  bool operator <=(MyBreakpoint other) => isSmallerThanOrEqual(other);

  /// Returns true if this breakpoint is the active one in [context].
  bool isActive(BuildContext context) => this == of(context);

  /// Creates a copy of this breakpoint with modified properties.
  MyBreakpoint copyWith({
    required MyBreakpointType type,
    double? start,
    double? end,
  }) {
    return MyBreakpoint(
      start: start ?? this.start,
      end: end ?? this.end,
      type: type,
    );
  }

  /// Resolves a value using this breakpoint's fallback chain.
  T resolve<T>({
    required T compact,
    T? medium,
    T? expanded,
    T? large,
    T? extraLarge,
  }) {
    return switch (type) {
      MyBreakpointType.compact => compact,
      MyBreakpointType.medium => medium ?? compact,
      MyBreakpointType.expanded => expanded ?? medium ?? compact,
      MyBreakpointType.large => large ?? expanded ?? medium ?? compact,
      MyBreakpointType.extraLarge =>
        extraLarge ?? large ?? expanded ?? medium ?? compact,
    };
  }

  /// Retrieves the active breakpoint from the nearest [MyBreakpointProvider].
  static MyBreakpoint of(BuildContext context, {bool listen = true}) {
    final result = maybeOf(context, listen: listen);
    if (result != null) return result;

    throw FlutterError(
      'MyBreakpoint.of() called with a context that does not contain a '
      'MyBreakpointProvider.',
    );
  }

  /// Retrieves the active breakpoint from the nearest [MyBreakpointProvider].
  ///
  /// Returns `null` when no [MyBreakpointProvider] is found.
  static MyBreakpoint? maybeOf(BuildContext context, {bool listen = true}) {
    if (listen) {
      return context
          .dependOnInheritedWidgetOfExactType<_BreakpointInherited>()
          ?.breakpoint;
    }

    final inheritedElement = context
        .getElementForInheritedWidgetOfExactType<_BreakpointInherited>();
    final result = inheritedElement?.widget as _BreakpointInherited?;
    return result?.breakpoint;
  }

  /// Resolves a breakpoint from a sorted non-empty [breakpoints] list.
  ///
  /// The highest breakpoint with `start <= width` is selected.
  static MyBreakpoint forWidth(
    double width, {
    List<MyBreakpoint> breakpoints = defaults,
  }) {
    assert(breakpoints.isNotEmpty, 'breakpoints must not be empty');
    assert(
      _debugIsSortedByStart(breakpoints),
      'breakpoints must be sorted by start in ascending order',
    );
    if (breakpoints.isEmpty) {
      throw ArgumentError.value(
        breakpoints,
        'breakpoints',
        'must not be empty',
      );
    }

    var result = breakpoints.first;
    for (final breakpoint in breakpoints) {
      if (width >= breakpoint.start) {
        result = breakpoint;
      } else {
        break;
      }
    }
    return result;
  }

  /// Returns a human-readable representation, e.g. `compact: 0, 600`.
  String toPrettyString() => '${type.name}: $start, $end';

  static bool _debugIsSortedByStart(List<MyBreakpoint> breakpoints) {
    for (var index = 1; index < breakpoints.length; index++) {
      if (breakpoints[index].start < breakpoints[index - 1].start) {
        return false;
      }
    }
    return true;
  }

  /// The default Material 3 width breakpoints.
  static const List<MyBreakpoint> defaults = [
    MyBreakpoint.compact(),
    MyBreakpoint.medium(),
    MyBreakpoint.expanded(),
    MyBreakpoint.large(),
    MyBreakpoint.extraLarge(),
  ];

  @override
  String toString() => type.name;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! MyBreakpoint) return false;
    return start == other.start && end == other.end && type == other.type;
  }

  @override
  int get hashCode => Object.hash(start, end, type);
}

/// Provides information about the current platform size and orientation.
class MyPlatformSizeInfo {
  /// Creates an instance of [MyPlatformSizeInfo].
  const MyPlatformSizeInfo({
    required this.platform,
    required this.breakpoint,
    required this.orientation,
    this.screenSize = Size.zero,
  });

  /// The active breakpoint.
  final MyBreakpoint breakpoint;

  /// The orientation of the screen.
  final Orientation orientation;

  /// The platform the app is running on.
  final TargetPlatform platform;

  /// The logical size of the screen.
  final Size screenSize;
}

/// An inherited widget that holds the current [MyBreakpoint] for descendants.
class _BreakpointInherited extends InheritedWidget {
  /// Creates an instance of [_BreakpointInherited].
  const _BreakpointInherited({required this.breakpoint, required super.child});

  /// The current breakpoint.
  final MyBreakpoint breakpoint;

  @override
  bool updateShouldNotify(_BreakpointInherited oldWidget) {
    return breakpoint != oldWidget.breakpoint;
  }
}

/// Provides the active [MyBreakpoint] to descendants.
///
/// Place this below a [MediaQuery], for example in [MaterialApp.builder]:
///
/// ```dart
/// MaterialApp(
///   builder: (context, child) {
///     return MyBreakpointProvider(
///       child: child ?? const SizedBox.shrink(),
///     );
///   },
/// );
/// ```
class MyBreakpointProvider extends StatefulWidget {
  /// Creates an instance of [MyBreakpointProvider].
  const MyBreakpointProvider({
    required this.child,
    this.breakpoints = MyBreakpoint.defaults,
    super.key,
  });

  /// The widget below this widget in the tree.
  final Widget child;

  /// Defines the breakpoints used for width detection.
  final List<MyBreakpoint> breakpoints;

  @override
  State<MyBreakpointProvider> createState() => _BreakpointProviderState();
}

class _BreakpointProviderState extends State<MyBreakpointProvider> {
  late List<MyBreakpoint> _breakpoints;

  @override
  void initState() {
    super.initState();
    _breakpoints = _sortBreakpoints(widget.breakpoints);
  }

  @override
  void didUpdateWidget(covariant MyBreakpointProvider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.breakpoints, widget.breakpoints)) {
      _breakpoints = _sortBreakpoints(widget.breakpoints);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.maybeSizeOf(context);
    if (size == null) {
      throw FlutterError(
        'MyBreakpointProvider requires a MediaQuery ancestor. Place it inside '
        'MaterialApp.builder or below another widget that provides MediaQuery.',
      );
    }

    final breakpoint = MyBreakpoint.forWidth(
      size.width,
      breakpoints: _breakpoints,
    );

    return _BreakpointInherited(breakpoint: breakpoint, child: widget.child);
  }

  List<MyBreakpoint> _sortBreakpoints(List<MyBreakpoint> breakpoints) {
    assert(breakpoints.isNotEmpty, 'breakpoints must not be empty');
    if (breakpoints.isEmpty) {
      throw ArgumentError.value(
        breakpoints,
        'breakpoints',
        'must not be empty',
      );
    }

    final sorted = List<MyBreakpoint>.of(breakpoints)
      ..sort((a, b) => a.start.compareTo(b.start));
    return List<MyBreakpoint>.unmodifiable(sorted);
  }
}

/// Extension methods on [BuildContext] for breakpoint and platform info.
extension MyContextPlatformExtension on BuildContext {
  /// Gets the current [MyBreakpoint] if available and establishes a dependency.
  MyBreakpoint? get maybeWatchBreakpoint => MyBreakpoint.maybeOf(this);

  /// Gets the current [MyBreakpoint] if available without establishing a dependency.
  MyBreakpoint? get maybeReadBreakpoint =>
      MyBreakpoint.maybeOf(this, listen: false);

  /// Gets the current [MyBreakpoint] and establishes a dependency.
  ///
  /// Throws a [FlutterError] if no [MyBreakpointProvider] is found.
  MyBreakpoint get watchBreakpoint => MyBreakpoint.of(this);

  /// Gets the current [MyBreakpoint] without establishing a dependency.
  ///
  /// Throws a [FlutterError] if no [MyBreakpointProvider] is found.
  MyBreakpoint get readBreakpoint => MyBreakpoint.of(this, listen: false);

  /// Gets the current [MyPlatformSizeInfo].
  MyPlatformSizeInfo get platformSizeInfo => MyPlatformSizeInfo(
    breakpoint: watchBreakpoint,
    orientation: MediaQuery.orientationOf(this),
    platform: MyPlatform.targetPlatform,
    screenSize: MediaQuery.sizeOf(this),
  );
}

/// Builds a widget from the current [MyPlatformSizeInfo].
class MyPlatformInfoLayoutBuilder extends StatelessWidget {
  /// Creates an instance of [MyPlatformInfoLayoutBuilder].
  const MyPlatformInfoLayoutBuilder({required this.builder, super.key});

  /// Builds the content from the platform, breakpoint, orientation and screen
  /// size.
  final Widget Function(BuildContext, MyPlatformSizeInfo) builder;

  @override
  Widget build(BuildContext context) {
    return builder(context, context.platformSizeInfo);
  }
}

/// Builds a widget from the current [MyBreakpoint] and rebuilds when it changes.
class MyBreakpointLayoutBuilder extends StatelessWidget {
  /// Creates an instance of [MyBreakpointLayoutBuilder].
  const MyBreakpointLayoutBuilder({required this.builder, super.key});

  /// Builds the content for the current breakpoint.
  final Widget Function(BuildContext, MyBreakpoint) builder;

  @override
  Widget build(BuildContext context) {
    return builder(context, context.watchBreakpoint);
  }
}
