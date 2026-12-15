import 'package:material_ui/material_ui.dart';

/// A wrapper widget that keeps its child alive using [AutomaticKeepAliveClientMixin].
///
/// This widget ensures that its child widget stays alive even when it's not visible
/// on the screen, preserving its state across different tab views or screen changes.
class MyKeepAliveWrapper extends StatefulWidget {
  /// Creates a [MyKeepAliveWrapper] around [child].
  const MyKeepAliveWrapper({required this.child, super.key});

  /// The widget that is kept alive.
  final Widget child;

  @override
  State<MyKeepAliveWrapper> createState() => _KeepAliveWrapperState();
}

/// State class for [MyKeepAliveWrapper], implementing [AutomaticKeepAliveClientMixin].
///
/// This state class ensures that the [MyKeepAliveWrapper.child] remains alive and its state
/// is preserved across different tab views or screen changes.
class _KeepAliveWrapperState extends State<MyKeepAliveWrapper>
    with AutomaticKeepAliveClientMixin {
  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    return widget.child;
  }

  @override
  bool get wantKeepAlive => true;
}
