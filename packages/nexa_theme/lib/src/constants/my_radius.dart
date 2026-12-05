import 'package:material_ui/material_ui.dart';

/// Corner radius scale of the design system, in logical pixels.
///
/// See [MyRadi] for [Radius] values and [MyBorderRadius] for [BorderRadius]
/// values.
class MyRadius {
  MyRadius._();

  /// Small radius, 3 logical pixels.
  static const double small = 3;

  /// Medium radius, 6 logical pixels.
  static const double medium = 6;

  /// Large radius, 9 logical pixels.
  static const double large = 9;

  /// Extra large radius, 12 logical pixels.
  static const double extraLarge = 12;

  /// Radius large enough to make any box fully rounded (pill or circle).
  static const double round = 9999;
}

/// The [MyRadius] scale as circular [Radius] values.
class MyRadi {
  MyRadi._();

  /// A [Radius] of [MyRadius.small].
  static const small = Radius.circular(MyRadius.small);

  /// A [Radius] of [MyRadius.medium].
  static const medium = Radius.circular(MyRadius.medium);

  /// A [Radius] of [MyRadius.large].
  static const large = Radius.circular(MyRadius.large);

  /// A [Radius] of [MyRadius.extraLarge].
  static const extraLarge = Radius.circular(MyRadius.extraLarge);

  /// A [Radius] of [MyRadius.round].
  static const round = Radius.circular(MyRadius.round);
}

/// The [MyRadius] scale as uniform [BorderRadius] values.
class MyBorderRadius {
  const MyBorderRadius._();

  /// A [BorderRadius] on all corners of [MyRadius.small].
  static const small = BorderRadius.all(MyRadi.small);

  /// A [BorderRadius] on all corners of [MyRadius.medium].
  static const medium = BorderRadius.all(MyRadi.medium);

  /// A [BorderRadius] on all corners of [MyRadius.large].
  static const large = BorderRadius.all(MyRadi.large);

  /// A [BorderRadius] on all corners of [MyRadius.extraLarge].
  static const extraLarge = BorderRadius.all(MyRadi.extraLarge);

  /// A [BorderRadius] on all corners of [MyRadius.round], for pill shaped
  /// boxes.
  static const round = BorderRadius.all(MyRadi.round);
}
