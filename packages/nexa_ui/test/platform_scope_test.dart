import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

final class _FakePlatform implements MyPlatformDelegate {
  final List<Uri> opened = <Uri>[];
  int imagePicks = 0;
  int multiImagePicks = 0;
  int videoPicks = 0;

  @override
  Future<bool> openUrl(Uri url) async {
    opened.add(url);
    return true;
  }

  @override
  Future<MyPickedFile?> pickImage() async {
    imagePicks += 1;
    return null;
  }

  @override
  Future<List<MyPickedFile>> pickImages() async {
    multiImagePicks += 1;
    return const <MyPickedFile>[];
  }

  @override
  Future<MyPickedFile?> pickVideo() async {
    videoPicks += 1;
    return null;
  }
}

/// Pumps [child] inside MyUILayer. MyUILayer's localizations load
/// asynchronously, so the content appears one frame later.
Future<void> _pumpApp(
  WidgetTester tester, {
  required Widget child,
  MyPlatformDelegate? platform,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, _) => MyUILayer(
        theme: MyColorScheme.fromName('blue'),
        platform: platform,
        child: Scaffold(body: child),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('MyUILayer installs the platform delegate', (tester) async {
    final platform = _FakePlatform();
    MyPlatformDelegate? found;

    await _pumpApp(
      tester,
      platform: platform,
      child: Builder(
        builder: (context) {
          found = MyPlatformScope.maybeOf(context);
          return const SizedBox();
        },
      ),
    );

    expect(found, same(platform));
  });

  testWidgets('without a delegate, of() explains how to install one', (
    tester,
  ) async {
    late BuildContext context;
    await _pumpApp(
      tester,
      child: Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );

    expect(MyPlatformScope.maybeOf(context), isNull);
    expect(
      () => MyPlatformScope.of(context),
      throwsA(
        isA<FlutterError>().having(
          (e) => e.toString(),
          'message',
          contains('MyPlatformServices'),
        ),
      ),
    );
  });

  testWidgets('MyLinkText opens tapped links through the delegate', (
    tester,
  ) async {
    final platform = _FakePlatform();
    await _pumpApp(
      tester,
      platform: platform,
      child: const MyLinkText('Docs at https://example.com/docs today'),
    );

    await tester.tapOnText(
      find.textRange.ofSubstring('https://example.com/docs'),
    );
    await tester.pump();

    expect(platform.opened, [Uri.parse('https://example.com/docs')]);
  });

  testWidgets('MyLinkText prefers onLinkTap over the delegate', (tester) async {
    final platform = _FakePlatform();
    final tapped = <String>[];
    await _pumpApp(
      tester,
      platform: platform,
      child: MyLinkText('See https://example.com', onLinkTap: tapped.add),
    );

    await tester.tapOnText(find.textRange.ofSubstring('https://example.com'));
    await tester.pump();

    expect(tapped, ['https://example.com']);
    expect(platform.opened, isEmpty);
  });

  testWidgets('MyUpload picks one image through the delegate', (tester) async {
    final platform = _FakePlatform();
    await _pumpApp(
      tester,
      platform: platform,
      child: const MyUpload(files: [], mediaType: [MyUploadMediaType.image]),
    );

    await tester.tap(find.byType(MyGestureDetector).first);
    await tester.pump();

    expect(platform.imagePicks, 1);
    expect(platform.videoPicks, 0);
  });

  testWidgets('MyUpload with multiple: true picks several images', (
    tester,
  ) async {
    final platform = _FakePlatform();
    await _pumpApp(
      tester,
      platform: platform,
      child: const MyUpload(files: [], multiple: true),
    );

    await tester.tap(find.byType(MyGestureDetector).first);
    await tester.pump();

    expect(platform.multiImagePicks, 1);
  });

  testWidgets('switching platform keeps the app subtree mounted', (
    tester,
  ) async {
    final platform = _FakePlatform();
    MyPlatformDelegate? found;
    Widget app(MyPlatformDelegate? delegate) => MaterialApp(
      builder: (context, navigator) => MyUILayer(
        theme: MyColorScheme.fromName('blue'),
        platform: delegate,
        child: navigator!,
      ),
      home: Scaffold(
        body: Column(
          children: [
            const TextField(),
            Builder(
              builder: (context) {
                found = MyPlatformScope.maybeOf(context);
                return const SizedBox();
              },
            ),
          ],
        ),
      ),
    );

    await tester.pumpWidget(app(null));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'typed');
    expect(found, isNull);

    await tester.pumpWidget(app(platform));
    await tester.pump();
    expect(find.text('typed'), findsOneWidget);
    expect(found, same(platform));

    await tester.pumpWidget(app(null));
    await tester.pump();
    expect(find.text('typed'), findsOneWidget);
    expect(found, isNull);
  });

  testWidgets('MyUILayer without platform inherits an enclosing scope', (
    tester,
  ) async {
    final outer = _FakePlatform();
    MyPlatformDelegate? found;
    await tester.pumpWidget(
      MyPlatformScope(
        delegate: outer,
        child: MaterialApp(
          builder: (context, navigator) => MyUILayer(
            theme: MyColorScheme.fromName('blue'),
            child: navigator!,
          ),
          home: Builder(
            builder: (context) {
              found = MyPlatformScope.maybeOf(context);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    await tester.pump();
    expect(found, same(outer));
  });
}
