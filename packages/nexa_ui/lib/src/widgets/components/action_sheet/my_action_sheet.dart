import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../popup/my_popup_route.dart';
import 'my_action_sheet.dart';
import 'my_action_sheet_grid.dart';
import 'my_action_sheet_group.dart';
import 'my_action_sheet_list.dart';

export 'my_action_sheet_item.dart';

/// Signature of the callback invoked when an item is selected.
///
/// Receives the selected [item] and its [index] in the list of items.
typedef MyActionSheetItemCallback = void Function(
  MyActionSheetItem item,
  int index,
);

/// The layout used by a [MyActionSheet].
enum MyActionSheetTheme {
  /// A vertical list with one item per row.
  list,

  /// A grid of icon items, optionally paginated or horizontally scrollable.
  grid,

  /// Items split into labelled rows according to [MyActionSheetItem.group].
  group,
}

/// How the content of a [MyActionSheet] is aligned horizontally.
enum MyActionSheetAlign {
  /// Content is centered.
  center,

  /// Content is aligned to the reading-start edge (the left in a
  /// left-to-right layout, the right in right-to-left).
  start,

  /// Content is aligned to the reading-end edge (the right in a
  /// left-to-right layout, the left in right-to-left).
  end,
}

/// A bottom sheet that offers a set of actions to pick from.
///
/// Choose the layout with [theme] (list, grid or group). The sheet is shown
/// as a slide-up popup route on the navigator of [context]; only one action
/// sheet can be open per navigator at a time. Use the static
/// [showListActionSheet], [showGridActionSheet] and [showGroupActionSheet]
/// helpers to show a sheet without keeping an instance.
///
/// ```dart
/// MyActionSheet.showListActionSheet(
///   context,
///   items: [
///     MyActionSheetItem(label: 'Edit'),
///     MyActionSheetItem(label: 'Delete', disabled: true),
///   ],
///   onSelected: (item, index) => debugPrint(item.label),
/// );
/// ```
class MyActionSheet {
  /// Creates an action sheet for [items].
  ///
  /// The sheet is shown immediately when [visible] is true; otherwise call
  /// [show] or [open].
  MyActionSheet(
    this.context, {
    required this.items,
    this.align = MyActionSheetAlign.center,
    this.cancelText,
    this.count = 8,
    this.rows = 2,
    this.itemHeight = 96.0,
    this.itemMinWidth = 80.0,
    this.description,
    this.showCancel = true,
    this.showPagination = false,
    this.scrollable = false,
    this.theme = MyActionSheetTheme.list,
    this.visible = false,
    this.onCancel,
    this.onClose,
    this.onSelected,
    this.showOverlay = true,
    this.closeOnOverlayClick = true,
    this.useSafeArea = true,
  }) {
    if (visible) show();
  }

  /// The build context whose navigator hosts the sheet.
  final BuildContext context;

  /// How the item content and description are aligned.
  final MyActionSheetAlign align;

  /// The label of the cancel button, shown when [showCancel] is true.
  ///
  /// Defaults to [MyTranslations.cancel].
  final String? cancelText;

  /// Number of items displayed per page
  /// Valid when [theme] equals [MyActionSheetTheme.grid] and [showPagination]
  /// is true
  final int count;

  /// Number of rows displayed
  /// Valid when [theme] equals [MyActionSheetTheme.grid]
  final int rows;

  /// Row height of items
  /// Valid when [theme] equals [MyActionSheetTheme.grid] or [theme] equals
  /// [MyActionSheetTheme.group]
  final double itemHeight;

  /// Minimum width of items
  /// Valid when [theme] equals [MyActionSheetTheme.grid] and [scrollable] is
  /// true
  /// Or valid when [theme] equals [MyActionSheetTheme.group]
  final double itemMinWidth;

  /// Description text
  /// This is valid when [theme] equals [MyActionSheetTheme.grid] or [theme]
  /// equals [MyActionSheetTheme.list].
  final String? description;

  /// The actions offered by the sheet.
  final List<MyActionSheetItem> items;

  /// Whether a cancel button is shown below the items.
  final bool showCancel;

  /// Whether a dimmed barrier is shown behind the sheet.
  ///
  /// When false the barrier is transparent and the sheet cannot be dismissed by
  /// tapping outside it.
  final bool showOverlay;

  /// Whether tapping the barrier outside the sheet closes it.
  ///
  /// Has no effect when [showOverlay] is false.
  final bool closeOnOverlayClick;

