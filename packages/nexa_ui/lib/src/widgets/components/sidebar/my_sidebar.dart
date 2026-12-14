import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../badge/my_badge.dart';
import '../loading/indicators/my_loader_options.dart';
import '../loading/my_loader.dart';
import './my_sidebar_controller.dart';
import './my_sidebar_item.dart';
import './my_wrap_sidebar_item.dart';

/// The visual style of a [MySideBar].
enum MySideBarStyle {
  /// Items are full-width rows with a marker line beside the selected one.
  normal,

  /// The selected item is drawn as a rounded highlighted block.
  outline,
}

/// The resolved description of a [MySideBar] item, used by the sidebar and
/// its [MySideBarController].
///
/// Unlike [MySideBarItem] it also carries the position of the item.
class MySideItemProps {
  /// Creates a [MySideItemProps] for the item with the given [value] at
  /// [index].
  MySideItemProps({
    required this.value,
    required this.index,
    this.enabled = true,
    this.icon,
    this.label,
    this.badge,
    this.textStyle,
  });

  /// The position of the item in the list.
  int index;

  /// The value that identifies the item.
  int value;

  /// Whether the item can be selected.
  bool enabled;

  /// An icon shown before the label.
  IconData? icon;

  /// The text of the item.
  String? label;

  /// A badge shown at the upper right of the label.
  MyBadge? badge;

  /// The text style of the label while the item is not selected.
  TextStyle? textStyle;
}

/// A vertical list of items for switching between categories or pages, with
/// the selected item highlighted.
///
/// Items are given as [MySideBarItem]s (or through a [MySideBarController]).
/// The initially selected item is [value], else [defaultValue], else the first
/// item.
///
/// ```dart
/// MySideBar(
///   height: 300,
///   onSelected: (value) => debugPrint('selected $value'),
///   children: const [
///     MySideBarItem(label: 'Fruits', value: 0),
///     MySideBarItem(label: 'Drinks', value: 1),
///   ],
/// )
/// ```
class MySideBar extends StatefulWidget {
  /// Creates a [MySideBar].
  const MySideBar({
    super.key,
    this.value,
    this.defaultValue,
    this.selectedColor,
    this.children = const [],
    this.onChanged,
    this.onSelected,
    this.height,
    this.controller,
    this.contentPadding,
    this.selectedTextStyle,
    this.style = MySideBarStyle.normal,
    this.loading,
    this.loadingWidget,
    this.selectedBgColor,
    this.unSelectedBgColor,
  });

  /// The `value` of the selected item.
  ///
  /// When it changes the sidebar selects (and scrolls to) the new item
  /// without calling [onChanged] or [onSelected]. A [controller] can also
  /// change the selection.
  final int? value;

  /// The `value` of the item that is selected initially when [value] is null.
  final int? defaultValue;

  /// The items of the sidebar.
  ///
  /// Ignored while [controller] provides a non-empty
  /// [MySideBarController.children].
  final List<MySideBarItem> children;

  /// Called with the `value` of an item selected through [controller]
  /// (see [MySideBarController.selectTo]).
  ///
  /// This is not called for taps; see [onSelected].
  final ValueChanged<int>? onChanged;

  /// Called with the `value` of an item that the user tapped.
  ///
  /// It is not called when the item is already selected, nor for programmatic
  /// changes; see [onChanged].
  final ValueChanged<int>? onSelected;

  /// The color of the selected item's icon, label and marker line.
  ///
  /// Defaults to the theme's primary color. [selectedTextStyle]'s color takes
  /// precedence for the marker line and the icon.
  final Color? selectedColor;

  /// The text style of the selected item's label.
  ///
  /// Defaults to the theme's `bodyLarge` style.
  final TextStyle? selectedTextStyle;

  /// The visual style of the items.
  final MySideBarStyle style;

  /// The height of the sidebar; defaults to the screen height.
  final double? height;

