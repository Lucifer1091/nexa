import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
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
    this.semanticLabel,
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

  /// The name screen readers announce for the strip; defaults to "Index".
  ///
  /// The strip is exposed as one adjustable control whose value is the
  /// active index: screen reader users swipe up or down on it, and keyboard
  /// users press the arrow keys (or Home and End) while it has focus, to
  /// move to the previous or next index.
  final String? semanticLabel;

  @override
  State<MyIndexesList> createState() => _MyIndexesListState();
}

class _MyIndexesListState extends State<MyIndexesList> {
  late Map<String, GlobalKey> _containerKeys;
  final _indexSize = 20.0;
  Timer? _hideTipTimer;
  var _showTip = false;
  var _focusHighlight = false;

  /// Selects the index [delta] places from the active one, clamped to the
  /// ends of the list.
  void _step(int delta) {
    final list = widget.indexList;
    if (list.isEmpty) return;
    final current = list.indexOf(widget.activeIndex.value);
    final target = (current < 0 ? 0 : current + delta).clamp(
      0,
      list.length - 1,
    );
    _select(list[target]);
  }

  void _select(String newIndex) {
    final oldIndex = widget.activeIndex.value;
    if (newIndex == oldIndex) return;
    widget.activeIndex.value = newIndex;
    widget.onSelect.call(newIndex, oldIndex);
  }

  String? _neighbour(String value, int delta) {
    final list = widget.indexList;
    final i = list.indexOf(value);
    if (i < 0) return null;
    final j = i + delta;
    return j < 0 || j >= list.length ? null : list[j];
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      _step(1);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _step(-1);
    } else if (key == LogicalKeyboardKey.home && widget.indexList.isNotEmpty) {
      _select(widget.indexList.first);
    } else if (key == LogicalKeyboardKey.end && widget.indexList.isNotEmpty) {
      _select(widget.indexList.last);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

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
            child: _semantics(
              GestureDetector(
                // The strip's own semantics expose the adjustable control.
                excludeFromSemantics: true,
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
                                      textColor: context
                                          .colorScheme
                                          .secondaryForeground,
                                    ),
                                  ),
                                ),
                              ),
                            Container(
                              key: _containerKeys[e],
                              padding: const EdgeInsetsDirectional.only(
                                start: 8,
                              ),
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
      ),
    );
  }

  /// Wraps the strip in one adjustable, focusable control.
  Widget _semantics(Widget strip) {
    return ValueListenableBuilder<String>(
      valueListenable: widget.activeIndex,
      builder: (context, value, child) {
        final next = _neighbour(value, 1);
        final previous = _neighbour(value, -1);
        return Focus(
          onKeyEvent: _handleKey,
          onFocusChange: (focused) => setState(
            () => _focusHighlight =
                focused &&
                FocusManager.instance.highlightMode ==
                    FocusHighlightMode.traditional,
          ),
          includeSemantics: false,
          child: Semantics(
            container: true,
            slider: true,
            label: widget.semanticLabel ?? 'Index',
            value: value,
            increasedValue: next,
            decreasedValue: previous,
            onIncrease: next == null ? null : () => _select(next),
            onDecrease: previous == null ? null : () => _select(previous),
            // The letters are read through the value instead.
            child: ExcludeSemantics(
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: MyBorderRadius.medium,
                  border: _focusHighlight
                      ? Border.all(color: context.colorScheme.ring, width: 2)
                      : null,
                ),
                child: child,
              ),
            ),
          ),
        );
      },
      child: strip,
    );
  }

  void _changeSelect(Offset globalPosition) {
    final newIndex = _fingerInsideContainer(globalPosition);
    if (newIndex != null && newIndex != widget.activeIndex.value) {
      _showTip = true;
      _select(newIndex);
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
