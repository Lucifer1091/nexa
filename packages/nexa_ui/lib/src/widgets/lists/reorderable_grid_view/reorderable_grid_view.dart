import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'src/reorderable_item.dart';
import 'src/reorderable_wrapper_widget.dart';

export 'src/reorderable_sliver_grid_view.dart' show ReorderableSliverGridView;

/// Build the drag widget under finger when dragging.
/// The index here represents the index of current dragging widget
/// The child here represents the current index widget
/// [takeScreenshot] If you pass true, then it will take a screenshot of the
/// drag widget.
class DragWidgetBuilder {
  /// Creates a [DragWidgetBuilder] that builds the widget under the finger with
  /// [builder].
  DragWidgetBuilder({required this.builder, this.takeScreenshot = false});

  /// Whether a screenshot of the dragged widget is taken and passed to
  /// [builder].
  final bool takeScreenshot;

  /// Builds the widget shown under the finger while dragging.
  ///
  /// The screenshot is only non-null when [takeScreenshot] is true.
  final Widget Function(int index, Widget child, ImageProvider? screenshot)
  builder;
}

/// Controls the scroll speed while an item is dragged over the boundary.
///
/// [timeInMilliSecond] is the time passed since the drag reached the boundary.
/// [overSize] is the distance in pixels the drag is over the boundary.
/// [itemSize] is the size of the dragged item.
///
/// Returns how many pixels to scroll in about 14 ms (roughly one frame). The
/// default speed is 5.
typedef ScrollSpeedController = double Function(
  int timeInMilliSecond,
  double overSize,
  double itemSize,
);

/// Called whenever the index at which the dragged item would be dropped
/// changes.
///
/// [index] is the new drop index. [old] is the previous one, or null when the
/// drag has just started.
typedef OnDropIndexChange = void Function(int index, int? old);

/// Builds the placeholder shown where the dragged item would be dropped.
///
/// The first argument is the index of the item the placeholder belongs to, the
/// second one is the current drop index and [dragWidget] is the item.
typedef PlaceholderBuilder = Widget Function(
  int dropIndex,
  int dropInddex,
  Widget dragWidget,
);

/// Called when an item starts being dragged, with the index of that item.
typedef OnDragStart = void Function(int dragIndex);

/// Returns whether the item at [index] can be dragged.
typedef DragEnableConfig = bool Function(int index);

/// Called when the position of the dragged widget changes.
///
/// [dragIndex] is the index of the item that is dragged.
/// [position] is the current position of the pointer in the
/// global coordinate system. [delta] is the offset of the current
/// position relative to the position of the last drag update call.
typedef OnDragUpdate = void Function(
  int dragIndex,
  Offset position,
  Offset delta,
);

/// A grid whose items can be reordered by dragging them.
///
/// Every item needs a key. Dropping an item calls [onReorder] with its old and
/// new index; the caller is responsible for updating the data.
///
/// ```dart
/// ReorderableGridView.count(
///   crossAxisCount: 3,
///   children: [for (final e in data) buildItem(e)],
///   onReorder: (oldIndex, newIndex) {
///     setState(() {
///       final element = data.removeAt(oldIndex);
///       data.insert(newIndex, element);
///     });
///   },
/// )
/// ```
class ReorderableGridView extends StatelessWidget {
  /// Creates a [ReorderableGridView] from a [gridDelegate] and a
  /// [childrenDelegate].
  ///
  /// Every child built by [childrenDelegate] needs a key. See
  /// [ReorderableGridView.builder] and [ReorderableGridView.count] for
  /// convenience constructors.
  const ReorderableGridView({
    required this.onReorder,
    required this.gridDelegate,
    required this.childrenDelegate,
    super.key,
    this.dragWidgetBuilder,
    this.dragEnableConfig,
    this.scrollSpeedController,
    this.placeholderBuilder,
    this.onDragStart,
    this.onDragUpdate,
    this.restrictDragScope = false,
    this.reverse = false,
    this.primary,
    this.physics,
    this.shrinkWrap = false,
    this.padding,
    this.cacheExtent,
    this.semanticChildCount,
    this.keyboardDismissBehavior = ScrollViewKeyboardDismissBehavior.manual,
    this.restorationId,
    this.clipBehavior = Clip.hardEdge,
    this.controller,
    this.dragStartBehavior = DragStartBehavior.start,
    this.dragStartDelay,
    this.dragEnabled,
    this.onDropIndexChange,
  });

