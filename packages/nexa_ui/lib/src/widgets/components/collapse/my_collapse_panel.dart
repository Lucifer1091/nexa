import 'package:material_ui/material_ui.dart';

import 'my_collapse.dart';

/// Signature of a function that builds the text shown before a panel's expand
/// icon.
///
/// [isExpanded] is whether the panel is currently expanded.
typedef MyCollapseIconTextBuilder = String Function(
  BuildContext context,
  bool isExpanded,
);

/// A panel of a [MyCollapse]: a header that toggles an expandable body.
///
/// Must be used as a child of [MyCollapse]; tapping the header expands or
/// collapses the body.
class MyCollapsePanel extends ExpansionPanel {
  /// Creates a panel with the given header and [body].
  ///
  /// [isExpanded] is only used by a plain [MyCollapse]; an accordion tracks the
  /// open panel by [value] instead.
  MyCollapsePanel({
    required super.headerBuilder,
    required super.body,
    super.isExpanded,
    this.expandIconTextBuilder,
    this.value,
    super.backgroundColor,
  }) : super(canTapOnHeader: true);

  /// The identifier of the panel.
  ///
  /// Required, and unique among the panels, when the panel is used in a
  /// [MyCollapse.accordion].
  ///
  /// It also identifies the panel across rebuilds: give each panel a unique
  /// value when panels can be inserted, removed or reordered, so that their
  /// expanded state and animation stay with them. Panels without a value are
  /// identified by their position.
  final Object? value;

  /// Builds a short text shown before the expand icon, such as "Expand" or
  /// "Collapse".
  final MyCollapseIconTextBuilder? expandIconTextBuilder;
}
