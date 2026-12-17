import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../text/my_text.dart';
import './my_collapse_panel.dart';
import './my_inset_divider.dart';
import './my_nonanimated_expand_icon.dart';

/// The look of a [MyCollapse].
enum MyCollapseStyle {
  /// Full-width panels.
  block,

  /// Panels inset horizontally and clipped to rounded corners.
  card,
}

/// A list of [MyCollapsePanel]s that can be expanded and collapsed.
///
/// With the default constructor each panel is expanded according to its own
/// [MyCollapsePanel.isExpanded]. With [MyCollapse.accordion] at most one panel
/// is open at a time, tracked by [MyCollapsePanel.value].
///
/// ```dart
/// MyCollapse.accordion(
///   initialOpenPanelValue: 'a',
///   children: [
///     MyCollapsePanel(
///       value: 'a',
///       headerBuilder: (context, isExpanded) => const Text('Section A'),
///       body: const Text('Content A'),
///     ),
///     MyCollapsePanel(
///       value: 'b',
///       headerBuilder: (context, isExpanded) => const Text('Section B'),
///       body: const Text('Content B'),
///     ),
///   ],
/// )
/// ```
class MyCollapse extends StatefulWidget {
  /// Creates a list of panels that are expanded independently.
  const MyCollapse({
    required this.children,
    this.style = MyCollapseStyle.block,
    this.expansionCallback,
    this.animationDuration = kThemeAnimationDuration,
    this.elevation = 0,
    this.backgroundColor,
    super.key,
  }) : _allowOnlyOnePanelOpen = false,
       initialOpenPanelValue = null;

  /// Creates a list in which at most one panel is open at a time.
  ///
  /// Every panel must have a distinct [MyCollapsePanel.value].
  const MyCollapse.accordion({
    required this.children,
    this.style = MyCollapseStyle.block,
    this.expansionCallback,
    this.animationDuration = kThemeAnimationDuration,
    this.elevation = 0,
    this.initialOpenPanelValue,
    this.backgroundColor,
    super.key,
  }) : _allowOnlyOnePanelOpen = true;

  /// The look of the list: full-width ([MyCollapseStyle.block]) or inset
  /// rounded card ([MyCollapseStyle.card]).
  final MyCollapseStyle style;

  /// The panels of the list.
  final List<MyCollapsePanel> children;

  /// Called when a panel header is tapped.
  ///
  /// Receives the index of the tapped panel and whether it was expanded before
  /// the
  /// tap. In an accordion it is also called with `false` for the panel that is
  /// closed by opening another one.
  final ExpansionPanelCallback? expansionCallback;

  /// The duration of the expand and collapse animation.
  final Duration animationDuration;

  /// The elevation of the panels' material.
  final double elevation;

  /// The [MyCollapsePanel.value] of the panel that is initially open.
  ///
  /// Only used by [MyCollapse.accordion].
  final Object? initialOpenPanelValue;

  /// The background color of the panels; defaults to the theme's background.
  final Color? backgroundColor;

  final bool _allowOnlyOnePanelOpen;

  @override
  State createState() => _MyCollapseState();
}

class _MyCollapseState extends State<MyCollapse> {
  MyCollapsePanel? _currentOpenPanel;

  @override
  void initState() {
    super.initState();

    if (!widget._allowOnlyOnePanelOpen) return;

    assert(
      _allPanelsHaveValue(),
      'When allowing only one panel to be open, every panel must have a value.',
    );
    assert(
      _allPanelsHaveDistinctValues(),
      'When allowing only one panel to be open, every panel must have a distinct value.',
    );

    if (widget.initialOpenPanelValue != null) {
      _currentOpenPanel = _searchPanelByValue(widget.initialOpenPanelValue);
    }
  }

  @override
  void didUpdateWidget(MyCollapse oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!widget._allowOnlyOnePanelOpen) {
      _currentOpenPanel = null;
      return;
    }

    assert(
      _allPanelsHaveValue(),
      'When allowing only one panel to be open, every panel must have a value.',
    );
    assert(
      _allPanelsHaveDistinctValues(),
      'When allowing only one panel to be open, every panel must have a distinct value.',
    );

