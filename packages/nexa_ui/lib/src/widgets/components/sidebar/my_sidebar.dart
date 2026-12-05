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

  /// The `value` of the item that is selected initially.
  ///
  /// It is only read when the widget's state is created; later changes are not
  /// applied. Use [controller] to change the selection afterwards.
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
  /// It is only read when the widget's state is created; falls back to
  /// [MySideBarController.loading]. Use [controller] to change it afterwards.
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
  final double itemHeight = 56;
  bool _loading = false;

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

    // While the loader was showing the list is not laid out yet.
    if (needScroll && item != null && globalKey.currentContext != null) {
      try {
        final height = globalKey.currentContext!.size!.height;
        final offset = _scrollerController.offset;
        final distance = item.index * itemHeight - offset;
        if (distance + itemHeight > height) {
          unawaited(
            _scrollerController.animateTo(
              offset + itemHeight,
              duration: const Duration(milliseconds: 100),
              curve: Curves.easeIn,
            ),
          );
        } else if (distance < 0) {
          unawaited(
            _scrollerController.animateTo(
              offset - itemHeight,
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

    if (item != null) {
      onSelect(item, isController: true);
    }
  }

  @override
  void initState() {
    super.initState();

    _loading = widget.loading ?? widget.controller?.loading ?? false;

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
      widget.controller?.loading = true;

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
    super.didUpdateWidget(oldWidget);
  }
}
