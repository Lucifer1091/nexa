import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:material_ui/material_ui.dart';

import 'my_swipe_cell.dart';
import 'my_swipe_cell_action.dart';

/// How the actions of a [MySwipeCellPanel] move while the cell is swiped.
enum MySwipeMotion {
  /// The actions scroll in together with the cell.
  scroll,

  /// The actions stay in place and are revealed behind the cell.
  behind,

  /// The actions are revealed like a drawer, clipped by the cell edge.
  drawer,

  /// The actions stretch to fill the space revealed by the cell.
  stretch,
}

/// The actions revealed on one side of a [MySwipeCell].
///
/// The [children] share the panel width according to their `flex`. A panel can
/// also make the cell dismissible by dragging, see [dragDismissible].
class MySwipeCellPanel {
  /// Creates a [MySwipeCellPanel] showing [children].
  ///
  /// Every [confirms] action must have a `confirmIndex` whose entries are valid
  /// indexes into [children].
  MySwipeCellPanel({
    required this.children,
    this.extentRatio = 0.3,
    this.openThreshold,
    this.closeThreshold,
    this.motionType,
    this.dragDismissible = false,
    this.dismissThreshold = 0.75,
    this.dismissalDuration = const Duration(milliseconds: 300),
    this.resizeDuration = const Duration(milliseconds: 300),
    this.closeOnCancel = false,
    this.confirmDismiss,
    this.onDismissed,
    this.confirms,
  }) : assert(
         confirms == null ||
             confirms.every(
               (item) =>
                   item.confirmIndex != null &&
                   item.confirmIndex!.every(
                     (index) => index >= 0 && index < children.length,
                   ),
             ),
         'Confirms must have a confirmIndex, '
         'and each confirmIndex in confirms must be within the range of children indices.',
       );

  /// The fraction of the cell's size taken by the panel; defaults to 0.3.
  final double? extentRatio;

  /// The drag ratio that makes the panel open when released; defaults to
  /// half of [extentRatio].
  final double? openThreshold;

  /// The drag ratio that makes the panel close when released; defaults to
  /// half of [extentRatio].
  final double? closeThreshold;

  /// How the panel moves while the cell is swiped; defaults to
  /// [MySwipeMotion.scroll].
  final MySwipeMotion? motionType;

  /// The actions of the panel, in order.
  final List<MySwipeCellAction> children;

  /// Actions shown as a confirmation step.
  ///
  /// Tapping a child listed in an action's `confirmIndex` shows that action
  /// over the panel instead of performing the child's `onPressed`.
  final List<MySwipeCellAction>? confirms;

  /// Whether the [MySwipeCell] component can be removed by dragging
  final bool? dragDismissible;

  /// The fraction of the cell's size the cell must be dragged to be dismissed;
  /// defaults to 0.75. Only used when [dragDismissible] is true.
  final double? dismissThreshold;

  /// The duration of the dismiss animation; defaults to 300 milliseconds.
  final Duration? dismissalDuration;

  /// The duration of the animation that collapses the cell after it was
  /// dismissed; defaults to 300 milliseconds.
  final Duration? resizeDuration;

  /// Whether the cell closes again when [confirmDismiss] returns false;
  /// defaults to false.
  final bool? closeOnCancel;

  /// Called before the cell is dismissed; the cell is only dismissed when the
  /// future completes with true.
  ///
  /// When null the dismissal is cancelled.
  final Future<bool> Function(BuildContext context)? confirmDismiss;

  /// Called after the cell has been dismissed and closed.
  final void Function(BuildContext context)? onDismissed;

  Duration get _dismissalDuration =>
      dismissalDuration ?? const Duration(milliseconds: 300);

  Duration get _resizeDuration =>
      resizeDuration ?? const Duration(milliseconds: 300);

  bool get _dragDismissible => dragDismissible ?? false;

  double get _extentRatio => extentRatio ?? 0.3;

  double get _openThreshold => openThreshold ?? (_extentRatio / 2);

  double get _closeThreshold => closeThreshold ?? (_extentRatio / 2);

  /// Builds the Flutter action pane for this panel.
  Widget build(BuildContext context) {
    return ActionPane(
      extentRatio: _extentRatio,
      motion: getMotionWidget(),
      openThreshold: _openThreshold,
      closeThreshold: _closeThreshold,
      dragDismissible: _dragDismissible,
      dismissible: _dragDismissible
          ? DismissiblePane(
              closeOnCancel: closeOnCancel ?? false,
              dismissThreshold: dismissThreshold ?? 0.75,
              dismissalDuration: _dismissalDuration,
              resizeDuration: _resizeDuration,
              confirmDismiss: () async {
                return confirmDismiss?.call(context) ?? false;
              },
              onDismissed: () async {
                final cell = MySwipeCell.of(context);
                await cell?.close();
                if (!context.mounted) return;
                onDismissed?.call(context);
              },
            )
          : null,
      children: children,
    );
  }

  /// Returns the motion widget matching [motionType].
  Widget getMotionWidget() {
    switch (motionType) {
      case MySwipeMotion.scroll:
        return const ScrollMotion();
      case MySwipeMotion.behind:
        return const BehindMotion();
      case MySwipeMotion.drawer:
        return const DrawerMotion();
      case MySwipeMotion.stretch:
        return const StretchMotion();
      case null:
        return const ScrollMotion();
    }
  }
}