  /// The layout of the sheet.
  final MyActionSheetTheme theme;

  /// Whether the sheet is shown as soon as the instance is constructed.
  final bool visible;

  /// Whether to display pagination
  /// Effective when [theme] equals [MyActionSheetTheme.grid]
  final bool showPagination;

  /// Whether to allow horizontal scrolling
  /// Effective when [theme] equals [MyActionSheetTheme.grid] and
  /// [showPagination] is false
  final bool scrollable;

  /// Called when the cancel button is tapped, after the sheet has started
  /// closing.
  final VoidCallback? onCancel;

  /// Called after the sheet has been closed, however it was dismissed.
  final VoidCallback? onClose;

  /// Called with the item and its index when an enabled item is tapped.
  ///
  /// The sheet's own route is closed first and then [onSelected] runs, so it
  /// may push a new route or show a dialog without that route being popped.
  final MyActionSheetItemCallback? onSelected;

  /// Whether the sheet is padded by the bottom safe-area inset.
  final bool useSafeArea;

  /// The open action sheet of each navigator: one sheet at a time per
  /// navigator, so nested and multi-window navigators work independently.
  static final Expando<MySlidePopupRoute<void>> _routes = Expando();

  static MySlidePopupRoute<void>? _openRoute(NavigatorState navigator) {
    final route = _routes[navigator];
    // A route removed without being popped never completes its future, so
    // treat any inactive route as closed.
    return route != null && route.isActive ? route : null;
  }

  /// Shows a sheet with the [MyActionSheetTheme.list] layout.
  ///
  /// Does nothing if an action sheet is already open on the navigator of
  /// [context]. See the fields of [MyActionSheet] for the meaning of each
  /// argument.
  static void showListActionSheet(
    BuildContext context, {
    required List<MyActionSheetItem> items,
    MyActionSheetAlign align = MyActionSheetAlign.center,
    String? cancelText,
    bool showCancel = true,
    VoidCallback? onCancel,
    MyActionSheetItemCallback? onSelected,
    bool showOverlay = true,
    bool closeOnOverlayClick = true,
    VoidCallback? onClose,
    bool useSafeArea = true,
  }) {
    _createRoute(
      context,
      theme: MyActionSheetTheme.list,
      items: items,
      align: align,
      cancelText: cancelText,
      showCancel: showCancel,
      onSelected: onSelected,
      onCancel: onCancel,
      showOverlay: showOverlay,
      closeOnOverlayClick: closeOnOverlayClick,
      onClose: onClose,
      useSafeArea: useSafeArea,
    );
  }

  /// Shows a sheet with the [MyActionSheetTheme.grid] layout.
  ///
  /// Does nothing if an action sheet is already open on the navigator of
  /// [context]. See the fields of [MyActionSheet] for the meaning of each
  /// argument.
  static void showGridActionSheet(
    BuildContext context, {
    required List<MyActionSheetItem> items,
    MyActionSheetAlign align = MyActionSheetAlign.center,
    String? cancelText,
    bool showCancel = true,
    MyActionSheetItemCallback? onSelected,
    bool showOverlay = true,
    bool closeOnOverlayClick = true,
    int count = 8,
    int rows = 2,
    double itemHeight = 96.0,
    double itemMinWidth = 80.0,
    bool scrollable = false,
    bool showPagination = false,
    VoidCallback? onCancel,
    String? description,
    VoidCallback? onClose,
    bool useSafeArea = true,
  }) {
    _createRoute(
      context,
      theme: MyActionSheetTheme.grid,
      items: items,
      align: align,
      cancelText: cancelText,
      showCancel: showCancel,
      onSelected: onSelected,
      onCancel: onCancel,
      showOverlay: showOverlay,
      closeOnOverlayClick: closeOnOverlayClick,
      count: count,
      rows: rows,
      itemHeight: itemHeight,
      itemMinWidth: itemMinWidth,
      scrollable: scrollable,
      showPagination: showPagination,
      description: description,
      onClose: onClose,
      useSafeArea: useSafeArea,
    );
  }

