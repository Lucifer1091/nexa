import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../../common/my_border.dart';
import '../../common/my_decoration.dart';
import '../../common/my_decorator.dart';
import '../../common/my_disabled.dart';
import '../../common/my_gesture_detector.dart';
import '../../common/my_provider.dart';
import '../../common/portal.dart';
import '../../form/focusable.dart';
import '../divider/my_divider.dart';
import '../input/my_input.dart';
import '../loading/indicators/my_loader_options.dart';
import '../loading/my_loader.dart';
import '../popover/popover.dart';
import '../tag/my_tag.dart';
import '../tag/my_tag_styles.dart';

/// The default minimum width of the select trigger and popup.
const kDefaultSelectMinWidth = 128.0;

/// The default maximum height of the select popup.
const kDefaultSelectMaxHeight = 384.0;

/// The default spacing between selected chips in a multiple select.
const kDefaultSelectChipSpacing = 4.0;

/// Builder for the selected option widget in [MySelect].
typedef MySelectedOptionBuilder<T> = Widget Function(
  BuildContext context,
  T value,
);

/// Builder for an individual selected chip in multi-select [MySelect].
typedef MySelectedChipBuilder<T> = Widget Function(
  BuildContext context,
  T value,
  VoidCallback? onRemoved,
);

/// Builds a select item delegate, optionally based on a search query.
typedef MySelectItemsBuilder<T> = FutureOr<MySelectItemDelegate?> Function(
  BuildContext context,
  String? searchQuery,
);

/// Builds the error state shown by [MySelect] when async items fail.
typedef MySelectErrorBuilder = Widget Function(
  BuildContext context,
  Object error,
  StackTrace? stackTrace,
);

/// Controls the selection state of a [MySelect] widget.
///
/// It extends [ValueNotifier] to provide reactive updates when the selected
/// values change.
class MySelectController<T> extends ValueNotifier<Set<T>> {
  /// Creates a [MySelectController] holding [initialValue], or an empty
  /// selection when it is null.
  MySelectController({Set<T>? initialValue}) : super(initialValue ?? {});
}

/// Defines the different variants of the [MySelect] widget.
/// Defines the different variants of the [MySelect] widget.
enum MySelectVariant {
  /// Single selection without a search field.
  primary,

  /// Single selection with a search field in the popup.
  search,

  /// Multiple selection without a search field.
  multiple,

  /// Multiple selection with a search field in the popup.
  multipleWithSearch,
}

/// Controls how the popover width is resolved.
/// Controls how the popover width is resolved.
enum MySelectPopupWidth {
  /// The popup is as wide as the trigger.
  matchTrigger,

  /// The popup is at least as wide as the trigger.
  minTrigger,
}

/// Delegate that lazily builds the selectable content of a [MySelect].
abstract class MySelectItemDelegate {
  /// Creates a [MySelectItemDelegate].
  const MySelectItemDelegate();

  /// A delegate without any items.
  static const empty = MySelectEmptyItemDelegate();

  /// Builds the item at [index], or returns null if there is none.
  Widget? build(BuildContext context, int index);

  /// The number of items, or null if it is unknown.
  int? get itemCount => null;

  /// Whether the items should be laid out shrink-wrapped.
  bool get preferShrinkWrap => false;

  /// The fixed main-axis extent of every item, or null when items size
  /// themselves.
  ///
  /// When given, the popup list lays items out more cheaply and can scroll
  /// straight to an item that is not built yet.
  double? get itemExtent => null;

  /// The index of the item that shows [value], or null when unknown.
  ///
  /// Used to scroll the selected option into view when the popup opens even
  /// though, in a lazily built list, it is not built yet.
  int? indexOf(Object? value) => null;
}

/// Delegate backed by an indexed widget builder.
///
/// Items are built lazily, only when they scroll into view, so prefer it to
/// [MySelectItemList] for long lists such as a country picker: rebuilding the
/// popup (for example on each search keystroke) then builds only the visible
/// options.
class MySelectItemBuilder extends MySelectItemDelegate {
  /// Creates a [MySelectItemBuilder] that builds items with [builder].
  ///
  /// [itemCount] bounds the number of items; when null the builder is called
  /// until it returns null. [indexOfValue] lets the popup scroll to the
  /// selected option before it is built; [itemExtent] and [shrinkWrap] tune
  /// the layout of the popup list.
  const MySelectItemBuilder({
    required this.builder,
    this.itemCount,
    this.itemExtent,
    this.indexOfValue,
    this.shrinkWrap = false,
  });

  /// Builds the item at the given index, or returns null if there is none.
  final Widget? Function(BuildContext context, int index) builder;

  @override
  final int? itemCount;

  @override
  final double? itemExtent;

  /// Returns the index of the item showing a value, or null (or a negative
  /// number) when no item shows it.
  final int? Function(Object? value)? indexOfValue;

  /// Whether the popup list shrink-wraps its items, so a short (for example
  /// filtered) list makes a short popup. Defaults to `false`.
  final bool shrinkWrap;

  @override
  bool get preferShrinkWrap => shrinkWrap;

  @override
  int? indexOf(Object? value) {
    final index = indexOfValue?.call(value);
    return index == null || index < 0 ? null : index;
  }

  @override
  Widget? build(BuildContext context, int index) {
    return builder(context, index);
  }
}

/// Delegate backed by a static list of widgets.
///
/// Every widget of the list is created up front, each time the delegate is
/// created; for long lists prefer [MySelectItemBuilder].
class MySelectItemList extends MySelectItemDelegate {
  /// Creates a [MySelectItemList] with the given [children].
  const MySelectItemList(this.children);

  /// The widgets to show, in order.
  final List<Widget> children;

  @override
  Widget build(BuildContext context, int index) {
    return children[index];
  }

  @override
  int get itemCount => children.length;

  @override
  int? indexOf(Object? value) {
    for (var i = 0; i < children.length; i++) {
      final child = children[i];
      if (child is MyOption && child.value == value) return i;
    }
    return null;
  }

  @override
  bool get preferShrinkWrap => true;
}

/// Empty delegate used when there are no options to render.
class MySelectEmptyItemDelegate extends MySelectItemDelegate {
  /// Creates a [MySelectEmptyItemDelegate].
  const MySelectEmptyItemDelegate();

  @override
  Widget? build(BuildContext context, int index) => null;

  @override
  int get itemCount => 0;

  @override
  bool get preferShrinkWrap => true;
}

class _MySelectScope<T> {
  const _MySelectScope({
    required this.controller,
    required this.onSelect,
    required this.ensureSelectedVisible,
    this.searchFocusNode,
  });

  final MySelectController<T> controller;
  final ValueChanged<T> onSelect;
  final bool ensureSelectedVisible;
  final FocusNode? searchFocusNode;
}

/// Lives as long as the popover of a select is open, so the selected option is
/// focused and scrolled into view only once per opening, not each time the
/// options are rebuilt (for example on every search keystroke).
class _MySelectOpenSession extends StatefulWidget {
  const _MySelectOpenSession({required this.child});

  final Widget child;

  @override
  State<_MySelectOpenSession> createState() => _MySelectOpenSessionState();
}

class _MySelectOpenSessionState extends State<_MySelectOpenSession> {
  bool _selectedShown = false;

  /// Whether the popup already tried to scroll an unbuilt selected option
  /// into view during this opening.
  bool _revealStarted = false;

