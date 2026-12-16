import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../text/my_text.dart';

/// The vertical strip of index letters shown beside a [MyIndexes] list.
///
/// The user can tap or drag along the strip to select an index.
class MyIndexesList extends StatefulWidget {
  /// Creates a [MyIndexesList] showing [indexList].
  const MyIndexesList({
    required this.indexList,
    required this.activeIndex,
    required this.onSelect,
    super.key,
    this.indexListMaxHeight = 0.8,
    this.indexBuilder,
  });

  /// Index character list. If not passed, the default is A-Z
  final List<String> indexList;

  /// Maximum height of the index list (percentage of parent container height, default 0.8)
  final double indexListMaxHeight;

  /// The currently active index, which is highlighted.
  final ValueNotifier<String> activeIndex;

  /// Called with the newly selected index and the previously selected one.
  final void Function(String newIndex, String oldIndex) onSelect;

  /// Builds a custom entry of the strip.
  ///
  /// Receives the index label and whether it is the active one.
  final Widget Function(BuildContext context, String index, bool isActive)?
  indexBuilder;

  @override
  State<MyIndexesList> createState() => _MyIndexesListState();
}

class _MyIndexesListState extends State<MyIndexesList> {
  late Map<String, GlobalKey> _containerKeys;
  final _indexSize = 20.0;
  Timer? _hideTipTimer;
  var _showTip = false;

  @override
  void initState() {
    super.initState();
    _containerKeys = {for (final e in widget.indexList) e: GlobalKey()};
  }

  @override
  void didUpdateWidget(MyIndexesList oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Keep each letter's key stable so its entry is not remounted.
    final old = _containerKeys;
    _containerKeys = {
      for (final e in widget.indexList) e: old[e] ?? GlobalKey(),
    };
  }

  @override
  void dispose() {
    _hideTipTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The index bar sits on the reading-end edge, with the letter bubble
    // popping out towards the content (the reading start).
    return PositionedDirectional(
      end: 8,
      top: 0,
      bottom: 0,
      child: Align(
        child: FractionallySizedBox(
          heightFactor: widget.indexListMaxHeight,
          child: Align(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onVerticalDragUpdate: (details) {
                _changeSelect(details.globalPosition);
              },
              onTapUp: (details) {
                _changeSelect(details.globalPosition);
                _hideTip();
              },
              onVerticalDragEnd: (details) {
                _hideTip();
              },
              child: ValueListenableBuilder(
                valueListenable: widget.activeIndex,
                builder: (context, value, child) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: widget.indexList.map((e) {
                      final isActive = value == e;
                      if (widget.indexBuilder != null) {
                        return Container(
                          key: _containerKeys[e],
                          child: widget.indexBuilder!(context, e, isActive),
                        );
                      }
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          if (_showTip && value == e)
                            PositionedDirectional(
                              top: -48 / 2 + _indexSize / 2,
                              start: -48,
                              child: Container(
                                height: 48,
                                width: 48,
                                decoration: BoxDecoration(
                                  borderRadius: MyBorderRadius.round,
                                  color: context.colorScheme.secondary,
                                ),
                                child: Center(
                                  child: MyText(
                                    e,
                                    style: context.textTheme.displaySmall,
                                    textColor:
                                        context.colorScheme.secondaryForeground,
                                  ),
                                ),
                              ),
                            ),
                          Container(
                            key: _containerKeys[e],
                            padding: const EdgeInsetsDirectional.only(start: 8),
                            color: Colors.transparent,
                            child: Container(
                              width: _indexSize,
                              height: _indexSize,
                              decoration: isActive
                                  ? BoxDecoration(
                                      borderRadius: MyBorderRadius.round,
                                      color: context.colorScheme.primary,
                                    )
                                  : null,
                              child: Center(
                                child: MyText(
                                  e,
                                  style: isActive
                                      ? context.textTheme.bodySmall
                                      : context.textTheme.labelSmall,
                                  textColor: isActive
                                      ? context.colorScheme.primaryForeground
                                      : context.colorScheme.foreground,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _changeSelect(Offset globalPosition) {
    final newIndex = _fingerInsideContainer(globalPosition);
    if (newIndex != null && newIndex != widget.activeIndex.value) {
      final oldIndex = widget.activeIndex.value;
      widget.activeIndex.value = newIndex;
      _showTip = true;
      widget.onSelect.call(newIndex, oldIndex);
    }
  }

  String? _fingerInsideContainer(Offset globalPosition) {
    for (final entry in _containerKeys.entries) {
      final renderBox =
          entry.value.currentContext?.findRenderObject() as RenderBox?;

      if (renderBox != null) {
        final localPosition = renderBox.globalToLocal(globalPosition);
        final isIn = renderBox.hitTest(
          BoxHitTestResult(),
          position: localPosition,
        );

        if (isIn) return entry.key;
      }
    }
    return null;
  }

  void _hideTip() {
    _hideTipTimer?.cancel();
    _hideTipTimer = Timer(const Duration(seconds: 1), () {
      setState(() {
        _showTip = false;
      });
    });
  }
}
