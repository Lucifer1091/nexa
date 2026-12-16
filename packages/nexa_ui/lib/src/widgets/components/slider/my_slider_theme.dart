// ignore_for_file: prefer_asserts_with_message

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import './my_slider.dart';

/// Formats a slider value as the text shown at the thumb and at the scale
/// marks.
typedef MyScaleFormatter = String Function(double value);

/// Signature of a function that returns a modified copy of a
/// [SliderThemeData].
typedef MyOnSliderThemeDataUpdate = SliderThemeData Function(
  SliderThemeData sliderThemeData,
);

/// Formats [value] as the thumb text of [themeData].
String _formatThumbValue(MySliderThemeData themeData, double value) {
  return themeData.scaleFormatter == null
      ? value.toStringAsFixed(2)
      : themeData.scaleFormatter!(value);
}

/// The value of the range [thumb] whose center is at [center].
///
/// Uses the values recorded by [MyRangeSlider] in
/// [MySliderMeasureData.rangeValues]. When the shapes paint a plain
/// [RangeSlider] (nothing recorded), falls back to the thumb's position on the
/// track, measured from the reading start. [padding] is the inset of the
/// thumb travel inside the recorded track bounds.
double? _rangeThumbValue(
  MySliderThemeData themeData,
  Thumb? thumb,
  Offset center,
  TextDirection? textDirection, {
  double padding = 0,
}) {
  final values = themeData.sliderMeasureData.rangeValues;
  if (values != null) return thumb == Thumb.end ? values.end : values.start;
  final trackerRect = themeData.sliderMeasureData.trackerRect;
  if (trackerRect == null) return null;
  final travel = trackerRect.width - padding * 2;
  if (travel <= 0) return themeData.min;
  var ratio = ((center.dx - trackerRect.left - padding) / travel).clamp(
    0.0,
    1.0,
  );
  if (textDirection == TextDirection.rtl) ratio = 1 - ratio;
  return (themeData.max - themeData.min) * ratio + themeData.min;
}

/// The index of the scale mark at [dx], counted from the reading start
/// ([index]) and from the physical left ([physicalIndex]).
///
/// Scale values follow the reading direction (in RTL the minimum is on the
/// right), while label placement at the track ends is physical.
({int index, int physicalIndex}) _scaleIndex({
  required double dx,
  required double markStart,
  required double perWidth,
  required int divisions,
  required TextDirection textDirection,
}) {
  final physicalIndex = ((dx - markStart) / perWidth).round();
  final index = textDirection == TextDirection.rtl
      ? divisions - physicalIndex
      : physicalIndex;
  return (index: index, physicalIndex: physicalIndex);
}

/// The appearance of a [MySlider] or [MyRangeSlider]: the Flutter
/// [SliderThemeData] plus the value range, divisions and the value texts shown
/// above the track.
///
/// The default constructor draws a thin round track; use
/// [MySliderThemeData.capsule] for a thick capsule-shaped track. The custom
/// shapes record where they paint in [sliderMeasureData].
class MySliderThemeData {
  /// Creates a [MySliderThemeData] with the round track style.
  ///
  /// The text styles default to the theme's `bodyMedium` at size 14, in the
  /// foreground color (enabled) or the muted foreground color (disabled). The
  /// value range defaults to 0 to 1. When `sliderThemeData` is given it is
  /// used as is instead of the generated style (see [sliderThemeData]).
  MySliderThemeData({
    required this.context,
    this.showScaleValue = false,
    this.showThumbValue = false,
    this.divisions,
    TextStyle? scaleTextStyle,
    TextStyle? disabledScaleTextStyle,
    TextStyle? thumbTextStyle,
    TextStyle? disabledThumbTextStyle,
    this.min = 0.0,
    this.max = 1.0,
    this.scaleFormatter,
    this.activeTrackColor,
    this.inactiveTrackColor,
    SliderThemeData? sliderThemeData,
  }) : _baseSliderThemeData = sliderThemeData,
       scaleTextStyle =
           scaleTextStyle ??
           context.textTheme.bodyMedium.copyWith(
             fontSize: 14,
             color: context.colorScheme.foreground,
           ),
       disabledScaleTextStyle =
           disabledScaleTextStyle ??
           context.textTheme.bodyMedium.copyWith(
             fontSize: 14,
             color: context.colorScheme.mutedForeground,
           ),
       thumbTextStyle =
           thumbTextStyle ??
           context.textTheme.bodyMedium.copyWith(
             fontSize: 14,
             color: context.colorScheme.foreground,
           ),
       disabledThumbTextStyle =
           disabledThumbTextStyle ??
           context.textTheme.bodyMedium.copyWith(
             fontSize: 14,
             color: context.colorScheme.mutedForeground,
           ),
       _capsule = false;

  /// Creates a [MySliderThemeData] with the capsule track style.
  ///
  /// The parameters are the same as in the default constructor.
  MySliderThemeData.capsule({
    required this.context,
    this.showScaleValue = false,
    this.showThumbValue = false,
    this.divisions,
    TextStyle? scaleTextStyle,
    TextStyle? disabledScaleTextStyle,
    TextStyle? thumbTextStyle,
    TextStyle? disabledThumbTextStyle,
    this.min = 0.0,
    this.max = 1.0,
    this.scaleFormatter,
    this.activeTrackColor,
    this.inactiveTrackColor,
    SliderThemeData? sliderThemeData,
  }) : _baseSliderThemeData = sliderThemeData,
       scaleTextStyle =
           scaleTextStyle ??
           context.textTheme.bodyMedium.copyWith(
             fontSize: 14,
             color: context.colorScheme.foreground,
           ),
       disabledScaleTextStyle =
           disabledScaleTextStyle ??
           context.textTheme.bodyMedium.copyWith(
             fontSize: 14,
             color: context.colorScheme.mutedForeground,
           ),
       thumbTextStyle =
           thumbTextStyle ??
           context.textTheme.bodyMedium.copyWith(
             fontSize: 14,
             color: context.colorScheme.foreground,
           ),
       disabledThumbTextStyle =
           disabledThumbTextStyle ??
           context.textTheme.bodyMedium.copyWith(
             fontSize: 14,
             color: context.colorScheme.mutedForeground,
           ),
       _capsule = true;

  /// Whether the current value is shown above the thumb.
  final bool showThumbValue;

  /// The style of the thumb value text while enabled; defaults to the theme's
  /// `bodyMedium` at size 14.
  final TextStyle? thumbTextStyle;

  /// The style of the thumb value text while disabled.
  final TextStyle disabledThumbTextStyle;

  /// Whether the values of the divisions are shown above the track.
  ///
  /// Requires [divisions] to be set.
  final bool showScaleValue;

  /// Formats the values shown at the thumb and at the scale marks.
  ///
  /// When null, the value is shown as is.
  final MyScaleFormatter? scaleFormatter;

  /// The style of the scale texts while enabled; defaults to the theme's
  /// `bodyMedium` at size 14.
  final TextStyle? scaleTextStyle;

  /// The style of the scale texts while disabled.
  final TextStyle disabledScaleTextStyle;

  /// The number of discrete divisions of the range; when null the slider is
  /// continuous.
  final int? divisions;

  /// The lowest selectable value; defaults to 0.
  final double min;

  /// The highest selectable value; defaults to 1.
  final double max;

  /// The positions recorded by the slider shapes while painting.
  ///
  /// Used to detect taps on the thumb value text.
  final MySliderMeasureData sliderMeasureData = MySliderMeasureData();

  /// The slider theme passed to the constructor, if any.
  final SliderThemeData? _baseSliderThemeData;

  /// The updates applied by [updateSliderThemeData], in order.
  final List<MyOnSliderThemeDataUpdate> _updates = [];

  /// The resolved [sliderThemeData], created on first access.
  SliderThemeData? _sliderThemeData;

  /// The build context used to resolve the theme colors and text styles.
  final BuildContext context;
  final bool _capsule;

  /// The color of the active part of the track; defaults to the theme's
  /// primary color.
  final Color? activeTrackColor;

  /// The color of the inactive part of the track; defaults to the theme's
  /// secondary color.
  final Color? inactiveTrackColor;

  /// The Flutter slider theme used by the slider, created on first access.
  ///
  /// It is the `sliderThemeData` passed to the constructor or, when none was
  /// passed, the generated [capsule] or [normal] style, with every
  /// [updateSliderThemeData] update applied.
  SliderThemeData get sliderThemeData {
    return _sliderThemeData ??= _updates.fold<SliderThemeData>(
      _baseSliderThemeData ?? (_capsule ? capsule() : normal()),
      (data, update) => update(data),
    );
  }

  /// Replaces [sliderThemeData] with the result of
  /// [onSliderThemeDataUpdate], which receives the current value.
  ///
  /// The update is also applied to copies made by [copyWith].
  void updateSliderThemeData(
    MyOnSliderThemeDataUpdate onSliderThemeDataUpdate,
  ) {
    final current = sliderThemeData;
    _updates.add(onSliderThemeDataUpdate);
    _sliderThemeData = onSliderThemeDataUpdate(current);
  }

