import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

/// A 1x1 transparent PNG.
final _png = Uint8List.fromList(const <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, //
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

const _ioDelay = Duration(milliseconds: 100);

List<Json> _rows() => [
  {'name': 'Carol', 'age': 30},
  {'name': 'Alice', 'age': 25},
  {'name': 'Bob', 'age': 35},
];

/// The names shown by the table, top to bottom.
List<String> _names(WidgetTester tester, List<String> known) => [
  for (final text in tester.widgetList<Text>(find.byType(Text)))
    if (known.contains(text.data)) text.data!,
];

void main() {
  group('MyPopupBottom panels', () {
    for (final draggable in [false, true]) {
      testWidgets('are as tall as header and content (draggable: $draggable)', (
        tester,
      ) async {
        final context = await pumpNavContext(
          tester,
          size: const Size(800, 1200),
        );
        for (final confirm in [false, true]) {
          const body = SizedBox(height: 200, child: Text('body'));
          final popped = Navigator.of(context).push(
            MySlidePopupRoute<void>(
              builder: (_) => confirm
                  ? MyPopupBottomConfirmPanel(
                      title: 'Panel',
                      draggable: draggable,
                      child: body,
                    )
                  : MyPopupBottomDisplayPanel(
                      title: 'Panel',
                      draggable: draggable,
                      child: body,
                    ),
            ),
          );
          await tester.pumpAndSettle();
          final panel = confirm
              ? find.byType(MyPopupBottomConfirmPanel)
              : find.byType(MyPopupBottomDisplayPanel);
          // The drag handle (when shown) and the header take 58 px together;
          // no blank space is reserved for a hidden handle.
          expect(tester.getSize(panel).height, 58 + 200);
          Navigator.of(context).pop();
          await tester.pumpAndSettle();
          await popped;
        }
      });
    }
  });

  group('MyTable sorting', () {
    final columns = [
      MyTableColumn(title: 'Name', field: 'name', sortable: true),
      MyTableColumn(title: 'Age', field: 'age'),
    ];

    testWidgets('defaultSort sorts the initial rows without changing data', (
      tester,
    ) async {
      final data = _rows();
      final taps = <(int, Object?)>[];
      await pumpApp(
        tester,
        MyTable(
          columns: columns,
          data: data,
          defaultSort: 'name',
          onCellTap: (index, row, _) => taps.add((index, row?['name'])),
        ),
      );
      expect(_names(tester, const ['Alice', 'Bob', 'Carol']), [
        'Alice',
        'Bob',
        'Carol',
      ]);
      expect(data.map((row) => row['name']), ['Carol', 'Alice', 'Bob']);
      // Row indices are indices into the caller's list.
      await tester.tap(find.text('Alice'));
      expect(taps, [(1, 'Alice')]);
    });

    testWidgets('the active sort is applied to new data', (tester) async {
      late StateSetter setOuter;
      var data = _rows();
      await pumpApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            setOuter = setState;
            return MyTable(columns: columns, data: data, defaultSort: 'name');
          },
        ),
      );
      setOuter(
        () => data = [
          {'name': 'Zed', 'age': 1},
          {'name': 'Dan', 'age': 2},
          {'name': 'Mia', 'age': 3},
        ],
      );
      await tester.pump();
      expect(_names(tester, const ['Dan', 'Mia', 'Zed']), [
        'Dan',
        'Mia',
        'Zed',
      ]);
      expect(data.map((row) => row['name']), ['Zed', 'Dan', 'Mia']);
    });
  });

  testWidgets('MyFavoriteButton follows a new selected value', (tester) async {
    late StateSetter setOuter;
    var selected = false;
    await pumpApp(
      tester,
      StatefulBuilder(
        builder: (context, setState) {
          setOuter = setState;
          return MyFavoriteButton(selected: selected);
        },
      ),
    );
    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
    setOuter(() => selected = true);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border_rounded), findsNothing);
    setOuter(() => selected = false);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
  });

  group('MySwipeCellAction', () {
    Widget host(MySwipeCellAction action) => Center(
      child: SizedBox(width: 200, height: 80, child: Row(children: [action])),
    );

    testWidgets('spacing is a gap along the direction', (tester) async {
      for (final direction in Axis.values) {
        await pumpApp(
          tester,
          host(
            MySwipeCellAction(
              icon: Icons.delete,
              label: 'Delete',
              spacing: 7,
              direction: direction,
            ),
          ),
        );
        final gap = tester.widget<SizedBox>(
          find.byWidgetPredicate(
            (w) => w is SizedBox && (w.width == 7 || w.height == 7),
          ),
        );
        if (direction == Axis.vertical) {
          expect((gap.width, gap.height), (null, 7));
        } else {
          expect((gap.width, gap.height), (7, null));
        }
      }
    });

    testWidgets('the label uses the color of labelStyle, else white', (
      tester,
    ) async {
      Color? labelColor() => tester
          .renderObject<RenderParagraph>(find.text('Delete'))
          .text
          .style
          ?.color;

      await pumpApp(
        tester,
        host(
          const MySwipeCellAction(
            label: 'Delete',
            labelStyle: TextStyle(color: Colors.red),
          ),
        ),
      );
      expect(labelColor(), Colors.red);

      await pumpApp(tester, host(const MySwipeCellAction(label: 'Delete')));
      expect(labelColor(), Colors.white);
    });
  });

  group('file sources without dart:io', () {
    test('web-facing libraries do not import dart:io', () {
      // pana marks a library importing dart:io as not web-compatible; File
      // sources go through the conditional `_io_file.dart` helper instead.
      final offenders = [
        for (final entity in Directory('lib').listSync(recursive: true))
          if (entity is File &&
              entity.path.endsWith('.dart') &&
              !entity.path.endsWith('_io_file.dart') &&
              entity.readAsStringSync().contains("import 'dart:io'"))
            entity.path,
      ];
      expect(offenders, isEmpty);
    });

    testWidgets('MyImage shows a File and a file path', (tester) async {
      final dir = Directory.systemTemp.createTempSync('nexa_img');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/dot.png')..writeAsBytesSync(_png);

      for (final source in <Object>[file, file.path]) {
        await pumpApp(
          tester,
          MyImage(
            source: source,
            width: 4,
            height: 4,
            error: const Text('no file'),
          ),
        );
        for (var i = 0; i < 5; i++) {
          await tester.runAsync(() => Future<void>.delayed(_ioDelay));
          await tester.pump();
        }
        expect(find.text('no file'), findsNothing);
        expect(
          tester.widget<RawImage>(find.byType(RawImage)).image,
          isNotNull,
          reason: '$source',
        );
      }

      // Rebuilding with the same path keeps the same (cached) provider.
      final before = tester.widget<Image>(find.byType(Image)).image;
      await pumpApp(tester, MyImage(source: file.path, width: 4, height: 4));
      expect(tester.widget<Image>(find.byType(Image)).image, before);

      await disposeApp(tester);
      imageCache
        ..clear()
        ..clearLiveImages();
    });

    test('MyUploadFile keys a File source by its path', () {
      expect(
        MyUploadFile(id: 1, source: File('/tmp/a.png')).key,
        const Key('/tmp/a.png'),
      );
    });
  });
}