  /// Returns true the first time it is called during this opening.
  bool claimSelectedVisible() {
    if (_selectedShown) return false;
    _selectedShown = true;
    return true;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

bool _setEquals<E>(Set<E> left, Set<E> right) {
  return left.length == right.length && left.containsAll(right);
}

Set<T> _initialSelectionFor<T>(MySelect<T> select) {
  return {
    if (select.initialValue is T) select.initialValue as T,
    ...select.initialValues,
  };
}

/// A customizable select dropdown widget with various variants and options.
///
/// It supports single and multiple selection, search functionality, and
/// extensive customization through various properties.
class MySelect<T> extends StatefulWidget {
  /// Creates a [MySelect] with the primary variant.
  const MySelect({
    this.selectedOptionBuilder,
    super.key,
    this.options,
    this.optionsBuilder,
    this.items,
    this.itemsBuilder,
    this.popoverController,
    this.semanticLabel,
    this.enabled = true,
    this.placeholder,
    this.placeholderStyle,
    this.initialValue,
    this.onChanged,
    this.focusNode,
    this.closeOnTapOutside = true,
    this.minWidth,
    this.maxWidth,
    this.maxHeight,
    this.decoration,
    this.trailing,
    this.padding,
    this.optionsPadding,
    this.showScrollToBottomChevron,
    this.showScrollToTopChevron,
    this.scrollController,
    this.anchor,
    this.shadows,
    this.filter,
    this.header,
    this.footer,
    this.closeOnSelect = true,
    this.allowDeselection = false,
    this.groupId,
    this.itemCount,
    this.shrinkWrap,
    this.controller,
    this.popoverReverseDuration,
    this.ensureSelectedVisible,
    this.popupWidth = MySelectPopupWidth.matchTrigger,
    this.loadingBuilder,
    this.emptyBuilder,
    this.errorBuilder,
  }) : variant = MySelectVariant.primary,
       initialValues = const {},
       onSearchChanged = null,
       searchDivider = null,
       searchPlaceholder = null,
       searchInputLeading = null,
       onMultipleChanged = null,
       searchPadding = null,
       search = null,
       searchController = null,
       clearSearchOnClose = false,
       searchFocusNode = null,
       onSearchSubmitted = null,
       selectedOptionsBuilder = null,
       selectedChipBuilder = null,
       assert(
         options != null ||
             optionsBuilder != null ||
             items != null ||
             itemsBuilder != null,
         'One of options, optionsBuilder, items, or itemsBuilder must be provided',
       );

  /// Creates a [MySelect] with the search variant.
  const MySelect.withSearch({
    this.selectedOptionBuilder,
    super.key,
    this.options,
    this.optionsBuilder,
    this.items,
    this.itemsBuilder,
    this.onSearchChanged,
    this.onChanged,
    this.popoverController,
    this.semanticLabel,
    this.searchDivider,
    this.searchInputLeading,
    this.searchPlaceholder,
    this.searchPadding,
    this.search,
    this.searchController,
    this.clearSearchOnClose,
    this.enabled = true,
    this.placeholder,
    this.placeholderStyle,
    this.initialValue,
    this.focusNode,
    this.closeOnTapOutside = true,
    this.minWidth,
    this.maxWidth,
    this.maxHeight,
    this.decoration,
    this.trailing,
    this.padding,
    this.optionsPadding,
    this.showScrollToBottomChevron,
    this.showScrollToTopChevron,
    this.scrollController,
    this.anchor,
    this.shadows,
    this.filter,
    this.header,
    this.footer,
    this.closeOnSelect = true,
    this.allowDeselection = false,
    this.groupId,
    this.itemCount,
    this.shrinkWrap,
    this.controller,
    this.popoverReverseDuration,
    this.ensureSelectedVisible,
    this.popupWidth = MySelectPopupWidth.matchTrigger,
    this.loadingBuilder,
    this.emptyBuilder,
    this.errorBuilder,
    this.searchFocusNode,
    this.onSearchSubmitted,
  }) : variant = MySelectVariant.search,
       selectedOptionsBuilder = null,
       selectedChipBuilder = null,
       onMultipleChanged = null,
       initialValues = const {},
       assert(
         options != null ||
             optionsBuilder != null ||
             items != null ||
             itemsBuilder != null,
         'One of options, optionsBuilder, items, or itemsBuilder must be provided',
       ),
       assert(
         search != null || onSearchChanged != null || itemsBuilder != null,
         'Provide search, onSearchChanged, or itemsBuilder when using a searchable select',
       );

  /// Creates a [MySelect] with the multiple select variant.
  const MySelect.multiple({
    this.selectedOptionsBuilder,
    super.key,
    this.options,
    this.optionsBuilder,
    this.items,
    this.itemsBuilder,
    this.popoverController,
    this.semanticLabel,
    this.enabled = true,
    this.placeholder,
    this.placeholderStyle,
    this.initialValues = const {},
    ValueChanged<Set<T>>? onChanged,
    this.focusNode,
    this.closeOnTapOutside = true,
    this.minWidth,
    this.maxWidth,
    this.maxHeight,
    this.decoration,
    this.trailing,
    this.padding,
    this.optionsPadding,
    this.showScrollToBottomChevron,
    this.showScrollToTopChevron,
    this.scrollController,
    this.anchor,
    this.shadows,
    this.filter,
    this.header,
    this.footer,
    this.allowDeselection = true,
    this.closeOnSelect = true,
    this.groupId,
    this.itemCount,
    this.shrinkWrap,
    this.controller,
    this.popoverReverseDuration,
    this.ensureSelectedVisible,
    this.popupWidth = MySelectPopupWidth.matchTrigger,
    this.loadingBuilder,
    this.emptyBuilder,
    this.errorBuilder,
    this.selectedChipBuilder,
  }) : variant = MySelectVariant.multiple,
       onSearchChanged = null,
       initialValue = null,
       selectedOptionBuilder = null,
       searchDivider = null,
       searchPlaceholder = null,
       searchInputLeading = null,
       searchPadding = null,
       search = null,
       searchController = null,
       clearSearchOnClose = false,
       onChanged = null,
       onMultipleChanged = onChanged,
       searchFocusNode = null,
       onSearchSubmitted = null,
       assert(
         options != null ||
             optionsBuilder != null ||
             items != null ||
             itemsBuilder != null,
         'One of options, optionsBuilder, items, or itemsBuilder must be provided',
       );

  /// Creates a [MySelect] with the multiple select and search variant.
  const MySelect.multipleWithSearch({
    this.selectedOptionsBuilder,
    super.key,
    this.options,
    this.optionsBuilder,
    this.items,
    this.itemsBuilder,
    this.onSearchChanged,
    ValueChanged<Set<T>>? onChanged,
    this.popoverController,
    this.semanticLabel,
    this.searchDivider,
    this.searchInputLeading,
    this.searchPlaceholder,
    this.searchPadding,
    this.search,
    this.searchController,
    this.clearSearchOnClose,
    this.enabled = true,
    this.placeholder,
    this.placeholderStyle,
    this.initialValues = const {},
    this.focusNode,
    this.closeOnTapOutside = true,
    this.minWidth,
    this.maxWidth,
    this.maxHeight,
    this.decoration,
    this.trailing,
    this.padding,
    this.optionsPadding,
    this.showScrollToBottomChevron,
    this.showScrollToTopChevron,
    this.scrollController,
    this.anchor,
    this.shadows,
    this.filter,
    this.header,
    this.footer,
    this.allowDeselection = true,
    this.closeOnSelect = true,
    this.groupId,
    this.itemCount,
    this.shrinkWrap,
    this.controller,
    this.popoverReverseDuration,
    this.ensureSelectedVisible,
    this.popupWidth = MySelectPopupWidth.matchTrigger,
    this.loadingBuilder,
    this.emptyBuilder,
    this.errorBuilder,
    this.selectedChipBuilder,
    this.searchFocusNode,
    this.onSearchSubmitted,
  }) : variant = MySelectVariant.multipleWithSearch,
       selectedOptionBuilder = null,
       onChanged = null,
       onMultipleChanged = onChanged,
       initialValue = null,
       assert(
         options != null ||
             optionsBuilder != null ||
             items != null ||
             itemsBuilder != null,
         'One of options, optionsBuilder, items, or itemsBuilder must be provided',
       ),
       assert(
         search != null || onSearchChanged != null || itemsBuilder != null,
         'Provide search, onSearchChanged, or itemsBuilder when using a searchable select',
       );

  /// Creates a [MySelect] with a raw variant, allowing full customization.
  const MySelect.raw({
    required this.variant,
    super.key,
    this.options,
    this.optionsBuilder,
    this.items,
    this.itemsBuilder,
    this.selectedOptionBuilder,
    this.selectedOptionsBuilder,
    this.popoverController,
    this.semanticLabel,
    this.onSearchChanged,
    this.searchDivider,
    this.searchInputLeading,
    this.searchPlaceholder,
    this.searchPadding,
    this.search,
    this.searchController,
    this.clearSearchOnClose,
    this.enabled = true,
    this.placeholder,
    this.placeholderStyle,
    this.initialValue,
    this.initialValues = const {},
    this.onChanged,
    this.onMultipleChanged,
    this.focusNode,
    this.closeOnTapOutside = true,
    this.minWidth,
    this.maxWidth,
    this.maxHeight,
    this.decoration,
    this.trailing,
    this.padding,
    this.optionsPadding,
    this.showScrollToBottomChevron,
    this.showScrollToTopChevron,
    this.scrollController,
    this.anchor,
    this.shadows,
    this.filter,
    this.header,
    this.footer,
    this.allowDeselection = false,
    this.closeOnSelect = true,
    this.groupId,
    this.itemCount,
    this.shrinkWrap,
    this.controller,
    this.popoverReverseDuration,
    this.ensureSelectedVisible,
    this.popupWidth = MySelectPopupWidth.matchTrigger,
    this.loadingBuilder,
    this.emptyBuilder,
    this.errorBuilder,
    this.selectedChipBuilder,
    this.searchFocusNode,
    this.onSearchSubmitted,
  }) : assert(
         variant == MySelectVariant.primary ||
             variant == MySelectVariant.multiple ||
             search != null ||
             onSearchChanged != null ||
             itemsBuilder != null,
         'Provide search, onSearchChanged, or itemsBuilder when using a searchable select',
       ),
       assert(
         options != null ||
             optionsBuilder != null ||
             items != null ||
             itemsBuilder != null,
         'One of options, optionsBuilder, items, or itemsBuilder must be provided',
       ),
       assert(
         ((variant == MySelectVariant.primary ||
                     variant == MySelectVariant.search) &&
                 selectedOptionBuilder != null &&
                 selectedOptionsBuilder == null &&
                 selectedChipBuilder == null) ||
             ((variant == MySelectVariant.multiple ||
                     variant == MySelectVariant.multipleWithSearch) &&
                 selectedOptionBuilder == null),
         '''Use selectedOptionBuilder for single-select variants. Multi-select variants use selectedOptionsBuilder, selectedChipBuilder, or the default chip renderer.''',
       );

  /// {@template MySelect.controller}
  /// The controller of the [MySelect].
  /// {@endtemplate}
  final MySelectController<T>? controller;

  /// {@template MySelect.onChanged}
  /// The callback that is called when the value of the [MySelect] changes.
  ///
  /// This is used for single selection [MySelect] variants.
  /// {@endtemplate}
  final ValueChanged<T?>? onChanged;

  /// {@template MySelect.onMultipleChanged}
  /// The callback that is called when the values of the [MySelect] changes.
  /// Called only the variant is [MySelect.multiple].
  /// {@endtemplate}
  final ValueChanged<Set<T>>? onMultipleChanged;

  /// {@template MySelect.allowDeselection}
  /// Whether the [MySelect] allows deselection, defaults to
  /// `false`.
  /// {@endtemplate}
  final bool allowDeselection;

  /// {@template MySelect.enabled}
  /// Whether the [MySelect] is enabled.
  ///
  /// When disabled, the select cannot be interacted with and visually appears
  /// disabled. Defaults to `true`.
  /// {@endtemplate}
  final bool enabled;

  /// {@template MySelect.initialValue}
  /// The initially selected value for single select [MySelect] variants.
  ///
  /// Defaults to `null`.
  /// {@endtemplate}
  final T? initialValue;

  /// {@template MySelect.initialValues}
  /// The initial values of the [MySelect], defaults to `[]`.
  /// {@endtemplate}
  final Set<T> initialValues;

  /// {@template MySelect.placeholder}
  /// The widget to display as a placeholder when no option is selected.
  ///
  /// Typically a [Text] widget prompting the user to make a selection.
  /// {@endtemplate}
  final Widget? placeholder;

  /// {@template MySelect.placeholderStyle}
  /// The text style to apply by default to the placeholder widget.
  /// If the placeholder contains a [Text] widget, this style will be merged
  /// with its existing style. Defaults to the muted foreground colour, like
  /// [MyInput]'s placeholder.
  /// {@endtemplate}
  final TextStyle? placeholderStyle;

  /// {@template MySelect.selectedOptionBuilder}
  /// Builder function for rendering the currently selected option in single
  /// select [MySelect] variants.
  ///
  /// This function is called with the current [BuildContext] and the selected
  /// value of type `T`.
  /// {@endtemplate}
  final MySelectedOptionBuilder<T>? selectedOptionBuilder;

  /// {@template MySelect.selectedOptionsBuilder}
  /// Builder function for rendering the currently selected options in multiple
  /// select [MySelect] variants.
  ///
  /// This function is called with the current [BuildContext] and a list of
  /// selected values of type `T`.
  /// {@endtemplate}
  final MySelectedOptionBuilder<List<T>>? selectedOptionsBuilder;

  /// Builder used for individual selected chips in multi-select variants.
  ///
  /// When [selectedOptionsBuilder] is not provided, [MySelect] renders the
  /// selected values as a wrapping list of chips. This builder can customize
  /// each chip while still receiving a removal callback when deselection is
  /// allowed.
  final MySelectedChipBuilder<T>? selectedChipBuilder;

  /// {@template MySelect.options}
  /// An iterable of widgets representing the selectable options.
  ///
  /// Use this for a small, static set of options. For larger or dynamic lists,
  /// consider using [optionsBuilder] for better performance.
  ///
  /// Each widget in this iterable should typically be a [MyOption] widget.
  /// {@endtemplate}
  final Iterable<Widget>? options;

  /// {@template MySelect.optionsBuilder}
  /// A builder function for creating options widgets on demand.
  ///
  /// This is efficient for large or dynamically generated lists of options, as
  /// it only builds options that are currently visible.
  ///
  /// The builder is called with the [BuildContext] and the index of the option
  /// to build. It should return a widget, typically a [MyOption].
  /// {@endtemplate}
  final Widget? Function(BuildContext, int)? optionsBuilder;

  /// Delegate that provides the popup items for [MySelect].
  final MySelectItemDelegate? items;

  /// Builder used to resolve popup items, including async and searchable data.
  final MySelectItemsBuilder<T>? itemsBuilder;

  /// Widget shown when the popup has no items to display.
  final WidgetBuilder? emptyBuilder;

  /// Widget shown while an async [itemsBuilder] request is in progress.
  final WidgetBuilder? loadingBuilder;

  /// Widget shown when an async [itemsBuilder] request fails.
  final MySelectErrorBuilder? errorBuilder;

  /// {@template MySelect.focusNode}
  /// The focus node to control the focus state of the [MySelect].
  ///
  /// If null, a default [FocusNode] will be created internally.
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@template MySelect.closeOnTapOutside}
  /// Whether to close the select popover when tapping outside of it.
  ///
  /// Defaults to `true`.
  /// {@endtemplate}
  final bool closeOnTapOutside;

  /// {@template MySelect.minWidth}
  /// The minimum width of the select input and popover.
  ///
  /// Defaults to `max(kDefaultSelectMinWidth, constraints.minWidth)`.
  /// The actual minimum width will be the maximum of this value and the
  /// intrinsic minimum width of the widget.
  /// {@endtemplate}
  final double? minWidth;

  /// {@template MySelect.maxWidth}
  /// The maximum width of the select input and popover.
  ///
  /// Defaults to `double.infinity`.
  /// {@endtemplate}
  final double? maxWidth;

  /// {@template MySelect.maxHeight}
  /// The maximum height of the select popover.
  ///
  /// Defaults to `kDefaultSelectMaxHeight`.
  /// {@endtemplate}
  final double? maxHeight;

  /// {@template MySelect.decoration}
  /// The visual decoration of the select input.
  ///
  /// Uses [MyDecoration] to define borders, colors, and more.
  /// {@endtemplate}
  final MyDecoration? decoration;

  /// {@template MySelect.trailing}
  /// The widget to display at the end of the select input, typically an icon.
  ///
  /// Defaults to a chevron-down icon.
  /// {@endtemplate}
  final Widget? trailing;

  /// {@template MySelect.padding}
  /// The padding around the content of the select input.
  ///
  /// Defaults to `EdgeInsets.symmetric(horizontal: 12, vertical: 8)`.
  /// {@endtemplate}
  final EdgeInsetsGeometry? padding;

  /// {@template MySelect.optionsPadding}
  /// The padding around the options within the popover.
  ///
  /// Defaults to `EdgeInsets.all(4)`.
  /// {@endtemplate}
  final EdgeInsetsGeometry? optionsPadding;

  /// {@template MySelect.showScrollToTopChevron}
  /// Whether to display a chevron icon at the top of the popover when
  /// scrollable. Defaults to `true`.
  /// {@endtemplate}
  final bool? showScrollToTopChevron;

  /// {@template MySelect.showScrollToBottomChevron}
  /// Whether to display a chevron icon at the bottom of the popover when
  /// scrollable. Defaults to `true`.
  /// {@endtemplate}
  final bool? showScrollToBottomChevron;

  /// {@template MySelect.scrollController}
  /// The scroll controller for the options list in the popover.
  ///
  /// If null, a default [ScrollController] will be created internally.
  /// {@endtemplate}
  final ScrollController? scrollController;

  /// {@template MySelect.anchor}
  /// The anchor configuration for positioning the popover relative to the
  /// select input.
  ///
  /// Defaults to `MyAnchorAuto(offset: Offset(0, 4))`
  /// {@endtemplate}
  final MyAnchorBase? anchor;

  /// {@template MySelect.variant}
  /// The variant of the [MySelect] widget, determining its behavior and
  /// appearance.
  ///
  /// See [MySelectVariant] for available variants.
  /// Defaults to [MySelectVariant.primary] for the default constructor.
  /// {@endtemplate}
  final MySelectVariant variant;

  /// {@template MySelect.onSearchChanged}
  /// Callback function invoked when the search query changes in search-enabled
  /// [MySelect] variants.
  ///
  /// Provides the current search string as an argument.
  /// {@endtemplate}
  final ValueChanged<String>? onSearchChanged;

  /// {@template MySelect.searchDivider}
  /// Widget to display as a divider between the search input and the options
  /// list
  /// in search-enabled [MySelect] variants.
  ///
  /// Defaults to a Divider with height 1.
  /// {@endtemplate}
  final Widget? searchDivider;

  /// {@template MySelect.searchInputLeading}
  /// Widget to display at the leading edge of the search input field.
  ///
  /// Typically an icon, like a search icon.
  /// {@endtemplate}
  final Widget? searchInputLeading;

  /// {@template MySelect.searchPlaceholder}
  /// Placeholder text to display in the search input field when no query is
  /// entered.
  /// {@endtemplate}
  final String? searchPlaceholder;

  /// {@template MySelect.searchPadding}
  /// Padding around the default search input field.
  ///
  /// Defaults to `EdgeInsets.all(12)`.
  /// {@endtemplate}
  final EdgeInsetsGeometry? searchPadding;

  /// {@template MySelect.search}
  /// A completely customizable search input widget.
  ///
  /// If provided, this widget will be used instead of the default [MyInput]
  /// for search functionality.
  /// {@endtemplate}
  final Widget? search;

  /// Controls the default search field.
  final TextEditingController? searchController;

  /// {@template MySelect.clearSearchOnClose}
  /// Whether to clear the search input when the popover is closed.
  ///
  /// Defaults to `true`. Can be overridden by `MyThemeData.selectTheme`.
  /// {@endtemplate}
  final bool? clearSearchOnClose;

  /// The shadows applied to the popup.
  ///
  /// When null, the default shadows of [MyPopover] are used.
  final List<BoxShadow>? shadows;

  /// The image filter applied behind the popup, for example a blur.
  ///
  /// When null, the value from the popover theme is used.
  final ImageFilter? filter;

  /// {@template MySelect.popoverController}
  /// Controller for managing the visibility and behavior of the popover.
  ///
  /// If null, a default [MyPopoverController] is created internally.
  /// {@endtemplate}
  final MyPopoverController? popoverController;

  /// {@template MySelect.semanticLabel}
  /// The label read by screen readers for the trigger, such as the name of
  /// the field.
  ///
  /// The trigger is announced as a button that is expanded while the options
  /// are open, followed by the selected value (or the placeholder). Each
  /// option is announced as selected or not.
  /// {@endtemplate}
  final String? semanticLabel;

  /// {@template MySelect.header}
  /// Widget to display at the top of the popover, above the options list.
  ///
  /// Useful for titles or additional information.
  /// {@endtemplate}
  final Widget? header;

  /// {@template MySelect.footer}
  /// Widget to display at the bottom of the popover, below the options list.
  ///
  /// Useful for actions or additional information.
  /// {@endtemplate}
  final Widget? footer;

  /// {@template MySelect.closeOnSelect}
  /// Whether to automatically close the popover when an option is selected.
  ///
  /// Defaults to `true`.
  /// {@endtemplate}
  final bool closeOnSelect;

  /// {@template MySelect.groupId}
  /// Group ID for the popover, used for managing popover visibility in groups.
  ///
  /// See [MyPopover.groupId] for more details.
  /// {@endtemplate}
  final Object? groupId;

  /// {@template MySelect.itemCount}
  /// The number of items to display when using [optionsBuilder].
  ///
  /// Required when using [optionsBuilder] to determine the scrollable extent.
  /// {@endtemplate}
  final int? itemCount;

  /// {@template MySelect.shrinkWrap}
  /// Whether the options list should shrink-wrap its content.
  ///
  /// Defaults to the active item delegate preference.
  /// {@endtemplate}
  final bool? shrinkWrap;

  /// {@template MySelect.popoverReverseDuration}
  /// The duration of the popover's exit animation.
  ///
  /// Defaults to [Duration.zero ].
  /// {@endtemplate}
  final Duration? popoverReverseDuration;

  /// {@template MySelect.ensureSelectedVisible}
  /// Whether to automatically scroll the options list to ensure the selected
  /// option is visible when the popover opens.
  /// Defaults to true if the variant is [MySelectVariant.primary] or
  /// [MySelectVariant.search], false otherwise.
  /// {@endtemplate}
  final bool? ensureSelectedVisible;

  /// {@template MySelect.searchFocusNode}
  /// Focus node for the search input field in search-enabled variants.
  /// If null, a default [FocusNode] will be created internally.
  /// {@endtemplate}
  final FocusNode? searchFocusNode;

  /// Controls how the popup width is resolved.
  final MySelectPopupWidth popupWidth;

  /// {@template MySelect.onSearchSubmitted}
  /// Callback function invoked when the search query is submitted in
  /// search-enabled
  /// [MySelect] variants.
  /// Provides the current search string as an argument.
  /// {@endtemplate}
  final ValueChanged<String>? onSearchSubmitted;

  @override
  MySelectState<T> createState() => MySelectState();
}

/// The state of a [MySelect].
///
/// Exposes the effective controllers and focus nodes (the ones passed to the
/// widget, or internally owned ones) and the selection operations.
class MySelectState<T> extends State<MySelect<T>> {
  FocusNode? _internalFocusNode;
  FocusNode? _internalSearchFocusNode;
  TextEditingController? _internalSearchController;
  MySelectController<T>? _controller;
  MyPopoverController? _popoverController;
  ScrollController? _scrollController;