  /// Returns the round track style.
  SliderThemeData normal() {
    return SliderThemeData(
      trackHeight: 4,
      activeTrackColor: activeTrackColor ?? context.colorScheme.primary,
      inactiveTrackColor: inactiveTrackColor ?? context.colorScheme.secondary,
      disabledActiveTrackColor: context.colorScheme.primary.withValues(
        alpha: 0.5,
      ),
      disabledInactiveTrackColor: context.colorScheme.muted,
      activeTickMarkColor: context.colorScheme.primary,
      inactiveTickMarkColor: context.colorScheme.border,
      disabledActiveTickMarkColor: context.colorScheme.primary.withValues(
        alpha: 0.3,
      ),
      disabledInactiveTickMarkColor: context.colorScheme.muted,
      thumbColor: context.colorScheme.background,
      disabledThumbColor: context.colorScheme.muted,
      overlayShape: const MyNoOverlayShape(),
      tickMarkShape: MyRoundSliderTickMarkShape(themeData: this),
      thumbShape: MyRoundSliderThumbShape(context: context, themeData: this),
      trackShape: MyRoundedRectSliderTrackShape(themeData: this),
      rangeTickMarkShape: MyRoundRangeSliderTickMarkShape(themeData: this),
      rangeThumbShape: MyRoundRangeSliderThumbShape(
        context: context,
        themeData: this,
      ),
      rangeTrackShape: MyRoundedRectRangeSliderTrackShape(themeData: this),
      showValueIndicator: ShowValueIndicator.never,
    );
  }

  /// Returns the capsule track style.
  SliderThemeData capsule() {
    return SliderThemeData(
      trackShape: MyCapsuleRectSliderTrackShape(
        themeData: this,
        trackColorWhenShowScale: context.colorScheme.secondary,
      ),
      tickMarkShape: MyCapsuleSliderTickMarkShape(themeData: this),
      thumbShape: MyCapsuleSliderThumbShape(context: context, themeData: this),
      rangeTrackShape: MyCapsuleRectRangeSliderTrackShape(
        themeData: this,
        trackColorWhenShowScale: context.colorScheme.secondary,
      ),
      rangeTickMarkShape: MyCapsuleRangeSliderTickMarkShape(themeData: this),
      rangeThumbShape: MyCapsuleRangeSliderThumbShape(
        context: context,
        themeData: this,
      ),
      activeTickMarkColor: context.colorScheme.background,
      inactiveTickMarkColor: context.colorScheme.border,
      disabledActiveTickMarkColor: context.colorScheme.primary.withValues(
        alpha: 0.3,
      ),
      disabledInactiveTickMarkColor: context.colorScheme.muted,
      thumbColor: context.colorScheme.background,
      disabledThumbColor: context.colorScheme.muted,
      trackHeight: 24,
      activeTrackColor: activeTrackColor ?? context.colorScheme.primary,
      inactiveTrackColor: inactiveTrackColor ?? context.colorScheme.secondary,
      disabledActiveTrackColor: context.colorScheme.primary.withValues(
        alpha: 0.5,
      ),
      disabledInactiveTrackColor: context.colorScheme.muted,
      overlayShape: const MyNoOverlayShape(),
      showValueIndicator: ShowValueIndicator.never,
    );
  }

  /// Returns a copy with the given fields replaced.
  ///
  /// The copy keeps the track style (round or [MySliderThemeData.capsule]).
  /// When [sliderThemeData] is given the copy uses it as is; otherwise the
  /// copy keeps the `sliderThemeData` passed to the constructor, or generates
  /// its own style, and repeats every [updateSliderThemeData] update. The
  /// generated shapes record their measurements in the copy's
  /// [sliderMeasureData].
  MySliderThemeData copyWith({
    SliderThemeData? sliderThemeData,
    bool? showScaleValue,
    bool? showThumbValue,
    TextStyle? disabledScaleTextStyle,
    TextStyle? disabledThumbTextStyle,
    TextStyle? scaleTextStyle,
    TextStyle? thumbTextStyle,
    int? divisions,
    double? min,
    double? max,
    MyScaleFormatter? scaleFormatter,
    Color? activeTrackColor,
    Color? inactiveTrackColor,
  }) {
    final create = _capsule ? MySliderThemeData.capsule : MySliderThemeData.new;
    final copy = create(
      context: context,
      sliderThemeData: sliderThemeData ?? _baseSliderThemeData,
      showScaleValue: showScaleValue ?? this.showScaleValue,
      showThumbValue: showThumbValue ?? this.showThumbValue,
      disabledScaleTextStyle:
          disabledScaleTextStyle ?? this.disabledScaleTextStyle,
      disabledThumbTextStyle:
          disabledThumbTextStyle ?? this.disabledThumbTextStyle,
      scaleTextStyle: scaleTextStyle ?? this.scaleTextStyle,
      thumbTextStyle: thumbTextStyle ?? this.thumbTextStyle,
      divisions: divisions ?? this.divisions,
      min: min ?? this.min,
      max: max ?? this.max,
      scaleFormatter: scaleFormatter ?? this.scaleFormatter,
      activeTrackColor: activeTrackColor ?? this.activeTrackColor,
      inactiveTrackColor: inactiveTrackColor ?? this.inactiveTrackColor,
    );
    if (sliderThemeData == null) copy._updates.addAll(_updates);
    return copy;
  }
}

/// Positions recorded by the slider shapes while they paint.
///
/// Used to find out whether a tap hit the thumb value text.
class MySliderMeasureData {
  /// The bounds of the track.
  Rect? trackerRect;

  /// The center of the thumb.
  Offset? thumbCenter;

  /// The bounds of the value text above the thumb of a [MySlider].
  Rect? thumbTextRect;

  /// The bounds of the value text above the start thumb of a [MyRangeSlider].
  Rect? startRangeThumbTextRect;

  /// The bounds of the value text above the end thumb of a [MyRangeSlider].
  Rect? endRangeThumbTextRect;

  /// The values of the [MyRangeSlider] being painted, recorded by the slider
  /// on every build.
  ///
  /// The range thumb shapes read their value texts from here instead of
  /// deriving them from pixel positions, so the texts are exact and follow the
  /// reading direction. Null when the shapes paint a plain [RangeSlider].
  RangeValues? rangeValues;
}

/// A slider track with rounded outer ends, in two segments for the active and
/// inactive parts.
///
/// Part of the round style of [MySliderThemeData]; records the track bounds in
/// [MySliderThemeData.sliderMeasureData].
class MyRoundedRectSliderTrackShape extends SliderTrackShape
    with BaseSliderTrackShape {
  /// Create a slider track that draws two rectangles with rounded outer edges.
  const MyRoundedRectSliderTrackShape({required this.themeData});

  /// The theme data that configures the track and receives its measurements.
  final MySliderThemeData themeData;

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isDiscrete = false,
    bool isEnabled = false,
    double additionalActiveTrackHeight = 2,
  }) {
    assert(sliderTheme.disabledActiveTrackColor != null);
    assert(sliderTheme.disabledInactiveTrackColor != null);
    assert(sliderTheme.activeTrackColor != null);
    assert(sliderTheme.inactiveTrackColor != null);
    assert(sliderTheme.thumbShape != null);
    // If the slider [SliderThemeData.trackHeight] is less than or equal to 0,
    // then it makes no difference whether the track is painted or not,
    // therefore the painting can be a no-op.
    if (sliderTheme.trackHeight == null || sliderTheme.trackHeight! <= 0) {
      return;
    }

    // Assign the track segment paints, which are leading: active and
    // trailing: inactive.
    final activeTrackColorTween = ColorTween(
      begin: sliderTheme.disabledActiveTrackColor,
      end: sliderTheme.activeTrackColor,
    );
    final inactiveTrackColorTween = ColorTween(
      begin: sliderTheme.disabledInactiveTrackColor,
      end: sliderTheme.inactiveTrackColor,
    );
    final activePaint = Paint()
      ..color = activeTrackColorTween.evaluate(enableAnimation)!;
    final inactivePaint = Paint()
      ..color = inactiveTrackColorTween.evaluate(enableAnimation)!;
    final Paint leftTrackPaint;
    final Paint rightTrackPaint;

    switch (textDirection) {
      case TextDirection.ltr:
        leftTrackPaint = activePaint;
        rightTrackPaint = inactivePaint;
      case TextDirection.rtl:
        leftTrackPaint = inactivePaint;
        rightTrackPaint = activePaint;
    }

    final trackRect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );

    // record size ,Use it when calculating thumb text position
    themeData.sliderMeasureData.trackerRect = trackRect;
    final trackRadius = Radius.circular(trackRect.height / 2);
    final activeTrackRadius = Radius.circular(
      (trackRect.height + additionalActiveTrackHeight) / 2,
    );

    context.canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        trackRect.left,
        (textDirection == TextDirection.rtl)
            ? trackRect.top - (additionalActiveTrackHeight / 2)
            : trackRect.top,
        thumbCenter.dx,
        (textDirection == TextDirection.rtl)
            ? trackRect.bottom + (additionalActiveTrackHeight / 2)
            : trackRect.bottom,
        topLeft: (textDirection == TextDirection.ltr)
            ? activeTrackRadius
            : trackRadius,
        bottomLeft: (textDirection == TextDirection.ltr)
            ? activeTrackRadius
            : trackRadius,
      ),
      leftTrackPaint,
    );

    context.canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        thumbCenter.dx,
        (textDirection == TextDirection.rtl)
            ? trackRect.top - (additionalActiveTrackHeight / 2)
            : trackRect.top,
        trackRect.right,
        (textDirection == TextDirection.rtl)
            ? trackRect.bottom + (additionalActiveTrackHeight / 2)
            : trackRect.bottom,
        topRight: (textDirection == TextDirection.rtl)
            ? activeTrackRadius
            : trackRadius,
        bottomRight: (textDirection == TextDirection.rtl)
            ? activeTrackRadius
            : trackRadius,
      ),
      rightTrackPaint,
    );
  }
}

