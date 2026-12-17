import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../common/a11y.dart';

/// Shows one bar per page with the current page highlighted.
///
/// The bars animate their size and color when [currentIndex] changes (the
/// animation is skipped when the platform asks to reduce motion). When
/// [onTap] is set, tapping a bar reports its index.
///
/// ## Accessibility
///
/// Without [onTap] the indicator is decorative and hidden from screen
/// readers; the page content should announce the position itself.
///
/// With [onTap] the row becomes a single adjustable control whose value is
/// "Indicator 2 of 5" (`MyTranslations.pageIndicatorLabel`). Screen reader
/// users swipe up or down on it to change the page, keyboard users focus it
/// and use the arrow keys, Home and End, and the tap area is at least
/// [kMinInteractiveDimension] square, with each tap going to the nearest bar.
class MyPageIndicator extends StatelessWidget {
  /// Creates a [MyPageIndicator] with [length] bars.
  ///
  /// Nothing is shown when [length] is zero or less.
  const MyPageIndicator({
    required this.length,
    required this.currentIndex,
    super.key,
    this.onTap,
    this.spacing = 4,
    this.alignment = Alignment.center,
    this.padding = EdgeInsets.zero,
    this.duration = Durations.short4,
    this.curve = Curves.linear,
    this.selectedColor,
    this.unselectedColor,
    this.width,
    this.height,
    this.selectedHeight,
    this.selectedWidth,
    this.borderRadius,
    this.shrinkIndicator = false,
  });

  /// The number of pages, and so bars.
  final int length;

  /// The index of the highlighted bar.
  ///
  /// Values outside the valid range are clamped.
  final int currentIndex;

  /// Called with the index of the bar that was tapped, or of the page chosen
  /// with the keyboard or a screen reader's adjust action.
  ///
  /// Bars are not tappable when null. When set, the indicator grows to at
  /// least [kMinInteractiveDimension] tall so it is a usable tap target.
  final ValueChanged<int>? onTap;

  /// The gap between bars, in logical pixels.
  final double spacing;

  /// How the row of bars is aligned within the available space.
  final AlignmentGeometry alignment;

  /// The padding around the row of bars.
  final EdgeInsetsGeometry padding;

  /// The duration of the size and color animation.
  final Duration duration;

  /// The curve of the size and color animation.
  final Curve curve;

  /// The color of the highlighted bar.
  ///
  /// Defaults to the theme primary color.
  final Color? selectedColor;

  /// The color of the other bars.
  ///
  /// Defaults to the theme secondary color.
  final Color? unselectedColor;

  /// The width of a bar.
  ///
  /// Defaults to 20, or 30 for the highlighted bar when [shrinkIndicator] is
  /// true.
  final double? width;

  /// The height of a bar.
  ///
  /// Defaults to 4, or 6 when [shrinkIndicator] is true.
  final double? height;

  /// The height of the highlighted bar. Defaults to [height].
  final double? selectedHeight;

  /// The width of the highlighted bar. Defaults to [width].
  final double? selectedWidth;

  /// The corner radius of the bars.
  ///
  /// Defaults to fully rounded ends.
  final BorderRadiusGeometry? borderRadius;

  /// When true, inactive bars use the indicator height as their width.
  final bool shrinkIndicator;

  @override
  Widget build(BuildContext context) {
    if (length <= 0) return const SizedBox.shrink();

    final selectedIndex = _normalizedIndex();
    final gap = spacing < 0 ? 0.0 : spacing;
    final reduceMotion = myReduceMotionOf(context);

    Widget row = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: gap,
      children: [
        for (int index = 0; index < length; index++) ...[
          _buildIndicator(
            context,
            index,
            index == selectedIndex,
            reduceMotion: reduceMotion,
          ),
        ],
      ],
    );

    final tapHandler = onTap;
    if (tapHandler == null) {
      row = ExcludeSemantics(child: row);
    } else {
      row = _TappablePageIndicator(
        length: length,
        selectedIndex: selectedIndex,
        gap: gap,
        widthOf: (index) {
          final selected = index == selectedIndex;
          return _resolvedWidth(selected, _resolvedHeight(selected));
        },
        onTap: tapHandler,
        child: row,
      );
    }