  /// Whether the scroll-to-bottom chevron is currently shown.
  final showScrollToBottom = ValueNotifier(false);

  /// Whether the scroll-to-top chevron is currently shown.
  final showScrollToTop = ValueNotifier(false);

  /// The text of the search field, updated only when the text changes, so
  /// cursor or selection moves do not rebuild or refetch the items.
  final _searchText = ValueNotifier<String>('');
  final _triggerKey = GlobalKey();

  /// Whether the popup list is being auto-scrolled towards the top.
  ///
  /// Set while the pointer is over the scroll-to-top chevron; see
  /// [animateToTop].
  bool shouldAnimateToTop = false;

  /// Whether the popup list is being auto-scrolled towards the bottom.
  ///
  /// Set while the pointer is over the scroll-to-bottom chevron; see
  /// [animateToBottom].
  bool shouldAnimateToBottom = false;

  /// The effective selection controller: the widget's own or an internal one.
  MySelectController<T> get controller => widget.controller ?? _controller!;

  /// The effective popover controller: the widget's own or an internal one.
  MyPopoverController get popoverController =>
      widget.popoverController ??
      (_popoverController ??= MyPopoverController());

  /// The effective scroll controller of the popup list.
  ScrollController get scrollController =>
      widget.scrollController ?? _scrollController!;