/// A slider thumb that draws a circle, with the value text above it when
/// [MySliderThemeData.showThumbValue] is true.
class MyRoundSliderThumbShape extends SliderComponentShape {
  /// Create a slider thumb that draws a circle.
  const MyRoundSliderThumbShape({
    required this.context,
    required this.themeData,
    this.enabledThumbRadius = 10.0,
    this.disabledThumbRadius,
    this.elevation = 4.0,
    this.pressedElevation = 4.0,
  });

  /// The build context used to resolve the theme colors and text styles.
  final BuildContext context;

  /// The preferred radius of the round thumb shape when the slider is enabled.
  ///
  /// If it is not provided, then the Material Design default of 10 is used.
  final double enabledThumbRadius;

  /// The preferred radius of the round thumb shape when the slider is disabled.
  ///
  /// If no disabledRadius is provided, then it is equal to the
  /// [enabledThumbRadius]
  final double? disabledThumbRadius;

  double get _disabledThumbRadius => disabledThumbRadius ?? enabledThumbRadius;

  /// The resting elevation adds shadow to the unpressed thumb.
  ///
  /// The default is 4.
  ///
  /// Use 0 for no shadow. The higher the value, the larger the shadow. For
  /// example, a value of 12 will create a very large shadow.
  ///
  final double elevation;

  /// The pressed elevation adds shadow to the pressed thumb.
  ///
  /// The default is 4.
  ///
  /// Use 0 for no shadow. The higher the value, the larger the shadow. For
  /// example, a value of 12 will create a very large shadow.
  final double pressedElevation;

  /// The theme data that configures the thumb and receives its measurements.
  final MySliderThemeData themeData;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return Size.fromRadius(
      isEnabled ? enabledThumbRadius : _disabledThumbRadius,
    );
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    assert(sliderTheme.disabledThumbColor != null);
    assert(sliderTheme.thumbColor != null);

    final canvas = context.canvas;
    final radiusTween = Tween<double>(
      begin: _disabledThumbRadius,
      end: enabledThumbRadius,
    );
    final colorTween = ColorTween(
      begin: sliderTheme.disabledThumbColor,
      end: sliderTheme.thumbColor,
    );

    final color = colorTween.evaluate(enableAnimation)!;
    final radius = radiusTween.evaluate(enableAnimation);

    final elevationTween = Tween<double>(
      begin: elevation,
      end: pressedElevation,
    );

    final evaluatedElevation = elevationTween.evaluate(activationAnimation);
    final path = Path()
      ..addArc(
        Rect.fromCenter(center: center, width: 2 * radius, height: 2 * radius),
        0,
        math.pi * 2,
      );

    final paintShadows = true;

    if (paintShadows) {
      canvas.drawShadow(
        path,
        const Color.fromRGBO(0, 0, 0, 0.5),
        evaluatedElevation,
        true,
      );
    }

    // Draw the thumb text. `value` is the slider's normalized value, so the
    // text does not depend on the thumb's pixel position (which is mirrored
    // in RTL).
    if (themeData.showThumbValue) {
      final thumbValue =
          (themeData.max - themeData.min) * value + themeData.min;
      final formatterValue = _formatThumbValue(themeData, thumbValue);
      // Plot values
      final painter = TextPainter(
        text: TextSpan(
          text: formatterValue,
          style: enableAnimation.value > 0
              ? themeData.thumbTextStyle
              : themeData.disabledThumbTextStyle,
        ),
        textDirection: textDirection,
        textAlign: TextAlign.center,
      )..layout(maxWidth: 100);

      final textPosition = Offset(
        center.dx - painter.width / 2,
        center.dy - painter.height - 14,
      );
      painter.paint(context.canvas, textPosition);
      themeData.sliderMeasureData.thumbTextRect = Rect.fromLTWH(
        center.dx - painter.width / 2,
        center.dy - painter.height - 14,
        painter.width,
        painter.height,
      );
      painter.dispose();
    }
    final paint = Paint()..color = color;
    canvas
      ..drawCircle(center, radius, paint)
      ..drawArc(
        Rect.fromCircle(center: center, radius: radius),
        0,
        2 * math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = this.context.colorScheme.primary,
      );
  }
}

/// The system is used to draw Overlay. No drawing is done here, only the width
/// and height calculation of the slider is done
class MyNoOverlayShape extends SliderComponentShape {
  /// Creates a [MyNoOverlayShape].
  const MyNoOverlayShape();

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return const Size(0, 40);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {}
}

/// A slider tick mark that draws a circle, with the scale value text above
/// it when [MySliderThemeData.showScaleValue] is true.
class MyRoundSliderTickMarkShape extends SliderTickMarkShape {
  /// Create a slider tick mark that draws a circle.
  const MyRoundSliderTickMarkShape({
    required this.themeData,
    this.tickMarkRadius,
  });

  /// The preferred radius of the round tick mark.
  ///
  /// If it is not provided, then a radius of 4 is used.
  final double? tickMarkRadius;

  /// The theme data that configures the tick marks.
  final MySliderThemeData themeData;

  @override
  Size getPreferredSize({
    required SliderThemeData sliderTheme,
    required bool isEnabled,
  }) {
    assert(sliderTheme.trackHeight != null);
    // The tick marks are tiny circles. If no radius is provided, then the
    // radius is defaulted to be a fraction of the
    // [SliderThemeData.trackHeight]. The fraction is 1/4.
    return Size.fromRadius(tickMarkRadius ?? 4);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    required bool isEnabled,
  }) {
    assert(sliderTheme.disabledActiveTickMarkColor != null);
    assert(sliderTheme.disabledInactiveTickMarkColor != null);
    assert(sliderTheme.activeTickMarkColor != null);
    assert(sliderTheme.inactiveTickMarkColor != null);
    // The paint color of the tick mark depends on its position relative
    // to the thumb and the text direction.
    Color? begin;
    Color? end;
    switch (textDirection) {
      case TextDirection.ltr:
        final isTickMarkRightOfThumb = center.dx > thumbCenter.dx;
        begin = isTickMarkRightOfThumb
            ? sliderTheme.disabledInactiveTickMarkColor
            : sliderTheme.disabledActiveTickMarkColor;
        end = isTickMarkRightOfThumb
            ? sliderTheme.inactiveTickMarkColor
            : sliderTheme.activeTickMarkColor;
      case TextDirection.rtl:
        final isTickMarkLeftOfThumb = center.dx < thumbCenter.dx;
        begin = isTickMarkLeftOfThumb
            ? sliderTheme.disabledInactiveTickMarkColor
            : sliderTheme.disabledActiveTickMarkColor;
        end = isTickMarkLeftOfThumb
            ? sliderTheme.inactiveTickMarkColor
            : sliderTheme.activeTickMarkColor;
    }
    final paint = Paint()
      ..color = ColorTween(begin: begin, end: end).evaluate(enableAnimation)!;

    // The tick marks are tiny circles that are the same height as the track.
    final tickMarkRadius =
        getPreferredSize(isEnabled: isEnabled, sliderTheme: sliderTheme).width /
        2;
    if (tickMarkRadius > 0 && themeData.showScaleValue) {
      assert(themeData.divisions != null);
      final rect = sliderTheme.trackShape?.getPreferredRect(
        parentBox: parentBox,
        sliderTheme: sliderTheme,
      );
      if (rect != null && themeData.divisions! > 0) {
        // The height of the track
        final trackHeight = rect.bottom - rect.top;
        // The length from the leftmost scale center to the rightmost scale center
        final markWidth = (rect.right - rect.left) - trackHeight;
        // The starting point of the leftmost scale
        final markStart = rect.left + trackHeight / 2;
        // The width of each tick
        final perWidth = markWidth / themeData.divisions!;
        assert(perWidth > 0);
        // The scale mark index, counted from the reading start; label
        // placement at the ends uses the physical index.
        final (:index, :physicalIndex) = _scaleIndex(
          dx: center.dx,
          markStart: markStart,
          perWidth: perWidth,
          divisions: themeData.divisions!,
          textDirection: textDirection,
        );
        // Get the current scale value
        final value =
            themeData.min +
            index * ((themeData.max - themeData.min) / themeData.divisions!);
        // Format numeric value
        final valueFormatter = themeData.scaleFormatter != null
            ? themeData.scaleFormatter!(value)
            : value.toString();
        // Draw the value of the scale
        final painter = TextPainter(
          text: TextSpan(
            text: valueFormatter,
            style: enableAnimation.value > 0
                ? themeData.scaleTextStyle
                : themeData.disabledScaleTextStyle,
          ),
          textDirection: textDirection,
          textAlign: TextAlign.center,
        )..layout(maxWidth: 100);
        // drawn x
        var x = center.dx - painter.size.width / 2;
        if (physicalIndex == 0) {
          x = center.dx - trackHeight;
        } else if (physicalIndex == themeData.divisions) {
          x = center.dx - painter.size.width + trackHeight;
        }
        painter.paint(
          context.canvas,
          Offset(x, center.dy - painter.height - 14),
        );
        painter.dispose();
      }
      // draw ticks
      context.canvas.drawCircle(center, tickMarkRadius, paint);
    }
  }
}

