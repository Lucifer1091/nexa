import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

const _size = Size(800, 1200);

void main() {
  testWidgets('MyBottomSheet.show displays title and content', (tester) async {
    final context = await pumpNavContext(tester, size: _size);
    final result = MyBottomSheet.show<String>(
      context,
      title: 'Sheet title',
      header: const Text('header'),
      bottomSheet: Builder(
        builder: (sheetContext) => Center(
          child: TextButton(
            onPressed: () => Navigator.pop(sheetContext, 'picked'),
            child: const Text('pick'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sheet title'), findsOneWidget);
    expect(find.text('header'), findsOneWidget);
    await tester.tap(find.text('pick'));
    await tester.pumpAndSettle();
    expect(await result, 'picked');
  });

  testWidgets('MyBottomSheet.show without bar or divider', (tester) async {
    final context = await pumpNavContext(tester, size: _size);
    final result = MyBottomSheet.show<void>(
      context,
      showDivider: false,
      showTopBar: false,
      maxHeight: 300,
      bottomSheet: const Text('bare'),
    );
    await tester.pumpAndSettle();
    expect(find.text('bare'), findsOneWidget);
    await tester.tapAt(const Offset(400, 50));
    await tester.pumpAndSettle();
    expect(find.text('bare'), findsNothing);
    await result;
  });

  for (final type in BottomSheetDialog.values) {
    for (final floating in [false, true]) {
      testWidgets('showBottomSheetOrDialog ${type.name} floating=$floating', (
        tester,
      ) async {
        final context = await pumpNavContext(tester, size: _size);
        final result = MyBottomSheet.showBottomSheetOrDialog(
          context: context,
          bottomSheetDialog: type,
          floating: floating,
          child: const SizedBox(height: 200, child: Text('either')),
        );
        await tester.pumpAndSettle();
        expect(find.text('either'), findsOneWidget);
        Navigator.of(context).pop();
        await tester.pumpAndSettle();
        expect(find.text('either'), findsNothing);
        await result;
      });
    }
  }

  testWidgets('floating sheet closes on a barrier tap', (tester) async {
    final context = await pumpNavContext(tester, size: _size);
    final result = MyBottomSheet.floating<void>(
      context: context,
      builder: (_) => const SizedBox(height: 150, child: Text('floating')),
    );
    await tester.pumpAndSettle();
    expect(find.text('floating'), findsOneWidget);
    await tester.tapAt(const Offset(400, 50));
    await tester.pumpAndSettle();
    expect(find.text('floating'), findsNothing);
    await result;
  });
}
