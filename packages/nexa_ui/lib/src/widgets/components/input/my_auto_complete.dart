import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../../common/my_decoration.dart';
import '../../common/my_gesture_detector.dart';
import '../../common/portal.dart';
import '../popover/popover.dart';
import 'my_input.dart';

/// Maps a selected suggestion to the text that is inserted into the input.
typedef MyAutoCompleteCompleter = String Function(String suggestion);

/// Returns whether [option] should be offered for the current [query].
typedef MyAutoCompleteFilter = bool Function(String option, String query);

/// Builds the row for a suggestion.
///
/// [highlighted] is true for the row focused with the keyboard or the pointer.
typedef MyAutoCompleteItemBuilder = Widget Function(
  BuildContext context,
  String suggestion,
  bool highlighted,
);

String _identityCompleter(String suggestion) => suggestion;

bool _containsFilter(String option, String query) {
  return option.toLowerCase().contains(query.toLowerCase());
}

bool _isWhitespace(String value) => RegExp(r'\s').hasMatch(value);

/// Returns the active selection or the whitespace-delimited word at the caret.
TextRange? currentWordRange(TextEditingValue value) {
  final selection = value.selection;
  if (!selection.isValid) return null;
  if (!selection.isCollapsed) {
    return TextRange(start: selection.start, end: selection.end);
  }

  final text = value.text;
  final caret = selection.extentOffset;
  if (caret < 0 || caret > text.length) return null;

  var start = caret;
  while (start > 0 && !_isWhitespace(text.substring(start - 1, start))) {
    start--;
  }

  var end = caret;
  while (end < text.length && !_isWhitespace(text.substring(end, end + 1))) {
    end++;
  }

  return TextRange(start: start, end: end);
}

/// Adds autocomplete helpers to [TextEditingController].
extension MyAutoCompleteTextEditingController on TextEditingController {
  /// The selected text or whitespace-delimited word around the caret.
  String? get currentWord {
    final range = currentWordRange(value);
    if (range == null || range.isCollapsed) return null;
    return text.substring(range.start, range.end);
  }
}

/// How an accepted suggestion is applied to the input text.
///
/// [append] inserts it at the selection (or at the end if there is none),
/// [replaceWord] replaces the selection or the word at the caret, and
/// [replaceAll] replaces the whole text.
enum MyAutoCompleteMode {
  /// Inserts the suggestion at the selection, or at the end of the text.
  append,

  /// Replaces the selection, or the word at the caret.
  replaceWord,

  /// Replaces the whole text.
  replaceAll,
}

/// An [Intent] that asks a text input to apply an autocomplete suggestion.
///
/// [MyInput] handles it by editing its controller.
class MyAutoCompleteIntent extends Intent {
  /// Creates an intent that applies [suggestion] according to [mode].
  const MyAutoCompleteIntent(this.suggestion, this.mode);

  /// The text to insert.
  final String suggestion;

  /// How [suggestion] is applied to the current text.
  final MyAutoCompleteMode mode;
}

/// Adds autocomplete suggestions to a compatible text input child.
///
/// [MyInput] handles [MyAutoCompleteIntent] automatically. When [controller]
/// is supplied, it must be the same controller used by the child.
class MyAutoComplete extends StatefulWidget {
  /// Creates an autocomplete that shows the given [suggestions].
  ///
  /// The list is expected to be already filtered. Use [MyAutoComplete.filtered]
  /// to filter a list of options by the text being typed.
  const MyAutoComplete({
    required this.suggestions,
    required this.child,
    super.key,
    this.controller,
    this.mode = MyAutoCompleteMode.replaceWord,
    this.completer = _identityCompleter,
    this.onSelected,
    this.popoverConstraints = const BoxConstraints(maxHeight: 300),
    this.matchInputWidth = true,
    this.anchor = const MyAnchorAuto(offset: Offset(0, 4)),
    this.popoverPadding = const EdgeInsets.all(4),
    this.popoverDecoration,
    this.shadows,
    this.filter,
    this.reverseDuration,
    this.itemBuilder,
    this.optionPadding = const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    this.highlightedBackgroundColor,
    this.closeOnTapOutside = true,
    this.scrollController,
  }) : options = const [],
       _usesInternalFiltering = false,
       suggestionFilter = null;

