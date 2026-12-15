import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/my_decoration.dart';
import '../../common/my_gesture_detector.dart';
import '../../common/portal.dart';
import '../popover/popover.dart';
import 'my_menu.dart';

/// Opens a reusable [MyMenuGroup] at the pointer location.
class MyContextMenu extends StatefulWidget {
  /// Creates a context menu around [child] that shows [items].
  const MyContextMenu({
    required this.child,
    required this.items,
    super.key,
    this.controller,
    this.enabled = true,
    this.closeOnSelect = true,
    this.closeOnTapOutside = true,
    this.requestFocusOnOpen = true,
    this.padding,
    this.decoration,
    this.shadows,
    this.constraints = const BoxConstraints(minWidth: 192, maxWidth: 320),
    this.behavior,
    this.longPressDuration,
    this.suppressBrowserContextMenu = true,
    this.onOpenChanged,
  });

  /// The widget that opens the menu on a secondary tap or a long press.
  final Widget child;

  /// The items of the menu.
  final List<MyMenuItem> items;

  /// Controls and observes whether the menu is open.
  ///
  /// If null, the menu creates its own controller.
  final MyPopoverController? controller;

  /// Whether the menu can be opened. Defaults to true.
  ///
  /// Disabling it closes an open menu.
  final bool enabled;

  /// Whether selecting an item closes the menu. Defaults to true.
  final bool closeOnSelect;

  /// Whether tapping outside the menu closes it. Defaults to true.
  final bool closeOnTapOutside;

  /// Whether focus moves to the menu when it opens. Defaults to true.
  final bool requestFocusOnOpen;

  /// The padding around the menu items.
  ///
  /// If null, 4 logical pixels on all sides.
  final EdgeInsetsGeometry? padding;

  /// The decoration of the menu surface, or null for the popover default.
  final MyDecoration? decoration;

  /// The shadows of the menu surface, or null for the popover default.
  final List<BoxShadow>? shadows;

  /// The size constraints of the menu.
  ///
  /// Defaults to a width between 192 and 320 logical pixels.
  final BoxConstraints constraints;

  /// How the area around [child] behaves during hit testing.
  final HitTestBehavior? behavior;

  /// How long a press must last to open the menu, or null for the platform's
  /// long-press timeout.
  final Duration? longPressDuration;

  /// Whether the browser's own context menu is disabled while this widget
  /// exists.
  ///
  /// Only has an effect on the web. Defaults to true.
  final bool suppressBrowserContextMenu;

  /// Called with whether the menu is open whenever that changes.
  final ValueChanged<bool>? onOpenChanged;

  @override
  State<MyContextMenu> createState() => _MyContextMenuState();
}

class _MyContextMenuState extends State<MyContextMenu> {
  final Object _groupId = Object();
  MyPopoverController? _controller;
  Offset _position = Offset.zero;