  /// Creates a [ReorderableGridView] whose items are built lazily by
  /// [itemBuilder].
  ///
  /// The items need keys. The other parameters match [ReorderableGridView.new].
  ReorderableGridView.builder({
    required ReorderCallback onReorder,
    required SliverGridDelegate gridDelegate,
    required IndexedWidgetBuilder itemBuilder,
    Key? key,
    ScrollSpeedController? scrollSpeedController,
    DragWidgetBuilder? dragWidgetBuilder,
    PlaceholderBuilder? placeholderBuilder,
    OnDragStart? onDragStart,
    OnDragUpdate? onDragUpdate,
    bool reverse = false,
    ScrollController? controller,
    bool? primary,
    ScrollPhysics? physics,
    bool shrinkWrap = false,
    EdgeInsetsGeometry? padding,
    int? itemCount,
    bool addAutomaticKeepAlives = true,
    bool addRepaintBoundaries = true,
    bool addSemanticIndexes = true,
    double? cacheExtent,
    int? semanticChildCount,
    DragStartBehavior dragStartBehavior = DragStartBehavior.start,
    ScrollViewKeyboardDismissBehavior keyboardDismissBehavior =
        ScrollViewKeyboardDismissBehavior.manual,
    String? restorationId,
    Clip clipBehavior = Clip.hardEdge,
    Duration? dragStartDelay,
    bool? dragEnabled,
    bool restrictDragScope = false,
    DragEnableConfig? dragEnableConfig,
    OnDropIndexChange? onDropIndexChange,
  }) : this(
         key: key,
         onReorder: onReorder,
         dragWidgetBuilder: dragWidgetBuilder,
         scrollSpeedController: scrollSpeedController,
         dragEnableConfig: dragEnableConfig,
         placeholderBuilder: placeholderBuilder,
         onDragStart: onDragStart,
         onDragUpdate: onDragUpdate,
         // how to determine the
         childrenDelegate: SliverChildBuilderDelegate(
           (BuildContext context, int index) {
             final Widget child = itemBuilder(context, index);
             assert(() {
               if (child.key == null) {
                 throw FlutterError(
                   'Every item of ReorderableGridView must have a key.',
                 );
               }
               return true;
             }(), '');
             return ReorderableItemView(
               key: child.key!,
               index: index,
               child: child,
             );
           },
           childCount: itemCount,
           addAutomaticKeepAlives: addAutomaticKeepAlives,
           addRepaintBoundaries: addRepaintBoundaries,
           addSemanticIndexes: addSemanticIndexes,
         ),

         gridDelegate: gridDelegate,
         reverse: reverse,
         controller: controller,
         primary: primary,
         physics: physics,
         shrinkWrap: shrinkWrap,
         padding: padding,
         cacheExtent: cacheExtent,
         semanticChildCount: semanticChildCount ?? itemCount,
         dragStartBehavior: dragStartBehavior,
         keyboardDismissBehavior: keyboardDismissBehavior,
         restorationId: restorationId,
         clipBehavior: clipBehavior,
         dragStartDelay: dragStartDelay,
         dragEnabled: dragEnabled,
         restrictDragScope: restrictDragScope,
         onDropIndexChange: onDropIndexChange,
       );

  /// Creates a [ReorderableGridView] with a fixed number of columns showing
  /// [children].
  ///
  /// Every child needs a key. [header] and [footer] children are shown before
  /// and
  /// after [children] and cannot be dragged.
  factory ReorderableGridView.count({
    required ReorderCallback onReorder,
    required int crossAxisCount,
    Key? key,
    DragEnableConfig? dragEnableConfig,
    DragWidgetBuilder? dragWidgetBuilder,
    ScrollSpeedController? scrollSpeedController,
    PlaceholderBuilder? placeholderBuilder,
    OnDragStart? onDragStart,
    OnDragUpdate? onDragUpdate,
    List<Widget>? footer,
    List<Widget>? header,
    double mainAxisSpacing = 0.0,
    double crossAxisSpacing = 0.0,
    double childAspectRatio = 1.0,
    double? mainAxisExtent,
    bool reverse = false,
    ScrollController? controller,
    bool? primary,
    ScrollPhysics? physics,
    bool shrinkWrap = false,
    EdgeInsetsGeometry? padding,
    bool addAutomaticKeepAlives = true,
    bool addRepaintBoundaries = true,
    bool addSemanticIndexes = true,
    double? cacheExtent,
    List<Widget> children = const <Widget>[],
    int? semanticChildCount,
    DragStartBehavior dragStartBehavior = DragStartBehavior.start,
    ScrollViewKeyboardDismissBehavior keyboardDismissBehavior =
        ScrollViewKeyboardDismissBehavior.manual,
    String? restorationId,
    Clip clipBehavior = Clip.hardEdge,
    Duration? dragStartDelay,
    bool? dragEnabled,
    bool restrictDragScope = false,
    OnDropIndexChange? onDropIndexChange,
  }) {
    assert(
      children.every((Widget w) => w.key != null),
      'All children of this widget must have a key.',
    );
    return ReorderableGridView(
      key: key,
      onReorder: onReorder,
      dragEnableConfig: dragEnableConfig,
      dragWidgetBuilder: dragWidgetBuilder,
      scrollSpeedController: scrollSpeedController,
      placeholderBuilder: placeholderBuilder,
      onDragStart: onDragStart,
      onDragUpdate: onDragUpdate,
      childrenDelegate: SliverChildListDelegate(
        ReorderableItemView.wrapMeList(header, children, footer),
        addAutomaticKeepAlives: addAutomaticKeepAlives,
        addRepaintBoundaries: addRepaintBoundaries,
        addSemanticIndexes: addSemanticIndexes,
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: mainAxisSpacing,
        crossAxisSpacing: crossAxisSpacing,
        childAspectRatio: childAspectRatio,
        mainAxisExtent: mainAxisExtent,
      ),
      reverse: reverse,
      controller: controller,
      primary: primary,
      physics: physics,
      shrinkWrap: shrinkWrap,
      padding: padding,
      cacheExtent: cacheExtent,
      semanticChildCount:
          semanticChildCount ??
          (header?.length ?? 0) + children.length + (footer?.length ?? 0),
      dragStartBehavior: dragStartBehavior,
      keyboardDismissBehavior: keyboardDismissBehavior,
      restorationId: restorationId,
      clipBehavior: clipBehavior,
      dragEnabled: dragEnabled,
      dragStartDelay: dragStartDelay,
      restrictDragScope: restrictDragScope,
      onDropIndexChange: onDropIndexChange,
    );
  }

