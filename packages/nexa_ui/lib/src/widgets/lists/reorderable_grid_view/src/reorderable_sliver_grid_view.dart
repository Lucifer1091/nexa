import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../reorderable_grid_view.dart';
import 'reorderable_item.dart';
import 'reorderable_wrapper_widget.dart';
import 'sliver_grid_with_reorderable_pos_delegate.dart';

/// A sliver grid whose items can be reordered by dragging them.
///
/// Use it inside a [CustomScrollView]. Every item needs a key. Dropping an item
/// calls [onReorder] with its old and new index. Items also offer "Move …"
/// semantics actions that call [onReorder], see [MyReorderableGridView].
class MyReorderableSliverGridView extends StatelessWidget {
  /// Creates a [MyReorderableSliverGridView] with a fixed number of columns.
  const MyReorderableSliverGridView({
    required this.crossAxisCount,
    required this.mainAxisSpacing,
    required this.crossAxisSpacing,
    required this.childAspectRatio,
    required this.onReorder,
    super.key,
    this.children = const <Widget>[],
    this.dragWidgetBuilder,
    this.header,
    this.footer,
    this.dragStartDelay = kLongPressTimeout,
    this.scrollSpeedController,
    this.placeholderBuilder,
    this.onDragStart,
    this.onDragUpdate,
    this.dragEnabled = true,
    this.dragEnableConfig,
  });

  /// Creates a [MyReorderableSliverGridView] with [crossAxisCount] columns and
  /// default spacing and aspect ratio.
  const MyReorderableSliverGridView.count({
    required int crossAxisCount,
    required ReorderCallback onReorder,
    Key? key,
    MyDragWidgetBuilder? dragWidgetBuilder,
    MyScrollSpeedController? scrollSpeedController,
    MyPlaceholderBuilder? placeholderBuilder,
    List<Widget>? footer,
    List<Widget>? header,
    MyOnDragStart? onDragStart,
    MyOnDragUpdate? onDragUpdate,
    double mainAxisSpacing = 0.0,
    double crossAxisSpacing = 0.0,
    double childAspectRatio = 1.0,
    Duration dragStartDelay = kLongPressTimeout,
    List<Widget> children = const <Widget>[],
    bool dragEnabled = true,
    MyDragEnableConfig? dragEnableConfig,
  }) : this(
         key: key,
         onReorder: onReorder,
         children: children,
         footer: footer,
         header: header,
         crossAxisCount: crossAxisCount,
         dragWidgetBuilder: dragWidgetBuilder,
         scrollSpeedController: scrollSpeedController,
         placeholderBuilder: placeholderBuilder,
         mainAxisSpacing: mainAxisSpacing,
         crossAxisSpacing: crossAxisSpacing,
         childAspectRatio: childAspectRatio,
         onDragStart: onDragStart,
         onDragUpdate: onDragUpdate,
         dragStartDelay: dragStartDelay,
         dragEnabled: dragEnabled,
         dragEnableConfig: dragEnableConfig,
       );

  /// The items of the grid. Every item needs a key.
  final List<Widget> children;

  /// Children shown before [children]. They cannot be dragged.
  final List<Widget>? header;

  /// Children shown after [children]. They cannot be dragged.
  final List<Widget>? footer;

  /// The number of columns.
  final int crossAxisCount;

  /// The space between rows, in logical pixels.
  final double mainAxisSpacing;

  /// The space between columns, in logical pixels.
  final double crossAxisSpacing;

  /// The ratio of the width to the height of each item.
  final double childAspectRatio;

  /// Decides for each item whether it can be dragged.
  ///
  /// All items can be dragged when null.
  final MyDragEnableConfig? dragEnableConfig;

  /// Called when an item is dropped at a new position.
  ///
  /// The arguments are the old and the new index of the item.
  final ReorderCallback onReorder;

  /// Builds the widget shown under the finger while dragging.
  final MyDragWidgetBuilder? dragWidgetBuilder;

  /// Controls how fast the view scrolls while an item is dragged over its
  /// boundary.
  final MyScrollSpeedController? scrollSpeedController;

  /// Builds the placeholder shown where the dragged item would be dropped.
  final MyPlaceholderBuilder? placeholderBuilder;

  /// Called when an item starts being dragged, with its index.
  final MyOnDragStart? onDragStart;

  /// Called when the position of the dragged item changes.
  final MyOnDragUpdate? onDragUpdate;

  /// The time a pointer must be held down on an item before dragging starts.
  final Duration dragStartDelay;

  /// Whether items can be dragged at all.
  final bool dragEnabled;

  @override
  Widget build(BuildContext context) {
    final child = SliverGridWithReorderablePosDelegate.count(
      key: key,
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: mainAxisSpacing,
      crossAxisSpacing: crossAxisSpacing,
      childAspectRatio: childAspectRatio,
      children: ReorderableItemView.wrapMeList(header, children, footer),
    );

    return ReorderableWrapperWidget(
      onReorder: onReorder,
      dragWidgetBuilder: dragWidgetBuilder,
      dragStartDelay: dragStartDelay,
      dragEnabled: dragEnabled,
      scrollSpeedController: scrollSpeedController,
      placeholderBuilder: placeholderBuilder,
      onDragStart: onDragStart,
      onDragUpdate: onDragUpdate,
      isSliver: true,
      dragEnableConfig: dragEnableConfig,
      child: child,
    );
  }
}
