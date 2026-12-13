import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import './color_schemes/blue.dart';
import 'color_scheme.dart';
import 'typography.dart';

/// The colors, typography and focus behavior of a design system theme.
///
/// Provide it to the widget tree with [MyTheme].
@immutable
class MyThemeData {
  /// Creates theme data with the given [colorScheme].
  ///
  /// [typography] defaults to [MyTypography.geist] and [enableFocusOutline] to
  /// `true`.
  const MyThemeData({
    required this.colorScheme,
    this.typography = const MyTypography.geist(),
    this.enableFocusOutline = true,
  });

  /// Creates the default theme data: the light blue color scheme, Geist
  /// typography and focus outlines enabled.
  const MyThemeData.defaults()
    : colorScheme = const MyBlueColorScheme.light(),
      enableFocusOutline = true,
      typography = const MyTypography.geist();

  /// The color tokens of the theme.
  final MyColorScheme colorScheme;

  /// The text styles of the theme.
  final MyTypography typography;

  /// Whether focusable widgets draw a focus outline.
  final bool enableFocusOutline;

  /// Whether the theme is light or dark, taken from [colorScheme].
  Brightness get brightness => colorScheme.brightness;

  /// Returns a copy of this theme data with the given fields replaced.
  MyThemeData copyWith({
    MyColorScheme? colorScheme,
    MyTypography? typography,
    bool? enableFocusOutline,
  }) {
    return MyThemeData(
      colorScheme: colorScheme ?? this.colorScheme,
      typography: typography ?? this.typography,
      enableFocusOutline: enableFocusOutline ?? this.enableFocusOutline,
    );
  }

  /// Linearly interpolates between [a] and [b] by [t].
  ///
  /// The focus outline setting of [a] is used while [t] is below 0.5, otherwise
  /// that of [b].
  static MyThemeData lerp(MyThemeData a, MyThemeData b, double t) {
    return MyThemeData(
      colorScheme: MyColorScheme.lerp(a.colorScheme, b.colorScheme, t),
      typography: MyTypography.lerp(a.typography, b.typography, t),
      enableFocusOutline: t < 0.5 ? a.enableFocusOutline : b.enableFocusOutline,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is MyThemeData &&
        other.colorScheme == colorScheme &&
        other.typography == typography &&
        other.enableFocusOutline == enableFocusOutline;
  }

  @override
  int get hashCode {
    return Object.hash(colorScheme, typography, enableFocusOutline);
  }

  @override
  String toString() {
    return 'MyThemeData(colorScheme: $colorScheme, typography: $typography, enableFocusOutline: $enableFocusOutline)';
  }
}

/// Provides a [MyThemeData] to its descendants.
///
/// Use [MyTheme.of] to read it.
class MyTheme extends InheritedTheme {
  /// Creates a theme that provides [data] to [child].
  const MyTheme({required this.data, required super.child, super.key});

  /// The theme data provided to the descendants.
  final MyThemeData data;

  /// Returns the [MyThemeData] of the closest [MyTheme] ancestor.
  ///
  /// Throws a [FlutterError] if there is none; use [maybeOf] when a theme may
  /// be missing.
  static MyThemeData of(BuildContext context) {
    final data = maybeOf(context);
    if (data == null) {
      throw FlutterError(
        'MyTheme.of() was called with a context that has no MyTheme.\n'
        'Wrap the app in MyUILayer (nexa_ui) or MyTheme.',
      );
    }
    return data;
  }

  /// Returns the [MyThemeData] of the closest [MyTheme] ancestor, or `null`
  /// if there is none.
  static MyThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MyTheme>()?.data;

  @override
  bool updateShouldNotify(covariant MyTheme oldWidget) {
    return oldWidget.data != data;
  }

  @override
  Widget wrap(BuildContext context, Widget child) {
    final MyTheme? ancestorTheme = context
        .findAncestorWidgetOfExactType<MyTheme>();

    return identical(this, ancestorTheme)
        ? child
        : MyTheme(data: data, child: child);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<MyThemeData>('data', data));
  }
}

/// A [Tween] that interpolates between two [MyThemeData]s.
class MyThemeDataTween extends Tween<MyThemeData> {
  /// Creates a tween from [begin] to [end].
  MyThemeDataTween({required MyThemeData super.begin, required super.end});

  @override
  MyThemeData lerp(double t) {
    if (end == null) return begin!;

    return MyThemeData.lerp(begin!, end!, t);
  }
}

/// Animates changes of [data] by implicitly interpolating the [MyTheme] it
/// provides.
class MyThemeAnimation extends ImplicitlyAnimatedWidget {
  /// Creates a widget that provides [data] to [child], animating changes over
  /// [duration] with [curve].
  const MyThemeAnimation({
    required this.data,
    required super.duration,
    required this.child,
    super.key,
    super.curve,
  });

  /// The target theme data.
  final MyThemeData data;

  /// The widget below this one.
  final Widget child;

  @override
  AnimatedWidgetBaseState<MyThemeAnimation> createState() =>
      _MyThemeAnimationState();
}

class _MyThemeAnimationState extends AnimatedWidgetBaseState<MyThemeAnimation> {
  MyThemeDataTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (value) => MyThemeDataTween(begin: value as MyThemeData, end: null),
    ) as MyThemeDataTween?;
  }

  @override
  Widget build(BuildContext context) {
    final theme = _data!.evaluate(animation);
    return MyTheme(data: theme, child: widget.child);
  }
}
