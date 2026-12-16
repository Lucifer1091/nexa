import 'package:material_ui/material_ui.dart';

/// Shows navigation beside content when enough width is available.
///
/// The navigation pane sits on the reading-start side: the left in
/// left-to-right text, the right in right-to-left text.
class MySplitView extends StatelessWidget {
  /// Creates a [MySplitView].
  const MySplitView({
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
  Widget build(BuildContext context) => _SplitViewBody(view: this);
}

class _SplitViewBody extends StatefulWidget {
  const _SplitViewBody({required this.view});

  final MySplitView view;

  @override
  State<_SplitViewBody> createState() => _SplitViewBodyState();
}

class _SplitViewBodyState extends State<_SplitViewBody> {
  // Moves the content between the single and split layouts without
  // remounting it, so its state survives crossing the breakpoint.
  final GlobalKey _contentKey = GlobalKey(debugLabel: 'MySplitView.content');

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    return LayoutBuilder(
      builder: (context, constraints) {
        final useSplitLayout =
            constraints.hasBoundedWidth &&
            constraints.maxWidth >= view.breakpoint;

        final content = KeyedSubtree(
          key: _contentKey,
          child: Builder(builder: view.contentBuilder),
        );

        if (!useSplitLayout) return content;

        final effectiveNavigationWidth = view.navigationWidth.clamp(
          0.0,
          constraints.maxWidth,
        );

        return Row(
          children: [
            SizedBox(
              width: effectiveNavigationWidth,
              child: view.navigationBuilder(context),
            ),
            Expanded(child: content),
          ],
        );
      },
    );
  }
}
