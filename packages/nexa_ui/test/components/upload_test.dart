import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

MyPickedFile _file(String name, {int length = 10}) =>
    MyPickedFile.fromData(Uint8List(length), name: name, path: name);

/// Hosts a [MyUpload] whose files live in parent state, the way apps use it:
/// every onChange replaces the list.
class _Host extends StatefulWidget {
  const _Host({
    this.multiple = false,
    this.max = 0,
    this.sizeLimit,
    this.replace = false,
    this.initial = const [],
    this.mediaType = const [MyUploadMediaType.image, MyUploadMediaType.video],
    this.onValidate,
    this.onClick,
    this.onMaxLimitReached,
    this.disabled = false,
  });

  final bool multiple;
  final int max;
  final double? sizeLimit;
  final bool replace;
  final List<MyUploadFile> initial;
  final List<MyUploadMediaType> mediaType;
  final MyUploadValidatorEvent? onValidate;
  final MyUploadClickEvent? onClick;
  final VoidCallback? onMaxLimitReached;
  final bool disabled;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late List<MyUploadFile> files = widget.initial;
  final events = <MyUploadType>[];

  @override
  Widget build(BuildContext context) {
    return MyUpload(
      files: files,
      multiple: widget.multiple,
      max: widget.max,
      sizeLimit: widget.sizeLimit,
      mediaType: widget.mediaType,
      enabledReplaceType: widget.replace,
      disabled: widget.disabled,
      onValidate: widget.onValidate,
      onClick: widget.onClick,
      onMaxLimitReached: widget.onMaxLimitReached,
      addIcon: Icons.add_a_photo,
      onChange: (changed, type) {
        events.add(type);
        setState(() {
          files = switch (type) {
            MyUploadType.add => [...files, ...changed],
            MyUploadType.remove => [
              for (final f in files)
                if (f.id != changed.single.id) f,
            ],
            MyUploadType.replace => [
              for (final f in files)
                f.id == changed.single.id ? changed.single : f,
            ],
          };
        });
      },
    );
  }
}

/// Disposes the tree and drops the image loads still pending for the fake
/// file paths, which hold image cache handles until they complete.
Future<void> _dispose(WidgetTester tester) async {
  await disposeApp(tester);
  imageCache
    ..clear()
    ..clearLiveImages();
}

/// A platform whose image picker completes only when the test says so.
final class _SlowPlatform implements MyPlatformDelegate {
  final Completer<MyPickedFile?> pick = Completer<MyPickedFile?>();
  int picks = 0;

  @override
  Future<bool> openUrl(Uri url) async => true;

  @override
  Future<MyPickedFile?> pickImage() {
    picks += 1;
    return pick.future;
  }

  @override
  Future<List<MyPickedFile>> pickImages() async => const [];

  @override
  Future<MyPickedFile?> pickVideo() async => null;
}

/// A picked file whose size can't be read.
final class _UnreadableFile implements MyPickedFile {
  @override
  String get path => 'gone.png';

  @override
  String get name => 'gone.png';

  @override
  String? get mimeType => 'image/png';

  @override
  bool get isInMemory => false;

  @override
  Future<int> length() => Future.error(StateError('file is gone'));

  @override
  Future<DateTime> lastModified() => Future.error(StateError('file is gone'));

  @override
  Future<Uint8List> readAsBytes() => Future.error(StateError('file is gone'));

  @override
  Future<String> readAsString({Encoding encoding = utf8}) =>
      Future.error(StateError('file is gone'));

  @override
  Stream<Uint8List> openRead([int? start, int? end]) =>
      Stream.error(StateError('file is gone'));

  @override
  Future<void> saveTo(String path) => Future.error(StateError('file is gone'));
}

