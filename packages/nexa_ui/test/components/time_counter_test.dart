import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

void main() {
  testWidgets('counts down, reports changes and calls onFinish once', (
    tester,
  ) async {
    var finished = 0;
    final changes = <int>[];
    await pumpApp(
      tester,
      MyTimeCounter(
        time: 3000,
        format: 'mm:ss',
        onChange: changes.add,
        onFinish: () => finished++,
      ),
    );
    expect(find.text('03'), findsOneWidget);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.text('01'), findsOneWidget);
    expect(changes, isNotEmpty);
    expect(changes.last, lessThan(3000));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('00'), findsNWidgets(2));
    expect(finished, 1);
    await disposeApp(tester);
  });

  testWidgets('controller pauses, resumes and resets', (tester) async {
    final controller = MyTimeCounterController();
    addTearDown(controller.dispose);
    await pumpApp(
      tester,
      MyTimeCounter(
        time: 10000,
        autoStart: false,
        format: 'ss',
        controller: controller,
      ),
    );
    expect(find.text('10'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('10'), findsOneWidget, reason: 'autoStart is off');

    controller.start();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2100));
    expect(find.text('07'), findsOneWidget);

    controller.pause();
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('07'), findsOneWidget);

    controller.resume();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('06'), findsOneWidget);

    controller.reset(5000);
    await tester.pump();
    expect(find.text('05'), findsOneWidget);
    expect(controller.time, 5000);
    controller.reset(4000);
    await tester.pump();
    expect(find.text('04'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('counts up and renders every style', (tester) async {
    var finished = false;
    await pumpApp(
      tester,
      Column(
        children: [
          MyTimeCounter(
            time: 2000,
            direction: MyTimeCounterDirection.up,
            format: 'ss',
            onFinish: () => finished = true,
          ),
          for (final size in MyTimeCounterSize.values)
            for (final theme in MyTimeCounterTheme.values)
              MyTimeCounter(
                time: 90061001,
                size: size,
                theme: theme,
                autoStart: false,
                format: 'DD:HH:mm:ss',
                millisecond: true,
              ),
          const MyTimeCounter(
            time: 3661000,
            autoStart: false,
            splitWithUnit: true,
          ),
          MyTimeCounter(
            time: 5000,
            autoStart: false,
            content: (time) => Text('custom $time'),
          ),
        ],
      ),
      size: const Size(1200, 1600),
    );
    expect(find.text('custom 5000'), findsOneWidget);
    expect(find.text('00'), findsWidgets);
    for (var i = 0; i < 25; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(finished, isTrue);
    await disposeApp(tester);
  });

  testWidgets('changing time restarts the counter', (tester) async {
    await pumpApp(tester, const MyTimeCounter(time: 5000, format: 'ss'));
    await tester.pumpWidget(
      buildTestApp(const MyTimeCounter(time: 9000, format: 'ss')),
    );
    await tester.pump();
    expect(find.text('09'), findsOneWidget);
    await disposeApp(tester);
  });
}
