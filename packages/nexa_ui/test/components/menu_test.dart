import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

const _size = Size(1200, 900);

Future<void> _rightClick(WidgetTester tester, Finder finder) async {
  await tester.tap(finder, buttons: kSecondaryButton);
  await tester.pumpAndSettle();
}

class _MenuHost extends StatefulWidget {
  const _MenuHost({required this.log, this.controller});

  final List<String> log;
  final MyPopoverController? controller;

  @override
  State<_MenuHost> createState() => _MenuHostState();
}

class _MenuHostState extends State<_MenuHost> {
  bool bookmarks = false;
  int person = 0;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: MyContextMenu(
        controller: widget.controller,
        onOpenChanged: (open) => widget.log.add('open:$open'),
        items: [
          const MyMenuLabel(text: 'Actions', leading: Icon(Icons.star)),
          MyMenuButton(
            text: 'Back',
            leading: const Icon(Icons.arrow_back),
            trailing: const MyMenuShortcut(
              activator: SingleActivator(
                LogicalKeyboardKey.bracketLeft,
                control: true,
              ),
            ),
            onPressed: () => widget.log.add('back'),
          ),
          MyMenuButton(
            text: 'Forward',
            enabled: false,
            onPressed: () => widget.log.add('forward'),
          ),
          MyMenuButton(
            text: 'More',
            subMenu: [
              MyMenuButton(
                text: 'Save',
                onPressed: () => widget.log.add('save'),
              ),
              const MyMenuDivider(),
              const MyMenuButton(text: 'Tools'),
            ],
          ),
          const MyMenuDivider(color: Colors.red),
          MyMenuCheckbox(
            value: bookmarks,
            text: 'Bookmarks',
            autoClose: false,
            onChanged: (value) {
              widget.log.add('bookmarks:$value');
              setState(() => bookmarks = value);
            },
          ),
          MyMenuRadioGroup<int>(
            value: person,
            onChanged: (value) {
              widget.log.add('person:$value');
              setState(() => person = value);
            },
            children: const [
              MyMenuRadio(value: 0, text: 'Pedro', autoClose: false),
              MyMenuRadio(value: 1, text: 'Colm', autoClose: false),
              MyMenuRadio(value: 2, text: 'Nobody', enabled: false),
            ],
          ),
        ],
        child: Container(
          width: 300,
          height: 200,
          color: Colors.grey,
          alignment: Alignment.center,
          child: const Text('target'),
        ),
      ),
    );
  }
}

