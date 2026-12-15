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

    test('nodes compare by key and state', () {
      expect(
        MyTreeItemNode(key: 1, data: 'a'),
        MyTreeItemNode(key: 1, data: 'a'),
      );
      expect(
        MyTreeItemNode(key: 1, data: 'a').hashCode,
        MyTreeItemNode(key: 1, data: 'a').hashCode,
      );
      expect(
        MyTreeItemNode(key: 1, data: 'a'),
        isNot(MyTreeItemNode(key: 1, data: 'b')),
      );
      // Nodes created without a key are distinct even when equal in value.
      expect(MyTreeItemNode(data: 'a'), isNot(MyTreeItemNode(data: 'a')));
      final node = MyTreeItemNode(data: 'a');
      expect(node.updateState(), node);
      expect(node.updateState(selected: true).key, same(node.key));
      expect(node.updateChildren(const []).key, same(node.key));
      expect(node.updateState(selected: true), isNot(node));

      final root = MyTreeRootNode<String>(children: const []);
      expect(root.updateState(expanded: true), same(root));
      final child = MyTreeItemNode(data: 'x');
      expect(root.updateChildren([child]).children, [child]);
      expect(root.updateChildren(const []), root);
      expect(const MyTreeNodeDepth(1, 2), const MyTreeNodeDepth(1, 2));
    });

    test('helpers find nodes by key, not by value', () {
      List<MyTreeNode<String>> nodes = [
        MyTreeItemNode(data: 'x'),
        MyTreeItemNode(data: 'x'),
      ];
      nodes = nodes.selectNode(nodes[1]);
      expect([for (final n in nodes) n.selected], [false, true]);

      // A node captured before an update still finds its updated copy.
      final stale = nodes[1];
      nodes = nodes.toggleSelectNode(stale).expandNode(stale);
      expect(nodes[1].selected, isFalse);
      expect(nodes[1].expanded, isTrue);
      nodes = nodes.setSelectedNodes([stale]);
      expect([for (final n in nodes) n.selected], [false, true]);
    });

    test('updateRecursiveSelection makes parents reflect children', () {
      List<MyTreeNode<String>> nodes = [
        MyTreeItemNode(
          data: 'p',
          children: [
            MyTreeItemNode(data: 'a', selected: true),
            MyTreeRootNode(children: [MyTreeItemNode(data: 'b')]),
          ],
        ),
        MyTreeItemNode(
          data: 'q',
          children: [MyTreeItemNode(data: 'c', selected: true)],
        ),
      ];
      nodes = nodes.updateRecursiveSelection();
      // p has a selected and an unselected child, q's only child is selected.
      expect(MyTree.getSelectedItems(nodes), ['a', 'q', 'c']);
      expect(nodes[0].indeterminate, isTrue);
      expect(nodes[1].indeterminate, isFalse);
      expect(nodes[1].selected, isTrue);

      // A selected parent still selects its subtree.
      nodes = nodes.selectItem('p').updateRecursiveSelection();
      expect(MyTree.getSelectedItems(nodes), ['p', 'a', 'b', 'q', 'c']);
      expect(nodes[0].indeterminate, isFalse);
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

  group('large trees', () {
    /// A parent with [count] leaf children, then 'Tail'.
    List<MyTreeNode<String>> bigTree(int count, {bool expanded = false}) => [
      MyTreeItemNode(
        data: 'Parent',
        expanded: expanded,
        children: [
          for (var i = 0; i < count; i++) MyTreeItemNode(data: 'Leaf $i'),
        ],
      ),
      MyTreeItemNode(data: 'Tail'),
    ];

    int builtRows() =>
        find.byType(MyTreeItem, skipOffstage: false).evaluate().length;

    testWidgets('10,000 collapsed descendants build no rows', (tester) async {
      var builds = 0;
      await pumpApp(
        tester,
        _BigTree(nodes: bigTree(10000), onBuild: (_) => builds++),
      );
      expect(builtRows(), 2);
      expect(builds, 2);
      await disposeApp(tester);
    });

    testWidgets('expanding 10,000 children only builds the rows in view', (
      tester,
    ) async {
      var builds = 0;
      await pumpApp(
        tester,
        _BigTree(nodes: bigTree(10000), onBuild: (_) => builds++),
      );
      builds = 0;
      final state = tester.state<_BigTreeState>(find.byType(_BigTree));
      state.set(state.nodes.expandItem('Parent'));
      await tester.pumpAndSettle();
      expect(find.text('Leaf 0'), findsOneWidget);
      // A 600 px view of 36 px rows plus the cache extent, not 10,000.
      expect(builtRows(), lessThan(40));
      expect(builds, lessThan(80));

      // Selecting a row rebuilds the rows in view, not the whole tree.
      builds = 0;
      state.set(state.nodes.selectItem('Leaf 3'));
      await tester.pumpAndSettle();
      expect(builds, lessThan(40));
      await disposeApp(tester);
    });

    testWidgets('expanding one of 10,000 nodes builds a viewport of rows', (
      tester,
    ) async {
      var builds = 0;
      final nodes = <MyTreeNode<String>>[
        for (var i = 0; i < 10000; i++)
          MyTreeItemNode(
            data: 'Node $i',
            children: [MyTreeItemNode(data: 'Child $i')],
          ),
      ];
      await pumpApp(tester, _BigTree(nodes: nodes, onBuild: (_) => builds++));
      expect(builtRows(), lessThan(40));
      builds = 0;
      final state = tester.state<_BigTreeState>(find.byType(_BigTree));
      state.set(state.nodes.expandItem('Node 2'));
      await tester.pumpAndSettle();
      expect(find.text('Child 2'), findsOneWidget);
      expect(builds, lessThan(40));
      await disposeApp(tester);
    });

    testWidgets('collapsing a large subtree drops its rows at once', (
      tester,
    ) async {
      await pumpApp(tester, _BigTree(nodes: bigTree(10000, expanded: true)));
      final state = tester.state<_BigTreeState>(find.byType(_BigTree));
      state.set(state.nodes.collapseItem('Parent'));
      await tester.pump();
      expect(find.text('Leaf 0', skipOffstage: false), findsNothing);
      expect(find.text('Tail'), findsOneWidget);
      await disposeApp(tester);
    });
  });

  group('row identity', () {
    State rowState(WidgetTester tester, String label) => tester.state(
      find.ancestor(of: find.text(label), matching: find.byType(MyTreeItem)),
    );

    testWidgets('focus and state follow the node when rows above change', (
      tester,
    ) async {
      await pumpApp(tester, const _TreeHarness(recursive: false));
      await tester.tap(find.text('Date'));
      await tester.pump(kDoubleTapTimeout);
      await tester.pumpAndSettle();
      final before = rowState(tester, 'Date');

      bool dateFocused() {
        final focused = FocusManager.instance.primaryFocus?.context;
        if (focused == null) return false;
        return find
            .descendant(
              of: find.byElementPredicate((e) => e == focused),
              matching: find.text('Date'),
            )
            .evaluate()
            .isNotEmpty;
      }

      expect(dateFocused(), isTrue);

      // Expanding Banana inserts a row above Date.
      _state(tester)._set(_state(tester).nodes.expandItem('Banana'));
      await tester.pumpAndSettle();
      expect(find.text('Yellow Banana'), findsOneWidget);
      expect(rowState(tester, 'Date'), same(before));
      expect(dateFocused(), isTrue);

      // Collapsing Apple removes rows above it.
      _state(tester)._set(_state(tester).nodes.collapseItem('Apple'));
      await tester.pumpAndSettle();
      expect(rowState(tester, 'Date'), same(before));
      expect(dateFocused(), isTrue);

      // The keyboard selection follows the node too.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(MyTree.getSelectedItems(_state(tester).nodes), isEmpty);
      await disposeApp(tester);
    });

    testWidgets('selecting and expanding do not remount rows', (tester) async {
      await pumpApp(tester, const _TreeHarness(recursive: false));
      final banana = rowState(tester, 'Banana');
      final date = rowState(tester, 'Date');
      await tester.tap(find.text('Banana'));
      await tester.pump(kDoubleTapTimeout);
      await tester.pumpAndSettle();
      expect(MyTree.getSelectedItems(_state(tester).nodes), ['Banana']);
      expect(rowState(tester, 'Banana'), same(banana));
      // No cross-fade: the row is shown once.
      expect(find.text('Banana'), findsOneWidget);

      _state(tester)._set(_state(tester).nodes.expandItem('Banana'));
      await tester.pumpAndSettle();
      expect(rowState(tester, 'Banana'), same(banana));
      expect(rowState(tester, 'Date'), same(date));
      await disposeApp(tester);
    });

    testWidgets('shown rows grow in and hidden rows shrink out', (
      tester,
    ) async {
      await pumpApp(tester, const _TreeHarness());
      double sizeOf(String label) => tester
          .widget<SizeTransition>(
            find
                .ancestor(
                  of: find.text(label),
                  matching: find.byType(SizeTransition),
                )
                .first,
          )
          .sizeFactor
          .value;

      _state(tester)._set(_state(tester).nodes.expandItem('Banana'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(sizeOf('Yellow Banana'), inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(sizeOf('Yellow Banana'), 1);

      _state(tester)._set(_state(tester).nodes.collapseItem('Banana'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(find.text('Yellow Banana'), findsOneWidget);
      expect(sizeOf('Yellow Banana'), inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(find.text('Yellow Banana'), findsNothing);
      await disposeApp(tester);
    });
  });

  group('recursive selection', () {
    Future<void> tapRow(WidgetTester tester, String label) async {
      await tester.tap(find.text(label));
      await tester.pump(kDoubleTapTimeout);
      await tester.pumpAndSettle();
    }

    Future<void> controlTapRow(WidgetTester tester, String label) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.tap(find.text(label));
      // Rows that expand on double tap report the tap after the timeout.
      await tester.pump(kDoubleTapTimeout);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
    }

    MyTreeNode<String> apple(WidgetTester tester) => _state(tester).nodes.first;

    testWidgets('a parent reflects its children', (tester) async {
      await pumpApp(tester, const _TreeHarness(recursive: true));
      await tapRow(tester, 'Apple');
      expect(
        MyTree.getSelectedItems(_state(tester).nodes),
        unorderedEquals([
          'Apple',
          'Red Apple',
          'Red Apple 1',
          'Red Apple 2',
          'Green Apple',
        ]),
      );

      // Deselecting a child deselects the parent, which is now partial.
      await controlTapRow(tester, 'Green Apple');
      expect(
        MyTree.getSelectedItems(_state(tester).nodes),
        unorderedEquals(['Red Apple', 'Red Apple 1', 'Red Apple 2']),
      );
      expect(apple(tester).selected, isFalse);
      expect(apple(tester).indeterminate, isTrue);

      // Pushing the selection down no longer re-selects the child.
      _state(tester)._set(_state(tester).nodes.updateRecursiveSelection());
      await tester.pumpAndSettle();
      expect(
        MyTree.getSelectedItems(_state(tester).nodes),
        isNot(contains('Green Apple')),
      );

      // Selecting the last child selects the parent again.
      await controlTapRow(tester, 'Green Apple');
      expect(apple(tester).selected, isTrue);
      expect(apple(tester).indeterminate, isFalse);

      // Deselecting all children leaves the parent unselected.
      await controlTapRow(tester, 'Red Apple');
      await controlTapRow(tester, 'Green Apple');
      expect(MyTree.getSelectedItems(_state(tester).nodes), isEmpty);
      expect(apple(tester).indeterminate, isFalse);
      await disposeApp(tester);
    });

    testWidgets('selecting every child selects the parent', (tester) async {
      await pumpApp(tester, const _TreeHarness(recursive: true));
      _state(tester)._set(_state(tester).nodes.expandItem('Red Apple'));
      await tester.pumpAndSettle();
      await tapRow(tester, 'Red Apple 1');
      expect(MyTree.getSelectedItems(_state(tester).nodes), ['Red Apple 1']);
      await controlTapRow(tester, 'Red Apple 2');
      expect(
        MyTree.getSelectedItems(_state(tester).nodes),
        unorderedEquals(['Red Apple', 'Red Apple 1', 'Red Apple 2']),
      );
      expect(apple(tester).indeterminate, isTrue);
      await disposeApp(tester);
    });
  });
}

class _BigTree extends StatefulWidget {
  const _BigTree({required this.nodes, this.onBuild});

  final List<MyTreeNode<String>> nodes;
  final ValueChanged<String>? onBuild;

  @override
  State<_BigTree> createState() => _BigTreeState();
}

class _BigTreeState extends State<_BigTree> {
  late List<MyTreeNode<String>> nodes = widget.nodes;

  void set(List<MyTreeNode<String>> value) => setState(() => nodes = value);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 400,
      height: 600,
      child: MyTree<String>(
        nodes: nodes,
        onSelectionChanged: MyTree.defaultSelectionHandler(nodes, set),
        builder: (context, node) {
          widget.onBuild?.call(node.data);
          return MyTreeItem(
            onExpand: MyTree.defaultItemExpandHandler(nodes, node, set),
            child: Text(node.data),
          );
        },
      ),
    );
  }
}
