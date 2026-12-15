import 'package:material_ui/material_ui.dart';

/// Defines a direction along an axis, either vertical or horizontal.
///
/// This is similar to [AxisDirection] but includes support for directional
/// values (start/end) that resolve based on [TextDirection].
enum MyAxisDirectional {
  /// Up direction.
  up,

  /// Down direction.
  down,

  /// Start direction (left in LTR, right in RTL).
  start,

  /// End direction (right in LTR, left in RTL).
  end;

  /// Resolves the directional axis to a concrete [AxisDirection] based on the
  /// text direction.
  ///
  /// Parameters:
  /// - [textDirection] (`TextDirection`, required): The text direction to
  /// resolve against.
  ///
  /// Returns:
  /// An [AxisDirection] corresponding to the resolved direction.
  AxisDirection resolve(TextDirection textDirection) {
    return switch ((this, textDirection)) {
      (MyAxisDirectional.up, _) => AxisDirection.up,
      (MyAxisDirectional.down, _) => AxisDirection.down,
      (MyAxisDirectional.start, TextDirection.ltr) => AxisDirection.left,
      (MyAxisDirectional.start, TextDirection.rtl) => AxisDirection.right,
      (MyAxisDirectional.end, TextDirection.ltr) => AxisDirection.right,
      (MyAxisDirectional.end, TextDirection.rtl) => AxisDirection.left,
    };
  }

  /// Returns the reversed direction.
  MyAxisDirectional get reversed => switch (this) {
    MyAxisDirectional.up => MyAxisDirectional.down,
    MyAxisDirectional.down => MyAxisDirectional.up,
    MyAxisDirectional.start => MyAxisDirectional.end,
    MyAxisDirectional.end => MyAxisDirectional.start,
  };
}

/// Base class for axis-based insets.
///
/// This allows defining insets along a single axis (start/end) which can be
/// resolved to concrete values based on [TextDirection].
abstract class MyAxisInsetsGeometry {
  /// Creates an [MyAxisInsetsGeometry].
  const MyAxisInsetsGeometry();

  /// Resolves the insets to a concrete [MyAxisInsets] based on the text
  /// direction.
  ///
  /// Parameters:
  /// - [textDirection] (`TextDirection`, required): The text direction to
  /// resolve against.
  ///
  /// Returns:
  /// An [MyAxisInsets] with resolved start/end values.
  MyAxisInsets resolve(TextDirection textDirection);
}

/// Insets along an axis with support for directionality.
class MyAxisInsets extends MyAxisInsetsGeometry {
  /// The text direction, if any.
  final TextDirection? direction;

  /// The start value.
  final double start;

  /// The end value.
  final double end;

  /// Creates an [MyAxisInsets].
  ///
  /// Parameters:
  /// - [start] (`double`, required): The start value.
  /// - [end] (`double`, required): The end value.
  const MyAxisInsets({required this.start, required this.end})
    : direction = null;
  const MyAxisInsets._(this.start, this.end, this.direction);

  /// Resolves the start and end values for a specific axis.
  ///
  /// Parameters:
  /// - [axis] (`Axis`, required): The axis to resolve for.
  ///
  /// Returns:
  /// A record containing the start and end values.
  ({double start, double end}) resolveValue(Axis axis) {
    return switch ((direction, axis)) {
      (TextDirection.ltr, Axis.horizontal) => (start: start, end: end),
      (TextDirection.rtl, Axis.horizontal) => (start: end, end: start),
      _ => (start: start, end: end),
    };
  }

  @override
  MyAxisInsets resolve(TextDirection textDirection) {
    return MyAxisInsets._(start, end, textDirection);
  }
}

/// Directional insets along an axis.
///
/// These insets are defined as start and end, and resolve to left/right or
/// right/left based on the [TextDirection].
class MyAxisInsetsDirectional extends MyAxisInsetsGeometry {
  /// The start value.
  final double start;

  /// The end value.
  final double end;

  /// Creates an [MyAxisInsetsDirectional].
  ///
  /// Parameters:
  /// - [start] (`double`, required): The start value.
  /// - [end] (`double`, required): The end value.
  const MyAxisInsetsDirectional({required this.start, required this.end});

  @override
  MyAxisInsets resolve(TextDirection textDirection) {
    return MyAxisInsets._(start, end, textDirection);
  }
}

/// Base class for axis-based alignment.
///
/// This allows defining alignment along a single axis which can be
/// resolved to concrete values based on [TextDirection].
abstract class MyAxisAlignmentGeometry {
  /// Creates an [MyAxisAlignmentGeometry].
  const MyAxisAlignmentGeometry();