  /// Creates an autocomplete that filters [options] by the word at the caret of
  /// [controller].
  ///
  /// Options are filtered with [suggestionFilter], which defaults to a case-
  /// insensitive substring match. No suggestions are shown while the current
  /// word is empty.
  MyAutoComplete.filtered({
    required this.options,
    required this.controller,
    required this.child,
    super.key,
    this.suggestionFilter,
    this.mode = MyAutoCompleteMode.replaceWord,
    this.completer = _identityCompleter,
    this.onSelected,
    this.popoverConstraints = const BoxConstraints(maxHeight: 300),
    this.matchInputWidth = true,
    this.anchor = const MyAnchorAuto(offset: Offset(0, 4)),
    this.popoverPadding = const EdgeInsets.all(4),
    this.popoverDecoration,
    this.shadows,
    this.filter,
    this.reverseDuration,
    this.itemBuilder,
    this.optionPadding = const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    this.highlightedBackgroundColor,
    this.closeOnTapOutside = true,
    this.scrollController,
  }) : assert(controller != null),
       assert(
         child is! MyInput || child.controller == controller,
         'MyAutoComplete.filtered and its MyInput child must use the same '
         'TextEditingController.',
       ),
       suggestions = const [],
       _usesInternalFiltering = true;

  /// Externally filtered suggestions displayed by the default constructor.
  final List<String> suggestions;

  /// Complete local option list used by [MyAutoComplete.filtered].
  final List<String> options;

  /// Controller observed for edits and built-in filtering.
  final TextEditingController? controller;

  /// The text input that suggestions are attached to, for example a [MyInput].
  final Widget child;

  /// Decides whether an option matches the current word.
  ///
  /// Only used by [MyAutoComplete.filtered]; defaults to a case-insensitive
  /// substring match.
  final MyAutoCompleteFilter? suggestionFilter;

  /// How an accepted suggestion is applied to the text. Defaults to
  /// [MyAutoCompleteMode.replaceWord].
  final MyAutoCompleteMode mode;

  /// Converts the accepted suggestion into the text to insert.
  ///
  /// Defaults to inserting the suggestion unchanged.
  final MyAutoCompleteCompleter completer;

  /// Called with the original suggestion when one is accepted.
  final ValueChanged<String>? onSelected;

  /// The constraints of the suggestion popover.
  ///
  /// Defaults to a maximum height of 300. When [matchInputWidth] is true the
  /// width is also fixed to that of the input.
  final BoxConstraints popoverConstraints;

  /// Whether the popover is as wide as the input. Defaults to true.
  final bool matchInputWidth;

  /// Where the popover is anchored relative to the input.
  ///
  /// Defaults to an automatically chosen side with a 4 pixel vertical offset.
  final MyAnchorBase anchor;

  /// The padding around the list of suggestions inside the popover. Defaults to
  /// 4 on all sides.
  final EdgeInsetsGeometry popoverPadding;

  /// The decoration of the popover, or null for the popover default.
  final MyDecoration? popoverDecoration;

  /// The shadows of the popover, or null for the popover default.
  final List<BoxShadow>? shadows;

  /// An image filter applied behind the popover, or null for none.
  final ImageFilter? filter;

  /// The duration of the popover's closing animation, or null for the popover
  /// default.
  final Duration? reverseDuration;

  /// Builds a custom row for each suggestion.
  ///
  /// If null, a text row is used.
  final MyAutoCompleteItemBuilder? itemBuilder;