    return Padding(
      padding: padding,
      child: Align(alignment: alignment, child: row),
    );
  }

  int _normalizedIndex() {
    if (currentIndex < 0) return 0;
    if (currentIndex >= length) return length - 1;
    return currentIndex;
  }

  Widget _buildIndicator(
    BuildContext context,
    int index,
    bool isSelected, {
    required bool reduceMotion,
  }) {
    final indicatorHeight = _resolvedHeight(isSelected);
    final indicatorWidth = _resolvedWidth(isSelected, indicatorHeight);

    return AnimatedContainer(
      duration: reduceMotion ? Duration.zero : duration,
      curve: curve,
      height: indicatorHeight,
      width: indicatorWidth,
      decoration: BoxDecoration(
        color: _resolvedColor(context, isSelected),
        borderRadius:
            borderRadius ?? BorderRadius.circular(indicatorHeight / 2),
      ),
    );
  }

  Color _resolvedColor(BuildContext context, bool isSelected) {
    if (isSelected) {
      return selectedColor ?? context.colorScheme.primary;
    }

    if (unselectedColor != null) return unselectedColor!;

    return context.colorScheme.secondary;
  }

  double _resolvedHeight(bool isSelected) {
    if (isSelected && selectedHeight != null) return selectedHeight!;

    return height ?? (shrinkIndicator ? 6 : 4);
  }

  double _resolvedWidth(bool isSelected, double resolvedHeight) {
    if (isSelected && selectedWidth != null) return selectedWidth!;

    if (!shrinkIndicator) return width ?? 20;
    return isSelected ? width ?? 30 : resolvedHeight;
  }
}

/// The interactive wrapper of a tappable [MyPageIndicator]: one adjustable
/// semantics node, keyboard focus with arrow keys, and a tap area at least
/// [kMinInteractiveDimension] square that picks the nearest bar.
class _TappablePageIndicator extends StatefulWidget {
  const _TappablePageIndicator({
    required this.length,
    required this.selectedIndex,
    required this.gap,
    required this.widthOf,
    required this.onTap,
    required this.child,
  });

  final int length;
  final int selectedIndex;
  final double gap;
  final double Function(int index) widthOf;
  final ValueChanged<int> onTap;
  final Widget child;

  @override
  State<_TappablePageIndicator> createState() => _TappablePageIndicatorState();
}

class _TappablePageIndicatorState extends State<_TappablePageIndicator> {
  bool _showFocusRing = false;

  void _select(int index) {
    final target = index.clamp(0, widget.length - 1);
    if (target != widget.selectedIndex) widget.onTap(target);
  }

  void _handleTapUp(TapUpDetails details, Size size) {
    final rtl = Directionality.maybeOf(context) == TextDirection.rtl;
    // The bars are centered in the (possibly wider) tap area.
    var total = widget.gap * (widget.length - 1);
    for (var i = 0; i < widget.length; i++) {
      total += widget.widthOf(i);
    }
    final start = (size.width - total) / 2;
    final local = details.localPosition.dx;
    final dx = rtl ? size.width - local : local;

    var position = start;
    var best = 0;
    var bestDistance = double.infinity;
    for (var i = 0; i < widget.length; i++) {
      final width = widget.widthOf(i);
      final center = position + width / 2;
      final distance = (dx - center).abs();
      if (distance < bestDistance) {
        bestDistance = distance;
        best = i;
      }
      position += width + widget.gap;
    }
    widget.onTap(best);
  }

  @override
  Widget build(BuildContext context) {
    final t = MyTranslations.of(context);
    String label(int index) => t.pageIndicatorLabel
        .replaceAll('{index}', '${index + 1}')
        .replaceAll('{count}', '${widget.length}');

    final index = widget.selectedIndex;
    final hasNext = index < widget.length - 1;
    final hasPrevious = index > 0;
    final rtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final forward = rtl
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    final backward = rtl
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;

    return Semantics(
      container: true,
      slider: true,
      value: label(index),
      increasedValue: hasNext ? label(index + 1) : null,
      decreasedValue: hasPrevious ? label(index - 1) : null,
      onIncrease: hasNext ? () => _select(index + 1) : null,
      onDecrease: hasPrevious ? () => _select(index - 1) : null,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (value) {
          if (value != _showFocusRing) setState(() => _showFocusRing = value);
        },
        shortcuts: <ShortcutActivator, Intent>{
          SingleActivator(forward): const _StepIntent(1),
          SingleActivator(backward): const _StepIntent(-1),
          const SingleActivator(LogicalKeyboardKey.arrowUp): const _StepIntent(
            1,
          ),
          const SingleActivator(LogicalKeyboardKey.arrowDown):
              const _StepIntent(-1),
          const SingleActivator(LogicalKeyboardKey.home): const _StepIntent(
            -1 << 20,
          ),
          const SingleActivator(LogicalKeyboardKey.end): const _StepIntent(
            1 << 20,
          ),
        },
        actions: <Type, Action<Intent>>{
          _StepIntent: CallbackAction<_StepIntent>(
            onInvoke: (intent) {
              _select(index + intent.delta);
              return null;
            },
          ),
        },
        child: MyFocusRing(
          visible: _showFocusRing,
          child: Builder(
            builder: (context) {
              return ExcludeSemantics(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (details) {
                    final box = context.findRenderObject();
                    if (box is RenderBox && box.hasSize) {
                      _handleTapUp(details, box.size);
                    }
                  },
                  child: MyMinTapTarget(child: widget.child),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _StepIntent extends Intent {
  const _StepIntent(this.delta);

  final int delta;
}
