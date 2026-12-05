import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../constants/my_radius.dart';
import '../extensions/context/theme.dart';

/// A themed [Scrollbar] with a thin, rounded thumb in the border color.
class MyScrollbar extends StatelessWidget {
  /// Creates a [MyScrollbar] around [child].
  const MyScrollbar({
    required this.child,
    this.controller,
    super.key,
    this.theme,
  });

  /// The widget the scrollbar is attached to.
  final Widget child;

  /// The scroll controller the scrollbar listens to.
  final ScrollController? controller;

  /// The scrollbar theme to use, instead of the default thin themed one.
  final ScrollbarThemeData? theme;

  @override
  Widget build(BuildContext context) {
    return ScrollbarTheme(
      data:
          theme ??
          ScrollbarThemeData(
            crossAxisMargin: 4,
            thumbColor: WidgetStateProperty.all(context.colorScheme.border),
            radius: MyRadi.small,
            interactive: true,
            thickness: WidgetStateProperty.all(7),
          ),
      child: Scrollbar(controller: controller, child: child),
    );
  }
}

/// Scroll behavior with bouncing physics everywhere.
///
/// A [MyScrollbar] is shown for vertical scrolling on desktop platforms, and
/// Android uses a stretching overscroll indicator.
class MyScrollBehavior extends ScrollBehavior {
  /// Creates a [MyScrollBehavior].
  const MyScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics();
  }

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    // When modifying this function, consider modifying the implementation in
    // the base class ScrollBehavior as well.
    switch (axisDirectionToAxis(details.direction)) {
      case Axis.horizontal:
        return child;
      case Axis.vertical:
        switch (getPlatform(context)) {
          case TargetPlatform.linux:
          case TargetPlatform.macOS:
          case TargetPlatform.windows:
            return MyScrollbar(controller: details.controller, child: child);
          case TargetPlatform.android:
          case TargetPlatform.fuchsia:
          case TargetPlatform.iOS:
            return child;
        }
    }
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    // When modifying this function, consider modifying the implementation in
    // the base class ScrollBehavior as well.
    switch (getPlatform(context)) {
      case TargetPlatform.iOS:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        return child;
      case TargetPlatform.android:
        return StretchingOverscrollIndicator(
          axisDirection: details.direction,
          clipBehavior: details.decorationClipBehavior ?? Clip.hardEdge,
          child: child,
        );
      case TargetPlatform.fuchsia:
        break;
    }

    return GlowingOverscrollIndicator(
      axisDirection: details.direction,
      color: context.colorScheme.secondary,
      child: child,
    );
  }
}

/// Applies [MyScrollBehavior] to the scrollables below it.
class MyScrollWrapper extends StatelessWidget {
  /// Creates a [MyScrollWrapper] around [child].
  const MyScrollWrapper({
    required this.child,
    super.key,
    this.dragWithMouse = true,
    this.overscroll = true,
    this.scrollbars = true,
  });

  /// Whether to enable, respectively: dragging scrollables with a mouse,
  /// trackpad or stylus ([dragWithMouse]), overscroll indicators
  /// ([overscroll]) and scrollbars ([scrollbars]).
  ///
  /// All three default to `true`. When [dragWithMouse] is `false` the default
  /// drag devices of the platform are used.
  final bool dragWithMouse, overscroll, scrollbars;

  /// The widget whose scrollables use [MyScrollBehavior].
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: MyScrollBehavior().copyWith(
        overscroll: overscroll,
        scrollbars: scrollbars,
        dragDevices: dragWithMouse
            ? <PointerDeviceKind>{
                PointerDeviceKind.touch,
                PointerDeviceKind.mouse,
                PointerDeviceKind.stylus,
                PointerDeviceKind.invertedStylus,
                PointerDeviceKind.trackpad,
                // The VoiceAccess sends pointer events with unknown type when scrolling
                // scrollables.
                PointerDeviceKind.unknown,
              }
            : null,
      ),
      child: child,
    );
  }
}

/// Hides scrollbars and allows dragging with every pointer device for the
/// scrollables below it.
class DisableScrollbar extends StatelessWidget {
  /// Creates a [DisableScrollbar] around [child].
  const DisableScrollbar({required this.child, super.key});

  /// The widget whose scrollables have no scrollbar.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: NoThumbScrollBehavior().copyWith(scrollbars: false),
      child: child,
    );
  }
}

/// Scroll behavior without scrollbars that can be dragged with touch, mouse,
/// stylus and trackpad.
class NoThumbScrollBehavior extends ScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.invertedStylus,
  };

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
