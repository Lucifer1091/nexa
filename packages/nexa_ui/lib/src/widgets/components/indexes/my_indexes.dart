import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import './my_indexes_anchor.dart';
import './my_indexes_list.dart';
import './sticky_header/sticky_header_render.dart';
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
/// [builder] builds each section's whole content as one widget, and every
/// section is built up front. For long lists (a contacts list with thousands
/// of rows) use [itemCount] + [itemBuilder] instead: rows are built lazily,
/// so only the rows near the viewport (plus the first row of each section)
/// are built. Give [itemExtent] when rows share a height.
///
/// ```dart
/// MyIndexes(
///   indexList: const ['A', 'B', 'C'],
///   builder: (context, index) => Text('Items for $index'),
/// )
///
/// MyIndexes(
///   indexList: letters,
///   itemCount: (index) => contacts[index]!.length,
///   itemExtent: 48,
///   itemBuilder: (context, index, i) => Text(contacts[index]![i]),
/// )
/// ```
class MyIndexes extends StatefulWidget {
  /// Creates a [MyIndexes] list.
  ///
  /// Give either [builder] (one widget per section) or both [itemCount] and
  /// [itemBuilder] (lazily built rows per section).
  const MyIndexes({
    super.key,
    this.builder,
    this.itemCount,
    this.itemBuilder,
    this.itemExtent,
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
    this.indexListSemanticLabel,
  }) : assert(
         builder != null || (itemCount != null && itemBuilder != null),
         'Give either builder, or both itemCount and itemBuilder.',
       );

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

  /// Builds the whole content of the section for an index.
  ///
  /// Every section is built up front, so prefer [itemCount] and
  /// [itemBuilder] for long lists. Ignored when those are given.
  final Widget? Function(BuildContext context, String index)? builder;

  /// The number of rows in the section for an index.
  ///
  /// Used with [itemBuilder] to build each section's rows lazily.
  final int Function(String index)? itemCount;

  /// Builds row [itemIndex] of the section for [index].
  ///
  /// Only rows near the viewport are built.
  final Widget Function(BuildContext context, String index, int itemIndex)?
  itemBuilder;

  /// The fixed main-axis extent of every row built by [itemBuilder].
  ///
  /// Optional, but when given the layout is cheaper and the offsets of
  /// unbuilt sections are exact, so index-strip jumps land in one frame.
  final double? itemExtent;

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

  /// The name screen readers announce for the index bar; defaults to
  /// "Index". See [MyIndexesList.semanticLabel].
  final String? indexListSemanticLabel;

  @override
  State<MyIndexes> createState() => _MyIndexesState();
}

class _MyIndexesState extends State<MyIndexes> {
  /// How many follow-up frames a jump may use to correct for section extents
  /// that were estimated before the target came into view.
  static const _maxJumpCorrections = 3;

