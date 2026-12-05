import 'package:flutter/widgets.dart';

import '../widgets/components/loading/my_loading_overlay.dart';
import '../widgets/components/toast/my_toast.dart';

/// Provides overlay controllers owned by one application root.
class MyOverlayScope extends InheritedWidget {
  /// Creates a scope that exposes [toast] and [loading] to its descendants.
  const MyOverlayScope({
    required this.toast,
    required this.loading,
    required super.child,
    super.key,
  });

  /// Controller that shows toasts.
  final MyToastController toast;

  /// Controller that shows the loading overlay.
  final MyLoadingController loading;

  /// Returns the closest [MyOverlayScope].
  ///
  /// Throws a [FlutterError] if there is none, wrap the app with `MyUILayer` to
  /// add one.
  static MyOverlayScope of(BuildContext context) {
    final scope = maybeOf(context);
    if (scope == null) {
      throw FlutterError(
        'No MyOverlayScope found. Wrap the app with MyUILayer.',
      );
    }
    return scope;
  }

  /// Returns the closest [MyOverlayScope], or `null` if there is none.
  static MyOverlayScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<MyOverlayScope>();
  }

  @override
  bool updateShouldNotify(MyOverlayScope oldWidget) {
    return toast != oldWidget.toast || loading != oldWidget.loading;
  }
}

/// Owns and disposes one isolated pair of app overlay controllers.
class MyOverlayScopeHost extends StatefulWidget {
  /// Creates a host that provides a [MyOverlayScope] around [child].
  const MyOverlayScopeHost({required this.child, super.key});

  /// The widget below the scope.
  final Widget child;

  @override
  State<MyOverlayScopeHost> createState() => _MyOverlayScopeHostState();
}

class _MyOverlayScopeHostState extends State<MyOverlayScopeHost> {
  late final MyToastController _toast = MyToastController();
  late final MyLoadingController _loading = MyLoadingController();

  @override
  void dispose() {
    _toast.dispose();
    _loading.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MyOverlayScope(
      toast: _toast,
      loading: _loading,
      child: widget.child,
    );
  }
}