/// Base track shape that provides an implementation of [getPreferredRect] for
/// default sizing.
///
/// The height is set from [SliderThemeData.trackHeight] and the width of the
/// parent box less the larger of the widths of [SliderThemeData.rangeThumbShape] and
/// [SliderThemeData.overlayShape].
///
/// See also:
///
///  * [RectangularRangeSliderTrackShape], which is a track shape with sharp
///    rectangular edges
mixin _BaseRangeSliderTrackShape {
  /// Returns a rect that represents the track bounds that fits within the
  /// [Slider].
  ///
  /// The width is the width of the [Slider] or [RangeSlider], but padded by
  /// the max of the overlay and thumb radius. The height is defined by the
  /// [SliderThemeData.trackHeight].
  ///
  /// The [Rect] is centered both horizontally and vertically within the slider
  /// bounds.
  Rect getPreferredRect({
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    Offset offset = Offset.zero,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    assert(sliderTheme.rangeThumbShape != null);
    assert(sliderTheme.overlayShape != null);
    final thumbWidth = sliderTheme.rangeThumbShape!
        .getPreferredSize(isEnabled, isDiscrete)
        .width;
    final overlayWidth = sliderTheme.overlayShape!
        .getPreferredSize(isEnabled, isDiscrete)
        .width;
    final trackHeight = sliderTheme.trackHeight!;
    assert(overlayWidth >= 0);
    assert(trackHeight >= 0);

    final trackLeft = offset.dx + math.max(overlayWidth / 2, thumbWidth / 2);
    final trackTop = offset.dy + (parentBox.size.height - trackHeight) / 2;
    final trackRight =
        trackLeft + parentBox.size.width - math.max(thumbWidth, overlayWidth);
    final trackBottom = trackTop + trackHeight;
    final rect = Rect.fromLTRB(
      math.min(trackLeft, trackRight),
      trackTop,
      math.max(trackLeft, trackRight),
      trackBottom,
    );
    // If the parentBox'size less than slider's size the trackRight will be less than trackLeft, so switch them.
    return rect;
  }
}

/// The default shape of a [MyRangeSlider]'s track.
///
/// It paints a solid colored rectangle with rounded edges, vertically centered
/// in the `parentBox`. The track rectangle extends to the bounds of the
/// `parentBox`, but is padded by the larger of [RoundSliderOverlayShape]'s
/// radius and [RoundRangeSliderThumbShape]'s radius. The height is defined by
/// the [SliderThemeData.trackHeight]. The color is determined by the
/// [RangeSlider]'s enabled state and the track segment's active state which are
/// defined by:
///   [SliderThemeData.activeTrackColor],
///   [SliderThemeData.inactiveTrackColor],
///   [SliderThemeData.disabledActiveTrackColor],
///   [SliderThemeData.disabledInactiveTrackColor].
///
/// {@macro flutter.material.RangeSliderTickMarkShape.paint.trackSegment}
///
/// ![A range slider widget, consisting of 5 divisions and showing the rounded rect range slider track shape.]
/// (https://flutter.github.io/assets-for-api-docs/assets/material/rounded_rect_range_slider_track_shape.png)
///
/// See also:
///
///  * [RangeSlider], for the component that is meant to display this shape.
///  * [SliderThemeData], where an instance of this class is set to inform the
///    slider of the visual details of the its track.
///  * [RangeSliderTrackShape], which can be used to create custom shapes for
///    the [RangeSlider]'s track.
///  * [RectangularRangeSliderTrackShape], for a similar track with sharp edges.
class MyRoundedRectRangeSliderTrackShape extends RangeSliderTrackShape
    with _BaseRangeSliderTrackShape {
  /// Create a slider track with rounded outer edges.
  ///
  /// The middle track segment is the selected range and is active, and the two
  /// outer track segments are inactive.
  const MyRoundedRectRangeSliderTrackShape({required this.themeData});

  /// The theme data that configures the track and receives its measurements.
  final MySliderThemeData themeData;

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset startThumbCenter,
    required Offset endThumbCenter,
    required TextDirection textDirection,
    bool isEnabled = false,
    bool isDiscrete = false,
    double additionalActiveTrackHeight = 0,
  }) {
    assert(sliderTheme.disabledActiveTrackColor != null);
    assert(sliderTheme.disabledInactiveTrackColor != null);
    assert(sliderTheme.activeTrackColor != null);
    assert(sliderTheme.inactiveTrackColor != null);
    assert(sliderTheme.rangeThumbShape != null);

    if (sliderTheme.trackHeight == null || sliderTheme.trackHeight! <= 0) {
      return;
    }

    // Assign the track segment paints, which are left: active, right: inactive,
    // but reversed for right to left text.
    final activeTrackColorTween = ColorTween(
      begin: sliderTheme.disabledActiveTrackColor,
      end: sliderTheme.activeTrackColor,
    );
    final inactiveTrackColorTween = ColorTween(
      begin: sliderTheme.disabledInactiveTrackColor,
      end: sliderTheme.inactiveTrackColor,
    );
    final activePaint = Paint()
      ..color = activeTrackColorTween.evaluate(enableAnimation)!;
    final inactivePaint = Paint()
      ..color = inactiveTrackColorTween.evaluate(enableAnimation)!;

    final Offset leftThumbOffset;
    final Offset rightThumbOffset;
    switch (textDirection) {
      case TextDirection.ltr:
        leftThumbOffset = startThumbCenter;
        rightThumbOffset = endThumbCenter;
      case TextDirection.rtl:
        leftThumbOffset = endThumbCenter;
        rightThumbOffset = startThumbCenter;
    }
    final thumbSize = sliderTheme.rangeThumbShape!.getPreferredSize(
      isEnabled,
      isDiscrete,
    );
    final thumbRadius = thumbSize.width / 2;
    assert(thumbRadius > 0);

    final trackRect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    themeData.sliderMeasureData.trackerRect = trackRect;

    final trackRadius = Radius.circular(trackRect.height / 2);

    context.canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        trackRect.left,
        trackRect.top,
        leftThumbOffset.dx,
        trackRect.bottom,
        topLeft: trackRadius,
        bottomLeft: trackRadius,
      ),
      inactivePaint,
    );
    context.canvas.drawRect(
      Rect.fromLTRB(
        leftThumbOffset.dx,
        trackRect.top - (additionalActiveTrackHeight / 2),
        rightThumbOffset.dx,
        trackRect.bottom + (additionalActiveTrackHeight / 2),
      ),
      activePaint,
    );
    context.canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        rightThumbOffset.dx,
        trackRect.top,
        trackRect.right,
        trackRect.bottom,
        topRight: trackRadius,
        bottomRight: trackRadius,
      ),
      inactivePaint,
    );
  }
}

/// The default shape of a [RangeSlider]'s thumbs.
///
/// There is a shadow for the resting and pressed state.
///
/// ![A slider widget, consisting of 5 divisions and showing the round range slider thumb shape.]
/// (https://flutter.github.io/assets-for-api-docs/assets/material/round_range_slider_thumb_shape.png)
///
/// See also:
///
///  * [RangeSlider], which includes thumbs defined by this shape.
///  * [SliderTheme], which can be used to configure the thumb shapes of all
///    range sliders in a widget subtree.
class MyRoundRangeSliderThumbShape extends RangeSliderThumbShape {
  /// Create a slider thumb that draws a circle.
  const MyRoundRangeSliderThumbShape({
    required this.context,
    required this.themeData,
    this.enabledThumbRadius = 10.0,
    this.disabledThumbRadius,
    this.elevation = 3.0,
    this.pressedElevation = 3.0,
  });

  /// The build context used to resolve the theme colors and text styles.
  final BuildContext context;

  /// The preferred radius of the round thumb shape when the slider is enabled.
  ///
  /// If it is not provided, then the Material Design default of 10 is used.
  final double enabledThumbRadius;

  /// The preferred radius of the round thumb shape when the slider is disabled.
  ///
  /// If no disabledRadius is provided, then it is equal to the
  /// [enabledThumbRadius].
  final double? disabledThumbRadius;

  double get _disabledThumbRadius => disabledThumbRadius ?? enabledThumbRadius;

  /// The resting elevation adds shadow to the unpressed thumb.
  ///
  /// The default is 3.
  final double elevation;

  /// The pressed elevation adds shadow to the pressed thumb.
  ///
  /// The default is 3.
  final double pressedElevation;

