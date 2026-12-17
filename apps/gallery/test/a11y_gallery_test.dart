// Accessibility smoke test over every page of the gallery.
//
// Each page in the gallery's page list is pumped the way the app shows it
// (the app's own route table, theme and MyUILayer setup), scrolled through
// from top to bottom, and checked for:
//
// * tappable semantics nodes without a label (labeledTapTargetGuideline),
// * tappable semantics nodes smaller than 48x48 (androidTapTargetGuideline),
// * exceptions (overflows included) at TextScaler.linear(2.0),
// * exceptions under a right-to-left Directionality.
//
// The two guidelines are re-implemented below, with the same rules as
// flutter_test's, so that intentionally dense controls can be skipped: those
// in [_denseWidgets], text fields, and buttons and switches given an explicit
// `tapTargetSize: MaterialTapTargetSize.shrinkWrap` (the documented opt-out).
// Keep [_denseWidgets] small: anything new that is unlabelled or under 48x48
// must fail this test.
//
// Run with --dart-define=A11Y_VERBOSE=true to print whole error reports and
// longer widget chains.
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_gallery/base/example_base.dart';
import 'package:nexa_gallery/base/example_route.dart';
import 'package:nexa_gallery/config.dart';
import 'package:nexa_gallery/main.dart';
import 'package:nexa_gallery/nexa_catalog.dart';
import 'package:nexa_gallery/theme_notifier.dart';

/// Pages that can't run in a widget test, by [ExamplePageModel.name], with
/// the reason.
///
/// None today. Network images can't load in a test (every request answers
/// 400, and the disk cache has no plugin); those errors are ignored (see
/// [_isNetworkImageError]) and the pages are checked with their error or
/// loading placeholders.
const Map<String, String> _skippedPages = {};

/// Intentionally dense controls, by the runtime type of the component that
/// builds them (private types included), with the reason.
///
/// A node under 48x48 is skipped when the nearest component above it is one
/// of these: the nearest widget whose type is a key here or a nexa `My...`
/// type, skipping the building blocks in [_transparentWidgets]. So a button
/// placed in a table cell is still checked; only the table's own rows,
/// headers and checkboxes are dense.
const Map<String, String> _denseWidgets = {
  'MyTable':
      'Rows and headers are dense (rowHeight + 16, 38 px by default; '
      'documented on MyTable), and so are their 16 px selection checkboxes.',
  'MyTreeItem': 'Tree rows are dense (at least 28 px; documented on MyTree).',
  'MyTag': 'The tag close button is a dense inline control inside the chip.',
  '_UploadButton':
      'The upload delete button is a 36 px corner badge that '
      'must not cover the thumbnail, which opens the file.',
  'MySelect':
      'Select triggers share the 38 px field height of MyInput (also '
      "the phone input's country selector and the colour picker's mode "
      'select); their options are dense list rows.',
  'MyReadMoreText':
      'The paragraph is the expand toggle: an inline text '
      'control (WCAG 2.5.8 inline exception) that keeps the text height.',
};

/// nexa building blocks that are part of the component around them, not a
/// component of their own.
const Set<String> _transparentWidgets = {
  'MyPortal',
  'MyPopover',
  'MyProvider',
  'MyFocusableControlBuilder',
  'MyFocusable',
  'MyDecorator',
  'MyGestureDetector',
  'MyDisabled',
};

/// Whether failures print the full error reports and widget chains.
const bool _verbose = bool.fromEnvironment('A11Y_VERBOSE');

/// The logical size of the test surface: a typical phone.
const Size _surface = Size(412, 915);