  /// The padding inside each item in [MySideBarStyle.normal].
  ///
  /// Defaults to 16 horizontally and 12 vertically.
  final EdgeInsetsGeometry? contentPadding;

  /// The controller used to change the selection, items and loading state from
  /// outside.
  final MySideBarController? controller;

  /// Whether to show a loading indicator instead of the items.
  ///
  /// When null, [MySideBarController.loading] decides. When set, it is applied
  /// on creation and whenever it changes, and is copied into
  /// [MySideBarController.loading]; the controller can still change it
  /// afterwards (for example [MySideBarController.init] clears it).
  final bool? loading;

  /// The widget shown while loading; defaults to a large loader.
  final Widget? loadingWidget;

  /// The background color of the selected item in [MySideBarStyle.normal].
  ///
  /// Defaults to the theme's background color.
  final Color? selectedBgColor;

  /// The background color of unselected items in [MySideBarStyle.normal].
  ///
  /// Defaults to the theme's secondary color.
  final Color? unSelectedBgColor;

  @override
  State<MySideBar> createState() => _MySideBarState();
}

class _MySideBarState extends State<MySideBar> {
  late List<MySideItemProps> displayChildren;
  late int? currentValue;
  late int? currentIndex;
  final _scrollerController = ScrollController();
  final GlobalKey globalKey = GlobalKey();
  bool _loading = false;

  /// Applies [MySideBar.loading], keeping the controller in step so its
  /// later notifications do not undo it.
  void _applyWidgetLoading() {
    final loading = widget.loading;
    if (loading == null) {
      _loading = widget.controller?.loading ?? false;
      return;
    }
    _loading = loading;
    widget.controller?.loading = loading;
  }

