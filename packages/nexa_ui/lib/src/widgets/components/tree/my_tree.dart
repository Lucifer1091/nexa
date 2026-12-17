import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../../../themes/my_ui_layer.dart';
import '../../common/my_decorator.dart';
import '../../common/my_gesture_detector.dart';
import '../../common/my_provider.dart';
import '../../form/focusable.dart';

/// A node of a [MyTree].
///
/// A node knows its [children] and whether it is [expanded] or [selected].
/// Nodes are immutable, [updateState] and [updateChildren] return changed
/// copies that keep the node's [key].
///
/// Use [MyTreeItemNode] for the nodes that are shown and [MyTreeRootNode] to
/// group nodes without showing the group.
abstract class MyTreeNode<T> {
  /// The child nodes.
  List<MyTreeNode<T>> get children;

  /// Whether the node is expanded, so that its children are shown.
  bool get expanded;

  /// Whether the node is selected.
  bool get selected;

  /// Whether the node has no children.
  bool get leaf => children.isEmpty;

  /// Identifies this node across the copies that [updateState] and
  /// [updateChildren] return.
  ///
  /// A [MyTree] keys its rows by it, so a row keeps its state and focus while
  /// the node is updated, and the static helpers of [MyTree] that take nodes,
  /// such as [MyTree.selectNode] or [MyTree.expandNode], find nodes by it.
  /// Keys must be unique within a tree.
  ///
  /// Defaults to the node itself.
  Object get key => this;

  /// Whether this node is not [selected] but an item node below it is.
  ///
  /// With [MyTree.recursiveSelection] a parent is selected when all of its
  /// children are, so this tells that only some of them are. The result is
  /// cached per node, which relies on nodes being immutable.
  bool get indeterminate => !selected && _hasSelectedDescendant(this);

  /// Returns a copy of this node with the given [expanded] and [selected]
  /// states.
  ///
  /// A null value keeps the current state.
  MyTreeNode<T> updateState({bool? expanded, bool? selected});

  /// Returns a copy of this node with the given [children].
  MyTreeNode<T> updateChildren(List<MyTreeNode<T>> children);
}

/// Whether a node has a selected item node below it, cached per node.
final Expando<bool> _selectedDescendantCache = Expando<bool>();

bool _hasSelectedDescendant(MyTreeNode<dynamic> node) {
  final cached = _selectedDescendantCache[node];
  if (cached != null) return cached;
  var result = false;
  for (final child in node.children) {
    if ((child is! MyTreeRootNode && child.selected) ||
        _hasSelectedDescendant(child)) {
      result = true;
      break;
    }
  }
  _selectedDescendantCache[node] = result;
  return result;
}

/// The identity of a node created without a key.
class _MyTreeNodeIdentity {}

/// A [MyTreeNode] that holds a [data] item and is shown as a row of a
/// [MyTree].
class MyTreeItemNode<T> extends MyTreeNode<T> {
  /// Creates a [MyTreeItemNode] that holds [data].
  ///
  /// Pass a [key], such as the id of [data], to recognize the node when you
  /// create it again; otherwise every node created with this constructor is
  /// distinct, even from one with equal values.
  MyTreeItemNode({
    required this.data,
    this.children = const [],
    this.expanded = false,
    this.selected = false,
    Object? key,
  }) : key = key ?? _MyTreeNodeIdentity();

  /// The item that this node represents.
  final T data;

  @override
  final List<MyTreeNode<T>> children;

  @override
  final bool expanded;

  @override
  final bool selected;

  /// Identifies this node across its copies.
  ///
  /// Defaults to a unique object created with the node and kept by the
  /// copies [updateState] and [updateChildren] return.
  @override
  final Object key;

  @override
  MyTreeItemNode<T> updateState({bool? expanded, bool? selected}) {
    return MyTreeItemNode(
      data: data,
      children: children,
      expanded: expanded ?? this.expanded,
      selected: selected ?? this.selected,
      key: key,
    );
  }

  @override
  MyTreeItemNode<T> updateChildren(List<MyTreeNode<T>> children) {
    return MyTreeItemNode(
      data: data,
      children: children,
      expanded: expanded,
      selected: selected,
      key: key,
    );
  }

  /// Whether [other] is the same node, by [key], in the same state.
  ///
  /// Children are compared only when the lists are not identical, so
  /// comparing a node with an updated copy is cheap.
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MyTreeItemNode<T> &&
        other.key == key &&
        other.data == data &&
        other.expanded == expanded &&
        other.selected == selected &&
        (identical(other.children, children) ||
            listEquals(other.children, children));
  }

  @override
  int get hashCode => Object.hash(key, data, expanded, selected);
}

/// A [MyTreeNode] that groups [children] without being shown itself.
///
/// It is always expanded and never selected.
class MyTreeRootNode<T> extends MyTreeNode<T> {
  /// Creates a [MyTreeRootNode] with the given [children].
  MyTreeRootNode({required this.children, Object? key})
    : key = key ?? _MyTreeNodeIdentity();

  @override
  final List<MyTreeNode<T>> children;

  /// Identifies this node across its copies.
  ///
  /// Defaults to a unique object created with the node and kept by the
  /// copies [updateChildren] returns.
  @override
  final Object key;

  @override
  bool get expanded => true;

  @override
  bool get selected => false;

  @override
  MyTreeRootNode<T> updateState({bool? expanded, bool? selected}) => this;

  @override
  MyTreeRootNode<T> updateChildren(List<MyTreeNode<T>> children) {
    return MyTreeRootNode(children: children, key: key);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MyTreeRootNode<T> &&
        other.key == key &&
        (identical(other.children, children) ||
            listEquals(other.children, children));
  }

  @override
  int get hashCode => key.hashCode;
}

/// The position of a selected tree row within a run of selected rows.
enum MyTreeSelectionPosition {
  /// The first row of a run of selected rows.
  start,

  /// A row between the first and last rows of a run of selected rows.
  middle,

  /// The last row of a run of selected rows.
  end,

  /// A selected row without selected neighbors.
  single,
}

enum _MyTreeFocusChangeReason { focusScope, userInteraction }

BorderRadius _borderRadiusFromPosition(
  MyTreeSelectionPosition? position,
  double value,
) {
  return switch (position) {
    MyTreeSelectionPosition.start => BorderRadius.vertical(
      top: Radius.circular(value),
    ),
    MyTreeSelectionPosition.middle => BorderRadius.zero,
    MyTreeSelectionPosition.end => BorderRadius.vertical(
      bottom: Radius.circular(value),
    ),
    MyTreeSelectionPosition.single => BorderRadius.all(Radius.circular(value)),
    null => BorderRadius.zero,
  };
}

/// The position of a node among its siblings.
///
/// A list of these, one for each level, describes where a node is in the tree
/// and
/// is used to draw branch lines.
class MyTreeNodeDepth {
  /// Creates a [MyTreeNodeDepth] for the child at [childIndex] of a parent that
  /// has [childCount] children.
  const MyTreeNodeDepth(this.childIndex, this.childCount);

  /// The index of the node among its siblings.
  final int childIndex;

  /// The number of siblings, including the node.
  final int childCount;

  @override
  bool operator ==(Object other) {
    return other is MyTreeNodeDepth &&
        other.childIndex == childIndex &&
        other.childCount == childCount;
  }

  @override
  int get hashCode => Object.hash(childIndex, childCount);
}

class _MyTreeNodeData {
  const _MyTreeNodeData({
    required this.depth,
    required this.node,
    required this.branchLine,
    required this.parentExpanded,
    required this.showExpandIcon,
    required this.onFocusChanged,
    this.selectionPosition,
  });

  final List<MyTreeNodeDepth> depth;
  final MyTreeItemNode<dynamic> node;
  final MyTreeBranchLine branchLine;
  final bool parentExpanded;
  final bool showExpandIcon;
  final void Function(_MyTreeFocusChangeReason reason) onFocusChanged;
  final MyTreeSelectionPosition? selectionPosition;

  @override
  bool operator ==(Object other) {
    return other is _MyTreeNodeData &&
        listEquals(other.depth, depth) &&
        other.node == node &&
        other.branchLine == branchLine &&
        other.parentExpanded == parentExpanded &&
        other.showExpandIcon == showExpandIcon &&
        other.selectionPosition == selectionPosition;
  }

  @override
  int get hashCode {
    return Object.hash(
      Object.hashAll(depth),
      node,
      branchLine,
      parentExpanded,
      showExpandIcon,
      selectionPosition,
    );
  }
}

/// Signature of a function that returns a replacement for [node], or null to
/// keep it.
typedef MyTreeNodeUnaryOperator<T> = MyTreeNode<T>? Function(
  MyTreeNode<T> node,
);

/// Signature of a function that returns a replacement for [node], which has
/// the given [parent], or null to keep it.
typedef MyTreeNodeUnaryOperatorWithParent<T> = MyTreeNode<T>? Function(
  MyTreeNode<T>? parent,
  MyTreeNode<T> node,
);

/// Convenience methods that update the nodes of a list of [MyTreeNode]s.
///
/// Each method returns a new list and leaves the original untouched. They call
/// the static methods of [MyTree] with this list.
extension MyTreeNodeListExtension<T> on List<MyTreeNode<T>> {
  /// Returns this list with nodes replaced by [operator].
  ///
  /// The operator is called for every node in the tree, parents before their
  /// children. Returning null keeps the node.
  ///
  /// See [MyTree.replaceNodes].
  List<MyTreeNode<T>> replaceNodes(MyTreeNodeUnaryOperator<T> operator) {
    return MyTree.replaceNodes(this, operator);
  }

