import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import './my_indexes_anchor.dart';
import './my_indexes_list.dart';
import './sticky_header/sticky_header_widget.dart';

export 'my_indexes_anchor.dart';
export 'my_indexes_list.dart';
export 'sticky_header/sticky_header_widget.dart'
    hide DefaultStickyHeaderController;

/// A scrolling list divided into sections with sticky headers and a side
/// strip of index letters.
///
/// Tapping or dragging on the strip scrolls to the matching section.
///
/// ```dart
/// MyIndexes(
///   indexList: const ['A', 'B', 'C'],
///   builder: (context, index) => Text('Items for $index'),
/// )
/// ```
class MyIndexes extends StatefulWidget {
  /// Creates a [MyIndexes] list.
  const MyIndexes({
    required this.builder,
    super.key,
    this.indexList,
    this.indexListMaxHeight = 0.8,
    this.sticky = true,
    this.stickyOffset = 0,
    this.capsuleTheme = false,
    this.reverse = false,
    this.scrollController,
    this.onChange,
    this.onSelect,
    this.anchorBuilder,
    this.indexBuilder,
  });

  /// Index character list. If not passed, the default is A-Z
  final List<String>? indexList;

  /// Maximum height of the index list (percentage of parent container height, default 0.8)
  final double? indexListMaxHeight;

  /// Whether the section headers stick to the top while scrolling.
  ///
  /// Defaults to `true`.
  final bool? sticky;

  /// The distance from the top at which sticky headers pin, defaults to 0.
  final double? stickyOffset;

  /// Whether the headers are drawn as rounded capsules, defaults to `false`.
  final bool? capsuleTheme;

  /// Whether the list scrolls in reverse, defaults to `false`.
  final bool? reverse;

  /// The controller of the list.
  ///
  /// When `null`, the widget creates and owns one.
  final ScrollController? scrollController;

  /// Called with the active index when it changes, whether by scrolling or by
  /// selecting it in the index strip.
  final void Function(String index)? onChange;

  /// Called with the index the user selects in the index strip.
  final void Function(String index)? onSelect;

  /// Builds the content of the section for an index.
  final Widget? Function(BuildContext context, String index) builder;

  /// Builds a custom section header.
  ///
  /// Receives the index and whether the header is the active one. When it
  /// returns `null`, the default header is used.
  final Widget? Function(
    BuildContext context,
    String index,
    bool isPinnedToTop,
  )?
  anchorBuilder;

  /// Builds a custom entry of the index strip.
  ///
  /// Receives the index and whether it is the active one.
  final Widget Function(BuildContext context, String index, bool isActive)?
  indexBuilder;

  @override
  State<MyIndexes> createState() => _MyIndexesState();
}