  /// The theme data that configures the thumb and receives its measurements.
  final MySliderThemeData themeData;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return Size.fromRadius(
      isEnabled ? enabledThumbRadius : _disabledThumbRadius,
    );
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required SliderThemeData sliderTheme,
    bool isDiscrete = false,
    bool isEnabled = false,
    bool? isOnTop,
    TextDirection? textDirection,
    Thumb? thumb,
    bool? isPressed,
  }) {
    assert(sliderTheme.showValueIndicator != null);
    assert(sliderTheme.overlappingShapeStrokeColor != null);
    final canvas = context.canvas;
    final radiusTween = Tween<double>(
      begin: _disabledThumbRadius,
      end: enabledThumbRadius,
    );
    final colorTween = ColorTween(
      begin: sliderTheme.disabledThumbColor,
      end: sliderTheme.thumbColor,
    );
    final radius = radiusTween.evaluate(enableAnimation);
    final elevationTween = Tween<double>(
      begin: elevation,
      end: pressedElevation,
    );

    // Add a stroke of 1dp around the circle if this thumb would overlap
    // the other thumb.
    if (isOnTop ?? false) {
      final strokePaint = Paint()
        ..color = sliderTheme.overlappingShapeStrokeColor!
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;
      canvas.drawCircle(center, radius, strokePaint);
    }

    final color = colorTween.evaluate(enableAnimation)!;

    final evaluatedElevation = isPressed!
        ? elevationTween.evaluate(activationAnimation)
        : elevation;
    final shadowPath = Path()
      ..addArc(
        Rect.fromCenter(center: center, width: 2 * radius, height: 2 * radius),
        0,
        math.pi * 2,
      );

    final paintShadows = true;
    if (paintShadows) {
      canvas.drawShadow(
        shadowPath,
        const Color.fromRGBO(0, 0, 0, 0.5),
        evaluatedElevation,
        true,
      );
    }
    final thumbValue = themeData.showThumbValue
        ? _rangeThumbValue(themeData, thumb, center, textDirection)
        : null;
    if (thumbValue != null) {
      final formatterValue = _formatThumbValue(themeData, thumbValue);

      final painter = TextPainter(
        text: TextSpan(
          text: formatterValue,
          style: enableAnimation.value > 0
              ? themeData.thumbTextStyle
              : themeData.disabledThumbTextStyle,
        ),
        textDirection: textDirection ?? TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout(maxWidth: 100);
      final textPosition = Offset(
        center.dx - painter.width / 2,
        center.dy - painter.height - 14,
      );
      painter.paint(context.canvas, textPosition);
      if (thumb == Thumb.start) {
        themeData.sliderMeasureData.startRangeThumbTextRect = Rect.fromLTWH(
          center.dx - painter.width / 2,
          center.dy - painter.height - 14,
          painter.width,
          painter.height,
        );
      } else {
        themeData.sliderMeasureData.endRangeThumbTextRect = Rect.fromLTWH(
          center.dx - painter.width / 2,
          center.dy - painter.height - 14,
          painter.width,
          painter.height,
        );
      }
      painter.dispose();
    }

    canvas
      ..drawCircle(center, radius, Paint()..color = color)
      ..drawArc(
        Rect.fromCircle(center: center, radius: radius),
        0,
        2 * math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = this.context.colorScheme.primary,
      );
  }
}

/// The default shape of each [RangeSlider] tick mark.
///
/// Tick marks are only displayed if the slider is discrete, which can be done
/// by setting the [RangeSlider.divisions] to an integer value.
///
/// It paints a solid circle, centered on the track.
/// The color is determined by the [Slider]'s enabled state and track's active
/// states. These colors are defined in:
///   [SliderThemeData.activeTrackColor],
///   [SliderThemeData.inactiveTrackColor],
///   [SliderThemeData.disabledActiveTrackColor],
///   [SliderThemeData.disabledInactiveTrackColor].
///
/// ![A slider widget, consisting of 5 divisions and showing the round range slider tick mark shape.]
/// (https://flutter.github.io/assets-for-api-docs/assets/material/round_range_slider_tick_mark_shape.png )
///
/// See also:
///
///  * [RangeSlider], which includes tick marks defined by this shape.
///  * [SliderTheme], which can be used to configure the tick mark shape of all
///    sliders in a widget subtree.
class MyRoundRangeSliderTickMarkShape extends RangeSliderTickMarkShape {
  /// Create a range slider tick mark that draws a circle.
  const MyRoundRangeSliderTickMarkShape({
    required this.themeData,
    this.tickMarkRadius,
  });

  /// The preferred radius of the round tick mark.
  ///
  /// If it is not provided, then a radius of 4 is used.
  final double? tickMarkRadius;

  /// The theme data that configures the tick marks.
  final MySliderThemeData themeData;

  @override
  Size getPreferredSize({
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
  }) {
    return Size.fromRadius(tickMarkRadius ?? 4);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset startThumbCenter,
    required Offset endThumbCenter,
    required TextDirection textDirection,
    bool isEnabled = false,
  }) {
    assert(sliderTheme.disabledActiveTickMarkColor != null);
    assert(sliderTheme.disabledInactiveTickMarkColor != null);
    assert(sliderTheme.activeTickMarkColor != null);
    assert(sliderTheme.inactiveTickMarkColor != null);

    final bool isBetweenThumbs;
    switch (textDirection) {
      case TextDirection.ltr:
        isBetweenThumbs =
            startThumbCenter.dx < center.dx && center.dx < endThumbCenter.dx;
      case TextDirection.rtl:
        isBetweenThumbs =
            endThumbCenter.dx < center.dx && center.dx < startThumbCenter.dx;
    }
    final begin = isBetweenThumbs
        ? sliderTheme.disabledActiveTickMarkColor
        : sliderTheme.disabledInactiveTickMarkColor;
    final end = isBetweenThumbs
        ? sliderTheme.activeTickMarkColor
        : sliderTheme.inactiveTickMarkColor;
    final paint = Paint()
      ..color = ColorTween(begin: begin, end: end).evaluate(enableAnimation)!;

    // The tick marks are tiny circles that are the same height as the track.
    final tickMarkRadius =
        getPreferredSize(isEnabled: isEnabled, sliderTheme: sliderTheme).width /
        2;
    if (tickMarkRadius > 0 && themeData.showScaleValue) {
      assert(themeData.divisions != null);
      final rect = sliderTheme.rangeTrackShape?.getPreferredRect(
        parentBox: parentBox,
        sliderTheme: sliderTheme,
      );
      if (rect != null && themeData.divisions! > 0) {
        //轨道的高度
        final trackHeight = rect.bottom - rect.top;
        //最左边的刻度中心到最右边刻度中心的长度
        final markWidth = (rect.right - rect.left) - trackHeight;
        //最左边刻度的起点
        final markStart = rect.left + trackHeight / 2;
        //每个刻度的宽度
        final perWidth = markWidth / themeData.divisions!;
        assert(perWidth > 0);
        // The scale mark index, counted from the reading start; label
        // placement at the ends uses the physical index.
        final (:index, :physicalIndex) = _scaleIndex(
          dx: center.dx,
          markStart: markStart,
          perWidth: perWidth,
          divisions: themeData.divisions!,
          textDirection: textDirection,
        );
        //获取当前刻度的值
        final value =
            themeData.min +
            index * ((themeData.max - themeData.min) / themeData.divisions!);
        //格式化数值
        final valueFormatter = themeData.scaleFormatter != null
            ? themeData.scaleFormatter!(value)
            : value.toString();
        //绘制刻度的值
        final painter = TextPainter(
          text: TextSpan(
            text: valueFormatter,
            style: enableAnimation.value > 0
                ? themeData.scaleTextStyle
                : themeData.disabledScaleTextStyle,
          ),
          textDirection: textDirection,
          textAlign: TextAlign.center,
        )..layout(maxWidth: 100);
        //绘制的x
        var x = center.dx - painter.size.width / 2;
        if (physicalIndex == 0) {
          x = center.dx - trackHeight;
        } else if (physicalIndex == themeData.divisions) {
          x = center.dx - painter.size.width + trackHeight;
        }
        painter.paint(
          context.canvas,
          Offset(x, center.dy - painter.height - 14),
        );
        painter.dispose();
      }
      context.canvas.drawCircle(center, tickMarkRadius, paint);
    }
  }
}

mixin _CapsuleTrackShape {
  Offset adjustThumbCenter(Offset thumbCenter, Rect trackRect) {
    final value = (thumbCenter.dx - trackRect.left) / trackRect.width;
    final x = value * (trackRect.width - 24) + trackRect.left + 12;
    return Offset(x, thumbCenter.dy);
  }
}

abstract interface class _CapsuleRectThemeData {
  _CapsuleRectThemeData({required this.themeData});
  final MySliderThemeData themeData;
}

mixin _CapsuleRectAdjustment implements _CapsuleRectThemeData {
  bool hasDivisions() {
    return themeData.divisions != null && themeData.divisions! > 0;
  }

  num extraPadding({num trackHeight = 24}) {
    if (hasDivisions()) return 0;

    return trackHeight / 2;
  }

  num trackPadding({num trackHeight = 24}) {
    if (hasDivisions()) return trackHeight / 2;

    return 0;
  }
}

