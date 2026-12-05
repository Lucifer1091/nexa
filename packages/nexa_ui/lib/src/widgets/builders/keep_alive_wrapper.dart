import 'package:material_ui/material_ui.dart';

/// A wrapper widget that keeps its child alive using [AutomaticKeepAliveClientMixin].
///
/// This widget ensures that its child widget stays alive even when it's not visible
/// on the screen, preserving its state across different tab views or screen changes.
class KeepAliveWrapper extends StatefulWidget {
  /// Creates a [KeepAliveWrapper] around [child].
  const KeepAliveWrapper({required this.child, super.key});

  /// The widget that is kept alive.
  final Widget child;

  @override
  State<KeepAliveWrapper> createState() => _KeepAliveWrapperState();
}

/// State class for [KeepAliveWrapper], implementing [AutomaticKeepAliveClientMixin].
///
/// This state class ensures that the [KeepAliveWrapper.child] remains alive and its state
/// is preserved across different tab views or screen changes.
class _KeepAliveWrapperState extends State<KeepAliveWrapper>
    with AutomaticKeepAliveClientMixin {
  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    return widget.child;
  }

  @override
  bool get wantKeepAlive => true;
}
