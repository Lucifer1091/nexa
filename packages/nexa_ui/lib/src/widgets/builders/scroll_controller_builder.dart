import 'package:material_ui/material_ui.dart';

/// {@template MyScrollControllerBuilder}
/// A widget that exposes a ScrollController to the child, thereby allowing
/// widgets that require a ScrollController to be fully declarative.
/// {@endtemplate}
class MyScrollControllerBuilder extends StatefulWidget {
  /// {@macro MyScrollControllerBuilder}
  const MyScrollControllerBuilder({
    required this.builder,
    super.key,
    this.listener,
  });

  /// Builds the content with the [ScrollController] owned by this widget.
  final Widget Function(BuildContext context, ScrollController controller)
  builder;

  /// Called every time the scroll controller notifies its listeners.
  final void Function(ScrollController controller)? listener;

  @override
  State<MyScrollControllerBuilder> createState() =>
      _ScrollControllerBuilderState();
}

class _ScrollControllerBuilderState extends State<MyScrollControllerBuilder> {
  late ScrollController controller;

  @override
  void initState() {
    super.initState();
    controller = ScrollController();
    if (widget.listener != null) {
      controller.addListener(() => widget.listener!(controller));
    }
  }

  @override
  void dispose() {
    if (widget.listener != null) {
      controller.removeListener(() => widget.listener!(controller));
    }
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, controller);
  }
}
