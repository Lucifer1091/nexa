import 'package:flutter/widgets.dart';

/// Adds [readMy] and [maybeRead] to [BuildContext].
extension MyProviderReadExtension on BuildContext {
  /// Returns the `T` provided by the nearest [MyProvider], without listening to
  /// changes.
  ///
  /// Throws a [FlutterError] if there is none.
  T readMy<T>() => MyProvider.of<T>(this, listen: false);

  /// Returns the `T` provided by the nearest [MyProvider] without listening to
  /// changes, or null if there is none.
  T? maybeRead<T>() => MyProvider.maybeOf<T>(this, listen: false);
}

/// Adds [watchMy] and [maybeWatch] to [BuildContext].
extension MyProviderWatchExtension on BuildContext {
  /// Returns the `T` provided by the nearest [MyProvider] and rebuilds when it
  /// notifies.
  ///
  /// Throws a [FlutterError] if there is none.
  T watchMy<T>() => MyProvider.of<T>(this);

  /// Returns the `T` provided by the nearest [MyProvider] and rebuilds when it
  /// notifies, or null if there is none.
  T? maybeWatch<T>() => MyProvider.maybeOf<T>(this);
}

/// Provides a value of type `T` to the widgets below it.
///
/// Read it with `context.readMy` or `context.watchMy`. Dependents are
/// rebuilt only when [notifyUpdate] returns true.
class MyProvider<T> extends InheritedWidget {
  /// Creates a [MyProvider] that makes [data] available to [child].
  const MyProvider({
    required super.child,
    required this.data,
    super.key,
    this.notifyUpdate,
  });

  /// The data to be provided
  final T data;

  /// Whether to notify the update of the provider, defaults to false
  final bool Function(MyProvider<T> oldWidget)? notifyUpdate;

  /// Returns the `T` provided by the nearest [MyProvider] above [context].
  ///
  /// Registers [context] as a dependent when [listen] is true. Throws a
  /// [FlutterError] if there is none.
  static T of<T>(BuildContext context, {bool listen = true}) {
    final inherited = maybeOf<T>(context, listen: listen);

    if (inherited == null) {
      throw FlutterError(
        'Could not find $T InheritedWidget in the ancestor widget tree.',
      );
    }

    return inherited;
  }

  /// Returns the `T` provided by the nearest [MyProvider] above [context], or
  /// null if there is none.
  ///
  /// Registers [context] as a dependent when [listen] is true.
  static T? maybeOf<T>(BuildContext context, {bool listen = true}) {
    if (listen) {
      return context.dependOnInheritedWidgetOfExactType<MyProvider<T>>()?.data;
    }

    final provider = context
        .getElementForInheritedWidgetOfExactType<MyProvider<T>>()
        ?.widget;

    return (provider as MyProvider<T>?)?.data;
  }

  @override
  bool updateShouldNotify(covariant MyProvider<T> oldWidget) {
    return notifyUpdate?.call(oldWidget) ?? false;
  }
}