  /// The effective focus node of the trigger.
  FocusNode get focusNode => widget.focusNode ?? _internalFocusNode!;

  /// The effective focus node of the search field.
  FocusNode get searchFocusNode =>
      widget.searchFocusNode ?? (_internalSearchFocusNode ??= FocusNode());

  /// The effective controller of the search field.
  TextEditingController get searchController =>
      widget.searchController ??
      (_internalSearchController ??= TextEditingController());

  /// Whether the popup contains a search field.
  bool get hasSearch =>
      widget.variant == MySelectVariant.search ||
      widget.variant == MySelectVariant.multipleWithSearch;

  /// Whether more than one value can be selected.
  bool get isMultiSelection =>
      widget.variant == MySelectVariant.multiple ||
      widget.variant == MySelectVariant.multipleWithSearch;

  /// Whether the popup scrolls so that the selected value is visible when
  /// it opens.
  ///
  /// Defaults to true for single selection variants and false for multiple
  /// selection variants.
  bool get ensureSelectedVisible =>
      widget.ensureSelectedVisible ??
      (widget.variant == MySelectVariant.primary ||
          widget.variant == MySelectVariant.search);

  @override
  void initState() {
    super.initState();
    _ensureOwnedObjects();
    _attachScrollController(scrollController);
    if (hasSearch) {
      _searchText.value = searchController.text;
      _attachSearchController(searchController);
      _attachPopoverController(popoverController);
    }
    _scheduleScrollIndicatorsUpdate();
  }

