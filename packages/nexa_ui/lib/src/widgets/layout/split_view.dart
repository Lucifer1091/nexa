import 'package:material_ui/material_ui.dart';

/// Shows navigation beside content when enough width is available.
class SplitView extends StatelessWidget {
  /// Creates a [SplitView].
  const SplitView({
    required this.navigationBuilder,
    required this.contentBuilder,
    super.key,
    this.breakpoint = 600,
    this.navigationWidth = 300,
  }) : assert(breakpoint >= 0, 'breakpoint must be non-negative'),
       assert(navigationWidth >= 0, 'navigationWidth must be non-negative');

  /// Builds the navigation shown beside the content on wide screens.
  final WidgetBuilder navigationBuilder;

  /// Builds the content, shown alone when there is not enough width.
  final WidgetBuilder contentBuilder;

  /// The minimum available width, in logical pixels, for the split layout.
  final double breakpoint;

  /// The width of the navigation pane, in logical pixels.
  ///
  /// It is limited to the available width.
  final double navigationWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useSplitLayout =
            constraints.hasBoundedWidth && constraints.maxWidth >= breakpoint;

        if (!useSplitLayout) return contentBuilder(context);

        final effectiveNavigationWidth = navigationWidth.clamp(
          0.0,
          constraints.maxWidth,
        );

        return Row(
          children: [
            SizedBox(
              width: effectiveNavigationWidth,
              child: navigationBuilder(context),
            ),
            Expanded(child: contentBuilder(context)),
          ],
        );
      },
    );
  }
}