  /// Resolves the alignment to a concrete [MyAxisAlignment] based on the text
  /// direction.
  ///
  /// Parameters:
  /// - [textDirection] (`TextDirection`, required): The text direction to
  /// resolve against.
  ///
  /// Returns:
  /// An [MyAxisAlignment] corresponding to the resolved alignment.
  MyAxisAlignment resolve(TextDirection textDirection);
}

/// Alignment along an axis.
///
/// Values range from -1.0 (start/left/top) to 1.0 (end/right/bottom).
class MyAxisAlignment extends MyAxisAlignmentGeometry {
  /// Alignment to the left (-1.0).
  static const MyAxisAlignment left = MyAxisAlignment(-1.0);

  /// Alignment to the right (1.0).
  static const MyAxisAlignment right = MyAxisAlignment(1.0);

  /// Alignment to the center (0.0).
  static const MyAxisAlignment center = MyAxisAlignment(0.0);

  /// The text direction, if any.
  final TextDirection? direction;

  /// The alignment value.
  final double value;

  const MyAxisAlignment._(this.direction, this.value);

  /// Creates an [MyAxisAlignment].
  ///
  /// Parameters:
  /// - [value] (`double`, required): The alignment value (-1.0 to 1.0).
  const MyAxisAlignment(this.value) : direction = null;

  /// Resolves the alignment value for a specific axis.
  ///
  /// Parameters:
  /// - [axis] (`Axis`, required): The axis to resolve for.
  ///
  /// Returns:
  /// The resolved alignment value.
  double resolveValue(Axis axis) {
    return switch ((direction, axis)) {
      (TextDirection.ltr, Axis.horizontal) => value,
      (TextDirection.rtl, Axis.horizontal) => value * -1,
      _ => value,
    };
  }

  /// Calculates the position along an axis for a given size.
  ///
  /// Parameters:
  /// - [axis] (`Axis`, required): The axis to calculate along.
  /// - [size] (`double`, required): The total size along the axis.
  ///
  /// Returns:
  /// The calculated position.
  double alongValue(Axis axis, double size) {
    final double center = size / 2;
    return center + resolveValue(axis) * center;
  }

  /// Converts this alignment to a standard [Alignment] with this as the
  /// horizontal component.
  ///
  /// Parameters:
  /// - [crossAxisAlignment] (`MyAxisAlignment`, required): The vertical alignment
  /// component.
  ///
  /// Returns:
  /// An [Alignment] combining this horizontal alignment with the given vertical
  /// alignment.
  Alignment asHorizontalAlignment(MyAxisAlignment crossAxisAlignment) {
    return Alignment(resolveValue(Axis.horizontal), crossAxisAlignment.value);
  }

  /// Converts this alignment to a standard [Alignment] with this as the
  /// vertical component.
  ///
  /// Parameters:
  /// - [crossAxisAlignment] (`MyAxisAlignment`, required): The horizontal
  /// alignment component.
  ///
  /// Returns:
  /// An [Alignment] combining this vertical alignment with the given horizontal
  /// alignment.
  Alignment asVerticalAlignment(MyAxisAlignment crossAxisAlignment) {
    return Alignment(crossAxisAlignment.value, resolveValue(Axis.vertical));
  }

  @override
  MyAxisAlignment resolve(TextDirection textDirection) {
    return MyAxisAlignment._(textDirection, value);
  }
}

/// Directional alignment along an axis.
///
/// Values range from -1.0 (start) to 1.0 (end).
class MyAxisAlignmentDirectional extends MyAxisAlignmentGeometry {
  /// Alignment to the start (-1.0).
  static const MyAxisAlignmentDirectional start = MyAxisAlignmentDirectional(
    -1.0,
  );

  /// Alignment to the end (1.0).
  static const MyAxisAlignmentDirectional end = MyAxisAlignmentDirectional(1.0);

  /// Alignment to the center (0.0).
  static const MyAxisAlignmentDirectional center = MyAxisAlignmentDirectional(
    0.0,
  );

  /// The alignment value.
  final double value;

  /// Creates an [MyAxisAlignmentDirectional].
  ///
  /// Parameters:
  /// - [value] (`double`, required): The alignment value (-1.0 to 1.0).
  const MyAxisAlignmentDirectional(this.value);

  @override
  MyAxisAlignment resolve(TextDirection textDirection) {
    return MyAxisAlignment._(textDirection, value);
  }
}