  /// The padding of the default suggestion row. Defaults to 8 horizontally and
  /// 6 vertically.
  final EdgeInsetsGeometry optionPadding;

  /// The background of the highlighted default row, or null to use the theme's
  /// accent color.
  final Color? highlightedBackgroundColor;

  /// Whether tapping outside the popover closes it. Defaults to true.
  final bool closeOnTapOutside;

  /// The controller of the suggestions list, or null to use an internal one.
  ///
  /// Use it to read or drive the scroll position of the popover.
  final ScrollController? scrollController;
  final bool _usesInternalFiltering;

  static var _debugKeyHandlerCount = 0;

  /// How many [MyAutoComplete]s currently have a global
  /// [HardwareKeyboard] handler registered.
  ///
  /// An instance registers one only while its input has focus and its
  /// suggestions are open, so this is at most 1 in a typical app.
  @visibleForTesting
  static int get debugKeyHandlerCount => _debugKeyHandlerCount;

  @override
  State<MyAutoComplete> createState() => _MyAutoCompleteState();
}

class _MyAutoCompleteState extends State<MyAutoComplete> {
  final MyPopoverController _popoverController = MyPopoverController();

  /// Reports when focus enters or leaves the input below this widget,
  /// without taking focus itself. Replaces a global FocusManager listener
  /// that walked the ancestors of the focused element on every focus change
  /// for every instance.
  final _focusWithin = FocusNode(
    debugLabel: 'MyAutoComplete',
    canRequestFocus: false,
    skipTraversal: true,
  );
  var _keyHandlerAttached = false;
  final Map<(int, String), GlobalKey> _itemKeys = {};
  ScrollController? _scrollController;
  late List<String> _visibleSuggestions;
  var _highlightedIndex = -1;
  var _hasFocus = false;
  var _suppressControllerReopen = false;
  var _suppressSuggestionReopen = false;

  ScrollController get _effectiveScrollController =>
      widget.scrollController ?? (_scrollController ??= ScrollController());