  /// Returns this list with nodes replaced by [operator].
  ///
  /// The operator is called for every node with its parent, which is null for
  /// top level nodes. Returning null keeps the node.
  ///
  /// See [MyTree.replaceNodesWithParent].
  List<MyTreeNode<T>> replaceNodesWithParent(
    MyTreeNodeUnaryOperatorWithParent<T> operator,
  ) {
    return MyTree.replaceNodesWithParent(this, operator);
  }

  /// Returns this list with [oldNode] replaced by [newNode].
  ///
  /// See [MyTree.replaceNode].
  List<MyTreeNode<T>> replaceNode(
    MyTreeNode<T> oldNode,
    MyTreeNode<T> newNode,
  ) {
    return MyTree.replaceNode(this, oldNode, newNode);
  }

  /// Returns this list with the node that holds [oldItem] replaced by
  /// [newItem].
  ///
  /// See [MyTree.replaceItem].
  List<MyTreeNode<T>> replaceItem(T oldItem, MyTreeNode<T> newItem) {
    return MyTree.replaceItem(this, oldItem, newItem);
  }

  /// Returns this list with every node expanded.
  ///
  /// See [MyTree.expandAll].
  List<MyTreeNode<T>> expandAll() => MyTree.expandAll(this);

  /// Returns this list with every node collapsed.
  ///
  /// See [MyTree.collapseAll].
  List<MyTreeNode<T>> collapseAll() => MyTree.collapseAll(this);

  /// Returns this list with [target] expanded.
  ///
  /// See [MyTree.expandNode].
  List<MyTreeNode<T>> expandNode(MyTreeNode<T> target) {
    return MyTree.expandNode(this, target);
  }

  /// Returns this list with the node that holds [target] expanded.
  ///
  /// See [MyTree.expandItem].
  List<MyTreeNode<T>> expandItem(T target) => MyTree.expandItem(this, target);

  /// Returns this list with [target] collapsed.
  ///
  /// See [MyTree.collapseNode].
  List<MyTreeNode<T>> collapseNode(MyTreeNode<T> target) {
    return MyTree.collapseNode(this, target);
  }

  /// Returns this list with the node that holds [target] collapsed.
  ///
  /// See [MyTree.collapseItem].
  List<MyTreeNode<T>> collapseItem(T target) {
    return MyTree.collapseItem(this, target);
  }

  /// The selected item nodes of this tree, in depth first order.
  List<MyTreeNode<T>> get selectedNodes => MyTree.getSelectedNodes(this);

  /// The data of the selected item nodes.
  List<T> get selectedItems => MyTree.getSelectedItems(this);

  /// Returns this list with [target] selected.
  ///
  /// See [MyTree.selectNode].
  List<MyTreeNode<T>> selectNode(MyTreeNode<T> target) {
    return MyTree.selectNode(this, target);
  }

  /// Returns this list with the node that holds [target] selected.
  ///
  /// See [MyTree.selectItem].
  List<MyTreeNode<T>> selectItem(T target) => MyTree.selectItem(this, target);

  /// Returns this list with [target] deselected.
  ///
  /// See [MyTree.deselectNode].
  List<MyTreeNode<T>> deselectNode(MyTreeNode<T> target) {
    return MyTree.deselectNode(this, target);
  }

  /// Returns this list with the node that holds [target] deselected.
  ///
  /// See [MyTree.deselectItem].
  List<MyTreeNode<T>> deselectItem(T target) {
    return MyTree.deselectItem(this, target);
  }

  /// Returns this list with the selection of [target] toggled.
  ///
  /// See [MyTree.toggleSelectNode].
  List<MyTreeNode<T>> toggleSelectNode(MyTreeNode<T> target) {
    return MyTree.toggleSelectNode(this, target);
  }

  /// Returns this list with the selection of each of [targets] toggled.
  ///
  /// See [MyTree.toggleSelectNodes].
  List<MyTreeNode<T>> toggleSelectNodes(Iterable<MyTreeNode<T>> targets) {
    return MyTree.toggleSelectNodes(this, targets);
  }

  /// Returns this list with the selection of the node that holds [target]
  /// toggled.
  ///
  /// See [MyTree.toggleSelectItem].
  List<MyTreeNode<T>> toggleSelectItem(T target) {
    return MyTree.toggleSelectItem(this, target);
  }

  /// Returns this list with the selection of each node that holds one of
  /// [targets] toggled.
  ///
  /// See [MyTree.toggleSelectItems].
  List<MyTreeNode<T>> toggleSelectItems(Iterable<T> targets) {
    return MyTree.toggleSelectItems(this, targets);
  }

  /// Returns this list with every item node selected.
  ///
  /// See [MyTree.selectAll].
  List<MyTreeNode<T>> selectAll() => MyTree.selectAll(this);

  /// Returns this list with every item node deselected.
  ///
  /// See [MyTree.deselectAll].
  List<MyTreeNode<T>> deselectAll() => MyTree.deselectAll(this);

  /// Returns this list with the selection of every item node toggled.
  ///
  /// See [MyTree.toggleSelectAll].
  List<MyTreeNode<T>> toggleSelectAll() => MyTree.toggleSelectAll(this);

  /// Returns this list with each of [selectedNodes] selected.
  ///
  /// See [MyTree.selectNodes].
  List<MyTreeNode<T>> selectNodes(Iterable<MyTreeNode<T>> selectedNodes) {
    return MyTree.selectNodes(this, selectedNodes);
  }

  /// Returns this list with each node that holds one of [selectedItems]
  /// selected.
  ///
  /// See [MyTree.selectItems].
  List<MyTreeNode<T>> selectItems(Iterable<T> selectedItems) {
    return MyTree.selectItems(this, selectedItems);
  }

  /// Returns this list with each of [deselectedNodes] deselected.
  ///
  /// See [MyTree.deselectNodes].
  List<MyTreeNode<T>> deselectNodes(Iterable<MyTreeNode<T>> deselectedNodes) {
    return MyTree.deselectNodes(this, deselectedNodes);
  }

  /// Returns this list with each node that holds one of [deselectedItems]
  /// deselected.
  ///
  /// See [MyTree.deselectItems].
  List<MyTreeNode<T>> deselectItems(Iterable<T> deselectedItems) {
    return MyTree.deselectItems(this, deselectedItems);
  }

  /// Returns this list where exactly [selectedNodes] are selected and all other
  /// item nodes are not.
  ///
  /// See [MyTree.setSelectedNodes].
  List<MyTreeNode<T>> setSelectedNodes(Iterable<MyTreeNode<T>> selectedNodes) {
    return MyTree.setSelectedNodes(this, selectedNodes);
  }

  /// Returns this list where exactly the nodes that hold [selectedItems] are
  /// selected and all other item nodes are not.
  ///
  /// See [MyTree.setSelectedItems].
  List<MyTreeNode<T>> setSelectedItems(Iterable<T> selectedItems) {
    return MyTree.setSelectedItems(this, selectedItems);
  }

  /// Returns this list where the children of selected nodes are selected as
  /// well.
  ///
  /// See [MyTree.updateRecursiveSelection].
  List<MyTreeNode<T>> updateRecursiveSelection() {
    return MyTree.updateRecursiveSelection(this);
  }
}

/// Signature of a callback that reports a selection change.
///
/// [selectedNodes] are the affected nodes. [multiSelect] is true when the user
/// is adding to or removing from the selection, for example with the control
/// key held, and [selected] tells whether they became selected.
typedef MyTreeNodeSelectionChanged<T> = void Function(
  List<MyTreeNode<T>> selectedNodes,
  bool multiSelect,
  bool selected,
);

/// Handles a [MyTreeNodeSelectionChanged] callback by updating [nodes] and
/// passing the result to [onChanged].
///
/// With multi-selection the nodes are selected or deselected, otherwise they
/// become the only selection. Use it through [MyTree.defaultSelectionHandler].
class MyTreeSelectionDefaultHandler<T> {
  /// Creates a [MyTreeSelectionDefaultHandler] for [nodes].
  const MyTreeSelectionDefaultHandler(this.nodes, this.onChanged);

  /// The nodes of the tree.
  final List<MyTreeNode<T>> nodes;

  /// Called with the updated nodes.
  final ValueChanged<List<MyTreeNode<T>>> onChanged;

  /// Updates the selection of [nodes] for the given change and calls
  /// [onChanged].
  void call(
    List<MyTreeNode<T>> selectedNodes,
    bool multiSelect,
    bool selected,
  ) {
    if (multiSelect) {
      onChanged(
        selected
            ? nodes.selectNodes(selectedNodes)
            : nodes.deselectNodes(selectedNodes),
      );
    } else {
      onChanged(nodes.setSelectedNodes(selectedNodes));
    }
  }
}

/// Handles an expansion change of [target] by updating [nodes] and passing the
/// result to [onChanged].
///
/// Use it through [MyTree.defaultItemExpandHandler].
class MyTreeItemExpandDefaultHandler<T> {
  /// Creates a [MyTreeItemExpandDefaultHandler] for [target].
  const MyTreeItemExpandDefaultHandler(this.nodes, this.target, this.onChanged);

  /// The nodes of the tree.
  final List<MyTreeNode<T>> nodes;

  /// The node that is expanded or collapsed.
  final MyTreeNode<T> target;

  /// Called with the updated nodes.
  final ValueChanged<List<MyTreeNode<T>>> onChanged;