void main() {
  configureExampleApp();

  setUpAll(_loadFonts);

  final pages = [
    ...exampleMap.values.expand((models) => models),
    ...sideBarExamplePage,
  ];

  for (final page in pages) {
    final skip = _skippedPages[page.name];

    group('${page.text} (${page.name})', () {
      testWidgets('tappables are labelled and at least 48x48', (tester) async {
        final handle = tester.ensureSemantics();
        final failures = <String>{};
        await _runPage(tester, page, (problems) async {
          await _scrollThrough(tester, problems, () {
            failures.addAll(_checkTapTargets(tester));
          });
        });
        handle.dispose();
        expect(failures, isEmpty, reason: failures.join('\n\n'));
      }, skip: skip != null);

      testWidgets('lays out without exceptions at 2x text', (tester) async {
        await _runPage(
          tester,
          page,
          textScaler: const TextScaler.linear(2),
          (problems) => _scrollThrough(tester, problems, () {}),
        );
      }, skip: skip != null);

      testWidgets('lays out without exceptions right-to-left', (tester) async {
        await _runPage(
          tester,
          page,
          textDirection: TextDirection.rtl,
          (problems) => _scrollThrough(tester, problems, () {}),
        );
      }, skip: skip != null);
    });
  }
}

/// Loads the Geist fonts the app uses, so text is measured as in the app
/// instead of with the wide test font.
Future<void> _loadFonts() async {
  const fonts = {
    'packages/nexa_theme/Geist': [
      'packages/nexa_theme/lib/fonts/geist/Geist-Variable.ttf',
      'packages/nexa_theme/lib/fonts/geist/Geist-Italic-Variable.ttf',
    ],
    'packages/nexa_theme/GeistMono': [
      'packages/nexa_theme/lib/fonts/geist_mono/GeistMono-Variable.ttf',
      'packages/nexa_theme/lib/fonts/geist_mono/GeistMono-Italic-Variable.ttf',
    ],
  };
  for (final MapEntry(key: family, value: assets) in fonts.entries) {
    final loader = FontLoader(family);
    for (final asset in assets) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }
}

/// Pumps the app on the route of [page], as `MyApp` builds it, runs [body]
/// and disposes the page. Every error reported meanwhile (layout overflows
/// included), apart from network images failing to load, fails the test.
Future<void> _runPage(
  WidgetTester tester,
  ExamplePageModel page,
  Future<void> Function(List<String> problems) body, {
  TextScaler textScaler = TextScaler.noScaling,
  TextDirection? textDirection,
}) async {
  tester.view.physicalSize = _surface;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final problems = <String>[];
  final previousOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    if (_isNetworkImageError(details)) return;
    // The summary and the widget that caused it are enough to find it; run
    // with --dart-define=A11Y_VERBOSE=true for the whole report.
    final lines = details.toString(minLevel: DiagnosticLevel.info).split('\n');
    problems.add(lines.take(_verbose ? lines.length : 8).join('\n'));
  };
  try {
    await tester.pumpWidget(
      ProviderScope(
        child: _GalleryTestApp(
          route: MyRoute.pagePath(page),
          textScaler: textScaler,
          textDirection: textDirection,
        ),
      ),
    );
    await tester.pump();
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    _takeException(tester, problems);
    if (problems.isEmpty) await body(problems);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    _takeException(tester, problems);
  } finally {
    FlutterError.onError = previousOnError;
  }
  expect(problems, isEmpty, reason: problems.join('\n\n'));
}

void _takeException(WidgetTester tester, List<String> problems) {
  final exception = tester.takeException();
  if (exception != null) problems.add('$exception');
}

/// Network images can't load in a test (every request answers 400 and the
/// disk cache has no platform plugin); those failures are expected.
bool _isNetworkImageError(FlutterErrorDetails details) {
  final exception = details.exception;
  return exception is NetworkImageLoadException ||
      (details.library == 'image resource service' &&
          (exception is MissingPluginException ||
              exception.toString().contains('HttpException') ||
              exception.toString().contains('statusCode')));
}