  @override
  void didUpdateWidget(covariant MySelect<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldHasSearch =
        oldWidget.variant == MySelectVariant.search ||
        oldWidget.variant == MySelectVariant.multipleWithSearch;
    final oldScrollController = oldWidget.scrollController ?? _scrollController;
    final oldPopoverController =
        oldWidget.popoverController ?? _popoverController;
    final oldSearchController =
        oldWidget.searchController ?? _internalSearchController;

    if (oldScrollController != null &&
        oldScrollController != scrollController) {
      _detachScrollController(oldScrollController);
    }

    if (oldHasSearch && oldSearchController != null) {
      if (!hasSearch || oldSearchController != searchController) {
        _detachSearchController(oldSearchController);
      }
    }

    if (oldHasSearch && oldPopoverController != null) {
      if (!hasSearch || oldPopoverController != popoverController) {
        _detachPopoverController(oldPopoverController);
      }
    }

    if (oldWidget.controller != widget.controller) {
      final previousSelection =
          oldWidget.controller?.value.toSet() ?? _controller?.value.toSet();
      if (widget.controller == null) {
        _controller = MySelectController<T>(
          initialValue: previousSelection ?? _initialSelectionFor(widget),
        );
      } else {
        _controller?.dispose();
        _controller = null;
      }
    }

    if (oldWidget.focusNode != widget.focusNode) {
      if (oldWidget.focusNode == null && widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      } else if (oldWidget.focusNode != null && widget.focusNode == null) {
        _internalFocusNode = FocusNode();
      }
    }

    if (oldWidget.scrollController != widget.scrollController) {
      if (widget.scrollController == null) {
        _scrollController ??= ScrollController();
      } else {
        _scrollController?.dispose();
        _scrollController = null;
      }
    }

    if (oldWidget.popoverController != widget.popoverController &&
        widget.popoverController != null) {
      _popoverController?.dispose();
      _popoverController = null;
    }

    if (oldHasSearch != hasSearch ||
        oldWidget.searchFocusNode != widget.searchFocusNode) {
      if (!hasSearch || widget.searchFocusNode != null) {
        _internalSearchFocusNode?.dispose();
        _internalSearchFocusNode = null;
      } else {
        _internalSearchFocusNode ??= FocusNode();
      }
    }

    if (oldHasSearch != hasSearch ||
        oldWidget.searchController != widget.searchController) {
      if (!hasSearch || widget.searchController != null) {
        _internalSearchController?.dispose();
        _internalSearchController = null;
      } else {
        _internalSearchController ??= TextEditingController();
      }
    }

    if (widget.controller == null &&
        (widget.initialValue != oldWidget.initialValue ||
            !_setEquals(widget.initialValues, oldWidget.initialValues))) {
      final nextSelection = _initialSelectionFor(widget);
      if (!_setEquals(controller.value, nextSelection)) {
        controller.value = nextSelection;
      }
    }

    _ensureOwnedObjects();
    _attachScrollController(scrollController);
    if (hasSearch) {
      _attachSearchController(searchController);
      _attachPopoverController(popoverController);
    }
    _scheduleScrollIndicatorsUpdate();
  }

  @override
  void dispose() {
    _detachScrollController(scrollController);
    if (hasSearch) {
      _detachSearchController(searchController);
      _detachPopoverController(popoverController);
    }
    _internalSearchFocusNode?.dispose();
    _internalSearchController?.dispose();
    _popoverController?.dispose();
    _internalFocusNode?.dispose();
    _scrollController?.dispose();
    _controller?.dispose();
    showScrollToBottom.dispose();
    showScrollToTop.dispose();
    _searchText.dispose();
    super.dispose();
  }

  void _ensureOwnedObjects() {
    if (widget.controller == null) {
      _controller ??= MySelectController<T>(
        initialValue: _initialSelectionFor(widget),
      );
    }
    if (widget.scrollController == null) {
      _scrollController ??= ScrollController();
    }
    if (widget.focusNode == null) {
      _internalFocusNode ??= FocusNode();
    }
    if (hasSearch && widget.searchFocusNode == null) {
      _internalSearchFocusNode ??= FocusNode();
    }
    if (hasSearch && widget.searchController == null) {
      _internalSearchController ??= TextEditingController();
    }
  }

  void _attachScrollController(ScrollController controller) {
    controller
      ..removeListener(_handleScrollChanged)
      ..addListener(_handleScrollChanged);
  }

  void _detachScrollController(ScrollController controller) {
    controller.removeListener(_handleScrollChanged);
  }

  void _attachPopoverController(MyPopoverController controller) {
    controller
      ..removeListener(_handlePopoverToggle)
      ..addListener(_handlePopoverToggle);
  }

  void _detachPopoverController(MyPopoverController controller) {
    controller.removeListener(_handlePopoverToggle);
  }

  void _attachSearchController(TextEditingController controller) {
    controller
      ..removeListener(_handleSearchTextChanged)
      ..addListener(_handleSearchTextChanged);
  }

  void _detachSearchController(TextEditingController controller) {
    controller.removeListener(_handleSearchTextChanged);
  }

  void _handleScrollChanged() {
    _updateScrollIndicators();
  }

  void _handleSearchTextChanged() {
    final text = searchController.text;
    // The controller also notifies for cursor and selection changes.
    if (text == _searchText.value) return;
    _searchText.value = text;
    widget.onSearchChanged?.call(text);
    if (scrollController.hasClients) {
      scrollController.jumpTo(0);
    }
    _scheduleScrollIndicatorsUpdate();
  }

