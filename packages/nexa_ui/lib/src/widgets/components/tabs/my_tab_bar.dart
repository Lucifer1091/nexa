library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import './my_tab.dart';
import './my_tab_indicator.dart';

part 'my_horizontal_tab_bar.dart';

/// A themed tab bar with a bottom divider and a [MyTabIndicator].
///
/// Pair it with a [MyTabView] that uses the same [controller].
///
/// ```dart
/// MyTabBar(
///   controller: tabController,
///   tabs: const [MyTab(text: 'One'), MyTab(text: 'Two')],
/// )
/// ```
class MyTabBar extends StatefulWidget {
  /// Creates a [MyTabBar] that shows [tabs].
  ///
  /// Only one of [backgroundColor] and [decoration] may be given.
  const MyTabBar({
    required this.tabs,
    super.key,
    this.controller,
    this.onTap,
    this.width,
    this.height,
    this.decoration,
    this.backgroundColor,
    this.labelColor,
    this.labelStyle,
    this.unselectedLabelColor,
    this.unselectedLabelStyle,
    this.indicator,
    this.indicatorPadding,
    this.labelPadding,
    this.physics,
    this.isScrollable = false,
    this.dividerColor,
    this.dividerHeight = 0.5,
    this.tabAlignment,
  }) : assert(
         backgroundColor == null || decoration == null,
         'Cannot provide both a backgroundColor and a decoration\n'
         'To provide both, use "decoration: BoxDecoration(color: color)".',
       );

  /// The tabs to show.
  final List<MyTab> tabs;

  /// The controller that coordinates the selected tab with a [MyTabView].
  ///
  /// When null, the nearest [DefaultTabController] is used.
  final TabController? controller;

  /// The decoration of the bar.
  ///
  /// Replaces the background color and the bottom divider.
  final Decoration? decoration;

  /// The background color of the bar.
  final Color? backgroundColor;

  /// The color of the label and icon of the selected tab.
  final Color? labelColor;

  /// The color of the label and icon of the unselected tabs.
  final Color? unselectedLabelColor;

  /// Whether the tabs scroll horizontally instead of sharing the bar width.
  ///
  /// Defaults to false.
  final bool isScrollable;

  /// The text style of the selected tab label.
  ///
  /// Defaults to a semi-bold style in the theme foreground color.
  final TextStyle? labelStyle;

  /// The text style of unselected tab labels.
  ///
  /// Defaults to a regular style in the theme muted foreground color.
  final TextStyle? unselectedLabelStyle;

  /// The width of the bar.
  ///
  /// Defaults to the width available from the parent, or the width of the
  /// screen when the parent's width is unbounded.
  final double? width;

  /// The height of the bar.
  ///
  /// Defaults to the preferred height of the tallest tab (48, or 72 for a
  /// tab with both an icon and a label) plus [dividerHeight], so the tabs
  /// above the divider keep a 48 pixel tap target.
  final double? height;

  /// The padding around the indicator.
  ///
  /// Defaults to none.
  final EdgeInsets? indicatorPadding;

  /// The indicator of the selected tab.
  ///
  /// Defaults to a [MyTabIndicator] built from the theme.
  final MyTabIndicator? indicator;

  /// The scroll physics when [isScrollable] is true.
  final ScrollPhysics? physics;

  /// Called with the index of the tab that was tapped.
  final void Function(int)? onTap;

  /// The padding around each tab label.
  ///
  /// Defaults to 8 pixels on all sides.
  final EdgeInsetsGeometry? labelPadding;

  /// The color of the bottom divider.
  ///
  /// Defaults to the theme border color.
  final Color? dividerColor;

  /// The thickness of the bottom divider.
  ///
  /// No divider is drawn when it is zero or less. Defaults to 0.5.
  final double dividerHeight;

  /// How the tabs are aligned in the bar.
  final TabAlignment? tabAlignment;

  @override
  State<StatefulWidget> createState() => _MyTabBarState();
}

class _MyTabBarState extends State<MyTabBar> {
  static const double _defaultHeight = 48;

  /// The default height: tall enough for every tab. When one tab has both an
  /// icon and a label, the other tabs are padded to its height; a 48 bar
  /// would squeeze their labels to a few pixels.
  double get _tabsHeight {
    var height = _defaultHeight;
    for (final tab in widget.tabs) {
      height = math.max(height, tab.preferredSize.height);
    }
    return height;
  }

  @override
  Widget build(BuildContext context) {
    final Widget bar = Container(
      // Fill the width the parent gives, capped to the screen width so an
      // unbounded parent (a Row, for example) still gets a finite bar.
      width: widget.width ?? double.infinity,
      // The divider is drawn inside the bar: add it, so the tabs above it
      // keep their full height.
      height:
          widget.height ??
          _tabsHeight +
              (widget.decoration == null && widget.dividerHeight > 0
                  ? widget.dividerHeight
                  : 0),
      decoration:
          widget.decoration ??
          BoxDecoration(
            color: widget.backgroundColor,
            border: widget.dividerHeight <= 0
                ? null
                : Border(
                    bottom: BorderSide(
                      color: widget.dividerColor ?? context.colorScheme.border,
                      width: widget.dividerHeight,
                    ),
                  ),
          ),
      child: _MyHorizontalTabBar(
        physics: widget.physics,
        isScrollable: widget.isScrollable,
        indicator: widget.indicator ?? MyTabIndicator(context),
        unselectedLabelColor: widget.unselectedLabelColor,
        labelColor: widget.labelColor,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: widget.labelStyle ?? _getLabelStyle(context),
        labelPadding: widget.labelPadding ?? const EdgeInsets.all(8),
        unselectedLabelStyle:
            widget.unselectedLabelStyle ?? _getUnSelectLabelStyle(context),
        tabs: widget.tabs,
        indicatorPadding: widget.indicatorPadding ?? EdgeInsets.zero,
        controller: widget.controller,
        backgroundColor: widget.backgroundColor,
        tabAlignment: widget.tabAlignment,
        onTap: widget.onTap,
        padding: EdgeInsets.zero,
      ),
    );
    if (widget.width != null) return bar;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width),
      child: bar,
    );
  }

  TextStyle _getUnSelectLabelStyle(BuildContext context) {
    return TextStyle(
      fontWeight: FontWeight.w400,
      color: context.colorScheme.mutedForeground,
    );
  }

  TextStyle _getLabelStyle(BuildContext context) {
    return TextStyle(
      fontWeight: FontWeight.w600,
      color: context.colorScheme.foreground,
    );
  }
}