/// Scrolls the page's main vertical scrollable from top to bottom, calling
/// [check] at every position, until the end or the first error.
Future<void> _scrollThrough(
  WidgetTester tester,
  List<String> problems,
  void Function() check,
) async {
  check();
  final scrollable = _mainScrollable(tester);
  if (scrollable == null) return;
  final position = scrollable.position;
  for (var i = 0; i < 300 && problems.isEmpty; i++) {
    if (!position.hasContentDimensions ||
        position.pixels >= position.maxScrollExtent - 1) {
      break;
    }
    position.jumpTo(
      (position.pixels + position.viewportDimension * 0.75).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    _takeException(tester, problems);
    check();
  }
}

/// The page's main scrollable: the vertical scrollable that can scroll and
/// shows the most of itself on screen. (A shrink-wrapped list nested in the
/// page is as tall as its content, so its own size says nothing.)
ScrollableState? _mainScrollable(WidgetTester tester) {
  final screen = Offset.zero & _surface;
  ScrollableState? best;
  var bestArea = 0.0;
  for (final element in find.byType(Scrollable).evaluate()) {
    final state = (element as StatefulElement).state as ScrollableState;
    final position = state.position;
    if (position.axis != Axis.vertical ||
        !position.hasContentDimensions ||
        position.maxScrollExtent <= position.minScrollExtent) {
      continue;
    }
    final box = element.renderObject as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) continue;
    final visible = (box.localToGlobal(Offset.zero) & box.size).intersect(
      screen,
    );
    if (visible.isEmpty) continue;
    final area = visible.width * visible.height;
    if (area > bestArea) {
      bestArea = area;
      best = state;
    }
  }
  return best;
}

/// Runs the labelled-tap-target and 48x48 tap-target checks over the
/// semantics tree, skipping the allow-listed dense controls.
List<String> _checkTapTargets(WidgetTester tester) {
  final failures = <String>[];
  Map<int, Element>? owners;
  for (final view in tester.binding.renderViews) {
    final root = view.owner!.semanticsOwner!.rootSemanticsNode!;
    void visit(SemanticsNode node) {
      node.visitChildren((child) {
        visit(child);
        return true;
      });
      final problems = [
        ?_labelProblem(node),
        ?_sizeProblem(view.flutterView, node),
      ];
      if (problems.isEmpty) return;
      final data = node.getSemanticsData();
      owners ??= _semanticsOwners(tester);
      final owner = owners![node.id];
      final elements = owner == null ? const <Element>[] : _ancestors(owner);
      final chain = elements.map(_typeName).toList();
      // Only the size check is waived for dense controls, never the label.
      if (problems.length == 1 &&
          problems.single == _tooSmall &&
          _isDense(data, elements, chain)) {
        return;
      }
      for (final problem in problems) {
        failures.add(
          '$problem: label "${data.label}", tooltip "${data.tooltip}", '
          'size ${node.rect.size}, component ${_component(chain)}\n'
          '  widgets: ${chain.take(_verbose ? 40 : 12).join(' < ')}',
        );
      }
    }

    visit(root);
  }
  return failures;
}

const String _tooSmall = 'Tap target smaller than 48x48';

/// Whether a node under 48x48 is an intentionally dense control.
bool _isDense(SemanticsData data, List<Element> elements, List<String> chain) {
  // Text fields follow the design system's 38-40 px field height (MyInput,
  // MyOtp cells, the stepper field, colour picker channel inputs).
  if (data.flagsCollection.isTextField) return true;
  // An explicit opt-out: `tapTargetSize: MaterialTapTargetSize.shrinkWrap`
  // on the button or switch that owns the node.
  for (final element in elements.take(3)) {
    final widget = element.widget;
    final size = switch (widget) {
      MyButton() => widget.tapTargetSize,
      MySwitch() => widget.tapTargetSize,
      _ => null,
    };
    if (size == MaterialTapTargetSize.shrinkWrap) return true;
  }
  return _denseWidgets.containsKey(_component(chain));
}

/// The nearest component in [chain] (owner first): a key of [_denseWidgets]
/// or a nexa `My...` widget that is not in [_transparentWidgets].
String? _component(List<String> chain) {
  for (final type in chain) {
    if (_denseWidgets.containsKey(type)) return type;
    if (type.startsWith('My') && !_transparentWidgets.contains(type)) {
      return type;
    }
  }
  return null;
}

