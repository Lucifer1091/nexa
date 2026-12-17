import 'dart:io';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/fonts.dart';
import '../support/pump.dart';

/// The tag of every golden test (declared in `dart_test.yaml`).
const goldenTag = 'golden';

/// The share of pixels that may differ from a baseline before a golden test
/// fails (0.5%), so small antialiasing changes between macOS versions pass.
const goldenTolerance = 0.005;

/// The date every golden scene sees as "now".
final goldenNow = DateTime(2026, 3, 11, 9, 30);

/// Why golden tests are skipped on Linux and Windows.
const _skipReason =
    'Golden baselines are rendered on macOS; font rasterization differs on '
    'other platforms. Run `flutter test --tags golden` on a Mac '
    '(see test/goldens/README.md).';

/// The three renderings of every scene.
enum GoldenMode {
  /// Light theme, left-to-right.
  light(Brightness.light, TextDirection.ltr),

  /// Dark theme, left-to-right.
  dark(Brightness.dark, TextDirection.ltr),

  /// Light theme, right-to-left.
  rtl(Brightness.light, TextDirection.rtl);

  const GoldenMode(this.brightness, this.textDirection);

  /// The theme brightness.
  final Brightness brightness;

  /// The ambient text direction of the scene.
  final TextDirection textDirection;
}

/// Declares the golden scenes of one file: [body] calls [goldenScene].
///
/// Loads the real fonts and installs [TolerantGoldenComparator] for the
/// file, and skips everything off macOS.
void goldenGroup(String description, void Function() body) {
  group(description, () {
    setUpAll(() async {
      await loadRealFonts();
      final previous = goldenFileComparator;
      if (previous is LocalFileComparator) {
        goldenFileComparator = TolerantGoldenComparator(
          previous.basedir.resolve('golden_test.dart'),
        );
        addTearDown(() => goldenFileComparator = previous);
      }
    });
    body();
  }, skip: Platform.isMacOS ? null : _skipReason);
}

/// Declares one golden test per [GoldenMode] for the scene called [name].
///
/// The scene is [builder]'s widget, padded by 16 and aligned to the top
/// start, on a [size] surface (logical pixels, device pixel ratio 1). Its
/// baselines are `baselines/<name>.<mode>.png`.
///
/// [act] runs after the first frame (to open a toast, for example); unless
/// [settle] is false, animations then settle. [reduceMotion] sets
/// [MediaQueryData.disableAnimations]. After the capture, time advances by
/// [drain] (in half-second frames) so timers such as a toast's run out.
void goldenScene(
  String name,
  WidgetBuilder builder, {
  Size size = const Size(400, 300),
  Future<void> Function(WidgetTester tester, BuildContext context)? act,
  bool settle = true,
  bool reduceMotion = false,
  Duration drain = Duration.zero,
}) {
  for (final mode in GoldenMode.values) {
    testWidgets('$name (${mode.name})', tags: const [goldenTag], (
      tester,
    ) async {
      await withClock(Clock.fixed(goldenNow), () async {
        setSurface(tester, size);
        late BuildContext pageContext;
        await tester.pumpWidget(
          buildGoldenApp(
            Builder(
              builder: (context) {
                pageContext = context;
                return builder(context);
              },
            ),
            mode: mode,
            reduceMotion: reduceMotion,
          ),
        );
        await tester.pump();
        if (act != null) await act(tester, pageContext);
        if (settle) await tester.pumpAndSettle();
        await expectLater(
          find.byKey(_boundaryKey),
          matchesGoldenFile('baselines/$name.${mode.name}.png'),
        );
        for (var t = Duration.zero; t < drain; t += _frame) {
          await tester.pump(_frame);
        }
        await disposeApp(tester);
      });
    });
  }
}

const _frame = Duration(milliseconds: 500);

final _boundaryKey = GlobalKey(debugLabel: 'golden boundary');

/// The app shell of a golden scene: [MyUILayer] with the default `blue`
/// scheme in the brightness of [mode], the Material theme built from the
/// same scheme, and [child] on a [Scaffold] in the text direction of [mode].
///
/// The captured boundary wraps the Navigator, so toasts and dialogs shown in
/// its Overlay are part of the image.
Widget buildGoldenApp(
  Widget child, {
  GoldenMode mode = GoldenMode.light,
  bool reduceMotion = false,
}) {
  final scheme = MyColorScheme.fromName('blue', brightness: mode.brightness);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: scheme.toMaterialTheme(),
    builder: (context, navigator) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
      child: MyUILayer(
        theme: scheme,
        themeMode: mode.brightness == Brightness.dark
            ? ThemeMode.dark
            : ThemeMode.light,
        enableThemeAnimation: false,
        child: Directionality(
          textDirection: mode.textDirection,
          child: RepaintBoundary(key: _boundaryKey, child: navigator),
        ),
      ),
    ),
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Align(alignment: AlignmentDirectional.topStart, child: child),
      ),
    ),
  );
}

/// A [LocalFileComparator] that passes when at most [tolerance] of the
/// pixels differ from the baseline.
///
/// Failures still write the masked and isolated diff images to the
/// `failures/` folder next to the test file.
class TolerantGoldenComparator extends LocalFileComparator {
  /// Creates a comparator for golden files relative to [testFile].
  TolerantGoldenComparator(super.testFile, {this.tolerance = goldenTolerance});

  /// The share of pixels (0 to 1) that may differ.
  final double tolerance;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    try {
      if (result.passed || result.diffPercent <= tolerance) return true;
      final error = await generateFailureOutput(result, golden, basedir);
      throw FlutterError(error);
    } finally {
      result.dispose();
    }
  }
}