  /// Shows a sheet with the [MyActionSheetTheme.group] layout.
  ///
  /// Does nothing if an action sheet is already open on the navigator of
  /// [context]. See the fields of [MyActionSheet] for the meaning of each
  /// argument.
  static void showGroupActionSheet(
    BuildContext context, {
    required List<MyActionSheetItem> items,
    MyActionSheetAlign align = MyActionSheetAlign.start,
    String? cancelText,
    bool showCancel = true,
    MyActionSheetItemCallback? onSelected,
    bool showOverlay = true,
    bool closeOnOverlayClick = true,
    double itemHeight = 96.0,
    double itemMinWidth = 80.0,
    VoidCallback? onCancel,
    VoidCallback? onClose,
    bool useSafeArea = true,
  }) {
    _createRoute(
      context,
      theme: MyActionSheetTheme.group,
      items: items,
      align: align,
      cancelText: cancelText,
      showCancel: showCancel,
      onSelected: onSelected,
      onCancel: onCancel,
      showOverlay: showOverlay,
      closeOnOverlayClick: closeOnOverlayClick,
      itemHeight: itemHeight,
      itemMinWidth: itemMinWidth,
      onClose: onClose,
      useSafeArea: useSafeArea,
    );
  }

  /// Shows the sheet using the configuration of this instance.
  ///
  /// Does nothing if an action sheet is already open on the navigator.
  void show() {
    MyActionSheet._createRoute(
      context,
      theme: theme,
      items: items,
      align: align,
      cancelText: cancelText,
      showCancel: showCancel,
      onSelected: onSelected,
      onCancel: onCancel,
      showOverlay: showOverlay,
      closeOnOverlayClick: closeOnOverlayClick,
      count: count,
      rows: rows,
      itemHeight: itemHeight,
      itemMinWidth: itemMinWidth,
      scrollable: scrollable,
      showPagination: showPagination,
      description: description,
      onClose: onClose,
      useSafeArea: useSafeArea,
    );
  }

  /// Shows the sheet; an alias of [show].
  void open() => show();

  /// Closes the action sheet opened on this context's navigator, even when
  /// another route (such as a dialog) is shown above it.
  @mustCallSuper
  void close() {
    final navigator = Navigator.of(context);
    final route = _openRoute(navigator);
    if (route == null) return;
    if (route.isCurrent) {
      navigator.pop();
    } else {
      navigator.removeRoute(route);
      _routes[navigator] = null;
    }
  }

  static void _createRoute(
    BuildContext context, {
    required MyActionSheetTheme theme,
    required List<MyActionSheetItem> items,
    MyActionSheetAlign align = MyActionSheetAlign.center,
    String? cancelText,
    bool showCancel = true,
    MyActionSheetItemCallback? onSelected,
    bool showOverlay = true,
    bool closeOnOverlayClick = true,
    int count = 8,
    int rows = 2,
    double itemHeight = 96.0,
    double itemMinWidth = 80.0,
    bool scrollable = false,
    bool showPagination = false,
    VoidCallback? onCancel,
    String? description,
    VoidCallback? onClose,
    bool useSafeArea = true,
  }) {
    final navigator = Navigator.of(context);
    if (_openRoute(navigator) != null) return;

    final route = MySlidePopupRoute<void>(
      isDismissible: showOverlay && closeOnOverlayClick,
      modalBarrierColor: showOverlay ? null : Colors.transparent,
      // Named by its description; Escape closes it like the cancel button.
      semanticLabel: description,
      dismissOnEscape: true,
      builder: (context) {
        switch (theme) {
          case MyActionSheetTheme.list:
            return MyActionSheetList(
              items: items,
              align: align,
              cancelText: cancelText,
              description: description,
              showCancel: showCancel,
              onCancel: onCancel,
              onSelected: onSelected,
              useSafeArea: useSafeArea,
            );
          case MyActionSheetTheme.grid:
            return MyActionSheetGrid(
              items: items,
              align: align,
              onSelected: onSelected,
              showCancel: showCancel,
              showPagination: showPagination,
              scrollable: scrollable,
              cancelText: cancelText,
              description: description,
              count: count,
              rows: rows,
              onCancel: onCancel,
              itemHeight: itemHeight,
              itemMinWidth: itemMinWidth,
              useSafeArea: useSafeArea,
            );
          case MyActionSheetTheme.group:
            return MyActionSheetGroup(
              items: items,
              align: align,
              cancelText: cancelText,
              showCancel: showCancel,
              onCancel: onCancel,
              onSelected: onSelected,
              itemHeight: itemHeight,
              itemMinWidth: itemMinWidth,
              useSafeArea: useSafeArea,
            );
        }
      },
    );
    _routes[navigator] = route;
    unawaited(
      navigator.push(route).then((_) {
        if (identical(_routes[navigator], route)) _routes[navigator] = null;
        onClose?.call();
      }),
    );
  }
}
