import 'package:material_ui/material_ui.dart';

/// An [Align] that positions its child at [Alignment.topLeft].
class TopLeft extends Align {
  /// Creates a [TopLeft].
  const TopLeft({super.key, super.widthFactor, super.heightFactor, super.child})
    : super(alignment: Alignment.topLeft);
}

/// An [Align] that positions its child at [Alignment.topCenter].
class TopCenter extends Align {
  /// Creates a [TopCenter].
  const TopCenter({
    super.key,
    super.widthFactor,
    super.heightFactor,
    super.child,
  }) : super(alignment: Alignment.topCenter);
}

/// An [Align] that positions its child at [Alignment.topRight].
class TopRight extends Align {
  /// Creates a [TopRight].
  const TopRight({
    super.key,
    super.widthFactor,
    super.heightFactor,
    super.child,
  }) : super(alignment: Alignment.topRight);
}

/// An [Align] that positions its child at [Alignment.centerLeft].
class CenterLeft extends Align {
  /// Creates a [CenterLeft].
  const CenterLeft({
    super.key,
    super.widthFactor,
    super.heightFactor,
    super.child,
  }) : super(alignment: Alignment.centerLeft);
}

/// An [Align] that positions its child at [Alignment.centerRight].
class CenterRight extends Align {
  /// Creates a [CenterRight].
  const CenterRight({
    super.key,
    super.widthFactor,
    super.heightFactor,
    super.child,
  }) : super(alignment: Alignment.centerRight);
}

/// An [Align] that positions its child at [Alignment.bottomLeft].
class BottomLeft extends Align {
  /// Creates a [BottomLeft].
  const BottomLeft({
    super.key,
    super.widthFactor,
    super.heightFactor,
    super.child,
  }) : super(alignment: Alignment.bottomLeft);
}

/// An [Align] that positions its child at [Alignment.bottomCenter].
class BottomCenter extends Align {
  /// Creates a [BottomCenter].
  const BottomCenter({
    super.key,
    super.widthFactor,
    super.heightFactor,
    super.child,
  }) : super(alignment: Alignment.bottomCenter);
}

/// An [Align] that positions its child at [Alignment.bottomRight].
class BottomRight extends Align {
  /// Creates a [BottomRight].
  const BottomRight({
    super.key,
    super.widthFactor,
    super.heightFactor,
    super.child,
  }) : super(alignment: Alignment.bottomRight);
}
