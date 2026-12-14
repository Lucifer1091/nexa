import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

List<MyTreeNode<String>> _fruits() => [
  MyTreeItemNode(
    data: 'Apple',
    expanded: true,
    children: [
      MyTreeItemNode(
        data: 'Red Apple',
        children: [
          MyTreeItemNode(data: 'Red Apple 1'),
          MyTreeItemNode(data: 'Red Apple 2'),
        ],
      ),
      MyTreeItemNode(data: 'Green Apple'),
    ],
  ),
  MyTreeItemNode(
    data: 'Banana',
    children: [MyTreeItemNode(data: 'Yellow Banana')],
  ),
  MyTreeItemNode(data: 'Date'),
  MyTreeRootNode(
    children: [
      MyTreeItemNode(
        data: 'Fig',
        children: [MyTreeItemNode(data: 'Green Fig')],
      ),
    ],
  ),
];

class _TreeHarness extends StatefulWidget {
  const _TreeHarness({
    this.branchLine,
    this.showExpandIcon,
    this.recursive,
    this.onTap,
  });

  final MyTreeBranchLine? branchLine;
  final bool? showExpandIcon;
  final bool? recursive;
  final ValueChanged<String>? onTap;

  @override
  State<_TreeHarness> createState() => _TreeHarnessState();
}

class _TreeHarnessState extends State<_TreeHarness> {
  List<MyTreeNode<String>> nodes = _fruits();

  void _set(List<MyTreeNode<String>> value) => setState(() => nodes = value);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 400,
      height: 600,
      child: MyTree<String>(
        nodes: nodes,
        branchLine: widget.branchLine,
        showExpandIcon: widget.showExpandIcon,
        recursiveSelection: widget.recursive,
        onSelectionChanged: MyTree.defaultSelectionHandler(nodes, _set),
        builder: (context, node) => MyTreeItem(
          onTap: () => widget.onTap?.call(node.data),
          leading: const Icon(Icons.folder),
          trailing: node.leaf ? const Icon(Icons.description) : null,
          onExpand: MyTree.defaultItemExpandHandler(nodes, node, _set),
          child: Text(node.data),
        ),
      ),
    );
  }
}

_TreeHarnessState _state(WidgetTester tester) =>
    tester.state<_TreeHarnessState>(find.byType(_TreeHarness));