/// A slider track in the capsule style, in two segments for the active and
/// inactive parts.
///
/// Part of the capsule style of [MySliderThemeData].
class MyCapsuleRectSliderTrackShape extends SliderTrackShape
    with BaseSliderTrackShape, _CapsuleTrackShape, _CapsuleRectAdjustment {
  /// Create a slider track that draws two rectangles with rounded outer edges.
  const MyCapsuleRectSliderTrackShape({
    required this.themeData,
    this.trackColorWhenShowScale = const Color(0xFFE7E7E7),
  });

  /// The color of the track while the scale values are shown.
  final Color trackColorWhenShowScale;

  @override
  final MySliderThemeData themeData;

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    Offset offset = Offset.zero,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final rect = super.getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    final padding = extraPadding();
    final realRect = Rect.fromLTRB(
      rect.left + padding,
      rect.top,
      rect.right - padding,
      rect.bottom,
    );
    themeData.sliderMeasureData.trackerRect = realRect;
    return realRect;
  }

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isDiscrete = false,
    bool isEnabled = false,
    double additionalActiveTrackHeight = 3,
  }) {
    assert(sliderTheme.disabledActiveTrackColor != null);
    assert(sliderTheme.disabledInactiveTrackColor != null);
    assert(sliderTheme.activeTrackColor != null);
    assert(sliderTheme.inactiveTrackColor != null);
    assert(sliderTheme.thumbShape != null);
    // If the slider [SliderThemeData.trackHeight] is less than or equal to 0,
    // then it makes no difference whether the track is painted or not,
    // therefore the painting can be a no-op.
    if (sliderTheme.trackHeight == null || sliderTheme.trackHeight! <= 0) {
      return;
    }
    // Assign the track segment paints, which are leading: active and
    // trailing: inactive.
    final showScale = themeData.showScaleValue;
    final activeTrackColorTween = ColorTween(
      begin: sliderTheme.disabledActiveTrackColor,
      end: sliderTheme.activeTrackColor,
    );
    final inactiveTrackColorTween = ColorTween(
      begin: sliderTheme.disabledInactiveTrackColor,
      end: showScale ? trackColorWhenShowScale : sliderTheme.inactiveTrackColor,
    );
    final activePaint = Paint()
      ..color = activeTrackColorTween.evaluate(enableAnimation)!;
    final inactivePaint = Paint()
      ..color = inactiveTrackColorTween.evaluate(enableAnimation)!;
    final isRtl = textDirection == TextDirection.rtl;

    final trackRect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    themeData.sliderMeasureData.trackerRect = trackRect;
    final trackRadius = Radius.circular(trackRect.height / 2);
    final activeTrackRadius = Radius.circular(
      (trackRect.height - additionalActiveTrackHeight) / 2,
    );

    final padding = extraPadding();
    // The inactive capsule spans the whole track.
    context.canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        trackRect.left - padding,
        trackRect.top,
        trackRect.right + padding,
        trackRect.bottom,
        topLeft: trackRadius,
        bottomLeft: trackRadius,
        topRight: trackRadius,
        bottomRight: trackRadius,
      ),
      inactivePaint,
    );
    // The inner segments, rounded at the outer track end they touch.
    final innerLeft = trackRect.left - padding + additionalActiveTrackHeight;
    final innerRight = trackRect.right + padding - additionalActiveTrackHeight;
    final innerTop = trackRect.top + additionalActiveTrackHeight;
    final innerBottom = trackRect.bottom - additionalActiveTrackHeight;
    final leftSegment = RRect.fromLTRBAndCorners(
      innerLeft,
      innerTop,
      thumbCenter.dx,
      innerBottom,
      topLeft: activeTrackRadius,
      bottomLeft: activeTrackRadius,
    );
    final rightSegment = RRect.fromLTRBAndCorners(
      thumbCenter.dx,
      innerTop,
      innerRight,
      innerBottom,
      topRight: activeTrackRadius,
      bottomRight: activeTrackRadius,
    );
    // The active segment runs from the reading start to the thumb.
    context.canvas.drawRRect(isRtl ? rightSegment : leftSegment, activePaint);
    if (themeData.showScaleValue) {
      final inactiveSecondPaint = Paint()
        ..color = sliderTheme.inactiveTrackColor!;
      context.canvas.drawRRect(
        isRtl ? leftSegment : rightSegment,
        inactiveSecondPaint,
      );
    }
  }
}

/// A slider thumb that draws a circle for the capsule style, with the value
/// text above it when [MySliderThemeData.showThumbValue] is true.
class MyCapsuleSliderThumbShape extends SliderComponentShape
    with _CapsuleRectAdjustment {
  /// Create a slider thumb that draws a circle.
  const MyCapsuleSliderThumbShape({
    required this.context,
    required this.themeData,
    this.enabledThumbRadius = 10.0,
    this.disabledThumbRadius,
    this.elevation = 4.0,
    this.pressedElevation = 4.0,
  });

  /// The build context used to resolve the theme colors and text styles.
  final BuildContext context;

  /// The preferred radius of the round thumb shape when the slider is enabled.
  ///
  /// If it is not provided, then the Material Design default of 10 is used.
  final double enabledThumbRadius;

  /// The preferred radius of the round thumb shape when the slider is disabled.
  ///
  /// If no disabledRadius is provided, then it is equal to the
  /// [enabledThumbRadius]
  final double? disabledThumbRadius;

  double get _disabledThumbRadius => disabledThumbRadius ?? enabledThumbRadius;

  /// The resting elevation adds shadow to the unpressed thumb.
  ///
  /// The default is 4.
  ///
  /// Use 0 for no shadow. The higher the value, the larger the shadow. For
  /// example, a value of 12 will create a very large shadow.
  ///
  final double elevation;

  /// The pressed elevation adds shadow to the pressed thumb.
  ///
  /// The default is 4.
  ///
  /// Use 0 for no shadow. The higher the value, the larger the shadow. For
  /// example, a value of 12 will create a very large shadow.
  final double pressedElevation;

  @override
  final MySliderThemeData themeData;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return Size.fromRadius(
      isEnabled ? enabledThumbRadius : _disabledThumbRadius,
    );
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    assert(sliderTheme.disabledThumbColor != null);
    assert(sliderTheme.thumbColor != null);

    final canvas = context.canvas;
    final radiusTween = Tween<double>(
      begin: _disabledThumbRadius,
      end: enabledThumbRadius,
    );
    final colorTween = ColorTween(
      begin: sliderTheme.disabledThumbColor,
      end: sliderTheme.thumbColor,
    );

    final color = colorTween.evaluate(enableAnimation)!;
    final radius = radiusTween.evaluate(enableAnimation);

    final elevationTween = Tween<double>(
      begin: elevation,
      end: pressedElevation,
    );
    final evaluatedElevation = elevationTween.evaluate(activationAnimation);
    final path = Path()
      ..addArc(
        Rect.fromCenter(center: center, width: 2 * radius, height: 2 * radius),
        0,
        math.pi * 2,
      );

    final paintShadows = true;

    if (paintShadows) {
      canvas.drawShadow(
        path,
        const Color.fromRGBO(0, 0, 0, 0.5),
        evaluatedElevation,
        true,
      );
    }
    // Draw the thumb text from the slider's normalized `value`, not from the
    // thumb's pixel position (which is mirrored in RTL).
    if (themeData.showThumbValue) {
      final thumbValue =
          (themeData.max - themeData.min) * value + themeData.min;
      final formatterValue = _formatThumbValue(themeData, thumbValue);
      final painter = TextPainter(
        text: TextSpan(
          text: formatterValue,
          style: enableAnimation.value > 0
              ? themeData.thumbTextStyle
              : themeData.disabledThumbTextStyle,
        ),
        textDirection: textDirection,
        textAlign: TextAlign.center,
      )..layout(maxWidth: 100);
      painter.paint(
        context.canvas,
        Offset(
          center.dx - painter.size.width / 2,
          center.dy - painter.height - 14,
        ),
      );
      painter.dispose();
    }
    final paint = Paint()..color = color;
    canvas
      ..drawCircle(center, radius, paint)
      ..drawArc(
        Rect.fromCircle(center: center, radius: radius),
        0,
        2 * math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = this.context.colorScheme.primary,
      );
  }
}

/// A slider tick mark for the capsule style that draws a circle, with the
/// scale value text above it when [MySliderThemeData.showScaleValue] is true.
class MyCapsuleSliderTickMarkShape extends SliderTickMarkShape {
  /// Create a slider tick mark that draws a circle.
  const MyCapsuleSliderTickMarkShape({
    required this.themeData,
    this.tickMarkRadius,
  });

  /// The preferred radius of the round tick mark.
  ///
  /// If it is not provided, then a radius of 4 is used.
  final double? tickMarkRadius;

  /// The theme data that configures the tick marks.
  final MySliderThemeData themeData;

