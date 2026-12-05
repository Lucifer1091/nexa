import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

const _wide = Size(1000, 1600);

void main() {
  group('MyProgress', () {
    testWidgets('every type, status and label position renders', (
      tester,
    ) async {
      await pumpApp(
        tester,
        Column(
          children: [
            for (final type in MyProgressType.values)
              for (final status in MyProgressStatus.values)
                for (final position in MyProgressLabelPosition.values)
                  MyProgress(
                    type: type,
                    value: 0.6,
                    progressStatus: status,
                    progressLabelPosition: position,
                    strokeWidth: type == MyProgressType.linear ? 8 : null,
                    circleRadius: type == MyProgressType.linear ? null : 20,
                  ),
          ],
        ),
        size: _wide,
        scrollable: true,
      );
      await tester.pumpAndSettle();
      expect(find.text('60%'), findsWidgets);
      await disposeApp(tester);
    });

    testWidgets('value is clamped and animates on change', (tester) async {
      var value = 0.2;
      late StateSetter setState;
      await pumpApp(
        tester,
        StatefulBuilder(
          builder: (context, set) {
            setState = set;
            return MyProgress(type: MyProgressType.linear, value: value);
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('20%'), findsOneWidget);
      setState(() => value = 3);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pumpAndSettle();
      expect(find.text('100%'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('custom labels, colours and taps', (tester) async {
      var taps = 0;
      var longPresses = 0;
      await pumpApp(
        tester,
        Column(
          children: [
            MyProgress(
              type: MyProgressType.micro,
              value: 0.5,
              label: const MyIconLabel(Icons.play_arrow),
              onTap: () => taps++,
              onLongPress: () => longPresses++,
            ),
            MyProgress(
              type: MyProgressType.linear,
              value: 0.4,
              label: const MyTextLabel('custom'),
              color: Colors.red,
              backgroundColor: Colors.grey,
              linearBorderRadius: BorderRadius.zero,
              labelWidgetWidth: 60,
              labelWidgetAlignment: Alignment.centerRight,
              progressLabelPosition: MyProgressLabelPosition.right,
            ),
            MyProgress(
              type: MyProgressType.circular,
              value: 0.4,
              showLabel: false,
            ),
            MyProgress(
              type: MyProgressType.linear,
              customProgressLabel: const Text('own label'),
              strokeWidth: -1,
              animationDuration: 0,
            ),
          ],
        ),
        size: _wide,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.play_arrow));
      await tester.longPress(find.byIcon(Icons.play_arrow));
      expect(taps, 1);
      expect(longPresses, 1);
      expect(find.text('custom'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('MyProgressCircular paints', (tester) async {
      await pumpApp(
        tester,
        const Center(
          child: MyProgressCircular(
            value: 0.5,
            strokeWidth: 4,
            backgroundColor: Colors.grey,
            valueColor: AlwaysStoppedAnimation(Colors.blue),
            circleRadius: 30,
          ),
        ),
      );
      expect(find.byType(MyProgressCircular), findsOneWidget);
      await disposeApp(tester);
    });
  });

  group('MySkeleton', () {
    testWidgets('themes, presets and animations render and dispose', (
      tester,
    ) async {
      await pumpApp(
        tester,
        Column(
          children: [
            for (final theme in MySkeletonTheme.values)
              MySkeleton(theme: theme),
            MySkeleton(animation: MySkeletonAnimation.none),
            MySkeleton.lines(count: 1),
            MySkeleton.lines(count: 4, rowSpacing: 4),
            MySkeleton.card(mediaHeight: 60),
            for (final direction in MySkeletonDirection.values)
              MySkeleton(
                style: MySkeletonStyle(
                  direction: direction,
                  duration: const Duration(milliseconds: 300),
                ),
              ),
            MySkeleton(style: const MySkeletonStyle(enabled: false)),
          ],
        ),
        size: const Size(1000, 2400),
      );
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.byType(MySkeleton), findsWidgets);
      await disposeApp(tester);
    });

    testWidgets('custom row/col layout with every item kind', (tester) async {
      await pumpApp(
        tester,
        Column(
          children: [
            MySkeleton.fromRowCol(
              rowCol: MySkeletonRowCol(
                style: MySkeletonRowColStyle(rowSpacing: (_) => 6),
                objects: [
                  const [
                    MySkeletonItem.circle(),
                    MySkeletonItem.spacer(width: 8),
                    MySkeletonItem.rect(width: 60, height: 40, flex: null),
                    MySkeletonItem.text(margin: EdgeInsets.all(2)),
                  ],
                  [
                    MySkeletonItem(
                      width: 100,
                      style: MySkeletonItemStyle(background: (_) => Colors.red),
                    ),
                    const MySkeletonItem.text(flex: 2),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(MySkeleton), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('switching the style restarts the animation', (tester) async {
      var enabled = true;
      late StateSetter setState;
      await pumpApp(
        tester,
        StatefulBuilder(
          builder: (context, set) {
            setState = set;
            return Column(
              children: [MySkeleton(style: MySkeletonStyle(enabled: enabled))],
            );
          },
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      setState(() => enabled = false);
      await tester.pump(const Duration(milliseconds: 100));
      setState(() => enabled = true);
      await tester.pump(const Duration(milliseconds: 100));
      await disposeApp(tester);
    });
  });

  testWidgets('MyResult renders every theme', (tester) async {
    await pumpApp(
      tester,
      Column(
        children: [
          for (final theme in MyResultTheme.values)
            MyResult(
              theme: theme,
              title: 'result ${theme.name}',
              subtitle: 'sub',
            ),
          const MyResult(
            icon: Icon(Icons.star),
            iconSize: 20,
            iconColor: Colors.red,
            title: 'custom',
            titleStyle: TextStyle(fontSize: 12),
            subtitleStyle: TextStyle(fontSize: 10),
          ),
        ],
      ),
      size: _wide,
      scrollable: true,
    );
    for (final theme in MyResultTheme.values) {
      expect(find.text('result ${theme.name}'), findsOneWidget);
    }
    expect(find.byIcon(Icons.star), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('MyError variants and the retry action', (tester) async {
    var retries = 0;
    await pumpApp(
      tester,
      Column(
        children: [
          MyError.generic(onAction: () => retries++, buttonText: 'Retry'),
          const MyError.empty(),
          const MyError.noInternet(),
          const MyError.restricted(),
          const MyError.pageNotFound(),
          const MyError(
            type: MyErrorType.empty,
            title: 'custom',
            action: Text('custom action'),
            icon: Icon(Icons.star),
          ),
        ],
      ),
      size: _wide,
      scrollable: true,
    );
    expect(find.text('Something Went Wrong !!'), findsOneWidget);
    expect(find.text('No Records Found !!'), findsOneWidget);
    expect(find.text('custom action'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retries, 1);
    await disposeApp(tester);
  });

  testWidgets('MyFooter text, links and brand', (tester) async {
    final tapped = <String>[];
    await pumpApp(
      tester,
      Column(
        children: [
          const MyFooter(MyFooterType.text, text: 'plain footer'),
          MyFooter(
            MyFooterType.link,
            text: 'link footer',
            links: [
              MyLink(text: 'First', onTap: (_) => tapped.add('first')),
              MyLink(text: 'Second', onTap: (_) => tapped.add('second')),
            ],
          ),
          const MyFooter(MyFooterType.link, text: 'no links'),
          const MyFooter(MyFooterType.brand, text: 'brand text'),
        ],
      ),
      size: _wide,
    );
    expect(find.text('plain footer'), findsOneWidget);
    expect(find.text('no links'), findsOneWidget);
    expect(find.text('brand text'), findsOneWidget);
    await tester.tap(find.text('Second'));
    expect(tapped, ['second']);
    await disposeApp(tester);
  });
}