  void _handlePopoverToggle() {
    if (popoverController.isOpen) {
      _scheduleScrollIndicatorsUpdate();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !hasSearch) return;
        searchFocusNode.requestFocus();
      });
      return;
    }

    final shouldClearSearch = widget.clearSearchOnClose ?? true;
    if (hasSearch && shouldClearSearch && searchController.text.isNotEmpty) {
      searchController.clear();
    }
  }

  void _scheduleScrollIndicatorsUpdate() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _updateScrollIndicators();
    });
  }

  void _updateScrollIndicators() {
    if (!scrollController.hasClients) {
      _setScrollIndicators(showTop: false, showBottom: false);
      return;
    }

    final position = scrollController.position;
    _setScrollIndicators(
      showTop: scrollController.offset > 0,
      showBottom: scrollController.offset < position.maxScrollExtent,
    );
  }

  void _clearScrollIndicators() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _setScrollIndicators(showTop: false, showBottom: false);
    });
  }

  void _setScrollIndicators({required bool showTop, required bool showBottom}) {
    if (showScrollToTop.value != showTop) {
      showScrollToTop.value = showTop;
    }
    if (showScrollToBottom.value != showBottom) {
      showScrollToBottom.value = showBottom;
    }
  }

  double _resolveTriggerWidth(double fallbackWidth) {
    final renderObject = _triggerKey.currentContext?.findRenderObject();
    final renderBox = renderObject is RenderBox ? renderObject : null;
    final width = renderBox?.size.width;
    if (width == null || width <= 0) {
      return fallbackWidth;
    }

    final minimum = max(fallbackWidth, width);
    final maximum = widget.maxWidth;
    if (maximum != null && maximum.isFinite) {
      return minimum.clamp(fallbackWidth, maximum);
    }
    return minimum;
  }

  /// Scrolls the popup list towards the top for as long as
  /// [shouldAnimateToTop] stays true and the list is not at the top.
  Future<void> animateToTop() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    while (shouldAnimateToTop && scrollController.hasClients) {
      shouldAnimateToTop = scrollController.offset > 0;
      await scrollController.animateTo(
        max(scrollController.offset - 30, 0),
        duration: const Duration(milliseconds: 20),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  /// Scrolls the popup list towards the bottom for as long as
  /// [shouldAnimateToBottom] stays true and the list is not at the bottom.
  Future<void> animateToBottom() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    while (shouldAnimateToBottom && scrollController.hasClients) {
      shouldAnimateToBottom =
          scrollController.offset < scrollController.position.maxScrollExtent;
      await scrollController.animateTo(
        min(
          scrollController.offset + 30,
          scrollController.position.maxScrollExtent,
        ),
        duration: const Duration(milliseconds: 20),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  /// Selects [value].
  ///
  /// In single selection the previous selection is replaced. If
  /// `allowDeselection` is true and [value] is already selected, it is
  /// deselected instead. Updates the controller, notifies `onChanged` or
  /// `onMultipleChanged` when the selection changed, and closes the popup if
  /// `closeOnSelect` is true.
  void select(T value) {
    final previousSelection = controller.value.toSet();
    final nextSelection = previousSelection.toSet();

    if (!isMultiSelection) {
      nextSelection.clear();
    }

    if (widget.allowDeselection && previousSelection.contains(value)) {
      nextSelection.remove(value);
    } else {
      nextSelection.add(value);
    }

    if (_setEquals(previousSelection, nextSelection)) {
      if (widget.closeOnSelect) {
        popoverController.hide();
        focusNode.requestFocus();
      }
      return;
    }

    controller.value = nextSelection;

    if (widget.closeOnSelect) {
      popoverController.hide();
      focusNode.requestFocus();
    }

    if (isMultiSelection) {
      widget.onMultipleChanged?.call(nextSelection);
    } else {
      widget.onChanged?.call(nextSelection.firstOrNull);
    }
  }

  /// Removes [value] from the selection.
  ///
  /// Does nothing unless this is a multiple selection that allows deselection
  /// and [value] is currently selected. Notifies `onMultipleChanged`.
  void deselect(T value) {
    if (!isMultiSelection ||
        !widget.allowDeselection ||
        !controller.value.contains(value)) {
      return;
    }

    final nextSelection = controller.value.toSet()..remove(value);
    controller.value = nextSelection;
    widget.onMultipleChanged?.call(nextSelection);
  }

  Widget _buildDefaultSelectedChip(
    BuildContext context,
    T value,
    VoidCallback? onRemoved,
  ) {
    return MyTag(
      '$value',
      size: MyTagSize.small,
      needCloseIcon: onRemoved != null,
      onCloseTap: onRemoved,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildSelectedChips(BuildContext context, List<T> values) {
    final onRemoved = widget.enabled && widget.allowDeselection
        ? deselect
        : null;

    return Wrap(
      spacing: kDefaultSelectChipSpacing,
      runSpacing: kDefaultSelectChipSpacing,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final value in values)
          widget.selectedChipBuilder?.call(
                context,
                value,
                onRemoved == null ? null : () => onRemoved(value),
              ) ??
              _buildDefaultSelectedChip(
                context,
                value,
                onRemoved == null ? null : () => onRemoved(value),
              ),
      ],
    );
  }

  FutureOr<MySelectItemDelegate?> _resolveItems(
    BuildContext context,
    String? searchQuery,
  ) {
    final normalizedSearch = searchQuery == null || searchQuery.isEmpty
        ? null
        : searchQuery;

    if (widget.itemsBuilder != null) {
      return widget.itemsBuilder!(context, normalizedSearch);
    }
    if (widget.items != null) {
      return widget.items;
    }
    if (widget.options != null) {
      return MySelectItemList(widget.options!.toList(growable: false));
    }
    if (widget.optionsBuilder != null) {
      return MySelectItemBuilder(
        builder: widget.optionsBuilder!,
        itemCount: widget.itemCount,
      );
    }
    return MySelectItemDelegate.empty;
  }

  Widget _buildDefaultLoading(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: MyLoader(
          size: MyLoaderSize.small,
          options: MyLoaderOptions(strokeWidth: 2),
        ),
      ),
    );
  }

  Widget _buildDefaultEmpty(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
      child: Text(
        MyTranslations.of(context).noOptions,
        textAlign: TextAlign.center,
        style: context.textTheme.bodyMedium.copyWith(
          color: context.colorScheme.popoverForeground,
        ),
      ),
    );
  }

  Widget _buildDefaultError(
    BuildContext context,
    Object error,
    StackTrace? stackTrace,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
      child: Text(
        error.toString(),
        textAlign: TextAlign.center,
        style: context.textTheme.bodyMedium.copyWith(
          color: context.colorScheme.destructive,
        ),
      ),
    );
  }

  Widget _buildItemsList(
    BuildContext context,
    MySelectItemDelegate? delegate,
    EdgeInsetsGeometry optionsPadding,
  ) {
    final effectiveDelegate = delegate ?? MySelectItemDelegate.empty;
    final itemCount = effectiveDelegate.itemCount;
    final hasItems = itemCount == null || itemCount > 0;

    if (!hasItems) {
      _clearScrollIndicators();
      return widget.emptyBuilder?.call(context) ?? _buildDefaultEmpty(context);
    }

    _scheduleScrollIndicatorsUpdate();
    _revealSelected(context, effectiveDelegate, optionsPadding);
    return ListView.builder(
      padding: optionsPadding,
      controller: scrollController,
      itemCount: itemCount,
      itemExtent: effectiveDelegate.itemExtent,
      shrinkWrap: widget.shrinkWrap ?? effectiveDelegate.preferShrinkWrap,
      itemBuilder: effectiveDelegate.build,
    );
  }

  /// How many frames the popup may take to bring an unbuilt selected option
  /// into the built range when item extents are estimated.
  static const _maxRevealAttempts = 3;

  /// Scrolls the selected option into view when it is not built (it lies
  /// beyond the visible part of a lazily built list), once per opening.
  ///
  /// The list jumps to the option's estimated offset; once built, the option
  /// itself scrolls precisely into view (see [MyOption]).
  void _revealSelected(
    BuildContext context,
    MySelectItemDelegate delegate,
    EdgeInsetsGeometry optionsPadding,
  ) {
    if (!ensureSelectedVisible) return;
    final session = context
        .findAncestorStateOfType<_MySelectOpenSessionState>();
    if (session == null || session._revealStarted) return;
    int? index;
    for (final value in controller.value) {
      index = delegate.indexOf(value);
      if (index != null) break;
    }
    if (index == null) return;
    session._revealStarted = true;
    final leading = optionsPadding
        .resolve(Directionality.maybeOf(context) ?? TextDirection.ltr)
        .top;
    void attempt(int count) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // The option was built and scrolled itself into view, or the popup
        // closed.
        if (!mounted || !session.mounted || session._selectedShown) return;
        if (!scrollController.hasClients) return;
        final position = scrollController.position;
        final itemCount = delegate.itemCount;
        final extent =
            delegate.itemExtent ??
            (itemCount == null || itemCount == 0
                ? null
                : (position.maxScrollExtent + position.viewportDimension) /
                      itemCount);
        if (extent == null) return;
        position.jumpTo(
          (leading + index! * extent).clamp(
            position.minScrollExtent,
            position.maxScrollExtent,
          ),
        );
        if (count + 1 < _maxRevealAttempts) attempt(count + 1);
      });
    }

    attempt(0);
  }

  Widget _buildResolvedItems(
    BuildContext context,
    EdgeInsetsGeometry optionsPadding,
  ) {
    final searchQuery = hasSearch ? searchController.text : null;
    final resolvedItems = _resolveItems(context, searchQuery);

    if (resolvedItems is Future<MySelectItemDelegate?>) {
      return FutureBuilder<MySelectItemDelegate?>(
        key: ValueKey(resolvedItems),
        future: resolvedItems,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            _clearScrollIndicators();
            return widget.loadingBuilder?.call(context) ??
                _buildDefaultLoading(context);
          }
          if (snapshot.hasError) {
            _clearScrollIndicators();
            return widget.errorBuilder?.call(
                  context,
                  snapshot.error!,
                  snapshot.stackTrace,
                ) ??
                _buildDefaultError(
                  context,
                  snapshot.error!,
                  snapshot.stackTrace,
                );
          }
          return _buildItemsList(context, snapshot.data, optionsPadding);
        },
      );
    }

    return _buildItemsList(context, resolvedItems, optionsPadding);
  }

  Widget? _buildSearch(BuildContext context, MyThemeData theme) {
    if (!hasSearch) return null;

    final leading =
        widget.searchInputLeading ??
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 8),
          child: Icon(
            LucideIcons.search,
            size: 16,
            color: theme.colorScheme.popoverForeground,
          ),
        );

    final searchField =
        widget.search ??
        MyInput(
          controller: searchController,
          focusNode: searchFocusNode,
          leading: leading,
          placeholder: widget.searchPlaceholder,
          decoration: MyDecoration.none,
          onSubmitted: widget.onSearchSubmitted,
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        searchField,
        widget.searchDivider ?? const MyDivider(margin: EdgeInsets.zero),
      ],
    );
  }

  /// Announces the trigger as one button that reports whether the options
  /// are expanded; the selected value or placeholder is merged into it.
  Widget _buildTriggerSemantics(
    MyPopoverController popoverController,
    Widget trigger,
  ) {
    return ListenableBuilder(
      listenable: popoverController,
      builder: (context, child) => Semantics(
        container: true,
        button: true,
        enabled: widget.enabled,
        expanded: popoverController.isOpen,
        label: widget.semanticLabel,
        child: child,
      ),
      child: trigger,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = MyTheme.of(context);

    final effectiveDecoration = MyDecoration(
      border: MyBorder.all(
        radius: MyBorderRadius.medium,
        color: context.colorScheme.input,
        width: 1,
      ),
    ).merge(widget.decoration);

    final decorationHorizontalPadding =
        (effectiveDecoration.border?.padding?.horizontal ?? 0.0) +
        (effectiveDecoration.secondaryBorder?.padding?.horizontal ?? 0.0);

    final effectivePadding =
        widget.padding ??
        const EdgeInsets.symmetric(horizontal: 12, vertical: 8);

    final effectiveShowScrollToTopChevron =
        widget.showScrollToTopChevron ?? true;

    final effectiveShowScrollToBottomChevron =
        widget.showScrollToBottomChevron ?? true;

    final effectivePopoverReverseDuration =
        widget.popoverReverseDuration ?? Duration.zero;

    final effectiveAnchor =
        widget.anchor ?? const MyAnchorAuto(offset: Offset(0, 4));

    final effectiveShadows = widget.shadows;
    final effectiveFilter = widget.filter;
    final effectiveMinWidth = widget.minWidth ?? kDefaultSelectMinWidth;
    final effectiveMaxWidth = widget.maxWidth ?? double.infinity;
    final effectiveMaxHeight = widget.maxHeight ?? kDefaultSelectMaxHeight;
    final effectiveOptionsPadding =
        widget.optionsPadding ?? const EdgeInsets.all(4);
    final isMultiSelect = isMultiSelection;

    final effectiveText = ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final Widget result;
        final TextStyle resultDefaultTextStyle;

        if (controller.value.isNotEmpty) {
          resultDefaultTextStyle = context.textTheme.bodyMedium.copyWith(
            color: theme.colorScheme.foreground,
          );
          switch (isMultiSelect) {
            case true:
              final values = controller.value.toList(growable: false);
              result =
                  widget.selectedOptionsBuilder?.call(context, values) ??
                  _buildSelectedChips(context, values);
            case false:
              result =
                  widget.selectedOptionBuilder?.call(
                    context,
                    controller.value.first,
                  ) ??
                  Text('${controller.value.first}');
          }
        } else {
          assert(
            widget.placeholder != null,
            'placeholder must not be null when value is null',
          );
          resultDefaultTextStyle =
              widget.placeholderStyle ??
              // Muted, like MyInput's placeholder, so it doesn't read as a
              // chosen value.
              context.textTheme.bodyMedium.copyWith(
                color: theme.colorScheme.mutedForeground,
              );
          result = widget.placeholder!;
        }
        return DefaultTextStyle(style: resultDefaultTextStyle, child: result);
      },
    );

    final effectiveTrailing =
        widget.trailing ??
        Icon(
          LucideIcons.chevronDown,
          size: 16,
          color: theme.colorScheme.popoverForeground.withValues(alpha: .5),
        );

    final search = _buildSearch(context, theme);

    return ListenableBuilder(
      listenable: hasSearch ? searchFocusNode : focusNode,
      builder: (context, child) {
        final shortcutsEnabled = !hasSearch || !searchFocusNode.hasFocus;
        return CallbackShortcuts(
          bindings: shortcutsEnabled
              ? {
                  const SingleActivator(LogicalKeyboardKey.enter):
                      popoverController.toggle,
                  const SingleActivator(LogicalKeyboardKey.space):
                      popoverController.toggle,
                  const SingleActivator(LogicalKeyboardKey.escape):
                      popoverController.hide,
                }
              : const {},
          child: child!,
        );
      },
      child: FocusTraversalGroup(
        policy: WidgetOrderTraversalPolicy(),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final calculatedMinWidth =
                max(effectiveMinWidth, constraints.minWidth) -
                decorationHorizontalPadding;

            final triggerWidth = _resolveTriggerWidth(calculatedMinWidth);
            final popupMinWidth =
                widget.popupWidth == MySelectPopupWidth.matchTrigger
                ? triggerWidth
                : max(calculatedMinWidth, triggerWidth);
            final popupMaxWidth =
                widget.popupWidth == MySelectPopupWidth.matchTrigger
                ? popupMinWidth
                : effectiveMaxWidth;

            final fieldConstraints = BoxConstraints(
              minWidth: calculatedMinWidth,
              maxWidth: effectiveMaxWidth,
            );

            final popupConstraints = BoxConstraints(
              minWidth: popupMinWidth,
              maxWidth: popupMaxWidth,
              maxHeight: effectiveMaxHeight,
            );

            final popupChildConstraints = BoxConstraints(
              minWidth: popupMinWidth,
              maxWidth: popupMaxWidth,
            );

            final Widget trigger = _buildTriggerSemantics(
              popoverController,
              MyDisabled(
                disabled: !widget.enabled,
                // Greyscale alone is invisible on neutral colours; fade too.
                child: Opacity(
                  opacity: widget.enabled ? 1 : 0.5,
                  child: MyFocusable(
                    params: MyFocusableParams(
                      canRequestFocus: widget.enabled,
                      focusNode: focusNode,
                    ),
                    builder: (context, focused, child) {
                      return MyDecorator(
                        focused: focused,
                        decoration: effectiveDecoration,
                        child: child,
                      );
                    },
                    child: MyGestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        FocusScope.of(context).unfocus();
                        popoverController.toggle();
                      },
                      child: ConstrainedBox(
                        key: _triggerKey,
                        constraints: fieldConstraints,
                        child: Padding(
                          padding: effectivePadding,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(child: effectiveText),
                              effectiveTrailing,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );

            final scrollToTopChild = effectiveShowScrollToTopChevron
                ? ValueListenableBuilder(
                    valueListenable: showScrollToTop,
                    builder: (context, show, child) {
                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: show
                            ? MouseRegion(
                                onEnter: (_) {
                                  shouldAnimateToTop = true;
                                  unawaited(animateToTop());
                                },
                                onExit: (_) => shouldAnimateToTop = false,
                                child: SizedBox(
                                  width: popupMinWidth,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                    ),
                                    child: Icon(
                                      LucideIcons.chevronUp,
                                      size: 16,
                                      color:
                                          theme.colorScheme.popoverForeground,
                                    ),
                                  ),
                                ),
                              )
                            : const SizedBox(),
                      );
                    },
                  )
                : null;

            final scrollToBottomChild = effectiveShowScrollToBottomChevron
                ? ValueListenableBuilder(
                    valueListenable: showScrollToBottom,
                    builder: (context, show, child) {
                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: show
                            ? MouseRegion(
                                onEnter: (_) {
                                  shouldAnimateToBottom = true;
                                  unawaited(animateToBottom());
                                },
                                onExit: (_) => shouldAnimateToBottom = false,
                                child: SizedBox(
                                  width: popupMinWidth,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                    ),
                                    child: Icon(
                                      LucideIcons.chevronDown,
                                      size: 16,
                                      color:
                                          theme.colorScheme.popoverForeground,
                                    ),
                                  ),
                                ),
                              )
                            : const SizedBox(),
                      );
                    },
                  )
                : null;

            return MyProvider<_MySelectScope<T>>(
              data: _MySelectScope<T>(
                controller: controller,
                onSelect: select,
                ensureSelectedVisible: ensureSelectedVisible,
                searchFocusNode: hasSearch ? searchFocusNode : null,
              ),
              child: MyPopover(
                groupId: widget.groupId,
                padding: EdgeInsets.zero,
                controller: popoverController,
                anchor: effectiveAnchor,
                closeOnTapOutside: widget.closeOnTapOutside,
                reverseDuration: effectivePopoverReverseDuration,
                shadows: effectiveShadows,
                filter: effectiveFilter,
                popover: (_) {
                  final items = hasSearch
                      ? ListenableBuilder(
                          listenable: _searchText,
                          builder: (context, child) {
                            return _buildResolvedItems(
                              context,
                              effectiveOptionsPadding,
                            );
                          },
                        )
                      // A Builder, so the items are built below the open
                      // session (see _revealSelected).
                      : Builder(
                          builder: (context) => _buildResolvedItems(
                            context,
                            effectiveOptionsPadding,
                          ),
                        );

                  return _MySelectOpenSession(
                    child: ConstrainedBox(
                      constraints: popupConstraints,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (search != null)
                            ConstrainedBox(
                              constraints: popupChildConstraints,
                              child: search,
                            ),
                          if (widget.header != null)
                            ConstrainedBox(
                              constraints: popupChildConstraints,
                              child: widget.header,
                            ),
                          ?scrollToTopChild,
                          Flexible(
                            child: ConstrainedBox(
                              constraints: popupChildConstraints,
                              child: items,
                            ),
                          ),
                          ?scrollToBottomChild,
                          if (widget.footer != null)
                            ConstrainedBox(
                              constraints: popupChildConstraints,
                              child: widget.footer,
                            ),
                        ],
                      ),
                    ),
                  );
                },
                child: trigger,
              ),
            );
          },
        ),
      ),
    );
  }
}

