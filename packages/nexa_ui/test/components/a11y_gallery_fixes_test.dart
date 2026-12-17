// Fixes found by the gallery's accessibility smoke test
// (apps/gallery/test/a11y_gallery_test.dart): large text, tap targets,
// labels and semantics.
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

/// A 1x1 transparent PNG.
final Uint8List _png = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, //
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

/// Shows text at [scale] times its size until the test ends.
void _scaleText(WidgetTester tester, double scale) {
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Keeps [child] away from the screen edges, where the tap target guideline
/// skips nodes.
Widget _inset(Widget child) =>
    Padding(padding: const EdgeInsets.all(40), child: child);

void main() {
  group('large text', () {
    testWidgets('MyButton wraps its text in a bounded button', (tester) async {
      _scaleText(tester, 2);
      await pumpApp(
        tester,
        Center(
          child: SizedBox(
            width: 120,
            child: MyButton(text: 'A long button label', onTap: () {}),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      await disposeApp(tester);
    });

    testWidgets('checkbox group cards grow instead of overflowing', (
      tester,
    ) async {
      _scaleText(tester, 2);
      await pumpApp(
        tester,
        Column(
          children: [
            MyCheckboxGroupContainer(
              cardMode: true,
              direction: Axis.vertical,
              directionalMyCheckboxes: const [
                MyCheckbox(
                  id: 'a',
                  title: 'Multiple-select',
                  subtitle: 'Description information',
                  cardMode: true,
                ),
              ],
            ),
            MyCheckboxGroupContainer(
              cardMode: true,
              direction: Axis.horizontal,
              directionalMyCheckboxes: const [
                MyCheckbox(id: 'b', title: 'Multiple-select', cardMode: true),
              ],
            ),
          ],
        ),
        scrollable: true,
      );
      expect(tester.takeException(), isNull);
      await disposeApp(tester);
    });

    testWidgets('radio group cards grow instead of overflowing', (
      tester,
    ) async {
      _scaleText(tester, 2);
      await pumpApp(
        tester,
        Column(
          children: [
            MyRadioGroup(
              selectId: 'a',
              cardMode: true,
              direction: Axis.vertical,
              radios: const [
                MyRadio(
                  id: 'a',
                  title: 'Single choice',
                  subtitle: 'Description information',
                  cardMode: true,
                ),
              ],
            ),
            MyRadioGroup(
              selectId: 'c',
              cardMode: true,
              direction: Axis.horizontal,
              rowCount: 2,
              radios: const [
                MyRadio(id: 'b', title: 'Single choice', cardMode: true),
                MyRadio(id: 'c', title: 'Single choice', cardMode: true),
                MyRadio(id: 'd', title: 'Single choice', cardMode: true),
              ],
            ),
          ],
        ),
        scrollable: true,
      );
      expect(tester.takeException(), isNull);
      // The third card starts a second row of the 2-column grid.
      expect(
        tester.getTopLeft(find.text('Single choice').at(3)).dy,
        greaterThan(tester.getBottomLeft(find.text('Single choice').at(1)).dy),
      );
      await disposeApp(tester);
    });

    testWidgets('MyTab with an icon ellipsizes a long label', (tester) async {
      _scaleText(tester, 2);
      await pumpApp(
        tester,
        DefaultTabController(
          length: 3,
          child: SizedBox(
            width: 300,
            child: MyTabBar(
              tabs: [
                for (var i = 0; i < 3; i++)
                  MyTab(text: 'Long label $i', iconData: Icons.home),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      await disposeApp(tester);
    });

    testWidgets('MyFractionPagination grows with the text', (tester) async {
      _scaleText(tester, 2);
      await pumpApp(
        tester,
        Center(
          child: SizedBox(
            width: 400,
            height: 200,
            child: MySwiper(
              itemCount: 12,
              pagination: const MySwiperPagination(
                builder: MyFractionPagination(),
              ),
              itemBuilder: (context, index) => Text('Page $index'),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      await disposeApp(tester);
    });

    testWidgets('the text loader letters ignore the text scale', (
      tester,
    ) async {
      // The letters and the arc between them are one drawing, sized by the
      // loader size: large text must not stretch it.
      Future<Size> loaderSize(double scale) async {
        _scaleText(tester, scale);
        await pumpApp(tester, Center(child: MyLoader(icon: MyLoaderIcon.text)));
        final size = tester.getSize(find.byType(MyLoader));
        await disposeApp(tester);
        return size;
      }

      expect(await loaderSize(3), await loaderSize(1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a sortable MyTable header ellipsizes its title', (
      tester,
    ) async {
      _scaleText(tester, 2);
      await pumpApp(
        tester,
        SizedBox(
          width: 240,
          child: MyTable(
            columns: [
              MyTableColumn(title: 'Name', field: 'name', sortable: true),
              MyTableColumn(title: 'Description', field: 'd', sortable: true),
            ],
            data: const [
              {'name': 'Alice', 'd': 'First'},
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      await disposeApp(tester);
    });
  });

  group('tap targets', () {
    testWidgets('MyTabBar tabs are 48 high above the divider', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        _inset(
          DefaultTabController(
            length: 3,
            child: MyTabBar(
              tabs: [for (var i = 0; i < 3; i++) MyTab(text: 'Tab $i')],
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(MyTabBar)).height, 48.5);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
      await disposeApp(tester);
    });

    testWidgets('MyMenuBar triggers are at least 48x48 on touch platforms', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        _inset(
          Align(
            alignment: Alignment.topLeft,
            child: MyMenuBar(
              items: [
                MyMenuBarItem(
                  text: 'File',
                  items: [MyMenuButton(text: 'New', onPressed: () {})],
                ),
                MyMenuBarItem(
                  text: 'Edit',
                  items: [MyMenuButton(text: 'Undo', onPressed: () {})],
                ),
              ],
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('File')).rect.height,
        greaterThanOrEqualTo(kMinInteractiveDimension),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
      await disposeApp(tester);
    });

    testWidgets('a MyCheckbox row with a title is at least 48 high', (
      tester,
    ) async {
      await pumpApp(
        tester,
        // A tight margin, as in a form field.
        const Column(
          children: [
            MyCheckbox(
              title: 'Accept terms and conditions',
              margin: EdgeInsets.symmetric(vertical: 4),
            ),
          ],
        ),
      );
      expect(
        tester.getSize(find.byType(MyCheckbox)).height,
        greaterThanOrEqualTo(kMinInteractiveDimension),
      );
      await disposeApp(tester);
    });

    testWidgets('a tappable MyNoticeBar is one labelled 48 pixel button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        _inset(
          MyNoticeBar(
            content: 'A regular notification message',
            prefixIcon: Icons.info_rounded,
            suffixIcon: Icons.chevron_right,
            onTap: () {},
          ),
        ),
      );
      // The icons only repeat onTap: no unlabelled buttons around the text.
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
      await disposeApp(tester);
    });
  });

  group('semantics', () {
    testWidgets('a MyHoverCard trigger is one labelled node', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        Center(
          child: MyHoverCard(
            hoverBuilder: (context) => const Text('Card'),
            child: MyButton(text: 'User', onTap: () {}),
          ),
        ),
      );
      // The long press that opens the card belongs to the button's node.
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      expect(
        tester.getSemantics(find.text('User')),
        matchesSemantics(
          label: 'User',
          isButton: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          hasLongPressAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
      await disposeApp(tester);
    });

    testWidgets('a sortable MyTable header is one labelled button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        MyTable(
          columns: [
            MyTableColumn(title: 'Name', field: 'name', sortable: true),
          ],
          data: const [
            {'name': 'Alice'},
          ],
        ),
      );
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
      await disposeApp(tester);
    });

    testWidgets(
      'a shrink-wrapped MyButton in a field suffix scrolled to the edge '
      'leaves no invisible semantics node',
      (tester) async {
        final handle = tester.ensureSemantics();
        final controller = ScrollController();
        addTearDown(controller.dispose);
        await pumpApp(
          tester,
          ListView(
            controller: controller,
            children: [
              const SizedBox(height: 300),
              MyInput(
                placeholder: 'Password',
                trailing: MyButton(
                  height: 20,
                  width: 20,
                  padding: EdgeInsets.zero,
                  icon: Icons.visibility,
                  semanticLabel: 'Show password',
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onTap: () {},
                ),
              ),
              const SizedBox(height: 2000),
            ],
          ),
          size: const Size(400, 800),
        );
        for (var offset = 0.0; offset < 600; offset += 10) {
          controller.jumpTo(offset);
          await tester.pump();
          // "Invisible SemanticsNodes should not be added to the tree."
          expect(tester.takeException(), isNull, reason: 'at $offset');
        }
        handle.dispose();
        await disposeApp(tester);
      },
    );
  });

  testWidgets('MyImage with an unbounded zoom builds', (tester) async {
    await pumpApp(
      tester,
      Center(
        child: MyImage(
          source: _png,
          width: 100,
          height: 100,
          enableZoom: true,
          maxZoom: double.infinity,
        ),
      ),
    );
    // Was: "Unsupported operation: Infinity or NaN toInt".
    expect(tester.takeException(), isNull);
    await disposeApp(tester);
    imageCache
      ..clear()
      ..clearLiveImages();
  });
}