  @override
  Size getPreferredSize({
    required SliderThemeData sliderTheme,
    required bool isEnabled,
  }) {
    assert(sliderTheme.trackHeight != null);
    // The tick marks are tiny circles. If no radius is provided, then the
    // radius is defaulted to be a fraction of the
    // [SliderThemeData.trackHeight]. The fraction is 1/4.
    return Size.fromRadius(tickMarkRadius ?? 4);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    required bool isEnabled,
  }) {
    assert(sliderTheme.disabledActiveTickMarkColor != null);
    assert(sliderTheme.disabledInactiveTickMarkColor != null);
    assert(sliderTheme.activeTickMarkColor != null);
    assert(sliderTheme.inactiveTickMarkColor != null);
    // The paint color of the tick mark depends on its position relative
    // to the thumb and the text direction.
    // Color? begin;
    // Color? end;
    // // final paint = Paint()..color = ColorTween(begin: begin, end: end).evaluate(enableAnimation)!;
    // final paint = Paint()
    //   ..strokeWidth = 2
    //   ..color = ColorTween(begin: begin, end: end).evaluate(enableAnimation)!;
    // The tick marks are tiny circles that are the same height as the track.
    final tickMarkRadius =
        getPreferredSize(isEnabled: isEnabled, sliderTheme: sliderTheme).width /
        2;
    var dx = center.dx;
    if (tickMarkRadius > 0 && themeData.showScaleValue) {
      assert(themeData.divisions != null);
      final rect = sliderTheme.trackShape?.getPreferredRect(
        parentBox: parentBox,
        sliderTheme: sliderTheme,
      );
      if (rect != null && themeData.divisions! > 0) {
        //轨道的高度
        final trackHeight = rect.bottom - rect.top;
        //最左边的刻度中心到最右边刻度中心的长度
        final markWidth = (rect.right - rect.left) - trackHeight;
        //最左边刻度的起点
        final markStart = rect.left + trackHeight / 2;
        //每个刻度的宽度
        final perWidth = markWidth / themeData.divisions!;
        assert(perWidth > 0);
        // The scale mark index, counted from the reading start; label
        // placement at the ends uses the physical index.
        final (:index, :physicalIndex) = _scaleIndex(
          dx: center.dx,
          markStart: markStart,
          perWidth: perWidth,
          divisions: themeData.divisions!,
          textDirection: textDirection,
        );
        //获取当前刻度的值
        final value =
            themeData.min +
            index * ((themeData.max - themeData.min) / themeData.divisions!);
        //修正x坐标
        dx =
            rect.left +
            physicalIndex * ((rect.right - rect.left) / themeData.divisions!);
        //格式化数值
        final valueFormatter = themeData.scaleFormatter != null
            ? themeData.scaleFormatter!(value)
            : value.toString();
        //绘制刻度的值
        final painter = TextPainter(
          text: TextSpan(
            text: valueFormatter,
            style: enableAnimation.value > 0
                ? themeData.scaleTextStyle
                : themeData.disabledScaleTextStyle,
          ),
          textDirection: textDirection,
          textAlign: TextAlign.center,
        )..layout(maxWidth: 100);
        final x = dx - painter.size.width / 2;
        painter.paint(
          context.canvas,
          Offset(x, center.dy - painter.height - 16),
        );

        // 第一个和最后一个不展示
        if (index > 0 && index < themeData.divisions!) {
          // The active part runs from the reading start to the thumb.
          final isBetweenThumbs = textDirection == TextDirection.rtl
              ? thumbCenter.dx < center.dx
              : thumbCenter.dx > center.dx;
          final begin = isBetweenThumbs
              ? sliderTheme.disabledActiveTickMarkColor
              : sliderTheme.disabledInactiveTickMarkColor;
          final end = isBetweenThumbs
              ? sliderTheme.activeTickMarkColor
              : sliderTheme.inactiveTickMarkColor;
          final paint = Paint()
            ..strokeWidth = 2
            ..color = ColorTween(
              begin: begin,
              end: end,
            ).evaluate(enableAnimation)!;
          context.canvas.drawLine(
            Offset(dx, themeData.sliderMeasureData.trackerRect!.top + 3),
            Offset(dx, themeData.sliderMeasureData.trackerRect!.bottom - 3),
            paint,
          );
        }
        painter.dispose();
      }
    }
  }
}

/// The default shape of a [MyRangeSlider]'s track.
///
/// It paints a solid colored rectangle with rounded edges, vertically centered
/// in the `parentBox`. The track rectangle extends to the bounds of the
/// `parentBox`, but is padded by the larger of [RoundSliderOverlayShape]'s
/// radius and [RoundRangeSliderThumbShape]'s radius. The height is defined by
/// the [SliderThemeData.trackHeight]. The color is determined by the
/// [RangeSlider]'s enabled state and the track segment's active state which are
/// defined by:
///   [SliderThemeData.activeTrackColor],
///   [SliderThemeData.inactiveTrackColor],
///   [SliderThemeData.disabledActiveTrackColor],
///   [SliderThemeData.disabledInactiveTrackColor].
///
/// {@macro flutter.material.RangeSliderTickMarkShape.paint.trackSegment}
///
/// ![A range slider widget, consisting of 5 divisions and showing the rounded rect range slider track shape.]
/// (https://flutter.github.io/assets-for-api-docs/assets/material/rounded_rect_range_slider_track_shape.png)
///
/// See also:
///
///  * [RangeSlider], for the component that is meant to display this shape.
///  * [SliderThemeData], where an instance of this class is set to inform the
///    slider of the visual details of the its track.
///  * [RangeSliderTrackShape], which can be used to create custom shapes for
///    the [RangeSlider]'s track.
///  * [RectangularRangeSliderTrackShape], for a similar track with sharp edges.
class MyCapsuleRectRangeSliderTrackShape extends RangeSliderTrackShape
    with _BaseRangeSliderTrackShape, _CapsuleRectAdjustment {
  /// Create a slider track with rounded outer edges.
  ///
  /// The middle track segment is the selected range and is active, and the two
  /// outer track segments are inactive.
  const MyCapsuleRectRangeSliderTrackShape({
    required this.themeData,
    this.trackColorWhenShowScale = const Color(0xFFE7E7E7),
  });

  /// The color of the track while the scale values are shown.
  final Color trackColorWhenShowScale;

  @override
  final MySliderThemeData themeData;

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    Offset offset = Offset.zero,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final rect = super.getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    final padding = extraPadding();
    return Rect.fromLTRB(
      rect.left + padding,
      rect.top,
      rect.right - padding,
      rect.bottom,
    );
  }

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset startThumbCenter,
    required Offset endThumbCenter,
    required TextDirection textDirection,
    bool isEnabled = false,
    bool isDiscrete = false,
    double additionalActiveTrackHeight = 3,
  }) {
    assert(sliderTheme.disabledActiveTrackColor != null);
    assert(sliderTheme.disabledInactiveTrackColor != null);
    assert(sliderTheme.activeTrackColor != null);
    assert(sliderTheme.inactiveTrackColor != null);
    assert(sliderTheme.rangeThumbShape != null);

    if (sliderTheme.trackHeight == null || sliderTheme.trackHeight! <= 0) {
      return;
    }
    final showScale = themeData.showScaleValue;
    // Assign the track segment paints, which are left: active, right: inactive,
    // but reversed for right to left text.
    final activeTrackColorTween = ColorTween(
      begin: sliderTheme.disabledActiveTrackColor,
      end: sliderTheme.activeTrackColor,
    );
    final inactiveTrackColorTween = ColorTween(
      begin: sliderTheme.disabledInactiveTrackColor,
      end: showScale ? trackColorWhenShowScale : sliderTheme.inactiveTrackColor,
    );
    final activePaint = Paint()
      ..color = activeTrackColorTween.evaluate(enableAnimation)!;
    final inactivePaint = Paint()
      ..color = inactiveTrackColorTween.evaluate(enableAnimation)!;

    final Offset leftThumbOffset;
    final Offset rightThumbOffset;
    switch (textDirection) {
      case TextDirection.ltr:
        leftThumbOffset = startThumbCenter;
        rightThumbOffset = endThumbCenter;
      case TextDirection.rtl:
        leftThumbOffset = endThumbCenter;
        rightThumbOffset = startThumbCenter;
    }
    final thumbSize = sliderTheme.rangeThumbShape!.getPreferredSize(
      isEnabled,
      isDiscrete,
    );
    final thumbRadius = thumbSize.width / 2;
    assert(thumbRadius > 0);

    final trackRect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    themeData.sliderMeasureData.trackerRect = trackRect;

    final trackRadius = Radius.circular(trackRect.height / 2);
    final padding = extraPadding();

    context.canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        trackRect.left - padding,
        trackRect.top,
        trackRect.right + padding,
        trackRect.bottom,
        topLeft: trackRadius,
        bottomLeft: trackRadius,
        topRight: trackRadius,
        bottomRight: trackRadius,
      ),
      inactivePaint,
    );
    final activeTrackRadius = Radius.circular(
      trackRect.height / 2 - additionalActiveTrackHeight,
    );
    final inactiveSecondPaint = Paint()
      ..color = sliderTheme.inactiveTrackColor!;
    if (showScale) {
      context.canvas.drawRRect(
        RRect.fromLTRBAndCorners(
          trackRect.left + additionalActiveTrackHeight,
          trackRect.top + additionalActiveTrackHeight,
          rightThumbOffset.dx,
          trackRect.bottom - additionalActiveTrackHeight,
          topLeft: activeTrackRadius,
          bottomLeft: activeTrackRadius,
        ),
        inactiveSecondPaint,
      );
    }
    context.canvas.drawRect(
      Rect.fromLTRB(
        leftThumbOffset.dx,
        trackRect.top + additionalActiveTrackHeight,
        rightThumbOffset.dx,
        trackRect.bottom - additionalActiveTrackHeight,
      ),
      activePaint,
    );
    if (themeData.showScaleValue) {
      context.canvas.drawRRect(
        RRect.fromLTRBAndCorners(
          rightThumbOffset.dx,
          trackRect.top + additionalActiveTrackHeight,
          trackRect.right - additionalActiveTrackHeight,
          trackRect.bottom - additionalActiveTrackHeight,
          topRight: activeTrackRadius,
          bottomRight: activeTrackRadius,
        ),
        inactiveSecondPaint,
      );
    }
  }
}