void main() {
  testWidgets('single upload picks an image, then hides the add box', (
    tester,
  ) async {
    final platform = FakePlatform()..picked = _file('a.png');
    await pumpApp(tester, const _Host(), platform: platform);
    await tester.tap(find.byIcon(Icons.add_a_photo));
    await tester.pump();
    await tester.pump();
    expect(platform.imagePicks, 1);
    final state = tester.state<_HostState>(find.byType(_Host));
    expect(state.events, [MyUploadType.add]);
    expect(state.files.single.id, 1);
    expect(find.byIcon(Icons.add_a_photo), findsNothing);

    // Delete it again.
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();
    expect(state.files, isEmpty);
    expect(find.byIcon(Icons.add_a_photo), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('video-only upload picks a video', (tester) async {
    final platform = FakePlatform();
    await pumpApp(
      tester,
      const _Host(mediaType: [MyUploadMediaType.video]),
      platform: platform,
    );
    await tester.tap(find.byIcon(Icons.add_a_photo));
    await tester.pump();
    expect(platform.videoPicks, 1);
    expect(platform.imagePicks, 0);
    await _dispose(tester);
  });

  testWidgets('multiple upload adds files and enforces max', (tester) async {
    final errors = <MyUploadValidatorError>[];
    var maxReached = 0;
    final platform = FakePlatform()
      ..pickedMany = [_file('a.png'), _file('b.png')];
    await pumpApp(
      tester,
      _Host(multiple: true, max: 3, onValidate: errors.add),
      platform: platform,
    );
    await tester.tap(find.byIcon(Icons.add_a_photo));
    await tester.pump();
    await tester.pump();
    final state = tester.state<_HostState>(find.byType(_Host));
    expect(state.files.map((f) => f.id), [1, 2]);

    // Two more would exceed max = 3.
    await tester.tap(find.byIcon(Icons.add_a_photo));
    await tester.pump();
    await tester.pump();
    expect(state.files, hasLength(2));
    expect(errors, [MyUploadValidatorError.overQuantity]);

    await tester.pumpWidget(
      buildTestApp(
        _Host(
          multiple: true,
          max: 1,
          onMaxLimitReached: () => maxReached++,
          initial: [MyUploadFile(id: 1, source: _file('x'))],
        ),
        platform: platform,
      ),
    );
    await tester.pump();
    expect(maxReached, 0, reason: 'one file is within max');
    await _dispose(tester);
  });

  testWidgets('oversized files are rejected', (tester) async {
    final errors = <MyUploadValidatorError>[];
    final platform = FakePlatform()..picked = _file('big', length: 4096);
    await pumpApp(
      tester,
      _Host(sizeLimit: 1, onValidate: errors.add),
      platform: platform,
    );
    await tester.tap(find.byIcon(Icons.add_a_photo));
    await tester.pump();
    await tester.pump();
    expect(errors, [MyUploadValidatorError.overSize]);
    expect(tester.state<_HostState>(find.byType(_Host)).files, isEmpty);
    await _dispose(tester);
  });

  testWidgets('tapping a file reports it and replaces it when enabled', (
    tester,
  ) async {
    final clicks = <int>[];
    final platform = FakePlatform()..picked = _file('new.png');
    await pumpApp(
      tester,
      _Host(
        replace: true,
        onClick: clicks.add,
        initial: [MyUploadFile(id: 7, source: _file('old.png'))],
      ),
      platform: platform,
    );
    await tester.tap(find.byType(MyImage));
    await tester.pump();
    await tester.pump();
    expect(clicks, [7]);
    final state = tester.state<_HostState>(find.byType(_Host));
    expect(state.events, [MyUploadType.replace]);
    expect((state.files.single.source! as MyPickedFile).name, 'new.png');
    await _dispose(tester);
  });

  testWidgets('disabled upload does not pick', (tester) async {
    final platform = FakePlatform();
    await pumpApp(tester, const _Host(disabled: true), platform: platform);
    await tester.tap(find.byIcon(Icons.add_a_photo));
    await tester.pump();
    expect(platform.imagePicks, 0);
    await _dispose(tester);
  });

  testWidgets('initial files over max report overQuantity', (tester) async {
    final errors = <MyUploadValidatorError>[];
    await pumpApp(
      tester,
      _Host(
        multiple: true,
        max: 1,
        onValidate: errors.add,
        initial: [
          MyUploadFile(id: 1, source: _file('a')),
          MyUploadFile(id: 2, source: _file('b')),
        ],
      ),
      platform: FakePlatform(),
    );
    await tester.pump();
    expect(errors, [MyUploadValidatorError.overQuantity]);
    await _dispose(tester);
  });

  testWidgets('status overlays and circle boxes render', (tester) async {
    await pumpApp(
      tester,
      MyUpload(
        type: MyUploadBoxType.circle,
        multiple: true,
        files: [
          MyUploadFile(
            id: 1,
            source: _file('a'),
            status: MyUploadFileStatus.loading,
            progress: 40,
          ),
          MyUploadFile(
            id: 2,
            source: _file('b'),
            status: MyUploadFileStatus.loading,
          ),
          MyUploadFile(
            id: 3,
            source: _file('c'),
            status: MyUploadFileStatus.retry,
            canDelete: false,
          ),
          MyUploadFile(
            id: 4,
            source: _file('d'),
            status: MyUploadFileStatus.error,
          ),
        ],
      ),
      platform: FakePlatform(),
    );
    expect(find.text('40%'), findsOneWidget);
    expect(find.text('Loading…'), findsOneWidget);
    expect(find.text('Upload again'), findsOneWidget);
    expect(find.text('Error'), findsOneWidget);
    await _dispose(tester);
  });

  test('MyUploadFile value semantics', () {
    final a = MyUploadFile(id: 1, source: 'x');
    expect(a, MyUploadFile(id: 1, source: 'x'));
    expect(a.hashCode, MyUploadFile(id: 1, source: 'x').hashCode);
    final b = a.copyWith(status: MyUploadFileStatus.error, progress: 3);
    expect(b.status, MyUploadFileStatus.error);
    expect(b.id, 1);
    expect(b == a, isFalse);
    expect(a.key, const Key('x'));
    expect(const MyUploadFile(id: 2).key, const Key(''));
    expect(MyUploadFile(id: 3, source: _file('p')).key, const Key('p'));
  });

  group('regressions', () {
    testWidgets('two quick taps pick once', (tester) async {
      final platform = _SlowPlatform();
      await pumpApp(tester, const _Host(), platform: platform);
      await tester.tap(find.byIcon(Icons.add_a_photo));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.add_a_photo));
      await tester.pump();
      platform.pick.complete(_file('a.png'));
      await tester.pump();
      await tester.pump();
      expect(platform.picks, 1);
      final state = tester.state<_HostState>(find.byType(_Host));
      expect(state.events, [MyUploadType.add]);
      await _dispose(tester);
    });

    testWidgets('removed while the picker is open', (tester) async {
      final platform = _SlowPlatform();
      await pumpApp(tester, const _Host(), platform: platform);
      await tester.tap(find.byIcon(Icons.add_a_photo));
      await tester.pump();
      await tester.pumpWidget(buildTestApp(const SizedBox()));
      platform.pick.complete(_file('a.png'));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await _dispose(tester);
    });

    testWidgets('a file whose size cannot be read reports onError', (
      tester,
    ) async {
      final errors = <Object>[];
      final platform = FakePlatform()..picked = _UnreadableFile();
      await pumpApp(
        tester,
        MyUpload(files: const [], sizeLimit: 1, onError: errors.add),
        platform: platform,
      );
      await tester.tap(find.byIcon(LucideIcons.imagePlus));
      await tester.pump();
      await tester.pump();
      expect(errors.single, isA<StateError>());
      await _dispose(tester);
    });

    testWidgets('initial files over max without handlers do not throw', (
      tester,
    ) async {
      final errors = <Object>[];
      await pumpApp(
        tester,
        MyUpload(
          multiple: true,
          max: 1,
          onError: errors.add,
          files: [
            MyUploadFile(id: 1, source: _file('a')),
            MyUploadFile(id: 2, source: _file('b')),
          ],
        ),
        platform: FakePlatform(),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(errors.single, isA<StateError>());
      await _dispose(tester);
    });

    testWidgets('disabled: null is treated as enabled', (tester) async {
      final platform = FakePlatform();
      await pumpApp(
        tester,
        // ignore: avoid_redundant_argument_values
        const MyUpload(files: [], disabled: null),
        platform: platform,
      );
      await tester.tap(find.byIcon(LucideIcons.imagePlus));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(platform.imagePicks, 1);
      await _dispose(tester);
    });
  });
}
