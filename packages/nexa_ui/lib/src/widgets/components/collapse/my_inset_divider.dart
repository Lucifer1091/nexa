import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

/// A hairline divider inset by 16 logical pixels from the start edge.
///
/// Used between the panels of a [MyCollapse].
class MyInsetDivider extends StatelessWidget {
  /// Creates an inset divider.
  const MyInsetDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1,
      child: Divider(
        color: context.colorScheme.border,
        indent: 16,
        endIndent: 0,
        height: 1,
        thickness: 0.5,
      ),
    );
  }
}
