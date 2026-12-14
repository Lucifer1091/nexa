import 'package:flutter/widgets.dart';
import 'package:nexa_core/nexa_core.dart';

/// Platform capabilities that some components need but that require native
/// plugins, which `nexa_ui` deliberately does not depend on.
///
/// `nexa_services` provides a ready-made implementation, `MyPlatformServices`,
/// backed by `url_launcher`, `image_picker` and `file_picker`. Install it once
/// at the app root through `MyUILayer(platform: ...)` or [MyPlatformScope].
/// Tests and apps with their own plugins can implement it directly.
abstract interface class MyPlatformDelegate {
  /// Opens [url] in the platform's default handler. Returns `false` when the
  /// URL could not be opened.
  Future<bool> openUrl(Uri url);

  /// Lets the user pick one image, or returns `null` if they cancel.
  Future<MyPickedFile?> pickImage();

  /// Lets the user pick several images. Returns an empty list if they cancel.
  Future<List<MyPickedFile>> pickImages();

  /// Lets the user pick one video, or returns `null` if they cancel.
  Future<MyPickedFile?> pickVideo();
}

/// Provides a [MyPlatformDelegate] to the components below it, such as
/// `MyLinkText` and `MyUpload`.
class MyPlatformScope extends InheritedWidget {
  /// Creates a scope that exposes [delegate] to [child].
  const MyPlatformScope({
    required this.delegate,
    required super.child,
    super.key,
  });

  /// The delegate that components use for platform services.
  final MyPlatformDelegate delegate;

  /// The nearest delegate, or `null` if there is no [MyPlatformScope] above
  /// [context].
  ///
  /// Pass `listen: false` from event handlers and other code outside `build`,
  /// so the caller is not rebuilt when the delegate changes.
  static MyPlatformDelegate? maybeOf(
    BuildContext context, {
    bool listen = true,
  }) {
    final scope = listen
        ? context.dependOnInheritedWidgetOfExactType<MyPlatformScope>()
        : context.getInheritedWidgetOfExactType<MyPlatformScope>();
    final delegate = scope?.delegate;
    return delegate is _NoPlatformDelegate ? null : delegate;
  }

  /// The nearest delegate.
  ///
  /// Throws a [FlutterError] explaining how to install one when there is no
  /// [MyPlatformScope] above [context].
  static MyPlatformDelegate of(BuildContext context, {bool listen = true}) {
    final delegate = maybeOf(context, listen: listen);
    if (delegate != null) return delegate;
    throw FlutterError.fromParts(<DiagnosticsNode>[
      ErrorSummary('No MyPlatformDelegate found in context.'),
      ErrorDescription(
        'This component needs platform services (opening links or picking '
        'files), which come from a MyPlatformScope above it.',
      ),
      ErrorHint(
        'Pass `platform: const MyPlatformServices()` (from nexa_services) to '
        'MyUILayer, or wrap your app in MyPlatformScope with your own '
        'MyPlatformDelegate.',
      ),
    ]);
  }

  @override
  bool updateShouldNotify(MyPlatformScope oldWidget) =>
      delegate != oldWidget.delegate;
}

/// Builds a [MyPlatformScope] that always occupies the same place in the tree.
///
/// With a null [delegate] the scope re-provides the delegate of the nearest
/// enclosing [MyPlatformScope], or none, so lookups behave as if the scope
/// were absent. Used by `MyUILayer` so that toggling its `platform` between
/// null and a value keeps the app subtree mounted.
///
/// Not exported from the package.
Widget buildStableMyPlatformScope({
  required BuildContext context,
  required MyPlatformDelegate? delegate,
  required Widget child,
}) {
  return MyPlatformScope(
    delegate:
        delegate ??
        MyPlatformScope.maybeOf(context) ??
        const _NoPlatformDelegate(),
    child: child,
  );
}

/// Marks a [MyPlatformScope] that provides no delegate.
///
/// [MyPlatformScope.maybeOf] reports it as `null`.
final class _NoPlatformDelegate implements MyPlatformDelegate {
  const _NoPlatformDelegate();

  Never _unsupported() =>
      throw UnsupportedError('No MyPlatformDelegate is installed.');

  @override
  Future<bool> openUrl(Uri url) => _unsupported();

  @override
  Future<MyPickedFile?> pickImage() => _unsupported();

  @override
  Future<List<MyPickedFile>> pickImages() => _unsupported();

  @override
  Future<MyPickedFile?> pickVideo() => _unsupported();
}