  MyPopoverController get _effectiveController =>
      widget.controller ?? _controller!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) _controller = MyPopoverController();
    _effectiveController.addListener(_handleControllerChanged);
    if (widget.suppressBrowserContextMenu) {
      _MyBrowserContextMenuSuppressor.acquire();
    }
  }

  @override
  void didUpdateWidget(covariant MyContextMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      final oldController = oldWidget.controller ?? _controller;
      oldController?.removeListener(_handleControllerChanged);
      if (widget.controller == null) {
        _controller = MyPopoverController(
          isOpen: oldController?.isOpen ?? false,
        );
      } else {
        _controller?.dispose();
        _controller = null;
      }
      _effectiveController.addListener(_handleControllerChanged);
    }
    if (oldWidget.suppressBrowserContextMenu !=
        widget.suppressBrowserContextMenu) {
      if (widget.suppressBrowserContextMenu) {
        _MyBrowserContextMenuSuppressor.acquire();
      } else {
        _MyBrowserContextMenuSuppressor.release();
      }
    }
    if (!widget.enabled && _effectiveController.isOpen) {
      _effectiveController.hide();
    }
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_handleControllerChanged);
    if (widget.suppressBrowserContextMenu) {
      _MyBrowserContextMenuSuppressor.release();
    }
    _controller?.dispose();
    super.dispose();
  }

  void _handleControllerChanged() {
    if (!_effectiveController.isOpen) {
      _hideSuppliedSubmenus(widget.items);
    }
    widget.onOpenChanged?.call(_effectiveController.isOpen);
    if (mounted) setState(() {});
  }

  void _hideSuppliedSubmenus(List<MyMenuItem> items) {
    for (final item in items) {
      item.submenuController?.hide();
      if (item is MyMenuButton && item.subMenu != null) {
        _hideSuppliedSubmenus(item.subMenu!);
      }
    }
  }

  void _openAt(Offset position) {
    if (!widget.enabled) return;
    setState(() => _position = position);
    _effectiveController.show();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _effectiveController;
    return MyPopover(
      controller: controller,
      anchor: MyGlobalAnchor(_position),
      closeOnTapOutside: widget.closeOnTapOutside,
      padding: widget.padding ?? const EdgeInsets.all(4),
      decoration: widget.decoration,
      shadows: widget.shadows,
      groupId: _groupId,
      areaGroupId: _groupId,
      requestFocusOnOpen: widget.requestFocusOnOpen,
      useSameGroupIdForChild: false,
      popover: (context) {
        return MyMenuGroup(
          key: ValueKey<bool>(controller.isOpen),
          constraints: widget.constraints,
          groupId: _groupId,
          allowAutoClose: widget.closeOnSelect,
          onDismissed: controller.hide,
          children: widget.items,
        );
      },
      child: Builder(
        builder: (triggerContext) {
          // MyGestureDetector rewrites `globalPosition` into the nested
          // navigator's overlay space, while MyGlobalAnchor expects a true
          // global position (the portal maps it into its own overlay). Derive
          // the global position from the trigger-local one instead.
          Offset toGlobal(Offset localPosition) {
            final box = triggerContext.findRenderObject();
            return box is RenderBox && box.attached
                ? box.localToGlobal(localPosition)
                : localPosition;
          }

          return MyGestureDetector(
            cursor: MouseCursor.defer,
            behavior: widget.behavior,
            longPressDuration: widget.longPressDuration,
            onSecondaryTapDown: (details) =>
                _openAt(toGlobal(details.localPosition)),
            onLongPressStart: (details) =>
                _openAt(toGlobal(details.localPosition)),
            child: widget.child,
          );
        },
      ),
    );
  }
}

/// Disables the browser's own context menu while any MyContextMenu is open.
///
/// The browser context menu belongs to the whole page, not to a widget tree,
/// so this reference count is deliberately process-wide.
class _MyBrowserContextMenuSuppressor {
  _MyBrowserContextMenuSuppressor._();

  static var _activeCount = 0;
  static var _disabledByUs = false;
  static Future<void> _operation = Future<void>.value();

  static void acquire() {
    if (!kIsWeb) return;
    _activeCount++;
    if (_activeCount != 1 || !BrowserContextMenu.enabled || _disabledByUs) {
      return;
    }
    _disabledByUs = true;
    _queue(() async {
      if (_activeCount > 0 && _disabledByUs) {
        await BrowserContextMenu.disableContextMenu();
      }
    });
  }

  static void release() {
    if (!kIsWeb || _activeCount == 0) return;
    _activeCount--;
    if (_activeCount != 0 || !_disabledByUs) return;
    _queue(() async {
      if (_activeCount == 0 && _disabledByUs) {
        _disabledByUs = false;
        await BrowserContextMenu.enableContextMenu();
      }
    });
  }

  static void _queue(Future<void> Function() action) {
    _operation = _operation.then((_) => action()).catchError((Object _) {});
    unawaited(_operation);
  }
}