  @override
  void initState() {
    super.initState();
    _visibleSuggestions = _resolveSuggestions();
    widget.controller?.addListener(_handleControllerChanged);
    _popoverController.addListener(_handlePopoverChanged);
    // The input may already have focus (autofocus) before the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _handleFocusChanged(_focusWithin.hasFocus);
    });
  }

  @override
  void didUpdateWidget(covariant MyAutoComplete oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_handleControllerChanged);
      widget.controller?.addListener(_handleControllerChanged);
    }
    if (oldWidget.scrollController != widget.scrollController) {
      _scrollController?.dispose();
      _scrollController = null;
    }

    final allowOpen = !_suppressSuggestionReopen;
    _suppressSuggestionReopen = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refreshSuggestions(allowOpen: allowOpen);
    });
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_handleControllerChanged);
    _detachKeyHandler();
    _focusWithin.dispose();
    _popoverController
      ..removeListener(_handlePopoverChanged)
      ..dispose();
    _scrollController?.dispose();
    super.dispose();
  }

  List<String> _resolveSuggestions() {
    if (!widget._usesInternalFiltering) {
      return List<String>.of(widget.suggestions);
    }

    final query = widget.controller?.currentWord;
    if (query == null || query.isEmpty) return const [];
    final suggestionFilter = widget.suggestionFilter ?? _containsFilter;
    return widget.options
        .where((option) => suggestionFilter(option, query))
        .toList(growable: false);
  }

  void _handleControllerChanged() {
    final allowOpen = !_suppressControllerReopen;
    _suppressControllerReopen = false;
    _refreshSuggestions(allowOpen: allowOpen);
  }

  void _handlePopoverChanged() {
    _syncKeyHandler();
    if (mounted) setState(() {});
  }

  /// Keeps the global key handler registered only while the input has focus
  /// and the suggestions are open: the only time it handles keys.
  void _syncKeyHandler() {
    if (mounted && _hasFocus && _popoverController.isOpen) {
      if (_keyHandlerAttached) return;
      _keyHandlerAttached = true;
      MyAutoComplete._debugKeyHandlerCount++;
      HardwareKeyboard.instance.addHandler(_handleKeyEvent);
    } else {
      _detachKeyHandler();
    }
  }

  void _detachKeyHandler() {
    if (!_keyHandlerAttached) return;
    _keyHandlerAttached = false;
    MyAutoComplete._debugKeyHandlerCount--;
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
  }

  void _refreshSuggestions({required bool allowOpen}) {
    final next = _resolveSuggestions();
    if (!listEquals(next, _visibleSuggestions)) {
      setState(() {
        _visibleSuggestions = next;
        _highlightedIndex = -1;
        _itemKeys.clear();
      });
    }
    _syncPopover(allowOpen: allowOpen);
  }

  void _syncPopover({required bool allowOpen}) {
    final shouldOpen = _hasFocus && _visibleSuggestions.isNotEmpty;
    if (!shouldOpen) {
      _popoverController.hide();
    } else if (allowOpen) {
      _popoverController.show();
    }
  }

  void _handleFocusChanged(bool focused) {
    if (_hasFocus == focused) return;
    setState(() => _hasFocus = focused);
    if (focused) {
      _refreshSuggestions(allowOpen: true);
    } else {
      _popoverController.hide();
    }
    _syncKeyHandler();
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent || !_hasFocus || !_popoverController.isOpen) {
      return false;
    }

    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      _navigate(1);
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      _navigate(-1);
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      _popoverController.hide();
      return true;
    }
    if (_highlightedIndex != -1 &&
        (event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.tab)) {
      _select(_highlightedIndex);
      return true;
    }
    return false;
  }

  void _navigate(int direction) {
    if (_visibleSuggestions.isEmpty) return;
    if (!_popoverController.isOpen) {
      _popoverController.show();
    }
    setState(() {
      if (_highlightedIndex == -1) {
        _highlightedIndex = direction > 0 ? 0 : _visibleSuggestions.length - 1;
      } else {
        _highlightedIndex =
            (_highlightedIndex + direction) % _visibleSuggestions.length;
      }
    });
    _scrollToHighlightedItem();
  }

  void _scrollToHighlightedItem() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _highlightedIndex < 0) return;
      final controller = _effectiveScrollController;
      if (!controller.hasClients) return;

      final itemContext =
          _itemKeys[(_highlightedIndex, _visibleSuggestions[_highlightedIndex])]
              ?.currentContext;
      if (itemContext != null) {
        unawaited(
          Scrollable.ensureVisible(
            itemContext,
            duration: const Duration(milliseconds: 80),
          ),
        );
        return;
      }

      final maxScrollExtent = controller.position.maxScrollExtent;
      final fraction = _visibleSuggestions.length == 1
          ? 0.0
          : _highlightedIndex / (_visibleSuggestions.length - 1);
      controller.jumpTo(maxScrollExtent * fraction);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final builtContext =
            _itemKeys[(
                  _highlightedIndex,
                  _visibleSuggestions[_highlightedIndex],
                )]
                ?.currentContext;
        if (builtContext != null) {
          unawaited(
            Scrollable.ensureVisible(
              builtContext,
              duration: const Duration(milliseconds: 80),
            ),
          );
        }
      });
    });
  }

  void _select(int index) {
    if (index < 0 || index >= _visibleSuggestions.length) return;
    final suggestion = _visibleSuggestions[index];
    final completedSuggestion = widget.completer(suggestion);
    _suppressControllerReopen = true;
    _suppressSuggestionReopen = true;
    _popoverController.hide();

    final focusedContext = FocusManager.instance.primaryFocus?.context;
    if (focusedContext != null) {
      Actions.maybeInvoke(
        focusedContext,
        MyAutoCompleteIntent(completedSuggestion, widget.mode),
      );
    }
    widget.onSelected?.call(suggestion);
  }

  BoxConstraints _resolvedPopoverConstraints(BoxConstraints fieldConstraints) {
    if (!widget.matchInputWidth || !fieldConstraints.hasBoundedWidth) {
      return widget.popoverConstraints;
    }
    final width = widget.popoverConstraints.constrainWidth(
      fieldConstraints.maxWidth,
    );
    return widget.popoverConstraints.copyWith(minWidth: width, maxWidth: width);
  }

  Widget _buildDefaultItem(
    BuildContext context,
    String suggestion,
    bool highlighted,
  ) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      padding: widget.optionPadding,
      decoration: BoxDecoration(
        color: highlighted
            ? widget.highlightedBackgroundColor ?? context.colorScheme.accent
            : null,
        borderRadius: MyBorderRadius.small,
      ),
      child: Text(
        suggestion,
        textAlign: .start,
        style: context.textTheme.bodyMedium.copyWith(
          color: context.colorScheme.popoverForeground,
        ),
      ),
    );
  }

  Widget _buildPopover(BuildContext context, BoxConstraints constraints) {
    return TextFieldTapRegion(
      key: const ValueKey<String>('my_auto_complete.popover'),
      child: ConstrainedBox(
        constraints: _resolvedPopoverConstraints(constraints),
        child: Padding(
          padding: widget.popoverPadding,
          child: ListView.builder(
            controller: _effectiveScrollController,
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            itemCount: _visibleSuggestions.length,
            itemBuilder: (context, index) {
              final suggestion = _visibleSuggestions[index];
              final highlighted = index == _highlightedIndex;
              return _MyAutoCompleteItem(
                key: _itemKeys.putIfAbsent(
                  (index, suggestion),
                  () => GlobalKey(
                    debugLabel: 'my_auto_complete.$index.$suggestion',
                  ),
                ),
                highlighted: highlighted,
                onHover: () {
                  if (_highlightedIndex != index) {
                    setState(() => _highlightedIndex = index);
                  }
                },
                onSelected: () => _select(index),
                child:
                    widget.itemBuilder?.call(
                      context,
                      suggestion,
                      highlighted,
                    ) ??
                    _buildDefaultItem(context, suggestion, highlighted),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return MyPopover(
          controller: _popoverController,
          requestFocusOnOpen: false,
          closeOnTapOutside: widget.closeOnTapOutside,
          anchor: widget.anchor,
          padding: EdgeInsets.zero,
          decoration: widget.popoverDecoration,
          shadows: widget.shadows,
          filter: widget.filter,
          reverseDuration: widget.reverseDuration,
          popover: (context) => _buildPopover(context, constraints),
          child: Focus(
            focusNode: _focusWithin,
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onFocusChange: _handleFocusChanged,
            child: widget.child,
          ),
        );
      },
    );
  }
}

class _MyAutoCompleteItem extends StatefulWidget {
  const _MyAutoCompleteItem({
    required this.highlighted,
    required this.onHover,
    required this.onSelected,
    required this.child,
    super.key,
  });

  final bool highlighted;
  final VoidCallback onHover;
  final VoidCallback onSelected;
  final Widget child;

  @override
  State<_MyAutoCompleteItem> createState() => _MyAutoCompleteItemState();
}

class _MyAutoCompleteItemState extends State<_MyAutoCompleteItem> {
  @override
  void didUpdateWidget(covariant _MyAutoCompleteItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.highlighted && widget.highlighted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(Scrollable.ensureVisible(context));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: widget.highlighted,
      onTap: widget.onSelected,
      child: MyGestureDetector(
        behavior: HitTestBehavior.opaque,
        onHover: (hovered) {
          if (hovered) widget.onHover();
        },
        onTap: widget.onSelected,
        child: widget.child,
      ),
    );
  }
}
