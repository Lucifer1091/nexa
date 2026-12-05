import 'package:material_ui/material_ui.dart';

/// A [TabBarView] whose swipe gesture is disabled unless [enableSwipe] is
/// true.
///
/// ```dart
/// MyTabView(
///   children: const [Text('One'), Text('Two')],
/// )
/// ```
class MyTabView extends TabBarView {
  /// Creates a [MyTabView] that shows [children], one per tab.
  ///
  /// The [physics] are only used when [enableSwipe] is true.
  const MyTabView({
    required super.children,
    super.key,
    super.controller,
    this.enableSwipe = false,
    ScrollPhysics? physics,
  }) : super(
         physics: enableSwipe
             ? physics ?? const ScrollPhysics()
             : const NeverScrollableScrollPhysics(),
       );

  /// Whether the user can switch tabs by swiping the content.
  ///
  /// Defaults to false.
  final bool enableSwipe;
}