/// An option of a [MySelect] popup.
///
/// It shows [child], highlights on hover or focus and, when its [value] is
/// the selected one, shows [selectedIcon] and the selected styling. Selecting
/// it (by tap or the enter key) selects [value] in the enclosing [MySelect].
class MyOption<T> extends StatefulWidget {
  /// Creates a [MyOption] for [value] that shows [child].
  const MyOption({
    required this.value,
    required this.child,
    super.key,
    this.hoveredBackgroundColor,
    this.padding,
    this.selectedIcon,
    this.radius,
    this.direction,
    this.backgroundColor,
    this.selectedBackgroundColor,
    this.textStyle,
    this.selectedTextStyle,
  });

  /// The value of the [MyOption], it must be unique above the options.
  final T value;

  /// The child widget.
  final Widget child;

  /// The background color of the [MyOption] when hovered, defaults to
  /// `MyThemeData.accent`.
  final Color? hoveredBackgroundColor;

  /// The padding of the [MyOption], defaults to
  /// `EdgeInsets.symmetric(horizontal: 8, vertical: 6)`
  final EdgeInsetsGeometry? padding;

  /// The icon of the [MyOption] when selected.
  final Widget? selectedIcon;

  /// The radius of the [MyOption], defaults to `MyThemeData.radius`.
  final BorderRadius? radius;

