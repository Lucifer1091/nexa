import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

/// Builds the app shell every component test uses: a [MaterialApp] whose
/// builder installs [MyUILayer] around the app's Navigator, with a
/// [Scaffold] holding [child] as the home page. Keeping the Navigator gives
/// dialogs, routes, toasts, text fields and popovers an Overlay to use.
Widget buildTestApp(
  Widget child, {
  MyPlatformDelegate? platform,
  String theme = 'blue',
  bool scrollable = false,
}) {
  return MaterialApp(
    builder: (context, navigator) => MyUILayer(
      theme: MyColorScheme.fromName(theme),
      platform: platform,
      child: navigator!,
    ),
    home: Scaffold(
      body: scrollable ? SingleChildScrollView(child: child) : child,
    ),
  );
}

/// Pumps [child] inside [MyUILayer] and waits one frame for its
/// localizations to load, so the content can be found afterwards.
///
/// When [size] is given the test surface is resized (logical pixels, DPR 1)
/// and reset at the end of the test.
Future<void> pumpApp(
  WidgetTester tester,
  Widget child, {
  MyPlatformDelegate? platform,
  Size? size,
  bool scrollable = false,
}) async {
  if (size != null) {
    setSurface(tester, size);
  }
  await tester.pumpWidget(
    buildTestApp(child, platform: platform, scrollable: scrollable),
  );
  await tester.pump();
}

/// Resizes the test surface to [size] logical pixels until the test ends.
void setSurface(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Replaces the tree with an empty box so every State disposes, then lets
/// pending zero-duration timers and animations settle.
Future<void> disposeApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

/// Like [pumpApp], but builds the page with [builder], whose context is
/// below the Navigator (for showDialog, routes and toasts).
Future<void> pumpNavApp(
  WidgetTester tester,
  WidgetBuilder builder, {
  Size? size,
  MyPlatformDelegate? platform,
}) => pumpApp(
  tester,
  Builder(builder: builder),
  size: size,
  platform: platform,
);

/// Pumps [child] and returns a context below the Navigator.
Future<BuildContext> pumpNavContext(
  WidgetTester tester, {
  Size? size,
  Widget child = const SizedBox.expand(),
}) async {
  late BuildContext captured;
  await pumpNavApp(tester, (context) {
    captured = context;
    return child;
  }, size: size);
  return captured;
}

/// A [MyPlatformDelegate] that records calls instead of touching plugins.
final class FakePlatform implements MyPlatformDelegate {
  /// URLs passed to [openUrl].
  final List<Uri> opened = <Uri>[];

  /// What [pickImage] and [pickVideo] return.
  MyPickedFile? picked;

  /// What [pickImages] returns.
  List<MyPickedFile> pickedMany = const <MyPickedFile>[];

  /// Number of [pickImage] calls.
  int imagePicks = 0;

  /// Number of [pickImages] calls.
  int multiImagePicks = 0;

  /// Number of [pickVideo] calls.
  int videoPicks = 0;

  @override
  Future<bool> openUrl(Uri url) async {
    opened.add(url);
    return true;
  }

  @override
  Future<MyPickedFile?> pickImage() async {
    imagePicks += 1;
    return picked;
  }

  @override
  Future<List<MyPickedFile>> pickImages() async {
    multiImagePicks += 1;
    return pickedMany;
  }

  @override
  Future<MyPickedFile?> pickVideo() async {
    videoPicks += 1;
    return picked;
  }
}

/// Pumps a home page holding a nested [Navigator] (like a go_router
/// ShellRoute) and returns a context below that inner navigator, on a page
/// showing 'inner home'.
Future<BuildContext> pumpNestedNavContext(
  WidgetTester tester, {
  Size? size,
}) async {
  late BuildContext inner;
  await pumpNavApp(
    tester,
    (_) => Navigator(
      onGenerateRoute: (_) => MaterialPageRoute<void>(
        builder: (context) {
          inner = context;
          return const Text('inner home');
        },
      ),
    ),
    size: size,
  );
  await tester.pumpAndSettle();
  return inner;
}

/// Pushes a page showing [label] on the navigator of [context] and returns
/// a context on that page.
Future<BuildContext> pushTextPage(
  WidgetTester tester,
  BuildContext context,
  String label,
) async {
  late BuildContext page;
  unawaited(
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) {
          page = context;
          return Scaffold(body: Text(label));
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  return page;
}
