import 'package:material_ui/material_ui.dart';

/// Dismisses the keyboard when the area of [child] is tapped.
///
/// Taps on any part of [child], including empty space, remove the focus from
/// the focused input.
class MyDismissKeyboard extends StatelessWidget {
  /// Creates a widget that dismisses the keyboard when [child] is tapped.
  const MyDismissKeyboard({required this.child, super.key});

  /// The widget to wrap.
  final Widget child;

  // Can be added in Context Extensions
  /// Removes the focus from the focused input of [context], which hides the
  /// keyboard.
  static void hideKeyboard(BuildContext context) {
    // https://github.com/flutter/flutter/issues/54277#issuecomment-640998757
    final currentScope = FocusScope.of(context);
    if (!currentScope.hasPrimaryFocus && currentScope.hasFocus) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // Not an action for screen readers: it would put a tap action on the
      // whole subtree and mislabel the screen as tappable.
      excludeFromSemantics: true,
      onTap: () {
        final FocusScopeNode currentFocus = FocusScope.of(context);
        if (!currentFocus.hasPrimaryFocus &&
            currentFocus.focusedChild != null) {
          FocusManager.instance.primaryFocus?.unfocus();
        }
      },
      child: child,
    );
  }
}

/// Example usage:
///
/// ```dart
/// return Navigator(
///   key: Get.nestedKey(AppStrings.GET_NESTED_KEY_1),
///   onGenerateRoute: AppPages.onGenerateRoute,
///   initialRoute: _initialRouteName,
///   observers: [MyKeyboardDismissalNavigatorObserver()],
/// );
/// ```
class MyKeyboardDismissalNavigatorObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    FocusManager.instance.primaryFocus?.unfocus();
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    FocusManager.instance.primaryFocus?.unfocus();
    super.didPop(route, previousRoute);
  }
}