  late List<String> _indexList;
  late ValueNotifier<String> _activeIndex;
  late ScrollController _scrollController;
  ScrollController? _ownedScrollController;
  final _anchorKeys = <String, BuildContext>{};
  final _rowExtents = _RowExtents();
  var _isAnimating = false;
  var _jumpGeneration = 0;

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
            _scrollToTarget(newIndex);
          },
          indexListMaxHeight: widget.indexListMaxHeight ?? 0.8,
          indexBuilder: widget.indexBuilder,
          semanticLabel: widget.indexListSemanticLabel,
        ),
      ],
    );
  }

  List<Widget> _slivers() {
    final capsuleTheme = widget.capsuleTheme ?? false;
    final stickyOffset = widget.stickyOffset ?? 0;
    _anchorKeys.clear();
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
      sliver: _content(index, isPinnedOffset),
    );
  }

  /// The lazily built content of the section for [index].
  Widget _content(String index, bool isPinnedOffset) {
    final itemCount = widget.itemCount;
    final itemBuilder = widget.itemBuilder;
    if (itemCount != null && itemBuilder != null) {
      final count = itemCount(index);
      Widget buildItem(BuildContext context, int i) =>
          itemBuilder(context, index, i);
      final itemExtent = widget.itemExtent;
      final Widget list = itemExtent != null
          ? SliverFixedExtentList.builder(
              itemExtent: itemExtent,
              itemCount: count,
              itemBuilder: buildItem,
            )
          : SliverList(
              delegate: _SectionRowsDelegate(
                buildItem,
                childCount: count,
                section: index,
                extents: _rowExtents,
              ),
            );
      return SliverPadding(
        padding: isPinnedOffset ? EdgeInsets.only(top: 8) : EdgeInsets.zero,
        sliver: list,
      );
    }
    return SliverToBoxAdapter(
      child: Builder(
        builder: (context) => Padding(
          padding: isPinnedOffset ? EdgeInsets.only(top: 8) : EdgeInsets.zero,
          child:
              widget.builder?.call(context, index) ?? const SizedBox.shrink(),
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

  /// The scroll offset at which the section for [index] starts, read from
  /// its sliver's last layout. Unbuilt sections before it contribute their
  /// (exact or estimated) scroll extents.
  double? _sectionOffset(String index) =>
      _sectionSliver(index)?.constraints.precedingScrollExtent;

  RenderSliverStickyHeader? _sectionSliver(String index) {
    final anchorContext = _anchorKeys[index];
    if (anchorContext == null || !anchorContext.mounted) return null;
    final sliver = anchorContext
        .findAncestorRenderObjectOfType<RenderSliverStickyHeader>();
    if (sliver == null || !sliver.attached || sliver.geometry == null) {
      return null;
    }
    return sliver;
  }

  /// Records the exact row extents of variable-height sections that the
  /// last layout scrolled past (a list walks every row of a section it jumps
  /// over), so the unbuilt sections' estimates use a measured average.
  void _recordPassedSections() {
    final itemCount = widget.itemCount;
    if (itemCount == null || widget.itemExtent != null) return;
    for (final index in _indexList) {
      final sliver = _sectionSliver(index);
      final content = sliver?.child?.geometry;
      if (sliver == null || content == null) continue;
      if (sliver.constraints.scrollOffset >= sliver.geometry!.scrollExtent) {
        _rowExtents.record(index, itemCount(index), content.scrollExtent);
      }
    }
  }

  /// Jumps straight to the section for [newIndex], then corrects the jump in
  /// at most [_maxJumpCorrections] following frames if the extents of the
  /// sections laid out at the new position differ from their estimates.
  void _scrollToTarget(String newIndex, [int attempt = 0, int? generation]) {
    // Steps run in post-frame callbacks and may outlive this state.
    if (!mounted || !_scrollController.hasClients) {
      _isAnimating = false;
      return;
    }
    final jump = generation ?? ++_jumpGeneration;
    // A newer selection supersedes this one.
    if (jump != _jumpGeneration) return;
    _isAnimating = true;

    final position = _scrollController.position;
    _recordPassedSections();
    final sectionOffset = _sectionOffset(newIndex);
    var done = sectionOffset == null || attempt >= _maxJumpCorrections;
    if (sectionOffset != null) {
      final target = min(
        position.maxScrollExtent,
        max(position.minScrollExtent, sectionOffset),
      );
      if ((position.pixels - target).abs() > 0.5) {
        _scrollController.jumpTo(target);
      } else if (attempt > 0) {
        done = true;
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (jump != _jumpGeneration) return;
      if (done) {
        _isAnimating = false;
      } else {
        _scrollToTarget(newIndex, attempt + 1, jump);
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }
}

/// The row extents observed in each section, so sections whose rows are not
/// built yet estimate their extent from the average row seen anywhere rather
/// than from their own first row only. Better estimates make index-strip
/// jumps to unbuilt sections land in fewer frames.
class _RowExtents {
  final _observed = <String, (int, double)>{};

  void record(String section, int count, double extent) {
    final previous = _observed[section];
    // Keep the observation covering the most rows.
    if (count > 0 && (previous == null || count >= previous.$1)) {
      _observed[section] = (count, extent);
    }
  }

  double? get average {
    var count = 0;
    var extent = 0.0;
    for (final (c, e) in _observed.values) {
      count += c;
      extent += e;
    }
    return count == 0 ? null : extent / count;
  }
}

class _SectionRowsDelegate extends SliverChildBuilderDelegate {
  _SectionRowsDelegate(
    super.builder, {
    required int super.childCount,
    required this.section,
    required this.extents,
  });

  final String section;
  final _RowExtents extents;

  @override
  double? estimateMaxScrollOffset(
    int firstIndex,
    int lastIndex,
    double leadingScrollOffset,
    double trailingScrollOffset,
  ) {
    final count = childCount!;
    // Rows 0..lastIndex end at trailingScrollOffset; a section walked to its
    // end (when a jump passes it) thereby reports its exact extent.
    extents.record(section, lastIndex + 1, trailingScrollOffset);
    if (lastIndex >= count - 1) return trailingScrollOffset;
    final average = extents.average;
    if (average == null) return null;
    return trailingScrollOffset + (count - lastIndex - 1) * average;
  }
}
