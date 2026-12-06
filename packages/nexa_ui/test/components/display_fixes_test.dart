import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

/// A platform delegate whose [openUrl] fails, by returning false or by
/// throwing when [error] is set.
final class _FailingPlatform implements MyPlatformDelegate {
  _FailingPlatform({this.error});

  final Object? error;

  @override
  Future<bool> openUrl(Uri url) async {
    if (error != null) throw error!;
    return false;
  }

  @override
  Future<MyPickedFile?> pickImage() async => null;

  @override
  Future<List<MyPickedFile>> pickImages() async => const <MyPickedFile>[];

  @override
  Future<MyPickedFile?> pickVideo() async => null;
}

const _launchFailed = 'Could not open link. Please try again later.';

void main() {
  testWidgets('MyText follows the ambient text scaler by default', (
    tester,
  ) async {
    await pumpApp(
      tester,
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: const Column(
            children: [MyText('scaled'), MyText('fixed', textScaler: 1.5)],
          ),
        ),
      ),
    );
    RichText paragraph(String text) => tester.widget<RichText>(
      find.descendant(
        of: find.widgetWithText(MyText, text),
        matching: find.byType(RichText),
      ),
    );
    expect(paragraph('scaled').textScaler, const TextScaler.linear(2));
    expect(paragraph('fixed').textScaler, const TextScaler.linear(1.5));
    await disposeApp(tester);
  });

  testWidgets('MyBadge without a value shows a dot, never "null"', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Column(
        children: [
          MyBadge(MyBadgeType.message),
          MyBadge(MyBadgeType.bubble),
          MyBadge(MyBadgeType.square),
          MyBadge(MyBadgeType.subscript),
        ],
      ),
    );
    expect(find.text('null'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(MyBadge),
        matching: find.byWidgetPredicate((w) => w is Text && w.data != ''),
      ),
      findsNothing,
    );
    // The value-less message badge is drawn as the 8x8 red point.
    expect(tester.getSize(find.byType(MyBadge).first), const Size(8, 8));
    await disposeApp(tester);
  });

  testWidgets('MyBadge.style is merged over the derived style', (tester) async {
    await pumpApp(
      tester,
      const MyBadge(
        MyBadgeType.message,
        count: 5,
        textColor: Color(0xFF00FF00),
        style: TextStyle(fontSize: 30),
      ),
    );
    final style = tester.widget<Text>(find.text('5')).style!;
    expect(style.fontSize, 30);
    expect(style.color, const Color(0xFF00FF00));
    expect(style.fontWeight, FontWeight.w500);
    await disposeApp(tester);
  });

  testWidgets('MyBanner draws the ribbon bannerWidth wide', (tester) async {
    await pumpApp(
      tester,
      const MyBanner(
        label: 'NEW',
        bannerWidth: 150,
        child: SizedBox(width: 200, height: 200),
      ),
    );
    final ribbon = find.descendant(
      of: find.byType(MyBanner),
      matching: find.byType(ClipPath),
    );
    expect(tester.getSize(ribbon), const Size(150, 150));
    await disposeApp(tester);
  });

  testWidgets('MyResult applies iconSize and iconColor to the default icon', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const MyResult(
        theme: MyResultTheme.success,
        title: 'Done',
        iconSize: 40,
        iconColor: Color(0xFF0000FF),
      ),
    );
    final icon = tester.widget<Icon>(find.byType(Icon));
    expect(icon.size, 40);
    expect(icon.color, const Color(0xFF0000FF));
    await disposeApp(tester);
  });

  testWidgets('MyTooltip.height sets the minimum height', (tester) async {
    await pumpApp(
      tester,
      const Column(
        children: [
          MyTooltip(message: 'a', height: 50, child: Text('one')),
          MyTooltip(
            message: 'b',
            height: 60,
            constraints: BoxConstraints(maxWidth: 100),
            child: Text('two'),
          ),
        ],
      ),
    );
    final tooltips = tester.widgetList<Tooltip>(find.byType(Tooltip)).toList();
    expect(tooltips[0].constraints, const BoxConstraints(minHeight: 50));
    expect(
      tooltips[1].constraints,
      const BoxConstraints(minHeight: 60, maxWidth: 100),
    );
    await disposeApp(tester);
  });

  testWidgets('MyBreadcrumbLink applies normalColor and hoverColor', (
    tester,
  ) async {
    const normal = Color(0xFFFF0000);
    const hover = Color(0xFF00FF00);
    await pumpApp(
      tester,
      Center(
        child: MyBreadcrumbLink(
          text: 'Home',
          normalColor: normal,
          hoverColor: hover,
          onTap: () {},
        ),
      ),
    );
    Color? color() => tester.widget<Text>(find.text('Home')).style?.color;
    expect(color(), normal);

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(tester.getCenter(find.text('Home')));
    await tester.pump();
    expect(color(), hover);

    await gesture.moveTo(Offset.zero);
    await tester.pump();
    expect(color(), normal);
    await disposeApp(tester);
  });

  testWidgets('MyCheckbox.duration animates the default indicator', (
    tester,
  ) async {
    const duration = Duration(milliseconds: 200);
    await pumpApp(
      tester,
      const MyCheckbox(title: 'Check', checked: true, duration: duration),
    );
    final animated = find.descendant(
      of: find.byType(MyCheckbox),
      matching: find.byWidgetPredicate(
        (w) => w is AnimatedContainer && w.duration == duration,
      ),
    );
    expect(animated, findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('MyDecorator.borderWidth sets the focus border width', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Center(
        child: MyDecorator(
          focused: true,
          borderWidth: 5,
          child: SizedBox(width: 40, height: 40),
        ),
      ),
    );
    expect(
      find.byType(MyDecorator),
      paints..something((method, arguments) {
        if (method != #drawDRRect) return false;
        final outer = arguments[0] as RRect;
        final inner = arguments[1] as RRect;
        return outer.width - inner.width == 10;
      }),
    );
    await disposeApp(tester);
  });

  testWidgets('MyFavoriteButton shows icon when unselected, selectedIcon '
      'when selected', (tester) async {
    await pumpApp(
      tester,
      const MyFavoriteButton(icon: Icons.star_border, selectedIcon: Icons.star),
    );
    expect(find.byIcon(Icons.star_border), findsOneWidget);
    expect(find.byIcon(Icons.star), findsNothing);
    await tester.tap(find.byType(MyFavoriteButton));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.star), findsOneWidget);
    expect(find.byIcon(Icons.star_border), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('MyLinkText shows a message when the link cannot be opened', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const MyLinkText('Visit https://example.com now'),
      platform: _FailingPlatform(),
    );
    await tester.tapOnText(find.textRange.ofSubstring('https://example.com'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.text(_launchFailed), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('MyLinkText reports a throwing delegate instead of throwing', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const MyLinkText('Visit https://example.com now'),
      platform: _FailingPlatform(error: StateError('no browser')),
    );
    await tester.tapOnText(find.textRange.ofSubstring('https://example.com'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isA<StateError>());
    expect(find.text(_launchFailed), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('MyUpload calls onCancel when nothing is picked', (tester) async {
    var cancels = 0;
    final platform = FakePlatform();
    await pumpApp(
      tester,
      MyUpload(
        files: const [],
        addIcon: Icons.add_a_photo,
        onCancel: () => cancels++,
        onChange: (_, _) => fail('nothing was picked'),
      ),
      platform: platform,
    );
    await tester.tap(find.byIcon(Icons.add_a_photo));
    await tester.pump();
    expect(platform.imagePicks, 1);
    expect(cancels, 1);
    await disposeApp(tester);
  });

  testWidgets('MyTable sorts a copy and keeps indices into data', (
    tester,
  ) async {
    final data = <Json>[
      {'name': 'Carol'},
      {'name': 'Alice'},
      {'name': 'Bob'},
    ];
    final taps = <(int, Object?)>[];
    await pumpApp(
      tester,
      MyTable(
        columns: [MyTableColumn(title: 'Name', field: 'name', sortable: true)],
        data: data,
        onCellTap: (index, row, _) => taps.add((index, row?['name'])),
      ),
    );
    List<String> names() => [
      for (final text in tester.widgetList<Text>(find.byType(Text)))
        if (const ['Alice', 'Bob', 'Carol'].contains(text.data)) text.data!,
    ];
    final sort = find.descendant(
      of: find.byType(MyGestureDetector),
      matching: find.byType(CustomPaint),
    );

    await tester.tap(sort.first);
    await tester.pump();
    expect(names(), ['Alice', 'Bob', 'Carol']);
    expect([for (final row in data) row['name']], ['Carol', 'Alice', 'Bob']);

    // Tapping the first displayed row reports its index in data.
    await tester.tap(find.text('Alice'));
    expect(taps, [(1, 'Alice')]);

    // The third tap restores the original order.
    await tester.tap(sort.first);
    await tester.pump();
    await tester.tap(sort.first);
    await tester.pump();
    expect(names(), ['Carol', 'Alice', 'Bob']);
    await disposeApp(tester);
  });
}