String? _labelProblem(SemanticsNode node) {
  if (node.isMergedIntoParent ||
      node.isInvisible ||
      node.flagsCollection.isHidden ||
      node.flagsCollection.isTextField) {
    return null;
  }
  final data = node.getSemanticsData();
  if (!data.hasAction(ui.SemanticsAction.longPress) &&
      !data.hasAction(ui.SemanticsAction.tap)) {
    return null;
  }
  if (data.label.isEmpty && data.tooltip.isEmpty) {
    return 'Tappable without a semantics label';
  }
  return null;
}

String? _sizeProblem(ui.FlutterView view, SemanticsNode node) {
  if (node.isMergedIntoParent) return null;
  final data = node.getSemanticsData();
  if ((!data.hasAction(ui.SemanticsAction.longPress) &&
          !data.hasAction(ui.SemanticsAction.tap)) ||
      data.flagsCollection.isHidden ||
      data.flagsCollection.isLink) {
    return null;
  }
  var paintBounds = node.rect;
  SemanticsNode? current = node;
  while (current != null) {
    final transform = current.transform;
    if (transform != null) {
      paintBounds = MatrixUtils.transformRect(transform, paintBounds);
    }
    // Partly scrolled off: checked again at another scroll position.
    if (current.flagsCollection.hasImplicitScrolling &&
        _isAtBoundary(paintBounds, current.rect)) {
      return null;
    }
    current = current.parent;
  }
  if (_isAtBoundary(paintBounds, Offset.zero & view.physicalSize)) return null;
  final size = paintBounds.size / view.devicePixelRatio;
  const min = kMinInteractiveDimension - precisionErrorTolerance;
  if (size.width < min || size.height < min) {
    return _tooSmall;
  }
  return null;
}

bool _isAtBoundary(Rect child, Rect parent) {
  const gap = 0.001;
  return !(child.left - parent.left > gap &&
      parent.right - child.right > gap &&
      child.top - parent.top > gap &&
      parent.bottom - child.bottom > gap);
}

/// Maps semantics node ids to the element whose render object owns them.
Map<int, Element> _semanticsOwners(WidgetTester tester) {
  final owners = <int, Element>{};
  void visit(Element element) {
    if (element is RenderObjectElement) {
      final semantics = element.renderObject.debugSemantics;
      if (semantics != null) owners.putIfAbsent(semantics.id, () => element);
    }
    element.visitChildren(visit);
  }

  tester.binding.rootElement!.visitChildren(visit);
  return owners;
}

/// [element] and its ancestors, nearest first.
List<Element> _ancestors(Element element) {
  final chain = [element];
  element.visitAncestorElements((ancestor) {
    chain.add(ancestor);
    return true;
  });
  return chain;
}

/// The runtime type name of the widget of [element], without type arguments.
String _typeName(Element element) =>
    element.widget.runtimeType.toString().replaceAll(RegExp(r'<.*>'), '');

/// The gallery app as `MyApp` builds it, opened on [route], with optional
/// text scaling and text direction.
class _GalleryTestApp extends ConsumerWidget {
  const _GalleryTestApp({
    required this.route,
    required this.textScaler,
    this.textDirection,
  });

  final String route;
  final TextScaler textScaler;
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeProvider);
    const typography = MyTypography.geist();
    final lightScheme = themeState.colorScheme(brightness: Brightness.light);
    final darkScheme = themeState.colorScheme(brightness: Brightness.dark);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: lightScheme.toMaterialTheme(typography: typography),
      darkTheme: darkScheme.toMaterialTheme(typography: typography),
      themeMode: themeState.mode,
      builder: (context, child) {
        Widget layer = MyUILayer(
          themeMode: themeState.mode,
          theme: lightScheme,
          darkTheme: darkScheme,
          typography: typography,
          platform: const MyPlatformServices(),
          child: child,
        );
        if (textDirection != null) {
          layer = Directionality(textDirection: textDirection!, child: layer);
        }
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: textScaler),
          child: layer,
        );
      },
      initialRoute: route,
      onGenerateInitialRoutes: (name) => [
        MyRoute.onGenerateRoute(RouteSettings(name: name)),
      ],
      onGenerateRoute: MyRoute.onGenerateRoute,
    );
  }
}