void main() {
  group('MyTree list helpers', () {
    test('expand, collapse and select by item', () {
      var nodes = _fruits();
      expect(MyTree.getSelectedItems(nodes), isEmpty);

      nodes = nodes.expandAll();
      bool expanded(String item) {
        var found = false;
        void walk(List<MyTreeNode<String>> list) {
          for (final n in list) {
            if (n is MyTreeItemNode<String> && n.data == item) {
              found = n.expanded;
            }
            walk(n.children);
          }
        }

        walk(nodes);
        return found;
      }

      expect(expanded('Banana'), isTrue);
      expect(expanded('Fig'), isTrue);
      nodes = nodes.collapseAll();
      expect(expanded('Apple'), isFalse);
      nodes = nodes.expandItem('Banana');
      expect(expanded('Banana'), isTrue);
      nodes = nodes.collapseItem('Banana');
      expect(expanded('Banana'), isFalse);

      nodes = nodes.selectItem('Date');
      expect(MyTree.getSelectedItems(nodes), ['Date']);
      nodes = nodes.toggleSelectItem('Date');
      expect(MyTree.getSelectedItems(nodes), isEmpty);
      nodes = nodes.selectItems(['Date', 'Fig']);
      expect(MyTree.getSelectedItems(nodes), unorderedEquals(['Date', 'Fig']));
      nodes = nodes.deselectItem('Fig');
      expect(MyTree.getSelectedItems(nodes), ['Date']);
      nodes = nodes.deselectItems(['Date']);
      expect(MyTree.getSelectedItems(nodes), isEmpty);
      nodes = nodes.toggleSelectItems(['Banana', 'Date']);
      expect(
        MyTree.getSelectedItems(nodes),
        unorderedEquals(['Banana', 'Date']),
      );
      nodes = nodes.setSelectedItems(['Apple']);
      expect(MyTree.getSelectedItems(nodes), ['Apple']);

      nodes = nodes.selectAll();
      expect(MyTree.getSelectedItems(nodes), hasLength(10));
      nodes = nodes.toggleSelectAll();
      expect(MyTree.getSelectedItems(nodes), isEmpty);
      nodes = nodes.toggleSelectAll();
      nodes = nodes.deselectAll();
      expect(MyTree.getSelectedItems(nodes), isEmpty);
    });

    test('node based operations and recursive selection', () {
      var nodes = _fruits();
      final apple = nodes.first;
      nodes = nodes.selectNode(apple);
      final selectedApple = MyTree.getSelectedNodes(nodes).single;
      expect((selectedApple as MyTreeItemNode<String>).data, 'Apple');

      nodes = nodes.deselectNode(selectedApple);
      expect(MyTree.getSelectedNodes(nodes), isEmpty);
      nodes = nodes.toggleSelectNode(nodes[1]);
      expect(MyTree.getSelectedItems(nodes), ['Banana']);
      nodes = nodes.toggleSelectNodes([nodes[1], nodes[2]]);
      expect(MyTree.getSelectedItems(nodes), ['Date']);
      nodes = nodes.selectNodes([nodes[0]]);
      nodes = nodes.deselectNodes([nodes[2]]);
      expect(MyTree.getSelectedItems(nodes), ['Apple']);
      nodes = nodes.setSelectedNodes([nodes[1]]);
      expect(MyTree.getSelectedItems(nodes), ['Banana']);

      // A selected parent selects its whole subtree.
      nodes = nodes.updateRecursiveSelection();
      expect(
        MyTree.getSelectedItems(nodes),
        unorderedEquals(['Banana', 'Yellow Banana']),
      );

      nodes = nodes.expandNode(nodes[1]);
      expect((nodes[1] as MyTreeItemNode<String>).expanded, isTrue);
      nodes = nodes.collapseNode(nodes[1]);
      expect((nodes[1] as MyTreeItemNode<String>).expanded, isFalse);

      final date = MyTreeItemNode(data: 'Dates');
      nodes = nodes.replaceItem('Date', date);
      expect(nodes[2], date);
      nodes = nodes.replaceNode(date, MyTreeItemNode(data: 'Durian'));
      expect((nodes[2] as MyTreeItemNode<String>).data, 'Durian');
      nodes = nodes.replaceNodesWithParent(
        (parent, node) => parent == null ? null : node.updateState(),
      );
      expect(nodes, hasLength(4));
    });

    test('nodes compare by value', () {
      expect(MyTreeItemNode(data: 'a'), MyTreeItemNode(data: 'a'));
      expect(
        MyTreeItemNode(data: 'a').hashCode,
        MyTreeItemNode(data: 'a').hashCode,
      );
      expect(MyTreeItemNode(data: 'a'), isNot(MyTreeItemNode(data: 'b')));
      final root = MyTreeRootNode<String>(children: const []);
      expect(root.updateState(expanded: true), same(root));
      expect(root.updateChildren([MyTreeItemNode(data: 'x')]).children, [
        MyTreeItemNode(data: 'x'),
      ]);
      expect(const MyTreeNodeDepth(1, 2), const MyTreeNodeDepth(1, 2));
    });
  });

  testWidgets('expand icon toggles a branch', (tester) async {
    await pumpApp(tester, const _TreeHarness());
    expect(find.text('Red Apple'), findsOneWidget);
    expect(find.text('Yellow Banana'), findsNothing);

    // The chevron sits left of the label: tap the second chevron (Banana).
    final bananaRow = find.ancestor(
      of: find.text('Banana'),
      matching: find.byType(MyTreeItem),
    );
    final chevron = find.descendant(
      of: bananaRow,
      matching: find.byType(AnimatedRotation),
    );
    await tester.tap(chevron);
    await tester.pump(kDoubleTapTimeout);
    await tester.pumpAndSettle();
    expect(find.text('Yellow Banana'), findsOneWidget);

    await tester.tap(chevron);
    await tester.pump(kDoubleTapTimeout);
    await tester.pumpAndSettle();
    expect(find.text('Yellow Banana'), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('double tap toggles, tap selects and calls onTap', (
    tester,
  ) async {
    final taps = <String>[];
    await pumpApp(tester, _TreeHarness(onTap: taps.add));

    await tester.tap(find.text('Date'));
    await tester.pump(kDoubleTapTimeout);
    await tester.pumpAndSettle();
    expect(taps, ['Date']);
    expect(MyTree.getSelectedItems(_state(tester).nodes), ['Date']);

    // Plain tap on another node replaces the selection.
    await tester.tap(find.text('Green Apple'));
    await tester.pump(kDoubleTapTimeout);
    await tester.pumpAndSettle();
    expect(MyTree.getSelectedItems(_state(tester).nodes), ['Green Apple']);

    await tester.tap(find.text('Banana'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('Banana'));
    await tester.pump(kDoubleTapTimeout);
    await tester.pumpAndSettle();
    expect(find.text('Yellow Banana'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('recursive selection selects the subtree', (tester) async {
    await pumpApp(tester, const _TreeHarness(recursive: true));
    await tester.tap(find.text('Red Apple'));
    await tester.pump(kDoubleTapTimeout);
    await tester.pumpAndSettle();
    expect(
      MyTree.getSelectedItems(_state(tester).nodes),
      unorderedEquals(['Red Apple', 'Red Apple 1', 'Red Apple 2']),
    );
    await disposeApp(tester);
  });

  testWidgets('control-click adds and shift-arrows extend the selection', (
    tester,
  ) async {
    await pumpApp(tester, const _TreeHarness(recursive: false));
    await tester.tap(find.text('Apple'));
    await tester.pump(kDoubleTapTimeout);
    await tester.pumpAndSettle();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.tap(find.text('Date'));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(
      MyTree.getSelectedItems(_state(tester).nodes),
      unorderedEquals(['Apple', 'Date']),
    );

    await tester.tap(find.text('Apple'));
    await tester.pump(kDoubleTapTimeout);
    await tester.pumpAndSettle();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    expect(
      MyTree.getSelectedItems(_state(tester).nodes),
      containsAll(['Apple', 'Red Apple']),
    );

    // Shift-click selects a range.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.tap(find.text('Green Apple'));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    expect(
      MyTree.getSelectedItems(_state(tester).nodes),
      containsAll(['Apple', 'Red Apple', 'Green Apple']),
    );

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    await disposeApp(tester);
  });

  testWidgets('shift-click keeps the current anchor node selected', (
    tester,
  ) async {
    await pumpApp(tester, const _TreeHarness(recursive: false));
    await tester.tap(find.text('Date'));
    await tester.pump(kDoubleTapTimeout);
    await tester.pumpAndSettle();
    expect(MyTree.getSelectedItems(_state(tester).nodes), ['Date']);

    // Green Apple's row was not rebuilt by the first tap; its callback must
    // still see the selected Date node.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.tap(find.text('Green Apple'));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    expect(
      MyTree.getSelectedItems(_state(tester).nodes),
      unorderedEquals(['Green Apple', 'Banana', 'Date']),
    );
    await disposeApp(tester);
  });

  testWidgets('arrow keys expand and collapse the focused node', (
    tester,
  ) async {
    await pumpApp(tester, const _TreeHarness());
    await tester.tap(find.text('Banana'));
    await tester.pump(kDoubleTapTimeout);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('Yellow Banana'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(find.text('Yellow Banana'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Yellow Banana'), findsOneWidget);
    await disposeApp(tester);
  });

  for (final line in <MyTreeBranchLine>[
    MyTreeBranchLine.line,
    MyTreeBranchLine.none,
    const MyTreeBranchLinePath(color: Colors.red),
    const MyTreeBranchLineLine(color: Colors.red),
  ]) {
    testWidgets('renders with ${line.runtimeType}', (tester) async {
      await pumpApp(tester, _TreeHarness(branchLine: line));
      _state(tester)._set(_state(tester).nodes.expandAll());
      await tester.pumpAndSettle();
      expect(find.text('Red Apple 1'), findsOneWidget);
      await tester.pumpWidget(
        buildTestApp(_TreeHarness(branchLine: line, showExpandIcon: false)),
      );
      await tester.pumpAndSettle();
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: tester.getCenter(find.text('Date')));
      await tester.pump();
      await gesture.removePointer();
      await disposeApp(tester);
    });
  }
}
