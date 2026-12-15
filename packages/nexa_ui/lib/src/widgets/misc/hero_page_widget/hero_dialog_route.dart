import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

/// Custom [PageRoute] that creates an overlay dialog (popup effect).
///
/// Best used with a [Hero] animation.
class MyHeroDialogRoute<T> extends PageRoute<T> {
  /// Creates a route that shows the widget built by `builder` over a
  /// dimmed barrier, so a [Hero] can fly from the page into the dialog.
  MyHeroDialogRoute({
    required this._builder,
    super.settings,
    super.fullscreenDialog,
  });

  final WidgetBuilder _builder;

  @override
  bool get opaque => false;

  @override
  bool get barrierDismissible => true;

  @override
  Duration get transitionDuration => Durations.short1;

  @override
  bool get maintainState => true;

  @override
  Color get barrierColor => Colors.black54;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return _builder(context);
  }

  /// The semantic label of the barrier, [MyTranslations.dismiss].
  @override
  String get barrierLabel {
    final context = navigator?.context;
    return context == null
        ? const MyEnglishTranslations().dismiss
        : MyTranslations.of(context).dismiss;
  }
}