  /// Called when an item is dropped at a new position.
  ///
  /// The arguments are the old and the new index of the item.
  final ReorderCallback onReorder;

  /// Builds the widget shown under the finger while dragging.
  ///
  /// When null, the dragged item itself is shown.
  final DragWidgetBuilder? dragWidgetBuilder;

  /// Controls how fast the grid scrolls while an item is dragged over its
  /// boundary.
  final ScrollSpeedController? scrollSpeedController;

  /// Builds the placeholder shown at the position where the item would be
  /// dropped.
  ///
  /// When null, nothing is shown there.
  final PlaceholderBuilder? placeholderBuilder;

  /// Called when an item starts being dragged, with its index.
  final OnDragStart? onDragStart;

  /// Called when the position of the dragged item changes.
  final OnDragUpdate? onDragUpdate;

  /// Called whenever the index at which the dragged item would be dropped
  /// changes.
  ///
  /// The second argument is the previous drop index, or null when the drag
  /// starts.
  final OnDropIndexChange? onDropIndexChange;

  /// Decides for each item whether it can be dragged.
  ///
  /// All items can be dragged when null.
  final DragEnableConfig? dragEnableConfig;

  /// Whether this is the primary scroll view, see [ScrollView.primary].
  final bool? primary;

  /// Whether the extent of the grid is determined by its contents, see
  /// [ScrollView.shrinkWrap].
  final bool shrinkWrap;

  /// Whether the dragged item is restricted to the bounds of the grid.
  final bool restrictDragScope;

  /// The padding around the grid.
  final EdgeInsetsGeometry? padding;

  /// How the grid responds to user input, see [ScrollView.physics].
  final ScrollPhysics? physics;

  /// Whether the grid scrolls in the reading direction, see
  /// [ScrollView.reverse].
  final bool reverse;

  /// The extent to preload in pixels, see [ScrollView.cacheExtent].
  final double? cacheExtent;

  /// The estimated number of children, see [ScrollView.semanticChildCount].
  final int? semanticChildCount;

  /// How the keyboard is dismissed on scroll, see
  /// [ScrollView.keyboardDismissBehavior].
  final ScrollViewKeyboardDismissBehavior keyboardDismissBehavior;

  /// How the grid is clipped, see [ScrollView.clipBehavior].
  final Clip clipBehavior;

  /// The restoration ID of the scroll position, see [ScrollView.restorationId].
  final String? restorationId;

  /// The delegate that builds the items of the grid.
  final SliverChildDelegate childrenDelegate;

  /// The delegate that controls the layout of the items.
  final SliverGridDelegate gridDelegate;

  /// The controller of the scroll position.
  final ScrollController? controller;

  /// How drag gestures start scrolling, see [ScrollView.dragStartBehavior].
  final DragStartBehavior dragStartBehavior;

  /// The time a pointer must be held down on an item before dragging starts.
  ///
  /// Defaults to [kLongPressTimeout].
  final Duration? dragStartDelay;

  /// Whether items can be dragged at all.
  ///
  /// Defaults to true when null.
  final bool? dragEnabled;

  @override
  Widget build(BuildContext context) {
    return ReorderableWrapperWidget(
      onReorder: onReorder,
      dragEnableConfig: dragEnableConfig,
      dragWidgetBuilder: dragWidgetBuilder,
      scrollSpeedController: scrollSpeedController,
      placeholderBuilder: placeholderBuilder,
      onDragStart: onDragStart,
      onDragUpdate: onDragUpdate,
      dragEnabled: dragEnabled,
      dragStartDelay: dragStartDelay,
      restrictDragScope: restrictDragScope,
      onDropIndexChange: onDropIndexChange,
      child: GridView.custom(
        key: key,
        gridDelegate: gridDelegate,
        childrenDelegate: childrenDelegate,
        controller: controller,
        reverse: reverse,
        primary: primary,
        physics: physics,
        shrinkWrap: shrinkWrap,
        padding: padding,
        scrollCacheExtent: cacheExtent == null
            ? null
            : ScrollCacheExtent.pixels(cacheExtent!),
        semanticChildCount: semanticChildCount,
        keyboardDismissBehavior: keyboardDismissBehavior,
        restorationId: restorationId,
        clipBehavior: clipBehavior,
        dragStartBehavior: dragStartBehavior,
      ),
    );
  }
}