    // when the widget is updated to accordion mode
    // we need to initialize the current open panel to defaultOpenPanelValue
    if (!oldWidget._allowOnlyOnePanelOpen) {
      _currentOpenPanel = _searchPanelByValue(widget.initialOpenPanelValue);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = <MergeableMaterialItem>[];
    // Panels open and close at once when the platform reduces motion.
    final Duration duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : widget.animationDuration;

    for (var index = 0; index < widget.children.length; index += 1) {
      if (_isChildExpanded(index) &&
          index != 0 &&
          !_isChildExpanded(index - 1)) {
        items.add(_buildGap(context, index - 1));
      }

      final isLastChild = index == widget.children.length - 1;
      final child = widget.children[index];

      final titleWidget = _buildTitleWidget(context, child, index);
      final expandIconWidget = _buildExpandIconWidget(context, child, index);

      items.add(
        MaterialSlice(
          key: ValueKey<Object>((#slice, _panelId(index))),
          color: widget.backgroundColor ?? context.colorScheme.background,
          child: Column(
            // Keyed by the panel, so its state follows it when panels are
            // inserted, removed or reordered.
            key: ValueKey<Object>((#panel, _panelId(index))),
            children: [
              // The header is one focusable button that reports whether its
              // panel is expanded; Enter and Space toggle it.
              MergeSemantics(
                child: Semantics(
                  button: true,
                  expanded: _isChildExpanded(index),
                  child: InkWell(
                    onTap: () => _handlePressed(index, _isChildExpanded(index)),
                    splashFactory: NoSplash.splashFactory,
                    highlightColor: Colors.transparent,
                    hoverColor: Colors.transparent,
                    child: Row(
                      children: [
                        Expanded(
                          child: AnimatedContainer(
                            duration: duration,
                            curve: Curves.fastOutSlowIn,
                            margin: EdgeInsets.zero,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: kMinInteractiveDimension,
                              ),
                              child: titleWidget,
                            ),
                          ),
                        ),
                        // The expanded state is announced by the header.
                        ExcludeSemantics(child: expandIconWidget),
                      ],
                    ),
                  ),
                ),
              ),
              AnimatedCrossFade(
                firstChild: Container(height: 0),
                secondChild: Column(
                  children: [
                    const MyInsetDivider(),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: child.body,
                    ),
                  ],
                ),
                firstCurve: const Interval(0, 0.6, curve: Curves.fastOutSlowIn),
                secondCurve: const Interval(
                  0.4,
                  1,
                  curve: Curves.fastOutSlowIn,
                ),
                sizeCurve: Curves.fastOutSlowIn,
                crossFadeState: _isChildExpanded(index)
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: duration,
              ),
              if (!isLastChild) const MyInsetDivider(),
            ],
          ),
        ),
      );

      if (_isChildExpanded(index) && !isLastChild) {
        items.add(_buildGap(context, index));
      }
    }

    Widget collapse = MergeableMaterial(
      elevation: widget.elevation,
      children: items,
    );

    if (_isCardStyle()) {
      collapse = Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        child: ClipRRect(borderRadius: MyBorderRadius.large, child: collapse),
      );
    }

    return collapse;
  }

  // The gap after the panel at [index].
  MergeableMaterialItem _buildGap(BuildContext context, int index) {
    return MaterialGap(
      size: 0,
      key: ValueKey<Object>((#gapAfter, _panelId(index))),
    );
  }

  // A stable identity for the panel at [index]: its [MyCollapsePanel.value]
  // when it has one, otherwise its position.
  Object _panelId(int index) {
    final value = widget.children[index].value;
    return value == null ? (#index, index) : (#value, value);
  }

  bool _isCardStyle() {
    return widget.style == MyCollapseStyle.card;
  }

  bool _isChildExpanded(int index) {
    final child = widget.children[index];

    if (widget._allowOnlyOnePanelOpen) {
      return _currentOpenPanel?.value == child.value;
    }

    return child.isExpanded;
  }

  void _handlePressed(int index, bool isExpanded) {
    widget.expansionCallback?.call(index, isExpanded);

    if (!widget._allowOnlyOnePanelOpen) return;

    // collapse the current open panel by calling its expansion callback to false
    for (
      var childIndex = 0;
      childIndex < widget.children.length;
      childIndex += 1
    ) {
      final curChild = widget.children[childIndex];
      if (widget.expansionCallback != null &&
          childIndex != index &&
          curChild.value == _currentOpenPanel?.value) {
        widget.expansionCallback!(childIndex, false);
      }
    }

    setState(() {
      _currentOpenPanel = isExpanded ? null : widget.children[index];
    });
  }

  Widget _buildTitleWidget(
    BuildContext context,
    MyCollapsePanel child,
    int index,
  ) {
    final titleWidget = child.headerBuilder(context, _isChildExpanded(index));
    return ListTile(title: titleWidget, mouseCursor: SystemMouseCursors.click);
  }

  Widget _buildExpandIconWidget(
    BuildContext context,
    MyCollapsePanel child,
    int index,
  ) {
    final Widget expandedIcon = Container(
      key: ValueKey<Object>((#icon, _panelId(index))),
      margin: EdgeInsetsDirectional.zero,
      child: MyNonAnimatedExpandIcon(
        isExpanded: _isChildExpanded(index),
        padding: child.expandIconTextBuilder != null
            ? const EdgeInsetsDirectional.only(end: 16, top: 16, bottom: 16)
            : const EdgeInsets.all(16),
      ),
    );

    return Row(
      children: [
        if (child.expandIconTextBuilder != null)
          MyText(
            child.expandIconTextBuilder!(context, _isChildExpanded(index)),
            textAlign: TextAlign.end,
            style: context.textTheme.bodySmall.copyWith(
              color: context.colorScheme.mutedForeground,
            ),
          ),
        expandedIcon,
      ],
    );
  }

  bool _allPanelsHaveValue() {
    return widget.children.every((MyCollapsePanel child) {
      return child.value != null;
    });
  }

  bool _allPanelsHaveDistinctValues() {
    final valueSet = <Object?>{};
    return widget.children.every((MyCollapsePanel child) {
      if (!valueSet.add(child.value)) return false;

      return true;
    });
  }

  MyCollapsePanel? _searchPanelByValue(Object? value) {
    for (var index = 0; index < widget.children.length; index += 1) {
      final child = widget.children[index];
      if (child.value == value) return child;
    }
    return null;
  }
}