void main() {
  testWidgets('right click opens the context menu; buttons call onPressed', (
    tester,
  ) async {
    final log = <String>[];
    await pumpNavApp(tester, (_) => _MenuHost(log: log), size: _size);
    expect(find.text('Back'), findsNothing);

    await _rightClick(tester, find.text('target'));
    expect(find.text('Actions'), findsOneWidget);
    expect(find.text('Back'), findsOneWidget);
    expect(log, ['open:true']);

    await tester.tap(find.text('Forward'));
    await tester.pumpAndSettle();
    expect(log, isNot(contains('forward')));

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(log, contains('back'));
    expect(find.text('Back'), findsNothing, reason: 'closes on select');
    expect(log.last, 'open:false');
  });

  testWidgets('checkbox and radio items keep the menu open', (tester) async {
    final log = <String>[];
    await pumpNavApp(tester, (_) => _MenuHost(log: log), size: _size);
    await _rightClick(tester, find.text('target'));

    await tester.tap(find.text('Bookmarks'));
    await tester.pumpAndSettle();
    expect(log, contains('bookmarks:true'));
    expect(find.text('Bookmarks'), findsOneWidget);

    await tester.tap(find.text('Colm'));
    await tester.pumpAndSettle();
    expect(log, contains('person:1'));

    await tester.tap(find.text('Nobody'));
    await tester.pumpAndSettle();
    expect(log, isNot(contains('person:2')));

    // Tapping outside closes it.
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Bookmarks'), findsNothing);
  });

  testWidgets('hovering a button opens its sub menu', (tester) async {
    final log = <String>[];
    await pumpNavApp(tester, (_) => _MenuHost(log: log), size: _size);
    await _rightClick(tester, find.text('target'));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('More')));
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsOneWidget);
    await mouse.moveTo(tester.getCenter(find.text('Save')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(log, contains('save'));
  });

  testWidgets('keyboard navigation moves focus and activates items', (
    tester,
  ) async {
    final log = <String>[];
    await pumpNavApp(tester, (_) => _MenuHost(log: log), size: _size);
    await _rightClick(tester, find.text('target'));
    for (final key in [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowLeft,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Back'), findsNothing);
  });

  testWidgets('long press and an external controller open the menu', (
    tester,
  ) async {
    final controller = MyPopoverController();
    addTearDown(controller.dispose);
    final log = <String>[];
    await pumpNavApp(
      tester,
      (_) => _MenuHost(log: log, controller: controller),
      size: _size,
    );
    await tester.longPress(find.text('target'));
    await tester.pumpAndSettle();
    expect(controller.isOpen, isTrue);
    expect(find.text('Back'), findsOneWidget);
    controller.hide();
    await tester.pumpAndSettle();
    expect(find.text('Back'), findsNothing);
  });

  testWidgets('a disabled context menu does not open', (tester) async {
    await pumpNavApp(
      tester,
      (_) => const Center(
        child: MyContextMenu(
          enabled: false,
          items: [MyMenuButton(text: 'Never')],
          child: SizedBox(width: 100, height: 100, child: Text('off')),
        ),
      ),
      size: _size,
    );
    await _rightClick(tester, find.text('off'));
    expect(find.text('Never'), findsNothing);
  });

  testWidgets('MyMenuBar opens menus and switches between them', (
    tester,
  ) async {
    final log = <String>[];
    await pumpNavApp(
      tester,
      (_) => Align(
        alignment: Alignment.topLeft,
        child: MyMenuBar(
          onOpenChanged: (open) => log.add('open:$open'),
          items: [
            MyMenuBarItem(
              text: 'File',
              items: [
                MyMenuButton(text: 'New', onPressed: () => log.add('new')),
                const MyMenuButton(text: 'Open'),
              ],
            ),
            MyMenuBarItem(
              text: 'Edit',
              leading: const Icon(Icons.edit),
              items: [
                MyMenuButton(text: 'Undo', onPressed: () => log.add('undo')),
              ],
            ),
            MyMenuBarItem(
              child: const Text('Help'),
              onPressed: () => log.add('help'),
            ),
            const MyMenuBarItem(text: 'Off', enabled: false),
          ],
        ),
      ),
      size: _size,
    );
    await tester.tap(find.text('File'));
    await tester.pumpAndSettle();
    expect(find.text('New'), findsOneWidget);

    // Hovering another top-level item while one is open switches menus.
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('Edit')));
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsOneWidget);
    expect(find.text('New'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(log, contains('undo'));
    expect(find.text('Undo'), findsNothing);

    await tester.tap(find.text('Help'));
    await tester.pumpAndSettle();
    expect(log, contains('help'));

    await tester.tap(find.text('Off'));
    await tester.pumpAndSettle();

    // Keyboard: open File, move right to Edit, escape closes.
    await tester.tap(find.text('File'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(1100, 800));
    await tester.pumpAndSettle();
    expect(find.text('New'), findsNothing);
    expect(log, contains('open:true'));
  });

  testWidgets('MyMenuShortcut lists every modifier', (tester) async {
    await pumpNavApp(
      tester,
      (_) => const Column(
        children: [
          MyMenuShortcut(
            activator: SingleActivator(
              LogicalKeyboardKey.keyK,
              control: true,
              alt: true,
              shift: true,
              meta: true,
            ),
          ),
          MyMenuShortcut(activator: CharacterActivator('?'), combiner: '-'),
        ],
      ),
      size: _size,
    );
    expect(find.text('Ctrl + Alt + Shift + Meta + K'), findsOneWidget);
  });

  Future<void> pumpGroup(WidgetTester tester, Axis direction) => pumpNavApp(
    tester,
    (_) => Center(
      child: MyMenuPanel(
        children: [
          MyMenuGroup(
            direction: direction,
            children: const [
              MyMenuButton(text: 'One'),
              MyMenuButton(text: 'Two'),
            ],
          ),
        ],
      ),
    ),
    size: _size,
  );

  testWidgets('MyMenuPanel and MyMenuGroup render standalone', (tester) async {
    await pumpGroup(tester, Axis.vertical);
    expect(find.text('One'), findsOneWidget);
    expect(find.text('Two'), findsOneWidget);
  });

  testWidgets('a horizontal MyMenuGroup lays out its buttons', (tester) async {
    await pumpGroup(tester, Axis.horizontal);
    expect(
      tester.getTopLeft(find.text('Two')).dx,
      greaterThan(tester.getTopLeft(find.text('One')).dx),
    );
  });

  group('MyContextMenu inside an overlay that is offset by a side panel', () {
    const sidebarWidth = 200.0;

    Widget shell(Widget Function(Widget page) wrapOverlay) {
      const page = Align(
        alignment: Alignment.topLeft,
        child: MyContextMenu(
          items: [MyMenuButton(text: 'Shifted')],
          child: SizedBox(width: 400, height: 400, child: Text('area')),
        ),
      );
      return Row(
        children: [
          const SizedBox(width: sidebarWidth),
          Expanded(child: wrapOverlay(page)),
        ],
      );
    }

    Future<void> expectMenuAtClick(WidgetTester tester) async {
      const click = Offset(sidebarWidth + 100, 120);
      await tester.tapAt(click, buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(find.text('Shifted'), findsOneWidget);
      // The menu's top-left corner is at the click position, not shifted by
      // the side panel's width.
      final menu = tester.getRect(find.byType(MyMenuGroup));
      expect(menu.left, moreOrLessEquals(click.dx, epsilon: 6));
      expect(menu.top, moreOrLessEquals(click.dy, epsilon: 6));
    }

    testWidgets('nested Navigator (desktop shell)', (tester) async {
      await pumpNavApp(
        tester,
        (_) => shell(
          (page) => Navigator(
            onGenerateRoute: (_) =>
                PageRouteBuilder<void>(pageBuilder: (_, _, _) => page),
          ),
        ),
        size: _size,
      );
      await expectMenuAtClick(tester);
    });

    testWidgets('plain Overlay', (tester) async {
      await pumpNavApp(
        tester,
        (_) => shell((page) => Overlay.wrap(child: page)),
        size: _size,
      );
      await expectMenuAtClick(tester);
    });
  });
}
