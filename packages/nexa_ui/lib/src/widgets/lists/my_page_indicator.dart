import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../common/my_gesture_detector.dart';

/// Shows one bar per page with the current page highlighted.
///
/// The bars animate their size and color when [currentIndex] changes. When
/// [onTap] is set, tapping a bar reports its index.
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

  /// Called with the index of the bar that was tapped.
  ///
  /// Bars are not tappable when null.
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

    return Padding(
      padding: padding,
      child: Align(
        alignment: alignment,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: gap,
          children: [
            for (int index = 0; index < length; index++) ...[
              _buildIndicator(context, index, index == selectedIndex),
            ],
          ],
        ),
      ),
    );
  }

  int _normalizedIndex() {
    if (currentIndex < 0) return 0;
    if (currentIndex >= length) return length - 1;
    return currentIndex;
  }

  Widget _buildIndicator(BuildContext context, int index, bool isSelected) {
    final indicatorHeight = _resolvedHeight(isSelected);
    final indicatorWidth = _resolvedWidth(isSelected, indicatorHeight);

    final Widget indicator = AnimatedContainer(
      duration: duration,
      curve: curve,
      height: indicatorHeight,
      width: indicatorWidth,
      decoration: BoxDecoration(
        color: _resolvedColor(context, isSelected),
        borderRadius:
            borderRadius ?? BorderRadius.circular(indicatorHeight / 2),
      ),
    );

    final tapHandler = onTap;
    if (tapHandler == null) return indicator;

    return Semantics(
      button: true,
      selected: isSelected,
      label: MyTranslations.of(context).pageIndicatorLabel
          .replaceAll('{index}', '${index + 1}')
          .replaceAll('{count}', '$length'),
      child: MyGestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => tapHandler(index),
        child: indicator,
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
