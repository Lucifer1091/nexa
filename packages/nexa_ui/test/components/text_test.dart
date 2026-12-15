import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

const _lorem =
    'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod '
    'tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim '
    'veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea '
    'commodo consequat. Duis aute irure dolor in reprehenderit in voluptate.';

/// Fires the tap recognizer of the read more / read less link. The text is a
/// SelectableText, which the textRange finders cannot hit.
void _tapLink(WidgetTester tester, String label) {
  final span = tester
      .widget<SelectableText>(find.byType(SelectableText))
      .textSpan!;
  TapGestureRecognizer? recognizer;
  span.visitChildren((child) {
    if (child is TextSpan && child.text == label) {
      recognizer = child.recognizer as TapGestureRecognizer?;
    }
    return true;
  });
  recognizer!.onTap!();
}

void main() {
  testWidgets('MyText applies its flattened style parameters', (tester) async {
    await pumpApp(
      tester,
      Column(
        children: [
          const MyText(
            'styled',
            fontSize: 20,
            fontWeight: FontWeight.bold,
            textColor: Colors.red,
            isTextThrough: true,
            lineThroughColor: Colors.blue,
            backgroundColor: Colors.yellow,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const MyText(null),
          Builder(
            builder: (context) => MyText.rich(
              MyTextSpan(
                context: context,
                text: 'rich',
                textColor: Colors.green,
                isTextThrough: true,
                children: [MyTextSpan(text: ' child', fontSize: 10)],
              ),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
    final text = tester.widget<Text>(find.text('styled'));
    expect(text.style!.fontSize, 20);
    expect(text.style!.color, Colors.red);
    expect(text.style!.decoration, TextDecoration.lineThrough);
    expect(find.text('rich child', findRichText: true), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('MyReadMoreText expands and collapses (length mode)', (
    tester,
  ) async {
    await pumpApp(tester, const MyReadMoreText(_lorem, trimLength: 20));
    expect(find.textContaining('...read more', findRichText: true), findsOne);
    expect(find.textContaining('Duis aute', findRichText: true), findsNothing);

    _tapLink(tester, ' ...read more');
    await tester.pump();
    expect(find.textContaining('Duis aute', findRichText: true), findsOne);
    expect(find.textContaining('read less', findRichText: true), findsOne);

    _tapLink(tester, ' read less');
    await tester.pump();
    expect(find.textContaining('Duis aute', findRichText: true), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('MyReadMoreText trims by lines', (tester) async {
    await pumpApp(
      tester,
      const Column(
        children: [
          SizedBox(
            width: 200,
            child: MyReadMoreText(
              _lorem,
              trimMode: MyTrimMode.line,
              trimLines: 2,
              colorClickableText: Colors.pink,
              semanticsLabel: 'lorem',
            ),
          ),
          MyReadMoreText('short', trimMode: MyTrimMode.line),
          MyReadMoreText('short'),
        ],
      ),
    );
    expect(find.textContaining('...read more', findRichText: true), findsOne);
    expect(find.text('short', findRichText: true), findsNWidgets(2));
    await disposeApp(tester);
  });

  testWidgets('MyDropCapText renders every mode', (tester) async {
    await pumpApp(
      tester,
      SizedBox(
        width: 400,
        child: Column(
          children: [
            for (final mode in MyDropCapMode.values)
              MyDropCapText(_lorem, mode: mode),
            const MyDropCapText(
              'Hello **bold** _italic_ ++under++ text',
              parseInlineMarkdown: true,
              dropCapChars: 2,
              forceNoDescent: true,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const MyDropCapText(
              _lorem,
              position: MyDropCapPosition.end,
              textDirection: TextDirection.rtl,
              dropCapPadding: EdgeInsets.all(4),
              indentation: Offset(4, 0),
            ),
            const MyDropCapText(
              _lorem,
              dropCap: MyDropCap(
                width: 40,
                height: 40,
                child: Icon(Icons.star),
              ),
            ),
            const MyDropCapText(''),
            const MyDropCapText('A'),
          ],
        ),
      ),
      scrollable: true,
    );
    expect(find.byIcon(Icons.star), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('MyCircularText paints items in both positions', (tester) async {
    List<MyCircularTextItem> items() => [
      for (final alignment in MyStartAngleAlignment.values)
        for (final direction in MyCircularTextDirection.values)
          MyCircularTextItem(
            text: const MyText('CIRCLE', style: TextStyle(fontSize: 14)),
            startAngle: 45,
            startAngleAlignment: alignment,
            direction: direction,
          ),
    ];
    await pumpApp(
      tester,
      Column(
        children: [
          MyCircularText(
            radius: 80,
            backgroundPaint: Paint()..color = Colors.grey,
            children: items(),
          ),
          MyCircularText(
            radius: 60,
            position: MyCircularTextPosition.outside,
            children: items(),
          ),
        ],
      ),
      scrollable: true,
    );
    // Repaint with changed items so shouldRepaint compares them.
    await tester.pumpWidget(
      buildTestApp(
        MyCircularText(
          radius: 80,
          children: [MyCircularTextItem(text: const MyText('OTHER'))],
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(MyCircularText), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('MyText does not forward its GlobalKey to the inner Text', (
    tester,
  ) async {
    await pumpApp(tester, MyText('keyed', key: GlobalKey()));
    expect(tester.takeException(), isNull);
    expect(find.text('keyed'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('MyCircularText repaints when a trailing item is removed', (
    tester,
  ) async {
    final first = MyCircularTextItem(text: const MyText('ONE'));
    final second = MyCircularTextItem(text: const MyText('TWO'));
    RenderCustomPaint render() => tester.renderObject<RenderCustomPaint>(
      find
          .descendant(
            of: find.byType(MyCircularText),
            matching: find.byType(CustomPaint),
          )
          .first,
    );

    await pumpApp(tester, MyCircularText(children: [first, second]));
    final before = render().painter!;
    await tester.pumpWidget(buildTestApp(MyCircularText(children: [first])));
    expect(render().painter!.shouldRepaint(before), isTrue);
    await disposeApp(tester);
  });

  testWidgets('MyReadMoreText trims whole characters, never half an emoji', (
    tester,
  ) async {
    await pumpApp(tester, MyReadMoreText('😀' * 30, trimLength: 3));
    final span = tester
        .widget<SelectableText>(find.byType(SelectableText))
        .textSpan!;
    expect(span.text, '😀😀😀');
    await disposeApp(tester);
  });

  testWidgets('MyReadMoreText renders with the scaler it measured with', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const SizedBox(
        width: 200,
        child: MyReadMoreText(
          _lorem,
          trimMode: MyTrimMode.line,
          textScaleFactor: TextScaler.linear(2),
        ),
      ),
    );
    expect(
      tester.widget<SelectableText>(find.byType(SelectableText)).textScaler,
      const TextScaler.linear(2),
    );
    await disposeApp(tester);
  });
}