  /// The background color of the [MyOption], defaults to
  /// `MyThemeData.optionTheme.backgroundColor`.
  final Color? backgroundColor;

  /// The background color of the [MyOption] when selected, defaults to
  /// `MyThemeData.optionTheme.selectedBackgroundColor`.
  final Color? selectedBackgroundColor;

  /// The text style of the [MyOption], defaults to
  /// `MyThemeData.optionTheme.textStyle`.
  final TextStyle? textStyle;

  /// The text style of the [MyOption] when selected, defaults to
  /// `MyThemeData.optionTheme.selectedTextStyle`.
  final TextStyle? selectedTextStyle;

  /// {@template MyOption.direction}
  /// The direction of the ambient.
  /// {@endtemplate}
  final TextDirection? direction;

  @override
  State<MyOption<T>> createState() => _MyOptionState<T>();
}

class _MyOptionState<T> extends State<MyOption<T>> {
  final hovered = ValueNotifier(false);
  final focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    focusNode.addListener(_onFocusChange);

    final inherited = context.readMy<_MySelectScope<T>>();
    final selected = inherited.controller.value.contains(widget.value);
    final session = context
        .findAncestorStateOfType<_MySelectOpenSessionState>();
    if (selected &&
        inherited.ensureSelectedVisible &&
        (session?.claimSelectedVisible() ?? true)) {
      // With a search field, typing goes there: only scroll the selected
      // option into view, do not take focus away from the search.
      if (inherited.searchFocusNode == null) focusNode.requestFocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(
          Scrollable.maybeOf(context)?.position
              .ensureVisible(context.findRenderObject()!),
        );
      });
    }
  }

  @override
  void dispose() {
    focusNode
      ..removeListener(_onFocusChange)
      ..dispose();
    hovered.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    hovered.value = focusNode.hasFocus;
  }

  @override
  Widget build(BuildContext context) {
    final theme = MyTheme.of(context);
    final inheritedSelect = context.readMy<_MySelectScope<T>>();

    final effectiveHoveredBackgroundColor =
        widget.hoveredBackgroundColor ?? theme.colorScheme.accent;

    final effectivePadding =
        widget.padding ??
        const EdgeInsets.symmetric(horizontal: 8, vertical: 6);

    final effectiveTextStyle =
        widget.textStyle ??
        context.textTheme.bodyMedium.copyWith(
          color: theme.colorScheme.popoverForeground,
        );

    final effectiveSelectedTextStyle =
        widget.selectedTextStyle ??
        context.textTheme.bodyMedium.copyWith(
          color: theme.colorScheme.popoverForeground,
        );

    final effectiveSelectedBackgroundColor = widget.selectedBackgroundColor;

    final effectiveBackgroundColor = widget.backgroundColor;

    final effectiveRadius = widget.radius ?? MyBorderRadius.small;

    void select() => inheritedSelect.onSelect(widget.value);

    final option = CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter): select,
        const SingleActivator(LogicalKeyboardKey.space): select,
      },
      child: Focus(
        focusNode: focusNode,
        child: MyGestureDetector(
          behavior: HitTestBehavior.opaque,
          onHover: (value) {
            hovered.value = value;
          },
          onTap: () => inheritedSelect.onSelect(widget.value),
          child: ListenableBuilder(
            listenable: inheritedSelect.controller,
            builder: (context, child) {
              final selected = inheritedSelect.controller.value.contains(
                widget.value,
              );
              final effectiveSelectedIcon = Visibility.maintain(
                visible: selected,
                child:
                    widget.selectedIcon ??
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: Icon(
                        LucideIcons.check,
                        size: 16,
                        color: theme.colorScheme.popoverForeground,
                      ),
                    ),
              );

              return ValueListenableBuilder<bool>(
                valueListenable: hovered,
                builder: (context, hovered, child) {
                  final resolvedBackgroundColor = hovered
                      ? effectiveHoveredBackgroundColor
                      : selected
                      ? effectiveSelectedBackgroundColor
                      : effectiveBackgroundColor;

                  return Container(
                    padding: effectivePadding,
                    decoration: BoxDecoration(
                      color: resolvedBackgroundColor,
                      borderRadius: effectiveRadius,
                    ),
                    child: child,
                  );
                },
                child: Row(
                  textDirection: widget.direction,
                  children: [
                    effectiveSelectedIcon,
                    Expanded(
                      child: DefaultTextStyle(
                        style: selected
                            ? effectiveSelectedTextStyle
                            : effectiveTextStyle,
                        child: widget.child,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );

    // One node per option: a button that reports whether it is selected.
    return ListenableBuilder(
      listenable: inheritedSelect.controller,
      builder: (context, child) => Semantics(
        container: true,
        button: true,
        selected: inheritedSelect.controller.value.contains(widget.value),
        child: child,
      ),
      child: option,
    );
  }
}
