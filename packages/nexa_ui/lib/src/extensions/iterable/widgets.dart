import 'package:flutter/widgets.dart';
import 'package:nexa_core/nexa_core.dart';

/// Builds widget lists from nullable lists.
extension MyWidgetListExtension<T> on List<T>? {
  /// Maps each element to a [Widget] and returns a materialized widget list.
  ///
  /// Returns an empty list when the source list is `null` or empty.
  List<Widget> toWidgetList(Widget Function(T value) map) =>
      isBlank ? [] : [...this!.map(map)];
}