  /// Expands [target] when [expanded] is true and collapses it otherwise, then
  /// calls [onChanged].
  void call(bool expanded) {
    onChanged(expanded ? nodes.expandNode(target) : nodes.collapseNode(target));
  }
}

/// A scrollable tree of selectable and expandable [MyTreeNode]s with keyboard
/// support.
///
/// The tree is controlled: it shows [nodes] and reports changes through
/// [onSelectionChanged] and the expansion callbacks of its [MyTreeItem]s, you
/// update the nodes and rebuild. The static methods and the list extension
/// help with that. Hold shift to select a range of rows and control to add to
/// the selection.
///
/// For screen readers each row is one node that is selected, expanded or
/// collapsed (when it can expand), mixed while only some of its descendants
/// are selected ([MyTreeNode.indeterminate]), and tells its level as a hint
/// (see [MyTreeItem.levelSemanticsLabel]); expand and collapse are offered
/// as actions. With the keyboard, the arrow keys move between rows and, on
/// the row's reading-end and reading-start side, expand and collapse it;
/// enter or space activate it. Rows are dense (at least 28 pixels high), as
/// in a file explorer. With reduced motion ([MediaQuery.disableAnimations])
/// rows appear and disappear without animating.
///
/// ```dart
/// MyTree<String>(
///   nodes: nodes,
///   onSelectionChanged: MyTree.defaultSelectionHandler(
///     nodes,
///     (value) => setState(() => nodes = value),
///   ),
///   builder: (context, node) => MyTreeItem(
///     onExpand: MyTree.defaultItemExpandHandler(
///       nodes,
///       node,
///       (value) => setState(() => nodes = value),
///     ),
///     child: Text(node.data),
///   ),
/// )
/// ```
class MyTree<T> extends StatefulWidget {
  /// Creates a [MyTree] that shows [nodes] using [builder].
  const MyTree({
    required this.nodes,
    required this.builder,
    super.key,
    this.shrinkWrap = false,
    this.controller,
    this.branchLine,
    this.padding,
    this.showExpandIcon,
    this.allowMultiSelect,
    this.focusNode,
    this.onSelectionChanged,
    this.recursiveSelection,
  });

  /// Returns a selection handler that updates [nodes] and calls [onChanged].
  ///
  /// The result can be used as [onSelectionChanged].
  static MyTreeNodeSelectionChanged<K> defaultSelectionHandler<K>(
    List<MyTreeNode<K>> nodes,
    ValueChanged<List<MyTreeNode<K>>> onChanged,
  ) {
    return MyTreeSelectionDefaultHandler(nodes, onChanged).call;
  }

  /// Returns an expansion handler for [target] that updates [nodes] and calls
  /// [onChanged].
  ///
  /// The result can be used as [MyTreeItem.onExpand].
  static ValueChanged<bool> defaultItemExpandHandler<K>(
    List<MyTreeNode<K>> nodes,
    MyTreeNode<K> target,
    ValueChanged<List<MyTreeNode<K>>> onChanged,
  ) {
    return MyTreeItemExpandDefaultHandler(nodes, target, onChanged).call;
  }

  static List<MyTreeNode<K>>? _replaceNodes<K>(
    List<MyTreeNode<K>> nodes,
    MyTreeNodeUnaryOperator<K> operator,
  ) {
    var changed = false;
    final newNodes = List<MyTreeNode<K>>.of(nodes);

    for (var i = 0; i < newNodes.length; i++) {
      final node = newNodes[i];
      var newNode = operator(node);
      final effectiveNode = newNode ?? node;
      final newChildren = _replaceNodes(effectiveNode.children, operator);

      if (newChildren != null) {
        newNode = effectiveNode.updateChildren(newChildren);
      }

      if (newNode != null) {
        newNodes[i] = newNode;
        changed = true;
      }
    }

    return changed ? newNodes : null;
  }

  static List<MyTreeNode<K>>? _replaceNodesWithParent<K>(
    MyTreeNode<K>? parent,
    List<MyTreeNode<K>> nodes,
    MyTreeNodeUnaryOperatorWithParent<K> operator,
  ) {
    var changed = false;
    final newNodes = List<MyTreeNode<K>>.of(nodes);

    for (var i = 0; i < newNodes.length; i++) {
      final node = newNodes[i];
      var newNode = operator(parent, node);
      final effectiveNode = newNode ?? node;
      final newChildren = _replaceNodesWithParent(
        effectiveNode,
        effectiveNode.children,
        operator,
      );

      if (newChildren != null) {
        newNode = effectiveNode.updateChildren(newChildren);
      }

      if (newNode != null) {
        newNodes[i] = newNode;
        changed = true;
      }
    }

    return changed ? newNodes : null;
  }

  /// Returns [nodes] with nodes replaced by [operator].
  ///
  /// The operator is called for every node in the tree, parents before their
  /// children. Returning null keeps the node.
  static List<MyTreeNode<K>> replaceNodes<K>(
    List<MyTreeNode<K>> nodes,
    MyTreeNodeUnaryOperator<K> operator,
  ) {
    return _replaceNodes(nodes, operator) ?? nodes;
  }

  /// Returns [nodes] with nodes replaced by [operator].
  ///
  /// The operator is called for every node with its parent, which is null for
  /// top level nodes. Returning null keeps the node.
  static List<MyTreeNode<K>> replaceNodesWithParent<K>(
    List<MyTreeNode<K>> nodes,
    MyTreeNodeUnaryOperatorWithParent<K> operator,
  ) {
    return _replaceNodesWithParent(null, nodes, operator) ?? nodes;
  }

  /// Returns [nodes] with [oldNode] replaced by [newNode].
  static List<MyTreeNode<K>> replaceNode<K>(
    List<MyTreeNode<K>> nodes,
    MyTreeNode<K> oldNode,
    MyTreeNode<K> newNode,
  ) {
    return replaceNodes(
      nodes,
      (node) => node.key == oldNode.key ? newNode : null,
    );
  }

  /// Returns [nodes] with the node that holds [oldItem] replaced by [newItem].
  static List<MyTreeNode<K>> replaceItem<K>(
    List<MyTreeNode<K>> nodes,
    K oldItem,
    MyTreeNode<K> newItem,
  ) {
    return replaceNodes(nodes, (node) {
      return node is MyTreeItemNode<K> && node.data == oldItem ? newItem : null;
    });
  }

  /// Returns [nodes] where the children of selected nodes are selected as
  /// well, and then every item node with item children is selected exactly
  /// when all of those children are.
  ///
  /// This is the selection [MyTree.recursiveSelection] maintains: a parent
  /// whose children are only partly selected is not selected and is
  /// [MyTreeNode.indeterminate].
  static List<MyTreeNode<K>> updateRecursiveSelection<K>(
    List<MyTreeNode<K>> nodes,
  ) {
    final pushedDown = _selectDescendants(nodes, false) ?? nodes;
    return _selectFromChildren(pushedDown) ?? pushedDown;
  }

  /// Selects the item nodes below selected item nodes, looking through root
  /// nodes; null when nothing changed.
  static List<MyTreeNode<K>>? _selectDescendants<K>(
    List<MyTreeNode<K>> nodes,
    bool parentSelected,
  ) {
    List<MyTreeNode<K>>? result;
    for (var i = 0; i < nodes.length; i++) {
      final node = nodes[i];
      var newNode =
          node is MyTreeItemNode<K> && parentSelected && !node.selected
          ? node.updateState(selected: true)
          : node;
      final childrenSelected = newNode is MyTreeRootNode<K>
          ? parentSelected
          : newNode.selected;
      final newChildren = _selectDescendants(
        newNode.children,
        childrenSelected,
      );
      if (newChildren != null) newNode = newNode.updateChildren(newChildren);
      if (!identical(newNode, node)) {
        (result ??= List<MyTreeNode<K>>.of(nodes))[i] = newNode;
      }
    }
    return result;
  }

  /// Selects each item node with item children exactly when all of them are
  /// selected, bottom up; null when nothing changed.
  static List<MyTreeNode<K>>? _selectFromChildren<K>(
    List<MyTreeNode<K>> nodes,
  ) {
    List<MyTreeNode<K>>? result;
    for (var i = 0; i < nodes.length; i++) {
      final node = nodes[i];
      final newChildren = _selectFromChildren(node.children);
      var newNode = newChildren == null
          ? node
          : node.updateChildren(newChildren);
      if (newNode is MyTreeItemNode<K>) {
        bool? allSelected;
        void visit(List<MyTreeNode<K>> children) {
          for (final child in children) {
            if (child is MyTreeRootNode<K>) {
              visit(child.children);
            } else {
              allSelected = (allSelected ?? true) && child.selected;
            }
          }
        }

        visit(newNode.children);
        final all = allSelected;
        if (all != null && all != newNode.selected) {
          newNode = newNode.updateState(selected: all);
        }
      }
      if (!identical(newNode, node)) {
        (result ??= List<MyTreeNode<K>>.of(nodes))[i] = newNode;
      }
    }
    return result;
  }

  static Set<Object> _keysOf<K>(Iterable<MyTreeNode<K>> nodes) => {
    for (final node in nodes) node.key,
  };

  /// Returns the selected item nodes of [nodes], in depth first order.
  static List<MyTreeNode<K>> getSelectedNodes<K>(List<MyTreeNode<K>> nodes) {
    final selected = <MyTreeNode<K>>[];

    void walk(MyTreeNode<K> node) {
      if (node.selected && node is MyTreeItemNode<K>) selected.add(node);
      for (final child in node.children) {
        walk(child);
      }
    }

    for (final node in nodes) {
      walk(node);
    }
    return selected;
  }

