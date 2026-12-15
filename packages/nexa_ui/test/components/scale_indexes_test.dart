import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

final _letters = [for (var i = 65; i <= 90; i++) String.fromCharCode(i)];

// 26 sections x 193 rows = 5,018 rows.
const _rowsPerSection = 193;

Finder _indexBarEntry(String letter) => find.descendant(
  of: find.byType(MyIndexesList),
  matching: find.text(letter),
);

void main() {
  group('MyIndexes scale', () {
    testWidgets('itemBuilder builds only the visible rows of 5,000', (
      tester,
    ) async {
      final built = <String>{};
      await pumpApp(
        tester,
        MyIndexes(
          indexList: _letters,
          itemCount: (_) => _rowsPerSection,
          itemExtent: 50,
          itemBuilder: (context, index, i) {
            built.add('$index$i');
            return Text('$index row $i');
          },
        ),
        size: const Size(600, 800),
      );
      expect(_letters.length * _rowsPerSection, greaterThan(5000));
      // One screen plus the cache extent, plus at most the first row each
      // later section's sliver lays out: far fewer than 5,000.
      expect(built.length, lessThan(80));
      expect(find.text('A row 0'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('jumping to an unbuilt fixed-extent section takes one frame', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await pumpApp(
        tester,
        MyIndexes(
          indexList: _letters,
          scrollController: controller,
          itemCount: (_) => _rowsPerSection,
          itemExtent: 50,
          itemBuilder: (context, index, i) => Text('$index row $i'),
        ),
        size: const Size(600, 800),
      );
      expect(find.text('T row 0'), findsNothing);
      await tester.tap(_indexBarEntry('T'));
      await tester.pump();
      expect(find.text('T row 0'), findsOneWidget);
      // The T header sits at the top of the viewport.
      final headerTop = tester
          .getTopLeft(
            find.descendant(
              of: find.byType(MyIndexesAnchor),
              matching: find.text('T'),
            ),
          )
          .dy;
      expect(headerTop, lessThan(40));
      await tester.pumpAndSettle();
      expect(find.text('T row 0'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await disposeApp(tester);
    });

    testWidgets(
      'jumping with variable row heights lands within 3 frames (was one section per frame)',
      (tester) async {
        await pumpApp(
          tester,
          MyIndexes(
            indexList: _letters,
            itemCount: (_) => _rowsPerSection,
            itemBuilder: (context, index, i) => SizedBox(
              height: i.isEven ? 30 : 70,
              child: Text('$index row $i'),
            ),
          ),
          size: const Size(600, 800),
        );
        for (final letter in ['W', 'C', 'P']) {
          await tester.tap(_indexBarEntry(letter));
          for (var frame = 0; frame < 3; frame++) {
            await tester.pump();
          }
          expect(find.text('$letter row 0'), findsOneWidget, reason: letter);
          expect(
            tester
                .getTopLeft(
                  find.descendant(
                    of: find.byType(MyIndexesAnchor),
                    matching: find.text(letter),
                  ),
                )
                .dy,
            lessThan(40),
            reason: letter,
          );
          await tester.pump(const Duration(seconds: 1));
        }
        await disposeApp(tester);
      },
    );
  });
}