/// The default shape of a [RangeSlider]'s thumbs.
///
/// There is a shadow for the resting and pressed state.
///
/// ![A slider widget, consisting of 5 divisions and showing the round range slider thumb shape.]
/// (https://flutter.github.io/assets-for-api-docs/assets/material/round_range_slider_thumb_shape.png)
///
/// See also:
///
///  * [RangeSlider], which includes thumbs defined by this shape.
///  * [SliderTheme], which can be used to configure the thumb shapes of all
///    range sliders in a widget subtree.
class MyCapsuleRangeSliderThumbShape extends RangeSliderThumbShape
    with _CapsuleRectAdjustment {
  /// Create a slider thumb that draws a circle.
  const MyCapsuleRangeSliderThumbShape({
    required this.context,
    required this.themeData,
    this.enabledThumbRadius = 10.0,
    this.disabledThumbRadius,
    this.elevation = 3.0,
    this.pressedElevation = 3.0,
  });

  /// The build context used to resolve the theme colors and text styles.
  final BuildContext context;

  /// The preferred radius of the round thumb shape when the slider is enabled.
  ///
  /// If it is not provided, then the Material Design default of 10 is used.
  final double enabledThumbRadius;

  /// The preferred radius of the round thumb shape when the slider is disabled.
  ///
  /// If no disabledRadius is provided, then it is equal to the
  /// [enabledThumbRadius].
  final double? disabledThumbRadius;

  double get _disabledThumbRadius => disabledThumbRadius ?? enabledThumbRadius;

  /// The resting elevation adds shadow to the unpressed thumb.
  ///
  /// The default is 3.
  final double elevation;

  /// The pressed elevation adds shadow to the pressed thumb.
  ///
  /// The default is 3.
  final double pressedElevation;

  @override
  final MySliderThemeData themeData;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return Size.fromRadius(
      isEnabled ? enabledThumbRadius : _disabledThumbRadius,
    );
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required SliderThemeData sliderTheme,
    bool isDiscrete = false,
    bool isEnabled = false,
    bool? isOnTop,
    TextDirection? textDirection,
    Thumb? thumb,
    bool? isPressed,
  }) {
    assert(sliderTheme.showValueIndicator != null);
    assert(sliderTheme.overlappingShapeStrokeColor != null);
    final canvas = context.canvas;
    final radiusTween = Tween<double>(
      begin: _disabledThumbRadius,
      end: enabledThumbRadius,
    );
    final colorTween = ColorTween(
      begin: sliderTheme.disabledThumbColor,
      end: sliderTheme.thumbColor,
    );
    final radius = radiusTween.evaluate(enableAnimation);
    final elevationTween = Tween<double>(
      begin: elevation,
      end: pressedElevation,
    );

    // Add a stroke of 1dp around the circle if this thumb would overlap
    // the other thumb.
    if (isOnTop ?? false) {
      final strokePaint = Paint()
        ..color = sliderTheme.overlappingShapeStrokeColor!
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;
      canvas.drawCircle(center, radius, strokePaint);
    }

    final color = colorTween.evaluate(enableAnimation)!;

    final evaluatedElevation = isPressed!
        ? elevationTween.evaluate(activationAnimation)
        : elevation;
    final shadowPath = Path()
      ..addArc(
        Rect.fromCenter(center: center, width: 2 * radius, height: 2 * radius),
        0,
        math.pi * 2,
      );

    final paintShadows = true;
    if (paintShadows) {
      canvas.drawShadow(
        shadowPath,
        const Color.fromRGBO(0, 0, 0, 0.5),
        evaluatedElevation,
        true,
      );
    }
    final thumbValue = themeData.showThumbValue
        ? _rangeThumbValue(
            themeData,
            thumb,
            center,
            textDirection,
            padding: trackPadding().toDouble(),
          )
        : null;
    if (thumbValue != null) {
      final formatterValue = _formatThumbValue(themeData, thumbValue);
      final painter = TextPainter(
        text: TextSpan(text: formatterValue, style: themeData.thumbTextStyle),
        textDirection: textDirection ?? TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout(maxWidth: 100);
      painter.paint(
        context.canvas,
        Offset(
          center.dx - painter.size.width / 2,
          center.dy - painter.height - 16,
        ),
      );
      painter.dispose();
    }

    canvas
      ..drawCircle(center, radius, Paint()..color = color)
      ..drawArc(
        Rect.fromCircle(center: center, radius: radius),
        0,
        2 * math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = this.context.colorScheme.primary,
      );
  }
}

/// The default shape of each [RangeSlider] tick mark.
///
/// Tick marks are only displayed if the slider is discrete, which can be done
/// by setting the [RangeSlider.divisions] to an integer value.
///
/// It paints a solid circle, centered on the track.
/// The color is determined by the [Slider]'s enabled state and track's active
/// states. These colors are defined in:
///   [SliderThemeData.activeTrackColor],
///   [SliderThemeData.inactiveTrackColor],
///   [SliderThemeData.disabledActiveTrackColor],
///   [SliderThemeData.disabledInactiveTrackColor].
///
/// ![A slider widget, consisting of 5 divisions and showing the round range slider tick mark shape.]
/// (https://flutter.github.io/assets-for-api-docs/assets/material/round_range_slider_tick_mark_shape.png )
///
/// See also:
///
///  * [RangeSlider], which includes tick marks defined by this shape.
///  * [SliderTheme], which can be used to configure the tick mark shape of all
///    sliders in a widget subtree.
class MyCapsuleRangeSliderTickMarkShape extends RangeSliderTickMarkShape {
  /// Create a range slider tick mark that draws a circle.
  const MyCapsuleRangeSliderTickMarkShape({
    required this.themeData,
    this.tickMarkRadius,
  });

  /// The preferred radius of the round tick mark.
  ///
  /// If it is not provided, then a radius of 4 is used.
  final double? tickMarkRadius;

  /// The theme data that configures the tick marks.
  final MySliderThemeData themeData;

  @override
  Size getPreferredSize({
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
  }) {
    return Size.fromRadius(tickMarkRadius ?? 4);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset startThumbCenter,
    required Offset endThumbCenter,
    required TextDirection textDirection,
    bool isEnabled = false,
  }) {
    assert(sliderTheme.disabledActiveTickMarkColor != null);
    assert(sliderTheme.disabledInactiveTickMarkColor != null);
    assert(sliderTheme.activeTickMarkColor != null);
    assert(sliderTheme.inactiveTickMarkColor != null);

    // The tick marks are tiny circles that are the same height as the track.
    final tickMarkRadius =
        getPreferredSize(isEnabled: isEnabled, sliderTheme: sliderTheme).width /
        2;
    var dx = center.dx;
    if (tickMarkRadius > 0 && themeData.showScaleValue) {
      assert(themeData.divisions != null);
      final rect = sliderTheme.rangeTrackShape?.getPreferredRect(
        parentBox: parentBox,
        sliderTheme: sliderTheme,
      );
      if (rect != null && themeData.divisions! > 0) {
        //轨道的高度
        final trackHeight = rect.bottom - rect.top;
        //最左边的刻度中心到最右边刻度中心的长度
        final markWidth = (rect.right - rect.left) - trackHeight;
        //最左边刻度的起点
        final markStart = rect.left + trackHeight / 2;
        //每个刻度的宽度
        final perWidth = markWidth / themeData.divisions!;
        assert(perWidth > 0);
        // The scale mark index, counted from the reading start; label
        // placement at the ends uses the physical index.
        final (:index, :physicalIndex) = _scaleIndex(
          dx: center.dx,
          markStart: markStart,
          perWidth: perWidth,
          divisions: themeData.divisions!,
          textDirection: textDirection,
        );
        //获取当前刻度的值
        final value =
            themeData.min +
            index * ((themeData.max - themeData.min) / themeData.divisions!);
        //格式化数值
        final valueFormatter = themeData.scaleFormatter != null
            ? themeData.scaleFormatter!(value)
            : value.toString();
        //修正x坐标
        dx =
            rect.left +
            physicalIndex * ((rect.right - rect.left) / themeData.divisions!);
        //绘制刻度的值
        final painter = TextPainter(
          text: TextSpan(
            text: valueFormatter,
            style: enableAnimation.value > 0
                ? themeData.scaleTextStyle
                : themeData.disabledScaleTextStyle,
          ),
          textDirection: textDirection,
          textAlign: TextAlign.center,
        )..layout(maxWidth: 100);
        final x = dx - painter.size.width / 2;
        painter.paint(
          context.canvas,
          Offset(x, center.dy - painter.height - 16),
        );

        // 第一个和最后一个不展示
        if (index > 0 && index < themeData.divisions!) {
          final bool isBetweenThumbs;
          switch (textDirection) {
            case TextDirection.ltr:
              isBetweenThumbs =
                  startThumbCenter.dx < center.dx &&
                  center.dx < endThumbCenter.dx;
            case TextDirection.rtl:
              isBetweenThumbs =
                  endThumbCenter.dx < center.dx &&
                  center.dx < startThumbCenter.dx;
          }
          final begin = isBetweenThumbs
              ? sliderTheme.disabledActiveTickMarkColor
              : sliderTheme.disabledInactiveTickMarkColor;
          final end = isBetweenThumbs
              ? sliderTheme.activeTickMarkColor
              : sliderTheme.inactiveTickMarkColor;
          final paint = Paint()
            ..strokeWidth = 2
            ..color = ColorTween(
              begin: begin,
              end: end,
            ).evaluate(enableAnimation)!;
          context.canvas.drawLine(
            Offset(dx, themeData.sliderMeasureData.trackerRect!.top + 3),
            Offset(dx, themeData.sliderMeasureData.trackerRect!.bottom - 3),
            paint,
          );
        }
        painter.dispose();
      }
    }
  }
}