  /// Returns the data of the selected item nodes of [nodes].
  static List<K> getSelectedItems<K>(List<MyTreeNode<K>> nodes) {
    return getSelectedNodes(nodes)
        .whereType<MyTreeItemNode<K>>()
        .map((node) => node.data)
        .toList();
  }

  /// Returns [nodes] with every node expanded.
  static List<MyTreeNode<K>> expandAll<K>(List<MyTreeNode<K>> nodes) {
    return replaceNodes(
      nodes,
      (node) => node.expanded ? null : node.updateState(expanded: true),
    );
  }

  /// Returns [nodes] with every node collapsed.
  static List<MyTreeNode<K>> collapseAll<K>(List<MyTreeNode<K>> nodes) {
    return replaceNodes(
      nodes,
      (node) => node.expanded ? node.updateState(expanded: false) : null,
    );
  }

  /// Returns [nodes] with [target] expanded.
  static List<MyTreeNode<K>> expandNode<K>(
    List<MyTreeNode<K>> nodes,
    MyTreeNode<K> target,
  ) {
    return replaceNodes(
      nodes,
      (node) =>
          node.key == target.key ? node.updateState(expanded: true) : null,
    );
  }

  /// Returns [nodes] with the node that holds [target] expanded.
  static List<MyTreeNode<K>> expandItem<K>(
    List<MyTreeNode<K>> nodes,
    K target,
  ) {
    return replaceNodes(nodes, (node) {
      if (node is MyTreeItemNode<K> && node.data == target && !node.expanded) {
        return node.updateState(expanded: true);
      }
      return null;
    });
  }

  /// Returns [nodes] with [target] collapsed.
  static List<MyTreeNode<K>> collapseNode<K>(
    List<MyTreeNode<K>> nodes,
    MyTreeNode<K> target,
  ) {
    return replaceNodes(
      nodes,
      (node) =>
          node.key == target.key ? node.updateState(expanded: false) : null,
    );
  }

  /// Returns [nodes] with the node that holds [target] collapsed.
  static List<MyTreeNode<K>> collapseItem<K>(
    List<MyTreeNode<K>> nodes,
    K target,
  ) {
    return replaceNodes(nodes, (node) {
      if (node is MyTreeItemNode<K> && node.data == target) {
        return node.updateState(expanded: false);
      }
      return null;
    });
  }

  /// Returns [nodes] with [target] selected.
  static List<MyTreeNode<K>> selectNode<K>(
    List<MyTreeNode<K>> nodes,
    MyTreeNode<K> target,
  ) {
    return replaceNodes(
      nodes,
      (node) =>
          node.key == target.key ? node.updateState(selected: true) : null,
    );
  }

  /// Returns [nodes] with the node that holds [target] selected.
  static List<MyTreeNode<K>> selectItem<K>(
    List<MyTreeNode<K>> nodes,
    K target,
  ) {
    return replaceNodes(nodes, (node) {
      if (node is MyTreeItemNode<K> && node.data == target) {
        return node.updateState(selected: true);
      }
      return null;
    });
  }

  /// Returns [nodes] with [target] deselected.
  static List<MyTreeNode<K>> deselectNode<K>(
    List<MyTreeNode<K>> nodes,
    MyTreeNode<K> target,
  ) {
    return replaceNodes(
      nodes,
      (node) =>
          node.key == target.key ? node.updateState(selected: false) : null,
    );
  }

  /// Returns [nodes] with the node that holds [target] deselected.
  static List<MyTreeNode<K>> deselectItem<K>(
    List<MyTreeNode<K>> nodes,
    K target,
  ) {
    return replaceNodes(nodes, (node) {
      if (node is MyTreeItemNode<K> && node.data == target) {
        return node.updateState(selected: false);
      }
      return null;
    });
  }

  /// Returns [nodes] with the selection of [target] toggled.
  static List<MyTreeNode<K>> toggleSelectNode<K>(
    List<MyTreeNode<K>> nodes,
    MyTreeNode<K> target,
  ) {
    return replaceNodes(
      nodes,
      (node) => node.key == target.key
          ? node.updateState(selected: !node.selected)
          : null,
    );
  }

  /// Returns [nodes] with the selection of each of [targets] toggled.
  static List<MyTreeNode<K>> toggleSelectNodes<K>(
    List<MyTreeNode<K>> nodes,
    Iterable<MyTreeNode<K>> targets,
  ) {
    final keys = _keysOf(targets);
    return replaceNodes(
      nodes,
      (node) => keys.contains(node.key)
          ? node.updateState(selected: !node.selected)
          : null,
    );
  }

  /// Returns [nodes] with the selection of the node that holds [target]
  /// toggled.
  static List<MyTreeNode<K>> toggleSelectItem<K>(
    List<MyTreeNode<K>> nodes,
    K target,
  ) {
    return replaceNodes(nodes, (node) {
      if (node is MyTreeItemNode<K> && node.data == target) {
        return node.updateState(selected: !node.selected);
      }
      return null;
    });
  }

  /// Returns [nodes] with the selection of each node that holds one of
  /// [targets] toggled.
  static List<MyTreeNode<K>> toggleSelectItems<K>(
    List<MyTreeNode<K>> nodes,
    Iterable<K> targets,
  ) {
    final items = targets.toSet();
    return replaceNodes(nodes, (node) {
      if (node is MyTreeItemNode<K> && items.contains(node.data)) {
        return node.updateState(selected: !node.selected);
      }
      return null;
    });
  }

  /// Returns [nodes] with every item node selected.
  static List<MyTreeNode<K>> selectAll<K>(List<MyTreeNode<K>> nodes) {
    return replaceNodes(nodes, (node) {
      return node is MyTreeItemNode<K> && !node.selected
          ? node.updateState(selected: true)
          : null;
    });
  }

  /// Returns [nodes] with every item node deselected.
  static List<MyTreeNode<K>> deselectAll<K>(List<MyTreeNode<K>> nodes) {
    return replaceNodes(nodes, (node) {
      return node is MyTreeItemNode<K> && node.selected
          ? node.updateState(selected: false)
          : null;
    });
  }

  /// Returns [nodes] with the selection of every item node toggled.
  static List<MyTreeNode<K>> toggleSelectAll<K>(List<MyTreeNode<K>> nodes) {
    return replaceNodes(nodes, (node) {
      return node is MyTreeItemNode<K>
          ? node.updateState(selected: !node.selected)
          : null;
    });
  }

  /// Returns [nodes] with each of [selectedNodes] selected.
  static List<MyTreeNode<K>> selectNodes<K>(
    List<MyTreeNode<K>> nodes,
    Iterable<MyTreeNode<K>> selectedNodes,
  ) {
    final keys = _keysOf(selectedNodes);
    return replaceNodes(nodes, (node) {
      return keys.contains(node.key) && !node.selected
          ? node.updateState(selected: true)
          : null;
    });
  }

  /// Returns [nodes] with each node that holds one of [selectedItems] selected.
  static List<MyTreeNode<K>> selectItems<K>(
    List<MyTreeNode<K>> nodes,
    Iterable<K> selectedItems,
  ) {
    final items = selectedItems.toSet();
    return replaceNodes(nodes, (node) {
      if (node is MyTreeItemNode<K> &&
          items.contains(node.data) &&
          !node.selected) {
        return node.updateState(selected: true);
      }
      return null;
    });
  }

  /// Returns [nodes] with each of [deselectedNodes] deselected.
  static List<MyTreeNode<K>> deselectNodes<K>(
    List<MyTreeNode<K>> nodes,
    Iterable<MyTreeNode<K>> deselectedNodes,
  ) {
    final keys = _keysOf(deselectedNodes);
    return replaceNodes(nodes, (node) {
      return keys.contains(node.key) && node.selected
          ? node.updateState(selected: false)
          : null;
    });
  }

  /// Returns [nodes] with each node that holds one of [deselectedItems]
  /// deselected.
  static List<MyTreeNode<K>> deselectItems<K>(
    List<MyTreeNode<K>> nodes,
    Iterable<K> deselectedItems,
  ) {
    final items = deselectedItems.toSet();
    return replaceNodes(nodes, (node) {
      if (node is MyTreeItemNode<K> &&
          items.contains(node.data) &&
          node.selected) {
        return node.updateState(selected: false);
      }
      return null;
    });
  }

  /// Returns [nodes] where exactly [selectedNodes] are selected and all other
  /// item nodes are not.
  static List<MyTreeNode<K>> setSelectedNodes<K>(
    List<MyTreeNode<K>> nodes,
    Iterable<MyTreeNode<K>> selectedNodes,
  ) {
    final keys = _keysOf(selectedNodes);
    return replaceNodes(nodes, (node) {
      if (node is! MyTreeItemNode<K>) return null;
      final selected = keys.contains(node.key);
      return node.selected == selected
          ? null
          : node.updateState(selected: selected);
    });
  }

  /// Returns [nodes] where exactly the nodes that hold [selectedItems] are
  /// selected and all other item nodes are not.
  static List<MyTreeNode<K>> setSelectedItems<K>(
    List<MyTreeNode<K>> nodes,
    Iterable<K> selectedItems,
  ) {
    final items = selectedItems.toSet();
    return replaceNodes(nodes, (node) {
      if (node is! MyTreeItemNode<K>) return null;
      final selected = items.contains(node.data);
      return node.selected == selected
          ? null
          : node.updateState(selected: selected);
    });
  }

