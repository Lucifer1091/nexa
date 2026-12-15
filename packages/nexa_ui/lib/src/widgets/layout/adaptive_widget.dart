import 'package:material_ui/material_ui.dart';

import 'adaptive_ui.dart';

/// Base class for building different widgets at each [MyBreakpointType].
abstract class MyAdaptiveWidget extends StatelessWidget {
  /// Creates an [MyAdaptiveWidget].
  const MyAdaptiveWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return MyBreakpointLayoutBuilder(builder: _buildForBreakpoint);
  }

  Widget _buildForBreakpoint(BuildContext context, MyBreakpoint breakpoint) {
    return switch (breakpoint.type) {
      MyBreakpointType.compact => buildCompact(context),
      MyBreakpointType.medium => buildMedium(context) ?? buildCompact(context),
      MyBreakpointType.expanded =>
        buildExpanded(context) ?? buildMedium(context) ?? buildCompact(context),
      MyBreakpointType.large =>
        buildLarge(context) ??
            buildExpanded(context) ??
            buildMedium(context) ??
            buildCompact(context),
      MyBreakpointType.extraLarge =>
        buildExtraLarge(context) ??
            buildLarge(context) ??
            buildExpanded(context) ??
            buildMedium(context) ??
            buildCompact(context),
    };
  }

  /// Builds the compact layout.
  Widget buildCompact(BuildContext context);

  /// Builds the medium layout, or falls back to [buildCompact].
  Widget? buildMedium(BuildContext context) => null;

  /// Builds the expanded layout, or falls back to the nearest smaller layout.
  Widget? buildExpanded(BuildContext context) => null;

  /// Builds the large layout, or falls back to the nearest smaller layout.
  Widget? buildLarge(BuildContext context) => null;

  /// Builds the extra-large layout, or falls back to the nearest smaller layout.
  Widget? buildExtraLarge(BuildContext context) => null;
}
