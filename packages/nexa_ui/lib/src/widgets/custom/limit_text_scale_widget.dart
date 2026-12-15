import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../extensions/context/size.dart';

/// Limits the system text scale factor for [child] to [maxTextScaleFactor].
class MyLimitTextScaleWidget extends StatelessWidget {
  /// Creates a widget that limits the text scale factor of [child].
  const MyLimitTextScaleWidget({
    required this.child,
    super.key,
    this.maxTextScaleFactor,
  });

  /// If the value is not set or set to 0,
  /// the application defaults to using the system textscale
  final double? maxTextScaleFactor;

  /// The widget whose text scale is limited.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final maxTextScale = maxTextScaleFactor ?? 0;

    if (maxTextScale > 0) {
      final limitTextScale = min(maxTextScale, context.textScaler.scale(1));

      return MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(limitTextScale)),
        child: child,
      );
    }

    return child;
  }
}
