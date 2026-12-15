import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../../utilities/my_platform.dart';

/// A [ScrollBehavior] without the glow overscroll indicator on Android and
/// Fuchsia.
///
/// It also lets scrollables be dragged with every pointer device, including the
/// mouse.
class MyNoWaveBehavior extends ScrollBehavior {
  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    if (MyPlatform.isAndroid || MyPlatform.isFuchsia) {
      return child;
    } else {
      return super.buildOverscrollIndicator(context, child, details);
    }
  }

  // Add mouse drag
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    PointerDeviceKind.trackpad,
    // The VoiceAccess sends pointer events with unknown type when scrolling
    // scrollables.
    PointerDeviceKind.unknown,
    PointerDeviceKind.mouse,
  };
}
