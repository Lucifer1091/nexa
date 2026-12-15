// Internal: not exported from package:nexa_ui.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';

import '../reorderable_grid_view.dart';
import 'reorderable_grid_mixin.dart';

class ReorderableWrapperWidget extends StatefulWidget
    with ReorderableGridWidgetMixin {
  const ReorderableWrapperWidget({
    required this.child,
    required this.onReorder,
    super.key,
    this.dragEnableConfig,
    this.restrictDragScope = false,
    this.dragWidgetBuilder,
    this.scrollSpeedController,
    this.placeholderBuilder,
    this.posDelegate,
    this.onDragStart,
    this.onDragUpdate,
    this.dragEnabled,
    this.dragStartDelay,
    this.isSliver,
    this.onDropIndexChange,
  });
  @override
  final MyDragEnableConfig? dragEnableConfig;

  @override
  final ReorderCallback onReorder;

  @override
  final MyDragWidgetBuilder? dragWidgetBuilder;

  @override
  final MyScrollSpeedController? scrollSpeedController;

  @override
  final MyPlaceholderBuilder? placeholderBuilder;

  final ReorderableChildPosDelegate? posDelegate;

  @override
  final MyOnDragStart? onDragStart;

  @override
  final MyOnDragUpdate? onDragUpdate;

  @override
  final Widget child;

  @override
  final bool? dragEnabled;

  @override
  final Duration? dragStartDelay;

  @override
  final bool? isSliver;

  @override
  final bool restrictDragScope;

  @override
  // every time an animation occurs begin
  final MyOnDropIndexChange? onDropIndexChange;

  @override
  State<ReorderableWrapperWidget> createState() {
    return _ReorderableWrapperWidgetState();
  }
}

/// Yes we can't get grid delegate here, because we don't know child.
class _ReorderableWrapperWidgetState extends State<ReorderableWrapperWidget>
    with
        TickerProviderStateMixin<ReorderableWrapperWidget>,
        ReorderableGridStateMixin {
  _ReorderableWrapperWidgetState();
}