class _MyIndexesState extends State<MyIndexes> {
  late List<String> _indexList;
  late ValueNotifier<String> _activeIndex;
  late ScrollController _scrollController;
  ScrollController? _ownedScrollController;
  final _anchorKeys = <String, BuildContext>{};
  final _contentKeys = <String, BuildContext>{};
  var _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _indexList = widget.indexList ?? _azList();
    _activeIndex = ValueNotifier(_indexList.elementAtOrNull(0) ?? '');
    _scrollController = widget.scrollController ?? _createScrollController();
  }

  ScrollController _createScrollController() =>
      _ownedScrollController = ScrollController();

  @override
  void didUpdateWidget(MyIndexes oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Compare by value: a parent rebuilding with an equal, non-const list must
    // not reset the active index.
    if (!listEquals(widget.indexList, oldWidget.indexList)) {
      _indexList = widget.indexList ?? _azList();
      if (!_indexList.contains(_activeIndex.value)) {
        _activeIndex.value = _indexList.elementAtOrNull(0) ?? '';
      }
    }
    if (widget.scrollController != oldWidget.scrollController) {
      // Only dispose the controller this state created, never the caller's.
      _ownedScrollController?.dispose();
      _ownedScrollController = null;
      _scrollController = widget.scrollController ?? _createScrollController();
    }
  }

  @override
  void dispose() {
    _ownedScrollController?.dispose();
    _activeIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CustomScrollView(
          controller: _scrollController,
          reverse: widget.reverse ?? false,
          slivers: _slivers(),
        ),
        MyIndexesList(
          indexList: _indexList,
          activeIndex: _activeIndex,
          onSelect: (newIndex, oldIndex) {
            widget.onSelect?.call(newIndex);
            widget.onChange?.call(newIndex);
            _scrollToTarget(newIndex, oldIndex);
          },
          indexListMaxHeight: widget.indexListMaxHeight ?? 0.8,
          indexBuilder: widget.indexBuilder,
        ),
      ],
    );
  }

  List<Widget> _slivers() {
    final capsuleTheme = widget.capsuleTheme ?? false;
    final stickyOffset = widget.stickyOffset ?? 0;
    _anchorKeys.clear();
    _contentKeys.clear();
    return _indexList.map((index) {
      if (!capsuleTheme) return _sliver(index, false, stickyOffset);
      // The capsule theme offsets the active section, so that section follows
      // the active index as it changes.
      return ValueListenableBuilder<String>(
        valueListenable: _activeIndex,
        builder: (context, active, _) =>
            _sliver(index, active == index, stickyOffset),
      );
    }).toList();
  }

  Widget _sliver(String index, bool isPinnedOffset, double stickyOffset) {
    final capsuleTheme = widget.capsuleTheme ?? false;
    return MySliverStickyHeader.builder(
      sticky: widget.sticky ?? true,
      pinnedOffset: isPinnedOffset ? 8 + stickyOffset : stickyOffset,
      builder: (context, state) {
        _anchorKeys[index] = context;

        // Sections scrolled fully past the top also report isPinned, with a
        // scroll percentage of 1; only the header on top is the active one,
        // otherwise each rebuild flips the active index between them.
        if (state.isPinned &&
            state.scrollPercentage < 1 &&
            _activeIndex.value != index &&
            !_isAnimating) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _activeIndex.value = index;
            widget.onChange?.call(index);
          });
        }

        return MyIndexesAnchor(
          text: index,
          capsuleTheme: capsuleTheme,
          activeIndex: _activeIndex,
          anchorBuilder: widget.anchorBuilder,
          sticky: widget.sticky ?? true,
        );
      },
      sliver: SliverToBoxAdapter(
        child: Builder(
          builder: (context) {
            _contentKeys[index] = context;
            return Padding(
              padding: isPinnedOffset
                  ? EdgeInsets.only(top: 8)
                  : EdgeInsets.zero,
              child: widget.builder(context, index),
            );
          },
        ),
      ),
    );
  }

  List<String> _azList() {
    final azList = <String>[];
    for (var i = 65; i <= 90; i++) {
      azList.add(String.fromCharCode(i));
    }
    return azList;
  }

  void _scrollToTarget(String newIndex, String oldIndex) {
    // Steps run in post-frame callbacks and may outlive this state.
    if (!mounted) return;
    _isAnimating = true;

    /// isUp: Whether (finger) slides up
    final isUp = _indexList.indexOf(newIndex) > _indexList.indexOf(oldIndex);
    if (isUp) {
      var index = oldIndex;
      final contentContext = _contentKeys[index];
      final contentRenderBox = contentContext != null && contentContext.mounted
          ? contentContext.findRenderObject() as RenderBox?
          : null;
      if (contentRenderBox != null) {
        final contentHeight = contentRenderBox.size.height;
        final maxScrollExtent = _scrollController.position.maxScrollExtent;
        final targetOffset = contentRenderBox.localToGlobal(
          Offset(0, contentHeight),
          ancestor: context.findRenderObject(),
        );
        final scrollOffset = targetOffset.dy + _scrollController.offset;
        _scrollController.jumpTo(min(maxScrollExtent, scrollOffset));
      }
      index = _indexList[_indexList.indexOf(index) + 1];
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (index != newIndex) {
          _scrollToTarget(newIndex, index);
        } else {
          _isAnimating = false;
        }
      });
    } else {
      final anchorContext = _anchorKeys[newIndex];
      if (anchorContext != null && anchorContext.mounted) {
        unawaited(
          Scrollable.ensureVisible(anchorContext).then((value) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _isAnimating = false;
            });
          }),
        );
      }
    }
  }
}
