import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

/// A bottom navigation bar with animated, pill-shaped items.
///
/// The item at [currentIndex] is highlighted with a colored background. Tapping
/// an item reports its index through [onTap].
///
/// ```dart
/// MyNavBar(
///   currentIndex: index,
///   onTap: (i) => setState(() => index = i),
///   items: [
///     MyNavBarItem(icon: const Icon(Icons.home), title: const Text('Home')),
///     MyNavBarItem(icon: const Icon(Icons.star), title: const Text('Stars')),
///   ],
/// )
/// ```
class MyNavBar extends StatelessWidget {
  /// Creates a [MyNavBar] that shows [items].
  const MyNavBar({
    required this.items,
    super.key,
    this.backgroundColor,
    this.currentIndex = 0,
    this.onTap,
    this.selectedItemColor,
    this.unselectedItemColor,
    this.selectedColorOpacity,
    this.itemShape = const StadiumBorder(),
    this.margin = const EdgeInsets.all(8),
    this.itemPadding = const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
    this.duration = const Duration(milliseconds: 500),
    this.curve = Curves.easeOutQuint,
    this.bottombarAlignment,
  });

  /// A list of tabs to display, ie `Home`, `Likes`, etc
  final List<MyNavBarItem> items;

  /// The tab to display.
  final int currentIndex;

  /// Returns the index of the tab that was tapped.
  final ValueChanged<int>? onTap;

  /// The background color of the bar.
  final Color? backgroundColor;

  /// The color of the icon and text when the item is selected.
  final Color? selectedItemColor;

  /// The color of the icon and text when the item is not selected.
  final Color? unselectedItemColor;

  /// The opacity of color of the touchable background when the item is selected.
  final double? selectedColorOpacity;

  /// The border shape of each item.
  final ShapeBorder itemShape;

  /// A convenience field for the margin surrounding the entire widget.
  final EdgeInsetsGeometry margin;

  /// The padding of each item.
  ///
  /// While an item is selected its title slides out after the icon, in
  /// reading order: the start padding stays before the icon and the end
  /// padding moves after the title.
  final EdgeInsetsGeometry itemPadding;

  /// The transition duration
  final Duration duration;

  /// The transition curve
  final Curve curve;

  /// The row items alignment for bottom bar.
  final MainAxisAlignment? bottombarAlignment;

  @override
  Widget build(BuildContext context) {
    final theme = MyTheme.of(context);
    final TextDirection textDirection = Directionality.of(context);
    final EdgeInsets padding = itemPadding.resolve(textDirection);
    final bool ltr = textDirection == TextDirection.ltr;
    final double startPadding = ltr ? padding.left : padding.right;
    final double endPadding = ltr ? padding.right : padding.left;
    final localizations = MaterialLocalizations.of(context);
    // The selection moves at once when the platform reduces motion.
    final Duration effectiveDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : duration;

    return ColoredBox(
      color: backgroundColor ?? context.colorScheme.secondary,
      child: SafeArea(
        minimum: margin.resolve(textDirection),
        child: Row(
          /// Using a different alignment when there are 2 items or less
          /// so it behaves the same as BottomNavigationBar.
          mainAxisAlignment: bottombarAlignment != null
              ? bottombarAlignment!
              : items.length <= 2
              ? MainAxisAlignment.spaceEvenly
              : MainAxisAlignment.spaceBetween,
          children: [
            for (final (index, item) in items.indexed)
              TweenAnimationBuilder<double>(
                tween: Tween(end: index == currentIndex ? 1.0 : 0.0),
                curve: curve,
                duration: effectiveDuration,
                builder: (context, t, _) {
                  final selectedColor =
                      item.selectedColor ??
                      selectedItemColor ??
                      theme.colorScheme.primary;

                  final unselectedColor =
                      item.unselectedColor ??
                      unselectedItemColor ??
                      theme.colorScheme.secondaryForeground;

                  return Material(
                    color: Color.lerp(
                      selectedColor.withValues(alpha: 0),
                      selectedColor.withValues(
                        alpha: selectedColorOpacity ?? 0.1,
                      ),
                      t,
                    ),
                    shape: itemShape,
                    // One focusable button per item, announced with its
                    // title (also when collapsed), position and selection.
                    child: MergeSemantics(
                      child: Semantics(
                        button: true,
                        selected: index == currentIndex,
                        label: item.semanticLabel,
                        hint: localizations.tabLabel(
                          tabIndex: index + 1,
                          tabCount: items.length,
                        ),
                        child: InkWell(
                          customBorder: itemShape,
                          splashFactory: NoSplash.splashFactory,
                          highlightColor: Colors.transparent,
                          hoverColor: Colors.transparent,
                          onTap: () => onTap?.call(index),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minWidth: kMinInteractiveDimension,
                              minHeight: kMinInteractiveDimension,
                            ),
                            child: Padding(
                              // The end padding moves to the title as it opens.
                              padding: EdgeInsetsDirectional.fromSTEB(
                                startPadding,
                                padding.top,
                                endPadding * (1 - t),
                                padding.bottom,
                              ),
                              child: Row(
                                children: [
                                  IconTheme(
                                    data: IconThemeData(
                                      color: Color.lerp(
                                        unselectedColor,
                                        selectedColor,
                                        t,
                                      ),
                                      size: 24,
                                    ),
                                    child: index == currentIndex
                                        ? item.activeIcon ?? item.icon
                                        : item.icon,
                                  ),
                                  IntrinsicHeight(
                                    child: Align(
                                      alignment: const AlignmentDirectional(
                                        -0.2,
                                        0,
                                      ),
                                      widthFactor: t,
                                      child: Padding(
                                        padding: EdgeInsetsDirectional.only(
                                          start: startPadding / 2,
                                          end: endPadding,
                                        ),
                                        child: DefaultTextStyle.merge(
                                          style: context.textTheme.bodyMedium
                                              .copyWith(
                                                color: Color.lerp(
                                                  selectedColor.withValues(
                                                    alpha: 0,
                                                  ),
                                                  selectedColor,
                                                  t,
                                                ),
                                                fontWeight: FontWeight.w600,
                                              ),
                                          child: item.title,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

/// A tab to display in a [MyNavBar]
class MyNavBarItem {
  /// Creates a [MyNavBarItem].
  MyNavBarItem({
    required this.icon,
    required this.title,
    this.selectedColor,
    this.unselectedColor,
    this.activeIcon,
    this.semanticLabel,
  });

  /// An icon to display.
  final Widget icon;

  /// An icon to display when this tab bar is active.
  final Widget? activeIcon;

  /// Text to display, ie `Home`
  final Widget title;

  /// A primary color to use for this tab.
  final Color? selectedColor;

  /// The color to display when this tab is not selected.
  final Color? unselectedColor;

  /// The name screen readers announce for the item, replacing the text of
  /// [title] and [icon]. Give one when [title] holds no text.
  final String? semanticLabel;
}
