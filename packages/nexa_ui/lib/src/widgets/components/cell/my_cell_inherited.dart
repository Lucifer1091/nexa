import 'package:cupertino_ui/cupertino_ui.dart';

import 'my_cell_style.dart';

/// Provides a [MyCellStyle] to the [MyCell]s below it.
///
/// [MyCellGroup] inserts one so that all its cells share its style.
class MyCellInherited extends InheritedWidget {
  /// Creates an inherited widget that supplies [style] to its descendants.
  const MyCellInherited({required super.child, required this.style, super.key});

  /// The style supplied to descendant cells.
  final MyCellStyle style;

  @override
  bool updateShouldNotify(covariant MyCellInherited oldWidget) {
    return true;
  }

  /// Returns the closest [MyCellInherited] above [context], or null if none.
  static MyCellInherited? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<MyCellInherited>();
  }
}