  /// The nodes of the tree.
  ///
  /// Only the rows of nodes whose ancestors are all expanded are built, and
  /// only those in view. Rows are keyed by [MyTreeNode.key].
  final List<MyTreeNode<T>> nodes;

  /// Builds the row of an item node, usually a [MyTreeItem].
  final Widget Function(BuildContext context, MyTreeItemNode<T> node) builder;

  /// Whether the tree only takes the space of its rows instead of filling the
  /// available space.
  ///
  /// Defaults to false.
  final bool shrinkWrap;

  /// The scroll controller of the list of rows.
  final ScrollController? controller;

  /// How branch lines between the rows are drawn.
  ///
  /// Defaults to [MyTreeBranchLine.path].
  final MyTreeBranchLine? branchLine;

  /// The padding around the rows.
  ///
  /// Defaults to 8 pixels on all sides.
  final EdgeInsetsGeometry? padding;

  /// Whether an expand icon is shown for the rows.
  ///
  /// Defaults to true.
  final bool? showExpandIcon;

  /// Whether several rows can be selected with the keyboard.
  ///
  /// Defaults to true.
  final bool? allowMultiSelect;

  /// The focus scope of the tree.
  final FocusScopeNode? focusNode;

  /// Called when the user changes the selection.
  ///
  /// See [MyTreeNodeSelectionChanged]. Use [MyTree.defaultSelectionHandler] for
  /// the usual behavior.
  final MyTreeNodeSelectionChanged<T>? onSelectionChanged;

  /// Whether selecting a row also selects all of its descendants.
  ///
  /// Parents then reflect their children: a selection change also reports
  /// the ancestors that become selected because all of their children are,
  /// or deselected because some are not. A parent with only some children
  /// selected is [MyTreeNode.indeterminate]. Use
  /// [MyTree.updateRecursiveSelection] to bring existing nodes in line.
  ///
  /// Defaults to true.
  final bool? recursiveSelection;

  @override
  State<MyTree<T>> createState() => _MyTreeState<T>();
}

typedef _MyNodeWalker<T> = void Function(MyTreeItemNode<T> node);

/// The most rows that animate in when a node expands, or out when it
/// collapses; larger changes show or hide their rows at once.
const int _kMaxAnimatedRows = 100;

/// The key of the list item of a tree row: the row's [MyTreeNode.key].
class _MyTreeRowKey extends ValueKey<Object> {
  const _MyTreeRowKey(super.value);
}

/// Wraps a tree row so it can grow in when shown and shrink out when hidden.
///
/// The structure is the same whatever the [animation], so the row keeps its
/// state when it stops animating.
class _MyTreeRow extends StatelessWidget {
  const _MyTreeRow({
    required this.animation,
    required this.leaving,
    required this.child,
    super.key,
  });

  final Animation<double> animation;
  final bool leaving;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: leaving,
      child: SizeTransition(
        sizeFactor: animation,
        alignment: Alignment.topCenter,
        child: FadeTransition(opacity: animation, child: child),
      ),
    );
  }
}

class _MyTreeState<T> extends State<MyTree<T>> with TickerProviderStateMixin {
  bool _multiSelect = false;
  bool _rangeMultiSelect = false;

  /// The keys of the focused node and of the node a shift selection starts
  /// at. Keys rather than row indices, so they follow the node when rows
  /// above it are shown or hidden.
  Object? _currentFocusedKey;
  Object? _startFocusedKey;

  /// The rows: the nodes on an expanded path, plus the rows of a collapsed
  /// node while they shrink out. Row callbacks read it when called rather
  /// than capturing a build's list.
  List<_MyTreeNodeData> _rows = const [];

  /// The index in [_rows] of each row's node key.
  Map<Object, int> _indexByKey = const {};

  /// The keys of the shown (not leaving) rows.
  Set<Object> _visibleKeys = const {};

  /// The keys of the rows that are growing in.
  Set<Object> _insertedKeys = const {};

  /// The keys of the rows that are shrinking out.
  Set<Object> _leavingKeys = const {};

  late final AnimationController _insertController = AnimationController(
    vsync: this,
    duration: kDefaultDuration,
    value: 1,
  );
  late final AnimationController _removeController = AnimationController(
    vsync: this,
    duration: kDefaultDuration,
    value: 1,
  )..addStatusListener(_handleRemoveStatus);
  late final CurvedAnimation _insertAnimation;
  late final CurvedAnimation _removeCurve;
  late final Animation<double> _removeAnimation;

  @override
  void initState() {
    super.initState();
    _insertAnimation = CurvedAnimation(
      parent: _insertController,
      curve: Curves.easeInOut,
    );
    _removeCurve = CurvedAnimation(
      parent: _removeController,
      curve: Curves.easeInOut,
    );
    _removeAnimation = ReverseAnimation(_removeCurve);
    _updateRows(animate: false);
  }

  @override
  void didUpdateWidget(covariant MyTree<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nodesChanged = !identical(oldWidget.nodes, widget.nodes);
    if (nodesChanged ||
        oldWidget.branchLine != widget.branchLine ||
        oldWidget.showExpandIcon != widget.showExpandIcon) {
      // Rows appear and disappear at once when reduced motion is asked for.
      _updateRows(
        animate:
            nodesChanged &&
            !(MediaQuery.maybeDisableAnimationsOf(context) ?? false),
      );
    }
  }

  @override
  void dispose() {
    _insertAnimation.dispose();
    _removeCurve.dispose();
    _insertController.dispose();
    _removeController.dispose();
    super.dispose();
  }

