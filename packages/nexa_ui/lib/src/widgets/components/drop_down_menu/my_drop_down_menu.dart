import 'package:material_ui/material_ui.dart';

import '../../common/my_decoration.dart';
import '../../common/portal.dart';
import '../menu/my_menu.dart';
import '../popover/popover.dart';

/// Builds the widget that opens a [MyDropDownMenu].
///
/// Receives the [controller] that toggles the menu and whether it is [open].
typedef MyDropDownMenuTriggerBuilder = Widget Function(
  BuildContext context,
  MyPopoverController controller,
  bool open,
);

/// A menu overlay anchored to a caller-built trigger.
/// A menu overlay anchored to a caller-built trigger.
///
/// ```dart
/// MyDropDownMenu(
///   triggerBuilder: (context, controller, open) => MyButton(
///     text: 'Open',
///     onTap: controller.toggle,
///   ),
///   children: [
///     MyMenuButton(text: 'Profile', onPressed: () {}),
///   ],
/// )
/// ```
class MyDropDownMenu extends StatefulWidget {
  /// Creates a [MyDropDownMenu] showing [children] when opened from the
  /// widget built by [triggerBuilder].
  const MyDropDownMenu({
    required this.triggerBuilder,
    required this.children,
    super.key,
    this.controller,
    this.anchor,
    this.padding,
    this.decoration,
    this.shadows,
    this.constraints = const BoxConstraints(minWidth: 192, maxWidth: 320),
    this.closeOnSelect = true,
    this.closeOnTapOutside = true,
    this.requestFocusOnOpen = true,
    this.onOpenChanged,
  });

  /// Builds the trigger widget the menu is anchored to.
  final MyDropDownMenuTriggerBuilder triggerBuilder;

  /// The entries shown in the menu.
  final List<MyMenuItem> children;

  /// Controls whether the menu is open.
  ///
  /// When `null`, the menu creates and owns a controller.
  final MyPopoverController? controller;

  /// Where the menu is placed relative to the trigger.
  ///
  /// Defaults to just below the trigger, aligned to its start edge.
  final MyAnchorBase? anchor;

  /// The padding around the entries, defaults to 4 logical pixels.
  final EdgeInsetsGeometry? padding;

  /// The decoration of the menu surface.
  final MyDecoration? decoration;

  /// The shadows of the menu surface.
  final List<BoxShadow>? shadows;

  /// The size constraints of the menu, defaults to a width of 192 to 320.
  final BoxConstraints constraints;

  /// Whether the menu closes after an entry is selected, defaults to `true`.
  final bool closeOnSelect;

  /// Whether tapping outside the menu closes it, defaults to `true`.
  final bool closeOnTapOutside;

  /// Whether the menu takes focus when it opens, defaults to `true`.
  final bool requestFocusOnOpen;

  /// Called with the new state whenever the menu opens or closes.
  final ValueChanged<bool>? onOpenChanged;

  @override
  State<MyDropDownMenu> createState() => _MyDropDownMenuState();
}

class _MyDropDownMenuState extends State<MyDropDownMenu> {
  final Object _groupId = Object();
  MyPopoverController? _controller;

  MyPopoverController get _effectiveController =>
      widget.controller ?? _controller!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) _controller = MyPopoverController();
    _effectiveController.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(covariant MyDropDownMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;

    final oldController = oldWidget.controller ?? _controller;
    oldController?.removeListener(_handleControllerChanged);
    if (widget.controller == null) {
      _controller = MyPopoverController(isOpen: oldController?.isOpen ?? false);
    } else {
      _controller?.dispose();
      _controller = null;
    }
    _effectiveController.addListener(_handleControllerChanged);
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_handleControllerChanged);
    _controller?.dispose();
    super.dispose();
  }

  void _handleControllerChanged() {
    if (!_effectiveController.isOpen) {
      _hideSuppliedSubmenus(widget.children);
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

  @override
  Widget build(BuildContext context) {
    final controller = _effectiveController;
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final effectiveAnchor =
        widget.anchor ??
        MyAnchorAuto(
          offset: const Offset(0, 4),
          targetAnchor: ltr ? Alignment.bottomLeft : Alignment.bottomRight,
          followerAnchor: ltr ? Alignment.topLeft : Alignment.topRight,
        );

    return MyPopover(
      controller: controller,
      anchor: effectiveAnchor,
      closeOnTapOutside: widget.closeOnTapOutside,
      padding: widget.padding ?? const EdgeInsets.all(4),
      decoration: widget.decoration,
      shadows: widget.shadows,
      groupId: _groupId,
      areaGroupId: _groupId,
      requestFocusOnOpen: widget.requestFocusOnOpen,
      popover: (context) {
        return MyMenuGroup(
          key: ValueKey<bool>(controller.isOpen),
          constraints: widget.constraints,
          groupId: _groupId,
          allowAutoClose: widget.closeOnSelect,
          onDismissed: controller.hide,
          children: widget.children,
        );
      },
      // The trigger reports whether the menu is open, merged into the
      // trigger's own node (usually a button).
      child: MergeSemantics(
        child: Semantics(
          expanded: controller.isOpen,
          child: widget.triggerBuilder(context, controller, controller.isOpen),
        ),
      ),
    );
  }
}
