import 'package:material_ui/material_ui.dart';

import 'package:nexa_core/nexa_core.dart';

/// The transition used by [MyPageRoute.build].
enum MyPageRouteAnimation {
  /// Fades the page in.
  Fade,

  /// Scales the page up from nothing.
  Scale,

  /// Rotates the page in.
  Rotate,

  /// Slides the page in from the end side: from the right in left-to-right
  /// text, from the left in right-to-left text.
  Slide,

  /// Slides the page in from the bottom.
  SlideBottomTop,
}

/// Builds page routes with a selectable transition animation.
abstract final class MyPageRoute<T> {
  /// App-wide default transition duration for [build], used when no
  /// duration is passed. Set it once at startup, before `runApp`.
  static Duration kDefaultTransitionDuration = 400.milliseconds;

  /// Builds a page route with the specified animation.
  static Route<T> build<T>(
    Widget child,
    MyPageRouteAnimation? animation,
    Duration? duration,
  ) {
    if (animation != null) {
      if (animation == MyPageRouteAnimation.Fade) {
        // Fade animation for page route.
        return PageRouteBuilder(
          pageBuilder: (c, a1, a2) => child,
          transitionsBuilder: (c, anim, a2, child) {
            return FadeTransition(opacity: anim, child: child);
          },
          transitionDuration: duration ?? kDefaultTransitionDuration,
        );
      } else if (animation == MyPageRouteAnimation.Rotate) {
        // Rotation animation for page route.
        return PageRouteBuilder(
          pageBuilder: (c, a1, a2) => child,
          transitionsBuilder: (c, anim, a2, child) {
            return RotationTransition(
              turns: ReverseAnimation(anim),
              child: child,
            );
          },
          transitionDuration: duration ?? kDefaultTransitionDuration,
        );
      } else if (animation == MyPageRouteAnimation.Scale) {
        // Scale animation for page route.
        return PageRouteBuilder(
          pageBuilder: (c, a1, a2) => child,
          transitionsBuilder: (c, anim, a2, child) {
            return ScaleTransition(scale: anim, child: child);
          },
          transitionDuration: duration ?? kDefaultTransitionDuration,
        );
      } else if (animation == MyPageRouteAnimation.Slide) {
        // Slide animation for page route.
        return PageRouteBuilder(
          pageBuilder: (c, a1, a2) => child,
          transitionsBuilder: (c, anim, a2, child) {
            return SlideTransition(
              textDirection: Directionality.maybeOf(c),
              position: Tween(
                begin: Offset(1, 0),
                end: Offset(0, 0),
              ).animate(anim),
              child: child,
            );
          },
          transitionDuration: duration ?? kDefaultTransitionDuration,
        );
      } else if (animation == MyPageRouteAnimation.SlideBottomTop) {
        // Slide from bottom to top animation for page route.
        return PageRouteBuilder(
          pageBuilder: (c, a1, a2) => child,
          transitionsBuilder: (c, anim, a2, child) {
            return SlideTransition(
              position: Tween(
                begin: Offset(0, 1),
                end: Offset(0, 0),
              ).animate(anim),
              child: child,
            );
          },
          transitionDuration: duration ?? kDefaultTransitionDuration,
        );
      }
    }
    // Default page route.
    return MaterialPageRoute<T>(builder: (_) => child);
  }
}