  void _onControllerChanged() {
    final controller = widget.controller!;
    _loading = controller.loading;
    getDisplayChildren();
    selectValue(controller.currentValue, needScroll: true);
    setState(() {});
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onControllerChanged);
    _scrollerController.dispose();
    super.dispose();
  }

  MySideItemProps findSideItem(int value) {
    return displayChildren.where((element) => element.value == value).first;
  }

  void selectValue(int value, {bool needScroll = false}) {
    MySideItemProps? item;
    for (final element in displayChildren) {
      if (element.value == value) {
        item = element;
      }
    }

    if (needScroll && item != null) _scrollTo(item.index);

    if (item != null) {
      onSelect(item, isController: true);
    }
  }

  /// Scrolls just far enough to show the item at [index].
  void _scrollTo(int index) {
    // While the loader was showing the list is not laid out yet.
    if (!_scrollerController.hasClients || displayChildren.isEmpty) return;
    try {
      final position = _scrollerController.position;
      final viewport = position.viewportDimension;
      // The items share one height; measure it rather than assume it.
      final itemExtent =
          (position.maxScrollExtent + viewport) / displayChildren.length;
      final top = index * itemExtent;
      final offset = position.pixels;
      double? target;
      if (top + itemExtent > offset + viewport) {
        target = top + itemExtent - viewport;
      } else if (top < offset) {
        target = top;
      }
      if (target != null) {
        unawaited(
          _scrollerController.animateTo(
            target.clamp(position.minScrollExtent, position.maxScrollExtent),
            duration: const Duration(milliseconds: 100),
            curve: Curves.easeIn,
          ),
        );
      }
    } catch (exception, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: exception,
          stack: stack,
          library: 'nexa_ui',
          context: ErrorDescription('while scrolling MySideBar to an item'),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();

    _applyWidgetLoading();

    widget.controller?.addListener(_onControllerChanged);

    displayChildren = widget.children
        .asMap()
        .entries
        .map(
          (entry) => MySideItemProps(
            index: entry.key,
            enabled: entry.value.enabled,
            value: entry.value.value,
            icon: entry.value.icon,
            label: entry.value.label,
            textStyle: entry.value.textStyle,
            badge: entry.value.badge,
          ),
        )
        .toList();

    currentValue =
        widget.value ??
        widget.defaultValue ??
        (displayChildren.isNotEmpty ? displayChildren[0].value : null);

    if (currentValue != null) {
      try {
        final item = findSideItem(currentValue!);
        currentIndex = item.index;
      } catch (e) {
        currentIndex = null;
        currentValue = null;
      }
    } else {
      currentIndex = null;
    }
  }

  void getDisplayChildren() {
    if (widget.controller != null && widget.controller!.children.isNotEmpty) {
      displayChildren = widget.controller!.children
          .asMap()
          .entries
          .map(
            (entry) => MySideItemProps(
              index: entry.key,
              enabled: entry.value.enabled,
              value: entry.value.value,
              icon: entry.value.icon,
              label: entry.value.label,
              textStyle: entry.value.textStyle,
              badge: entry.value.badge,
            ),
          )
          .toList();
    } else if (widget.children.isNotEmpty) {
      displayChildren = widget.children
          .asMap()
          .entries
          .map(
            (entry) => MySideItemProps(
              index: entry.key,
              enabled: entry.value.enabled,
              value: entry.value.value,
              icon: entry.value.icon,
              label: entry.value.label,
              textStyle: entry.value.textStyle,
              badge: entry.value.badge,
            ),
          )
          .toList();
    } else {
      displayChildren = [];
    }
  }

  void onSelect(MySideItemProps item, {bool isController = false}) {
    if (currentIndex != item.index) {
      if (isController) {
        widget.onChanged?.call(item.value);
      } else {
        widget.onSelected?.call(item.value);
      }

      setState(() {
        currentIndex = item.index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return widget.loadingWidget ??
          SizedBox(
            width: MediaQuery.of(context).size.width,
            child: const Align(child: MyLoader(size: MyLoaderSize.large)),
          );
    }

    return ConstrainedBox(
      key: globalKey,
      constraints: BoxConstraints(
        minWidth: 106,
        maxHeight:
            MediaQuery.of(context).size.height -
            MediaQuery.of(context).padding.top,
      ),

      child: SizedBox(
        height: widget.height ?? MediaQuery.of(context).size.height,
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          removeBottom: true,
          child: MyScrollWrapper(
            scrollbars: false,
            child: ListView.builder(
              physics: const ClampingScrollPhysics(),
              itemCount: displayChildren.length,
              controller: _scrollerController,
              itemBuilder: (BuildContext context, int index) {
                final ele = displayChildren[index];

                return MyWrapSideBarItem(
                  style: widget.style,
                  value: ele.value,
                  icon: ele.icon,
                  enabled: ele.enabled,
                  label: ele.label ?? '',
                  badge: ele.badge,
                  textStyle: ele.textStyle,
                  selected: currentIndex == ele.index,
                  selectedColor: widget.selectedColor,
                  selectedTextStyle: widget.selectedTextStyle,
                  contentPadding: widget.contentPadding,
                  topAdjacent:
                      currentIndex != null && currentIndex! + 1 == ele.index,
                  bottomAdjacent:
                      currentIndex != null && currentIndex! - 1 == ele.index,
                  selectedBgColor: widget.selectedBgColor,
                  unSelectedBgColor: widget.unSelectedBgColor,
                  onTap: () {
                    if (ele.enabled) onSelect(ele);
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  void didUpdateWidget(covariant MySideBar oldWidget) {
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_onControllerChanged);
      widget.controller?.addListener(_onControllerChanged);
    }
    getDisplayChildren();
    if (widget.loading != oldWidget.loading) {
      _applyWidgetLoading();
    }
    final value = widget.value;
    if (value != null && value != oldWidget.value) {
      final item = displayChildren.where((e) => e.value == value).firstOrNull;
      if (item != null && item.index != currentIndex) {
        currentValue = value;
        currentIndex = item.index;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _scrollTo(item.index);
        });
      }
    }
    super.didUpdateWidget(oldWidget);
  }
}
