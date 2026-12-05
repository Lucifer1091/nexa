import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

void main() {
  testWidgets('MyLink tap passes its uri, disabled ignores taps', (
    tester,
  ) async {
    final tapped = <Uri?>[];
    final uri = Uri.parse('https://example.com');
    await pumpApp(
      tester,
      Column(
        children: [
          MyLink(text: 'Open', uri: uri, onTap: tapped.add),
          MyLink(text: 'Disabled', enabled: false, onTap: tapped.add),
        ],
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pump();
    expect(tapped, [uri]);
    await tester.tap(find.text('Disabled'));
    await tester.pump();
    expect(tapped, [uri]);
    await disposeApp(tester);
  });

  testWidgets('MyLink renders every type, style and size', (tester) async {
    await pumpApp(
      tester,
      Column(
        children: [
          for (final type in MyLinkType.values)
            for (final style in MyLinkStyle.values)
              for (final enabled in [true, false])
                MyLink(
                  text: '$type $style $enabled',
                  type: type,
                  style: style,
                  enabled: enabled,
                ),
          for (final size in MyLinkSize.values)
            MyLink(text: 'size $size', size: size, type: MyLinkType.withPrefix),
          const MyLink(
            text: 'custom',
            type: MyLinkType.withSuffix,
            icon: Icon(Icons.star),
            color: Colors.purple,
            fontSize: 20,
            iconSize: 10,
            gap: 2,
          ),
        ],
      ),
      size: const Size(800, 3000),
      scrollable: true,
    );
    expect(find.byIcon(Icons.star), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('MyLinkText opens links through the platform delegate', (
    tester,
  ) async {
    final platform = FakePlatform();
    await pumpApp(
      tester,
      const MyLinkText('Visit https://example.com/page?x=1 now'),
      platform: platform,
    );
    await tester.tapOnText(find.textRange.ofSubstring('https://example.com'));
    await tester.pump();
    expect(platform.opened, [Uri.parse('https://example.com/page?x=1')]);
    await disposeApp(tester);
  });

  testWidgets('MyLinkText uses onLinkTap, trims params, handles plain text', (
    tester,
  ) async {
    final tapped = <String>[];
    Widget build(String text) => Column(
      children: [
        MyLinkText(text, shouldTrimParams: true, onLinkTap: tapped.add),
        const MyLinkText('no links here', maxLines: 1),
      ],
    );
    await pumpApp(tester, build('a https://a.dev/x?y=2 b http://b.dev c'));
    expect(find.textContaining('?y=2', findRichText: true), findsNothing);
    await tester.tapOnText(find.textRange.ofSubstring('http://b.dev'));
    expect(tapped, ['http://b.dev']);
    expect(find.text('no links here'), findsOneWidget);

    // Changing the text re-parses the links.
    await tester.pumpWidget(buildTestApp(build('now https://c.dev')));
    await tester.pump();
    await tester.tapOnText(find.textRange.ofSubstring('https://c.dev'));
    expect(tapped, ['http://b.dev', 'https://c.dev']);
    await disposeApp(tester);
  });
}
