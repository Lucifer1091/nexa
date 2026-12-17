import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:nexa_core/nexa_core.dart';

import '../cell/my_cell_style.dart';
import '../popup/my_popup_route.dart';
import './my_drawer_widget.dart';

/// The edge of the screen a [MyDrawer] slides in from.
///
/// The edges follow the ambient [Directionality], as [Scaffold.drawer] and
/// [Scaffold.endDrawer] do: in a right-to-left layout [start] is the right
/// edge and [end] the left edge.
enum MyDrawerPlacement {
  /// The drawer slides in from the reading-start edge (the left in
  /// left-to-right).
  start,

  /// The drawer slides in from the reading-end edge (the right in
  /// left-to-right).
  end,
}

/// A side panel that slides in over the current route.
///
/// The drawer is pushed as a route on the navigator of [context]. It lists
/// [items] with an optional [title] and [footer], or shows custom [content].
/// Constructing it with `visible: true` shows it immediately; otherwise call
/// [show] or [open].
///
/// ```dart
/// final drawer = MyDrawer(
///   context,
///   title: 'Menu',
///   items: [MyDrawerItem(title: 'Home')],
///   onItemTap: (index, item) {},
/// );
/// drawer.show();
/// ```
class MyDrawer {
  /// Creates a [MyDrawer] that is shown on the navigator of [context].
  ///
  /// The drawer is shown right away when [visible] is `true`.
  MyDrawer(
    this.context, {
    this.closeOnOverlayClick = true,
    this.footer,
    this.items,
    this.placement = MyDrawerPlacement.end,
    this.showOverlay = true,
    this.title,
    this.titleWidget,
    this.visible,
    this.onClose,
    this.onItemTap,
    this.width = 280,
    this.drawerTop,
    this.style,
    this.hover = true,
    this.backgroundColor,
    this.bordered = true,
    this.showLastBorder = true,
    this.content,
    this.semanticLabel,
  }) {
    if (visible.getOr()) show();
  }

  /// The context whose navigator the drawer is pushed on.
  final BuildContext context;

  /// Whether tapping the overlay closes the drawer, defaults to `true`.
  ///
  /// Has no effect when [showOverlay] is `false`.
  final bool? closeOnOverlayClick;

  /// A widget shown below the item list, with 16 pixels of padding.
  final Widget? footer;

  /// The entries shown in the drawer.
  final List<MyDrawerItem>? items;

  /// Custom content has higher priority than [items]/[footer]/[title]
  final Widget? content;

  /// The edge the drawer slides in from, defaults to [MyDrawerPlacement.end].
  final MyDrawerPlacement? placement;

  /// Whether the rest of the screen is dimmed behind the drawer.
  ///
  /// Defaults to `true`. When `false` the drawer cannot be dismissed by tapping
  /// outside it.
  final bool? showOverlay;

  /// The title shown above the items.
  final String? title;

  /// A widget shown as the title, in addition to [title].
  final Widget? titleWidget;

  /// Whether the drawer is shown as soon as it is created.
  final bool? visible;

  /// Called once each time the drawer has been closed.
  final VoidCallback? onClose;

  /// Called with the index and the item when an item is tapped.
  final MyOnTapMyDrawerItem? onItemTap;

  /// The width of the drawer, defaults to 280.
  final double? width;

  /// The distance from the top
  final double? drawerTop;

  /// The custom style for the list
  final MyCellStyle? style;

  /// Whether items react to pointer hover, defaults to `true`.
  final bool hover;

  /// The background color, defaults to the theme background color.
  final Color? backgroundColor;

  /// Whether items are separated by borders, defaults to `true`.
  final bool? bordered;

  /// Whether the border below the last item is shown, defaults to `true`.
  final bool? showLastBorder;

  /// The name screen readers announce when the drawer opens; defaults to
  /// [title], else the platform's default label.
  ///
  /// The open drawer scopes its own semantics, keeps keyboard focus inside
  /// it, closes on Escape, and returns focus to where it was when it closes.
  final String? semanticLabel;

  MySlidePopupRoute<void>? _drawerRoute;

  /// Shows the drawer, unless it is already shown.
  void show() {
    // If the drawer is already shown, don't show it again
    if (_drawerRoute != null) return;

    _drawerRoute = MySlidePopupRoute(
      slideTransitionFrom: placement == MyDrawerPlacement.start
          ? MySlideFrom.start
          : MySlideFrom.end,
      isDismissible: (showOverlay ?? true) && (closeOnOverlayClick ?? true),
      modalBarrierColor: (showOverlay ?? true) ? null : Colors.transparent,
      modalTop: drawerTop,
      semanticLabel: semanticLabel ?? title,
      // A drawer always closes on Escape, even without a dismissible overlay.
      dismissOnEscape: true,
      builder: (context) {
        return MyDrawerWidget(
          footer: footer,
          items: items,
          content: content,
          title: title,
          titleWidget: titleWidget,
          onItemTap: onItemTap,
          width: width,
          style: style,
          hover: hover,
          backgroundColor: backgroundColor,
          bordered: bordered,
          showLastBorder: showLastBorder,
        );
      },
    );

    final route = _drawerRoute!;
    unawaited(
      Navigator.of(context).push(route).then((_) {
        // When the drawer is closed, set _drawerRoute to null. close() may
        // already have done so; report each close once.
        if (identical(_drawerRoute, route)) _deleteRouter();
      }),
    );
  }

  /// Shows the drawer; an alias of [show].
  void open() => show();

  /// Closes the drawer if it is shown and calls [onClose].
  ///
  /// Only the drawer's own route is closed: if another route (such as a
  /// dialog opened from a drawer item) is shown above it, the drawer is
  /// removed from below that route and the route on top stays.
  @mustCallSuper
  void close() {
    final route = _drawerRoute;
    if (route == null) return;
    final navigator = route.navigator;
    if (route.isActive && navigator != null) {
      if (route.isCurrent) {
        navigator.pop();
      } else {
        navigator.removeRoute(route);
      }
    }
    _deleteRouter();
  }

  void _deleteRouter() {
    _drawerRoute = null;
    onClose?.call();
  }
}
