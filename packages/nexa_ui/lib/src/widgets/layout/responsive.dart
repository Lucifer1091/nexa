import 'package:material_ui/material_ui.dart';

import 'adaptive_ui.dart';
import 'adaptive_widget.dart';

/// Renders the nearest matching widget for the active breakpoint.
class MyResponsive extends MyAdaptiveWidget {
  /// Creates a [MyResponsive] widget.
  ///
  /// Only [compact] is required. Missing larger layouts fall back to the
  /// nearest
  /// smaller one.
  const MyResponsive({
    required this.compact,
    this.medium,
    this.expanded,
    this.large,
    this.extraLarge,
    super.key,
  });

  /// The widget shown on compact screens and as the fallback for all others.
  final Widget compact;

  /// The widget shown on medium screens.
  final Widget? medium;

  /// The widget shown on expanded screens.
  final Widget? expanded;

  /// The widget shown on large screens.
  final Widget? large;

  /// The widget shown on extra-large screens.
  final Widget? extraLarge;

  /// Lazily builds only the selected breakpoint branch.
  static Widget builder({
    required WidgetBuilder compact,
    WidgetBuilder? medium,
    WidgetBuilder? expanded,
    WidgetBuilder? large,
    WidgetBuilder? extraLarge,
  }) {
    return _ResponsiveBuilder(
      compact: compact,
      medium: medium,
      expanded: expanded,
      large: large,
      extraLarge: extraLarge,
    );
  }

  /// Retrieves a value for the active breakpoint.
  static T value<T>(
    BuildContext context, {
    required T compact,
    T? medium,
    T? expanded,
    T? large,
    T? extraLarge,
    bool listen = true,
  }) {
    final breakpoint = MyBreakpoint.of(context, listen: listen);
    return breakpoint.resolve<T>(
      compact: compact,
      medium: medium,
      expanded: expanded,
      large: large,
      extraLarge: extraLarge,
    );
  }

  /// Executes a callback for the active breakpoint.
  static void callback(
    BuildContext context, {
    required VoidCallback compact,
    VoidCallback? medium,
    VoidCallback? expanded,
    VoidCallback? large,
    VoidCallback? extraLarge,
    bool listen = false,
  }) {
    final breakpoint = MyBreakpoint.of(context, listen: listen);
    breakpoint
        .resolve<VoidCallback>(
          compact: compact,
          medium: medium,
          expanded: expanded,
          large: large,
          extraLarge: extraLarge,
        )
        .call();
  }

  @override
  Widget buildCompact(BuildContext context) => compact;

  @override
  Widget? buildMedium(BuildContext context) => medium;

  @override
  Widget? buildExpanded(BuildContext context) => expanded;

  @override
  Widget? buildLarge(BuildContext context) => large;

  @override
  Widget? buildExtraLarge(BuildContext context) => extraLarge;
}

class _ResponsiveBuilder extends MyAdaptiveWidget {
  const _ResponsiveBuilder({
    required this.compact,
    this.medium,
    this.expanded,
    this.large,
    this.extraLarge,
  });

  final WidgetBuilder compact;
  final WidgetBuilder? medium;
  final WidgetBuilder? expanded;
  final WidgetBuilder? large;
  final WidgetBuilder? extraLarge;

  @override
  Widget buildCompact(BuildContext context) => compact(context);

  @override
  Widget? buildMedium(BuildContext context) => medium?.call(context);

  @override
  Widget? buildExpanded(BuildContext context) => expanded?.call(context);

  @override
  Widget? buildLarge(BuildContext context) => large?.call(context);

  @override
  Widget? buildExtraLarge(BuildContext context) => extraLarge?.call(context);
}