  void _handleRemoveStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || _leavingKeys.isEmpty) return;
    if (!mounted) return;
    setState(() {
      _leavingKeys = const {};
      _updateRows(animate: false);
    });
  }

  static MyTreeItemNode<K>? _firstItem<K>(List<MyTreeNode<K>> nodes) {
    for (final node in nodes) {
      if (node is MyTreeItemNode<K>) return node;
      if (node is MyTreeRootNode<K>) {
        final first = _firstItem(node.children);
        if (first != null) return first;
      }
    }
    return null;
  }

  /// Flattens the nodes on an expanded path into [_rows].
  ///
  /// The children of collapsed nodes are skipped, so the cost follows the
  /// number of shown rows, not the size of the tree. When [animate] is true,
  /// rows that were not shown before grow in, and the rows of a node that was
  /// just collapsed stay as leaving rows while they shrink out.
  void _updateRows({required bool animate}) {
    final branchLine = widget.branchLine ?? MyTreeBranchLine.path;
    final showExpandIcon = widget.showExpandIcon ?? true;
    final previous = _visibleKeys;
    final wasShownKeys = animate
        ? {...previous, ..._leavingKeys}
        : _leavingKeys;
    final rows = <_MyTreeNodeData>[];
    final visible = <Object>{};
    final leaving = <Object>{};
    var leavingBudget = _kMaxAnimatedRows;

    _MyTreeNodeData row(
      MyTreeItemNode<T> node,
      List<MyTreeNodeDepth> depth,
      bool shown,
    ) {
      final key = node.key;
      return _MyTreeNodeData(
        depth: depth,
        node: node,
        branchLine: branchLine,
        parentExpanded: shown,
        showExpandIcon: showExpandIcon,
        onFocusChanged: (reason) => _handleRowFocusChanged(key, reason),
      );
    }

    // All children of an expanded node are shown together, so the first one
    // tells whether they were.
    bool childrenWereShown(List<MyTreeNode<T>> children) {
      if (wasShownKeys.isEmpty) return false;
      final first = _firstItem(children);
      return first != null && wasShownKeys.contains(first.key);
    }

    // Adds the leaving rows of [nodes]; false when they exceed the budget.
    bool addLeaving(
      List<MyTreeNode<T>> nodes,
      List<MyTreeNodeDepth> depth,
      List<_MyTreeNodeData> out,
    ) {
      for (var i = 0; i < nodes.length; i++) {
        final node = nodes[i];
        if (node is MyTreeItemNode<T>) {
          if (--leavingBudget < 0) return false;
          final nodeDepth = [...depth, MyTreeNodeDepth(i, nodes.length)];
          out.add(row(node, nodeDepth, false));
          if (childrenWereShown(node.children) &&
              !addLeaving(node.children, nodeDepth, out)) {
            return false;
          }
        } else if (node is MyTreeRootNode<T>) {
          if (!addLeaving(node.children, depth, out)) return false;
        }
      }
      return true;
    }

    void walk(List<MyTreeNode<T>> nodes, List<MyTreeNodeDepth> depth) {
      for (var i = 0; i < nodes.length; i++) {
        final node = nodes[i];
        if (node is MyTreeItemNode<T>) {
          final nodeDepth = [...depth, MyTreeNodeDepth(i, nodes.length)];
          rows.add(row(node, nodeDepth, true));
          visible.add(node.key);
          if (node.expanded) {
            walk(node.children, nodeDepth);
          } else if (leavingBudget > 0 && childrenWereShown(node.children)) {
            final out = <_MyTreeNodeData>[];
            if (addLeaving(node.children, nodeDepth, out)) {
              rows.addAll(out);
              for (final data in out) {
                leaving.add(data.node.key);
              }
            }
          }
        } else if (node is MyTreeRootNode<T>) {
          walk(node.children, depth);
        }
      }
    }

    walk(widget.nodes, const []);
    _markSelectionPositions(rows);

    final inserted = <Object>{};
    if (animate && previous.isNotEmpty) {
      for (final key in visible) {
        if (previous.contains(key)) continue;
        inserted.add(key);
        if (inserted.length > _kMaxAnimatedRows) break;
      }
    }
    if (inserted.isNotEmpty && inserted.length <= _kMaxAnimatedRows) {
      _insertedKeys = inserted;
      unawaited(_insertController.forward(from: 0));
    } else if (inserted.isNotEmpty || !_insertController.isAnimating) {
      _insertedKeys = const {};
    }

    if (leaving.isEmpty) {
      _leavingKeys = const {};
    } else {
      final fresh = !leaving.every(_leavingKeys.contains);
      _leavingKeys = leaving;
      if (fresh) unawaited(_removeController.forward(from: 0));
    }

    _rows = rows;
    _visibleKeys = visible;
    _indexByKey = {for (var i = 0; i < rows.length; i++) rows[i].node.key: i};
  }

  void _walkItemNodes(_MyNodeWalker<T> walker, List<MyTreeNode<T>> nodes) {
    for (final node in nodes) {
      if (node is MyTreeItemNode<T>) {
        walker(node);
        _walkItemNodes(walker, node.children);
      } else if (node is MyTreeRootNode<T>) {
        _walkItemNodes(walker, node.children);
      }
    }
  }

  bool get _recursive => widget.recursiveSelection ?? true;

  List<MyTreeNode<T>> _collectSelection(MyTreeItemNode<T> node) {
    if (!_recursive) return [node];

    final selectedItems = <MyTreeNode<T>>[];
    _walkItemNodes(selectedItems.add, [node]);
    return selectedItems;
  }

  /// Reports a selection change of [targets].
  ///
  /// With recursive selection a parent reflects its children: it ends up
  /// selected when all of them are and deselected otherwise, so ancestors
  /// whose state changes are reported along with [targets].
  void _reportSelection(
    List<MyTreeNode<T>> targets,
    bool multiSelect,
    bool selected,
  ) {
    final onSelectionChanged = widget.onSelectionChanged;
    if (onSelectionChanged == null) return;
    if (!_recursive) {
      onSelectionChanged(targets, multiSelect, selected);
      return;
    }

    final targetKeys = {for (final target in targets) target.key};
    // The selection state of every item node after the change.
    final result = <Object, bool>{};

    bool resolve(MyTreeNode<T> node) {
      var hasItemChildren = false;
      var allSelected = true;
      void visitChildren(List<MyTreeNode<T>> children) {
        for (final child in children) {
          if (child is MyTreeRootNode<T>) {
            visitChildren(child.children);
          } else {
            hasItemChildren = true;
            if (!resolve(child)) allSelected = false;
          }
        }
      }

      visitChildren(node.children);
      final bool state;
      if (hasItemChildren) {
        state = allSelected;
      } else if (targetKeys.contains(node.key)) {
        state = !multiSelect || selected;
      } else {
        state = multiSelect && node.selected;
      }
      result[node.key] = state;
      return state;
    }

    for (final node in widget.nodes) {
      if (node is MyTreeRootNode<T>) {
        for (final child in node.children) {
          resolve(child);
        }
      } else {
        resolve(node);
      }
    }

    final reported = <MyTreeNode<T>>[];
    _walkItemNodes((node) {
      final state = result[node.key] ?? false;
      if (!multiSelect) {
        if (state) reported.add(node);
      } else if (state == selected &&
          (targetKeys.contains(node.key) || node.selected != state)) {
        reported.add(node);
      }
    }, widget.nodes);
    onSelectionChanged(reported, multiSelect, selected);
  }

  void _handleRowFocusChanged(Object key, _MyTreeFocusChangeReason reason) {
    if (reason == _MyTreeFocusChangeReason.focusScope) {
      _startFocusedKey = key;
      _currentFocusedKey = key;
      return;
    }

    _currentFocusedKey = key;
    final rows = _rows;
    final index = _indexByKey[key];
    if (index == null) return;
    final startIndex = _indexByKey[_startFocusedKey];
    if (_rangeMultiSelect && startIndex != null) {
      _onChangeSelectionRange(rows, startIndex, index);
      return;
    }

    _startFocusedKey = key;
    final current = rows[index].node as MyTreeItemNode<T>;
    _reportSelection(
      _collectSelection(current),
      _multiSelect,
      !current.selected,
    );
  }

  void _onChangeSelectionRange(
    List<_MyTreeNodeData> children,
    int start,
    int end,
  ) {
    if (children.isEmpty) return;
    if (start > end) {
      final temp = start;
      start = end;
      end = temp;
    }

    final selectedItems = <MyTreeNode<T>>[];
    for (var i = start; i <= end && i < children.length; i++) {
      if (!children[i].parentExpanded) continue;
      selectedItems.addAll(
        _collectSelection(children[i].node as MyTreeItemNode<T>),
      );
    }
    _reportSelection(selectedItems, false, true);
  }

  @override
  Widget build(BuildContext context) {
    final allowMultiSelect = widget.allowMultiSelect ?? true;
    final rows = _rows;

    return Shortcuts(
      shortcuts: {
        if (allowMultiSelect) ...{
          LogicalKeySet(LogicalKeyboardKey.shift, LogicalKeyboardKey.arrowUp):
              const MyDirectionalSelectTreeNodeIntent(false),
          LogicalKeySet(LogicalKeyboardKey.shift, LogicalKeyboardKey.arrowDown):
              const MyDirectionalSelectTreeNodeIntent(true),
          LogicalKeySet(
            LogicalKeyboardKey.shiftLeft,
            LogicalKeyboardKey.arrowUp,
          ): const MyDirectionalSelectTreeNodeIntent(
            false,
          ),
          LogicalKeySet(
            LogicalKeyboardKey.shiftLeft,
            LogicalKeyboardKey.arrowDown,
          ): const MyDirectionalSelectTreeNodeIntent(
            true,
          ),
          LogicalKeySet(
            LogicalKeyboardKey.shiftRight,
            LogicalKeyboardKey.arrowUp,
          ): const MyDirectionalSelectTreeNodeIntent(
            false,
          ),
          LogicalKeySet(
            LogicalKeyboardKey.shiftRight,
            LogicalKeyboardKey.arrowDown,
          ): const MyDirectionalSelectTreeNodeIntent(
            true,
          ),
          LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.space):
              const MySelectTreeNodeIntent(),
          LogicalKeySet(
            LogicalKeyboardKey.controlLeft,
            LogicalKeyboardKey.space,
          ): const MySelectTreeNodeIntent(),
          LogicalKeySet(
            LogicalKeyboardKey.controlRight,
            LogicalKeyboardKey.space,
          ): const MySelectTreeNodeIntent(),
        },
      },
      child: Actions(
        actions: {
          MySelectTreeNodeIntent: CallbackAction<MySelectTreeNodeIntent>(
            onInvoke: (intent) {
              final index = _indexByKey[_currentFocusedKey];
              if (index == null) return null;

              final selectedNode = _rows[index].node as MyTreeItemNode<T>;
              _reportSelection(
                _collectSelection(selectedNode),
                _multiSelect,
                !selectedNode.selected,
              );
              return null;
            },
          ),
          MyDirectionalSelectTreeNodeIntent:
              CallbackAction<MyDirectionalSelectTreeNodeIntent>(
                onInvoke: (intent) {
                  final rows = _rows;
                  if (rows.isEmpty) return null;

                  final currentIndex = _indexByKey[_currentFocusedKey] ?? 0;
                  final startIndex =
                      _indexByKey[_startFocusedKey] ?? currentIndex;
                  _currentFocusedKey = rows[currentIndex].node.key;
                  _startFocusedKey = rows[startIndex].node.key;

                  final nextIndex = _nextSelectableIndex(
                    rows,
                    currentIndex,
                    startIndex,
                    currentIndex < startIndex,
                    currentIndex == startIndex,
                    intent.forward,
                  );

                  if (nextIndex != null) {
                    _currentFocusedKey = rows[nextIndex].node.key;
                  }
                  _onChangeSelectionRange(
                    rows,
                    startIndex,
                    nextIndex ?? currentIndex,
                  );
                  return null;
                },
              ),
        },
        child: FocusScope(
          node: widget.focusNode,
          onKeyEvent: (node, event) {
            if (!allowMultiSelect) return KeyEventResult.ignored;

            if (event is KeyDownEvent) {
              if (_isShift(event.logicalKey)) _rangeMultiSelect = true;
              if (_isControl(event.logicalKey)) _multiSelect = true;
            } else if (event is KeyUpEvent) {
              if (_isShift(event.logicalKey)) _rangeMultiSelect = false;
              if (_isControl(event.logicalKey)) _multiSelect = false;
            }
            return KeyEventResult.ignored;
          },
          child: ListView.builder(
            padding: widget.padding ?? const EdgeInsets.all(8),
            shrinkWrap: widget.shrinkWrap,
            controller: widget.controller,
            itemCount: rows.length,
            // Rows are keyed by node, so a row's state (and focus) follows
            // its node when rows above it are shown or hidden.
            findChildIndexCallback: (key) =>
                key is _MyTreeRowKey ? _indexByKey[key.value] : null,
            itemBuilder: (context, index) {
              final data = rows[index];
              final key = data.node.key;
              final leaving = !data.parentExpanded;
              return _MyTreeRow(
                key: _MyTreeRowKey(key),
                leaving: leaving,
                animation: leaving
                    ? _removeAnimation
                    : _insertedKeys.contains(key)
                    ? _insertAnimation
                    : kAlwaysCompleteAnimation,
                child: MyProvider<_MyTreeNodeData>(
                  data: data,
                  notifyUpdate: (oldWidget) => oldWidget.data != data,
                  child: Builder(
                    builder: (context) {
                      return widget.builder(
                        context,
                        data.node as MyTreeItemNode<T>,
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _markSelectionPositions(List<_MyTreeNodeData> children) {
    for (var i = 0; i < children.length; i++) {
      final child = children[i];
      if (!child.parentExpanded || !child.node.selected) continue;

      var nextSelected = false;
      for (var j = i + 1; j < children.length; j++) {
        if (!children[j].parentExpanded) continue;
        nextSelected = children[j].node.selected;
        break;
      }

      var previousSelected = false;
      for (var j = i - 1; j >= 0; j--) {
        if (!children[j].parentExpanded) continue;
        previousSelected = children[j].node.selected;
        break;
      }

      children[i] = _MyTreeNodeData(
        depth: child.depth,
        node: child.node,
        branchLine: child.branchLine,
        parentExpanded: child.parentExpanded,
        showExpandIcon: child.showExpandIcon,
        onFocusChanged: child.onFocusChanged,
        selectionPosition: switch ((previousSelected, nextSelected)) {
          (false, false) => MyTreeSelectionPosition.single,
          (false, true) => MyTreeSelectionPosition.start,
          (true, true) => MyTreeSelectionPosition.middle,
          (true, false) => MyTreeSelectionPosition.end,
        },
      );
    }
  }

  int? _nextSelectableIndex(
    List<_MyTreeNodeData> children,
    int currentIndex,
    int startIndex,
    bool reverseSelection,
    bool equalSelection,
    bool forward,
  ) {
    final step = forward ? 1 : -1;
    var index = currentIndex + step;

    while (index >= 0 && index < children.length) {
      final child = children[index];
      final selected = child.node.selected;
      final shouldUse =
          child.parentExpanded &&
          (equalSelection
              ? !selected
              : (reverseSelection ? selected == forward : selected != forward));

      if (shouldUse) return index;
      index += step;
    }
    return null;
  }

  bool _isShift(LogicalKeyboardKey key) {
    return key == LogicalKeyboardKey.shift ||
        key == LogicalKeyboardKey.shiftLeft ||
        key == LogicalKeyboardKey.shiftRight;
  }

  bool _isControl(LogicalKeyboardKey key) {
    return key == LogicalKeyboardKey.control ||
        key == LogicalKeyboardKey.controlLeft ||
        key == LogicalKeyboardKey.controlRight;
  }
}

/// Draws the lines that connect the rows of a [MyTree].
///
/// Use [none], [line] or [path], or a custom subclass.
abstract class MyTreeBranchLine {
  /// No branch lines.
  static const none = MyTreeBranchLineNone();

  /// Vertical lines at the indentation levels.
  static const line = MyTreeBranchLineLine();

  /// Lines that connect the children to their parent like a file tree.
  static const path = MyTreeBranchLinePath();

  /// Creates a [MyTreeBranchLine].
  const MyTreeBranchLine();

  /// Builds the branch line of the cell at level [index] of a row.
  ///
  /// [depth] describes the position of the row in the tree. An [index] of -1 is
  /// used for the cell next to the expand icon of a row without children.
  Widget build(BuildContext context, List<MyTreeNodeDepth> depth, int index);
}

/// A [MyTreeBranchLine] that draws nothing.
class MyTreeBranchLineNone extends MyTreeBranchLine {
  /// Creates a [MyTreeBranchLineNone].
  const MyTreeBranchLineNone();

  @override
  Widget build(BuildContext context, List<MyTreeNodeDepth> depth, int index) {
    return const SizedBox.shrink();
  }
}

/// A [MyTreeBranchLine] that draws a vertical line at every level below the
/// root.
class MyTreeBranchLineLine extends MyTreeBranchLine {
  /// Creates a [MyTreeBranchLineLine] with an optional line [color].
  const MyTreeBranchLineLine({this.color});

  /// The color of the line.
  ///
  /// Defaults to the theme border color.
  final Color? color;

  @override
  Widget build(BuildContext context, List<MyTreeNodeDepth> depth, int index) {
    if (index <= 0) return const SizedBox.shrink();

    return CustomPaint(
      painter: _MyTreePathPainter(
        color: color ?? context.colorScheme.border,
        textDirection: Directionality.of(context),
        top: true,
        bottom: true,
      ),
    );
  }
}

/// A [MyTreeBranchLine] that draws a path of straight lines from each row to
/// its parent, like a file tree.
class MyTreeBranchLinePath extends MyTreeBranchLine {
  /// Creates a [MyTreeBranchLinePath] with an optional line [color].
  const MyTreeBranchLinePath({this.color});

  /// The color of the path.
  ///
  /// Defaults to the theme border color.
  final Color? color;

  @override
  Widget build(BuildContext context, List<MyTreeNodeDepth> depth, int index) {
    var top = true;
    var end = true;
    var bottom = true;
    var start = false;

    if (index >= 0) {
      final current = depth[index];
      if (index != depth.length - 1) {
        end = false;
        if (current.childIndex >= current.childCount - 1) top = false;
      }

      if (current.childIndex >= current.childCount - 1) bottom = false;
    } else {
      start = true;
      top = false;
      bottom = false;
    }

    return CustomPaint(
      painter: _MyTreePathPainter(
        color: color ?? context.colorScheme.border,
        textDirection: Directionality.of(context),
        top: top,
        end: end,
        bottom: bottom,
        start: start,
      ),
    );
  }
}

class _MyTreePathPainter extends CustomPainter {
  _MyTreePathPainter({
    required this.color,
    required this.textDirection,
    this.top = false,
    this.end = false,
    this.bottom = false,
    this.start = false,
  });

  final Color color;
  final TextDirection textDirection;
  final bool top;

  /// Whether to draw the half line towards the reading end.
  final bool end;
  final bool bottom;

  /// Whether to draw the half line towards the reading start.
  final bool start;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    final path = Path();
    final halfWidth = size.width / 2;
    final halfHeight = size.height / 2;
    final rtl = textDirection == TextDirection.rtl;
    final right = rtl ? start : end;
    final left = rtl ? end : start;

    if (top) {
      path
        ..moveTo(halfWidth, 0)
        ..lineTo(halfWidth, halfHeight);
    }
    if (right) {
      path
        ..moveTo(halfWidth, halfHeight)
        ..lineTo(size.width, halfHeight);
    }
    if (bottom) {
      path
        ..moveTo(halfWidth, halfHeight)
        ..lineTo(halfWidth, size.height);
    }
    if (left) {
      path
        ..moveTo(halfWidth, halfHeight)
        ..lineTo(0, halfHeight);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _MyTreePathPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.top != top ||
        oldDelegate.textDirection != textDirection ||
        oldDelegate.end != end ||
        oldDelegate.bottom != bottom ||
        oldDelegate.start != start;
  }
}

/// A row of a [MyTree] with an expand icon, leading and trailing widgets and
/// keyboard and pointer interaction.
///
/// It must be built by the `builder` of a [MyTree].
///
/// ```dart
/// MyTreeItem(
///   leading: const Icon(Icons.folder),
///   onTap: () {},
///   child: const Text('Documents'),
/// )
/// ```
class MyTreeItem extends StatefulWidget {
  /// Creates a [MyTreeItem] that shows [child].
  const MyTreeItem({
    required this.child,
    super.key,
    this.leading,
    this.trailing,
    this.onTap,
    this.onDoubleTap,
    this.onExpand,
    this.expandable,
    this.focusNode,
    this.levelSemanticsLabel,
  });

  /// The main content of the row.
  final Widget child;

  /// A widget shown before [child].
  final Widget? leading;

  /// A widget shown after [child].
  final Widget? trailing;

  /// Called when the row is tapped or activated with the keyboard.
  final VoidCallback? onTap;

  /// Called when the row is double tapped.
  ///
  /// A double tap also toggles the expansion of the row.
  final VoidCallback? onDoubleTap;

  /// Called with the new expanded state when the row is expanded or collapsed.
  ///
  /// See [MyTree.defaultItemExpandHandler].
  final ValueChanged<bool>? onExpand;

  /// Whether the row can be expanded.
  ///
  /// Defaults to whether the node has children.
  final bool? expandable;

  /// The focus node of the row.
  ///
  /// When null the row creates its own.
  final FocusNode? focusNode;

  /// Builds the hint screen readers give for the row's level in the tree,
  /// from 1 for top-level rows. Defaults to `Level 2` for level 2.
  final String Function(int level)? levelSemanticsLabel;

  @override
  State<MyTreeItem> createState() => _MyTreeItemState();
}

class _MyTreeItemState extends State<MyTreeItem> {
  final WidgetStatesController _statesController = WidgetStatesController();
  FocusNode? _focusNode;
  bool _ownsFocusNode = false;
  _MyTreeNodeData? _data;

  FocusNode get _effectiveFocusNode => _focusNode!;

  @override
  void initState() {
    super.initState();
    _setFocusNode(widget.focusNode);
  }

  @override
  void didUpdateWidget(covariant MyTreeItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      _disposeOwnedFocusNode();
      _setFocusNode(widget.focusNode);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final newData = context.maybeWatch<_MyTreeNodeData>();
    if (_data != newData) {
      _data = newData;
      _statesController.update(
        WidgetState.selected,
        _data?.node.selected ?? false,
      );
    }
  }

  @override
  void dispose() {
    _disposeOwnedFocusNode();
    _statesController.dispose();
    super.dispose();
  }

  void _setFocusNode(FocusNode? focusNode) {
    _ownsFocusNode = focusNode == null;
    _focusNode = focusNode ?? FocusNode();
  }

  void _disposeOwnedFocusNode() {
    if (_ownsFocusNode) _focusNode?.dispose();
    _focusNode = null;
    _ownsFocusNode = false;
  }

  void _handleFocusChanged(bool focused) {
    _statesController.update(WidgetState.focused, focused);
    if (focused) {
      _data?.onFocusChanged(_MyTreeFocusChangeReason.focusScope);
    }
  }

  void _handleTap() {
    widget.onTap?.call();
    _effectiveFocusNode.requestFocus();
    _data?.onFocusChanged(_MyTreeFocusChangeReason.userInteraction);
  }

  void _handleDoubleTap() {
    widget.onDoubleTap?.call();
    _toggleExpansion();
    _effectiveFocusNode.requestFocus();
  }

  void _toggleExpansion() {
    final data = _data;
    if (data == null || !_isExpandable(data)) return;
    widget.onExpand?.call(!data.node.expanded);
  }

  /// The level of the row, from 1 for top-level rows.
  int _level(_MyTreeNodeData data) => data.depth.length;

  bool _isExpandable(_MyTreeNodeData data) {
    return widget.expandable ?? data.node.children.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    assert(data != null, 'MyTreeItem must be a descendant of MyTree.');

    final content = _buildFocusableItem(context, data!);

    // A row whose parent was just collapsed stays in the tree while it
    // shrinks out; it can't take focus meanwhile.
    return ExcludeFocus(
      excluding: !data.parentExpanded,
      child: DefaultTextStyle.merge(
        style: context.textTheme.bodyMedium,
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
        child: content,
      ),
    );
  }

  Widget _buildFocusableItem(BuildContext context, _MyTreeNodeData data) {
    final enabled =
        widget.onTap != null ||
        widget.onDoubleTap != null ||
        (widget.onExpand != null && _isExpandable(data));

    // The arrow pointing towards the reading end expands, the other collapses.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final expandKey = rtl
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    final collapseKey = rtl
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;

    return IntrinsicHeight(
      child: Shortcuts(
        shortcuts: {
          if (widget.onExpand != null && _isExpandable(data))
            LogicalKeySet(expandKey): const MyExpandTreeNodeIntent(),
          if (widget.onExpand != null && _isExpandable(data))
            LogicalKeySet(collapseKey): const MyCollapseTreeNodeIntent(),
        },
        child: Actions(
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (intent) {
                _toggleExpansion();
                widget.onTap?.call();
                return null;
              },
            ),
            MyCollapseTreeNodeIntent: CallbackAction<MyCollapseTreeNodeIntent>(
              onInvoke: (intent) {
                if (_isExpandable(data)) widget.onExpand?.call(false);
                return null;
              },
            ),
            MyExpandTreeNodeIntent: CallbackAction<MyExpandTreeNodeIntent>(
              onInvoke: (intent) {
                if (_isExpandable(data)) widget.onExpand?.call(true);
                return null;
              },
            ),
          },
          child: Semantics(
            container: true,
            button: enabled,
            selected: data.node.selected,
            mixed: data.node.indeterminate ? true : null,
            expanded: _isExpandable(data) ? data.node.expanded : null,
            hint:
                widget.levelSemanticsLabel?.call(_level(data)) ??
                'Level ${_level(data)}',
            focusable: enabled,
            enabled: enabled,
            // Like enter and space: toggles the expansion and calls onTap.
            onTap: enabled
                ? () {
                    _toggleExpansion();
                    _handleTap();
                  }
                : null,
            onExpand:
                widget.onExpand != null &&
                    _isExpandable(data) &&
                    !data.node.expanded
                ? () => widget.onExpand!(true)
                : null,
            onCollapse:
                widget.onExpand != null &&
                    _isExpandable(data) &&
                    data.node.expanded
                ? () => widget.onExpand!(false)
                : null,
            child: MyFocusable(
              // The row's Semantics above is the one node of the row.
              includeSemantics: false,
              params: MyFocusableParams(
                focusNode: _effectiveFocusNode,
                onFocusChange: _handleFocusChanged,
              ),
              builder: (context, focused, child) {
                return MyDecorator(
                  focused: focused && !data.node.selected,
                  radius: _borderRadiusFromPosition(
                    data.selectionPosition,
                    MyRadius.medium,
                  ),
                  child: child,
                );
              },
              child: ValueListenableBuilder<Set<WidgetState>>(
                valueListenable: _statesController,
                builder: (context, states, _) {
                  return MyGestureDetector(
                    // The row's Semantics above offers tap and expansion.
                    excludeFromSemantics: true,
                    behavior: HitTestBehavior.translucent,
                    cursor: enabled
                        ? SystemMouseCursors.click
                        : SystemMouseCursors.basic,
                    onHover: (hovered) {
                      _statesController.update(WidgetState.hovered, hovered);
                    },
                    onTapDown: (_) {
                      _statesController.update(WidgetState.pressed, true);
                    },
                    onTapUp: (_) {
                      _statesController.update(WidgetState.pressed, false);
                    },
                    onTapCancel: () {
                      _statesController.update(WidgetState.pressed, false);
                    },
                    onTap: enabled ? _handleTap : null,
                    onDoubleTap:
                        widget.onDoubleTap != null ||
                            (widget.onExpand != null && _isExpandable(data))
                        ? _handleDoubleTap
                        : null,
                    child: DecoratedBox(
                      decoration: _decorationFor(context, data, states),
                      child: _buildRow(context, data),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _decorationFor(
    BuildContext context,
    _MyTreeNodeData data,
    Set<WidgetState> states,
  ) {
    if (states.contains(WidgetState.selected)) {
      return BoxDecoration(
        color: context.colorScheme.primary.scaleAlpha(
          states.contains(WidgetState.focused) ? 0.10 : 0.05,
        ),
        borderRadius: _borderRadiusFromPosition(
          data.selectionPosition,
          MyRadius.medium,
        ),
      );
    }

    if (states.contains(WidgetState.hovered)) {
      return BoxDecoration(
        color: context.colorScheme.muted.scaleAlpha(0.5),
        borderRadius: MyBorderRadius.medium,
      );
    }

    return const BoxDecoration();
  }

  Widget _buildRow(BuildContext context, _MyTreeNodeData data) {
    const gap = 8.0;
    const indentWidth = 16.0;
    final rowChildren = <Widget>[];

    if (data.showExpandIcon) rowChildren.add(const SizedBox(width: gap));

    for (var i = 0; i < data.depth.length; i++) {
      if (i == 0) continue;
      if (!data.showExpandIcon) rowChildren.add(const SizedBox(width: gap));
      rowChildren.add(
        SizedBox(
          width: indentWidth,
          child: data.branchLine.build(context, data.depth, i),
        ),
      );
    }

    if (data.showExpandIcon) {
      rowChildren.add(_buildExpandIcon(context, data));
    }

    rowChildren.add(
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: gap, vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (widget.leading != null) ...[
                IconTheme.merge(
                  data: const IconThemeData(size: 16),
                  child: widget.leading!,
                ),
                const SizedBox(width: gap),
              ],
              Expanded(child: widget.child),
              if (widget.trailing != null) ...[
                const SizedBox(width: gap),
                widget.trailing!,
              ],
            ],
          ),
        ),
      ),
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 28),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rowChildren,
      ),
    );
  }

  Widget _buildExpandIcon(BuildContext context, _MyTreeNodeData data) {
    if (!_isExpandable(data)) {
      if (data.depth.length > 1) {
        return SizedBox(
          width: 20,
          child: data.branchLine.build(context, data.depth, -1),
        );
      }
      return const SizedBox(width: 20);
    }

    // Collapsed, the chevron points towards the reading end; expanded, it
    // turns a quarter towards the bottom.
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return MyGestureDetector(
      // The row's Semantics offers expand and collapse actions.
      excludeFromSemantics: true,
      behavior: HitTestBehavior.opaque,
      onTap: _toggleExpansion,
      child: SizedBox(
        width: 20,
        child: Center(
          child: AnimatedRotation(
            duration: MediaQuery.maybeDisableAnimationsOf(context) ?? false
                ? Duration.zero
                : kDefaultDuration,
            turns: data.node.expanded ? (rtl ? -0.25 : 0.25) : 0,
            child: Icon(
              rtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
              size: 16,
              color: context.colorScheme.mutedForeground,
            ),
          ),
        ),
      ),
    );
  }
}

/// An [Intent] to expand the focused tree node.
class MyExpandTreeNodeIntent extends Intent {
  /// Creates a [MyExpandTreeNodeIntent].
  const MyExpandTreeNodeIntent();
}

/// An [Intent] to collapse the focused tree node.
class MyCollapseTreeNodeIntent extends Intent {
  /// Creates a [MyCollapseTreeNodeIntent].
  const MyCollapseTreeNodeIntent();
}

/// An [Intent] to toggle the selection of the focused tree node.
class MySelectTreeNodeIntent extends Intent {
  /// Creates a [MySelectTreeNodeIntent].
  const MySelectTreeNodeIntent();
}

/// An [Intent] to extend the selection to the next or previous row.
class MyDirectionalSelectTreeNodeIntent extends Intent {
  /// Creates a [MyDirectionalSelectTreeNodeIntent].
  const MyDirectionalSelectTreeNodeIntent(this.forward);

  /// Whether the selection is extended to the next row, or to the previous row
  /// when false.
  final bool forward;
}
