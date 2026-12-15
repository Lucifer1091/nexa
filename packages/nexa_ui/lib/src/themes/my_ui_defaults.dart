import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../widgets/builders/delayed_builder.dart';
import '../widgets/components/data_handler/my_data_handler.dart';

/// App-wide defaults for nexa_ui components, provided to a subtree.
///
/// Pass one to `MyUILayer(defaults: ...)`, or wrap a subtree in
/// [MyUIDefaultsScope] to override it there. Components read it with
/// [MyUIDefaults.of], and an argument passed to a component always takes
/// precedence over these defaults. Without a scope, `const MyUIDefaults()` is
/// used.
///
/// Example:
/// ```dart
/// MyUILayer(
///   theme: MyColorScheme.fromName('blue'),
///   defaults: const MyUIDefaults(
///     delayedBuilderDelay: Duration(milliseconds: 100),
///   ),
///   child: child,
/// )
/// ```
@immutable
class MyUIDefaults with Diagnosticable {
  /// Creates a set of component defaults.
  const MyUIDefaults({
    this.dataHandler = const MyDataHandlerConfig(),
    this.delayedBuilderDelay = const Duration(milliseconds: 200),
    this.delayedBuilderFadeDuration = const Duration(milliseconds: 300),
    this.delayedBuilderPlaceholder,
  });

  /// The default loading, error and empty widgets of [MyDataHandler].
  final MyDataHandlerConfig dataHandler;

  /// The default [MyDelayedBuilder.delay].
  final Duration delayedBuilderDelay;

  /// The default [MyDelayedBuilder.fadeDuration].
  final Duration delayedBuilderFadeDuration;

  /// The default [MyDelayedBuilder.placeholder], or `null` for an empty box.
  final Widget? delayedBuilderPlaceholder;

  /// The defaults of the nearest [MyUIDefaultsScope] above [context], or
  /// `const MyUIDefaults()` when there is none.
  ///
  /// Pass `listen: false` outside `build` (for example in `initState` or a
  /// timer callback), so the caller is not rebuilt when the defaults change.
  static MyUIDefaults of(BuildContext context, {bool listen = true}) {
    return maybeOf(context, listen: listen) ?? const MyUIDefaults();
  }

  /// The defaults of the nearest [MyUIDefaultsScope] above [context], or
  /// `null` when there is none.
  static MyUIDefaults? maybeOf(BuildContext context, {bool listen = true}) {
    final scope = listen
        ? context.dependOnInheritedWidgetOfExactType<MyUIDefaultsScope>()
        : context.getInheritedWidgetOfExactType<MyUIDefaultsScope>();
    return scope?.defaults;
  }

  /// Returns a copy with the given fields replaced.
  MyUIDefaults copyWith({
    MyDataHandlerConfig? dataHandler,
    Duration? delayedBuilderDelay,
    Duration? delayedBuilderFadeDuration,
    Widget? delayedBuilderPlaceholder,
  }) {
    return MyUIDefaults(
      dataHandler: dataHandler ?? this.dataHandler,
      delayedBuilderDelay: delayedBuilderDelay ?? this.delayedBuilderDelay,
      delayedBuilderFadeDuration:
          delayedBuilderFadeDuration ?? this.delayedBuilderFadeDuration,
      delayedBuilderPlaceholder:
          delayedBuilderPlaceholder ?? this.delayedBuilderPlaceholder,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is MyUIDefaults &&
      other.dataHandler == dataHandler &&
      other.delayedBuilderDelay == delayedBuilderDelay &&
      other.delayedBuilderFadeDuration == delayedBuilderFadeDuration &&
      other.delayedBuilderPlaceholder == delayedBuilderPlaceholder;

  @override
  int get hashCode => Object.hash(
    dataHandler,
    delayedBuilderDelay,
    delayedBuilderFadeDuration,
    delayedBuilderPlaceholder,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('delayedBuilderDelay', delayedBuilderDelay))
      ..add(
        DiagnosticsProperty(
          'delayedBuilderFadeDuration',
          delayedBuilderFadeDuration,
        ),
      )
      ..add(
        DiagnosticsProperty<Widget>(
          'delayedBuilderPlaceholder',
          delayedBuilderPlaceholder,
          defaultValue: null,
        ),
      );
  }
}

/// Provides [MyUIDefaults] to the components below it.
///
/// `MyUILayer` inserts one when its `defaults` argument is given. Nest another
/// scope to change the defaults for part of the app, for example with
/// `MyUIDefaults.of(context).copyWith(...)`.
class MyUIDefaultsScope extends InheritedWidget {
  /// Creates a scope that provides [defaults] to [child].
  const MyUIDefaultsScope({
    required this.defaults,
    required super.child,
    super.key,
  });

  /// The defaults for the subtree.
  final MyUIDefaults defaults;

  @override
  bool updateShouldNotify(MyUIDefaultsScope oldWidget) =>
      defaults != oldWidget.defaults;
}
