import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

/// Bugs found while documenting the public API (Phase 7).
void main() {
  test('MyFocusableParams.copyWith keeps focusOutline and enableFeedback', () {
    const params = MyFocusableParams(
      focusOutline: false,
      enableFeedback: false,
    );
    final node = FocusNode();
    addTearDown(node.dispose);

    final copy = params.copyWith(focusNode: node);

    expect(copy.focusNode, node);
    expect(copy.focusOutline, isFalse);
    expect(copy.enableFeedback, isFalse);
    expect(params.copyWith(focusOutline: true).focusOutline, isTrue);
  });

  testWidgets('MyMultiTapDetector defaults to a double tap', (tester) async {
    var fired = 0;
    await pumpApp(
      tester,
      MyMultiTapDetector(
        onTap: () => fired++,
        child: const ColoredBox(
          color: Color(0xFFFF0000),
          child: SizedBox(width: 100, height: 100),
        ),
      ),
    );

    await tester.tap(find.byType(MyMultiTapDetector));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.byType(MyMultiTapDetector));
    await tester.pumpAndSettle();

    expect(fired, 1);
    await disposeApp(tester);
  });

  testWidgets('a glass toast keeps its background opacity', (tester) async {
    final context = await pumpNavContext(tester);
    MyToast.show(
      context: context,
      title: const Text('glass'),
      toastStyle: const MyToastStyle(
        glassBlur: 4,
        backgroundColor: Color(0xFFFF0000),
        backgroundColorOpacity: .5,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    final colors = [
      for (final box in tester.widgetList<Container>(
        find.ancestor(of: find.text('glass'), matching: find.byType(Container)),
      ))
        if (box.decoration case BoxDecoration(:final color?)) color,
    ];
    expect(
      colors,
      contains(
        isA<Color>()
            .having((c) => c.r, 'red', 1)
            .having((c) => c.a, 'alpha', closeTo(.5, .01)),
      ),
    );

    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  });
}
