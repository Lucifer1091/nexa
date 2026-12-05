import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

Future<BuildContext> _pumpApp(WidgetTester tester) async {
  late BuildContext context;
  await tester.pumpWidget(
    MaterialApp(
      builder: (_, child) =>
          MyUILayer(theme: MyColorScheme.fromName('blue'), child: child!),
      home: Builder(
        builder: (c) {
          context = c;
          return const Scaffold();
        },
      ),
    ),
  );
  await tester.pump();
  return context;
}

void main() {
  group('LifecycleEventHandler', () {
    testWidgets('statePrevious stays correct with several handlers', (
      tester,
    ) async {
      final seen = <AppLifecycleState>[];
      final handlers = [
        for (var i = 0; i < 2; i++)
          LifecycleEventHandler.listenLifecycle(onChangeState: seen.add),
      ];
      addTearDown(
        () => handlers.forEach(LifecycleEventHandler.unlistenLifecycle),
      );

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);

      expect(LifecycleEventHandler.stateCurrent, AppLifecycleState.hidden);
      // Each handler used to overwrite the shared previous state, so with two
      // handlers statePrevious ended up equal to stateCurrent.
      expect(LifecycleEventHandler.statePrevious, AppLifecycleState.inactive);
      expect(LifecycleEventHandler.isPaused, isTrue);
      expect(seen, [
        AppLifecycleState.inactive,
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.hidden,
      ]);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      expect(LifecycleEventHandler.isPaused, isFalse);
    });
  });

  group('MyActionSheet', () {
    testWidgets('close() removes the sheet, not a dialog shown above it', (
      tester,
    ) async {
      final context = await _pumpApp(tester);
      final sheet = MyActionSheet(
        context,
        items: [ActionSheetItem(label: 'Share')],
      )..show();
      await tester.pumpAndSettle();
      expect(find.text('Share'), findsOneWidget);

      unawaited(
        showDialog<void>(
          context: context,
          builder: (_) => const AlertDialog(content: Text('On top')),
        ),
      );
      await tester.pumpAndSettle();

      sheet.close();
      await tester.pumpAndSettle();

      expect(find.text('On top'), findsOneWidget);
      expect(find.text('Share'), findsNothing);
    });

    testWidgets('a sheet removed without pop does not block the next one', (
      tester,
    ) async {
      final context = await _pumpApp(tester);
      MyActionSheet.showListActionSheet(
        context,
        items: [ActionSheetItem(label: 'First')],
      );
      await tester.pumpAndSettle();

      // Remove the sheet the way popUntil / pushAndRemoveUntil would, which
      // never completes its future.
      final navigator = Navigator.of(context);
      navigator.popUntil((route) => route.isFirst);
      await tester.pumpAndSettle();

      MyActionSheet.showListActionSheet(
        context,
        items: [ActionSheetItem(label: 'Second')],
      );
      await tester.pumpAndSettle();

      expect(find.text('Second'), findsOneWidget);
    });
  });
}
