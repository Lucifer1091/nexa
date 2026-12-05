import 'package:material_ui/material_ui.dart';

import 'my_sidebar.dart';

/// Controls a [MySideBar] from outside the widget.
///
/// Attach it through [MySideBar.controller]. Changing the controller notifies
/// the sidebar, which then rebuilds its items and selection.
class MySideBarController extends ChangeNotifier {
  /// The `value` of the item that the sidebar should select.
  ///
  /// Use [selectTo] to change it and notify the sidebar.
  int currentValue = 0;

  /// The items to show instead of [MySideBar.children].
  ///
  /// When empty, the sidebar uses its own children. Set it with [init].
  List<MySideItemProps> children = [];

  /// Whether the sidebar shows its loading indicator instead of the items.
  bool loading = false;

  /// Selects the item whose `value` is [value] and notifies listeners.
  ///
  /// The sidebar scrolls to the item if needed and reports the change through
  /// [MySideBar.onChanged].
  void selectTo(int value) {
    currentValue = value;
    notifyListeners();
  }

  /// Replaces [children] with [data], clears [loading] and notifies listeners.
  void init(List<MySideItemProps> data) {
    closeLoading(false, needNotify: false);
    children = data;
    notifyListeners();
  }

  /// Sets [loading] to [load] and, unless [needNotify] is false, notifies
  /// listeners.
  ///
  /// Pass false for [load] to dismiss the loading indicator.
  void closeLoading(bool load, {bool needNotify = true}) {
    loading = load;

    if (needNotify) notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
    currentValue = 0;
  }
}
