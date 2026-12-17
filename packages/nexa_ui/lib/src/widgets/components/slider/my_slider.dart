import 'package:material_ui/material_ui.dart';
import 'package:nexa_core/nexa_core.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../text/my_text.dart';
import './my_slider_theme.dart';

/// Identifies one of the two thumbs of a [MyRangeSlider].
enum MySliderThumb {
  /// The thumb at the lower end of the range.
  start,

  /// The thumb at the upper end of the range.
  end,
}

/// A slider for choosing a single value from a range.
///
/// The range, divisions, value texts and track style come from
/// [sliderThemeData]; by default the range is 0 to 1. The slider is disabled
/// when [onChanged] is null.
///
/// Screen readers announce an adjustable slider with its value (as a
/// percentage unless [semanticFormatterCallback] is given) and swipe it up or
/// down; with the keyboard the arrow keys move it once it has focus.
///
/// ```dart
/// MySlider(
///   value: _value,
///   onChanged: (v) => setState(() => _value = v),
///   sliderThemeData: MySliderThemeData(
///     context: context,
///     min: 0,
///     max: 100,
///     showThumbValue: true,
///   ),
/// )
/// ```
class MySlider extends StatefulWidget {
  /// Creates a [MySlider] showing [value].
  const MySlider({
    required this.value,
    super.key,
    this.boxDecoration,
    this.onChanged,
    this.sliderThemeData,
    this.leadingLabel,
    this.trailingLabel,
    this.onChangeStart,
    this.onChangeEnd,
    this.onTap,
    this.onThumbTextTap,
    this.semanticLabel,
    this.semanticFormatterCallback,
  });

  /// The current value; it should lie within the range of [sliderThemeData].
  final double value;

  /// The decoration of the box around the slider; defaults to a box in the
  /// theme's background color.
  final Decoration? boxDecoration;

  /// Text shown before the slider, at the reading start (the left in LTR, the
  /// right in RTL); usually the minimum.
  final String? leadingLabel;

  /// Text shown after the slider, at the reading end (the right in LTR, the
  /// left in RTL); usually the maximum.
  final String? trailingLabel;

  /// Called while the user drags the thumb, with the new value.
  ///
  /// The slider is disabled when this is null.
  final ValueChanged<double>? onChanged;

  /// Called when the user starts a drag, with the value at that moment.
  final ValueChanged<double>? onChangeStart;

  /// Called when the user ends a drag, with the final value.
  final ValueChanged<double>? onChangeEnd;

  /// The range, divisions, value texts and track style of the slider.
  ///
  /// Defaults to the round style with the range 0 to 1.
  final MySliderThemeData? sliderThemeData;

  /// Called when the slider is touched while enabled.
  ///
  /// Receives the touch position relative to the slider and the current value.
  final void Function(Offset offset, double value)? onTap;

  /// Called when the value text above the thumb is touched.
  ///
  /// Only used when [MySliderThemeData.showThumbValue] of [sliderThemeData] is
  /// true. Receives the touch position relative to the slider and the current
  /// value.
  final void Function(Offset offset, double value)? onThumbTextTap;

  /// The label read by screen readers, such as the setting the slider
  /// controls.
  final String? semanticLabel;

  /// Formats the value for screen readers; defaults to a percentage of the
  /// range.
  final SemanticFormatterCallback? semanticFormatterCallback;

  @override
  State<StatefulWidget> createState() {
    return MySliderState();
  }
}

/// The state of a [MySlider].
class MySliderState extends State<MySlider> {
  final GlobalKey _sliderKey = GlobalKey();

  /// The current value shown by the slider.
  double value = 0;

  @override
  void initState() {
    super.initState();
    value = widget.value;
  }

  @override
  void didUpdateWidget(covariant MySlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only follow the prop when it changed, so a dragged value survives a
    // parent rebuild with the same value.
    if (oldWidget.value != widget.value) value = widget.value;
  }

  /// Whether the slider is enabled, which is when [MySlider.onChanged] is set.
  bool get enabled => widget.onChanged != null;

  /// The text style of the left and right labels.
  TextStyle get labelTextStyle => context.textTheme.bodyMedium.copyWith(
    fontSize: 16,
    color: enabled
        ? context.colorScheme.foreground
        : context.colorScheme.mutedForeground,
  );

  /// The widget showing [MySlider.leadingLabel], or an empty box when it is
  /// blank.
  Widget get leadingLabel => widget.leadingLabel.isNotBlank
      ? Padding(
          padding: const EdgeInsetsDirectional.only(start: 16),
          child: MyText(widget.leadingLabel, style: labelTextStyle),
        )
      : const SizedBox.shrink();

  /// The widget showing [MySlider.trailingLabel], or an empty box when it is
  /// blank.
  Widget get trailingLabel => widget.trailingLabel.isNotBlank
      ? Padding(
          padding: const EdgeInsetsDirectional.only(end: 16),
          child: MyText(widget.trailingLabel, style: labelTextStyle),
        )
      : const SizedBox.shrink();

  /// Merges [semanticLabel] into the slider's node.
  Widget _labelled(Widget slider) {
    final label = widget.semanticLabel;
    if (label == null) return slider;
    return MergeSemantics(
      child: Semantics(label: label, child: slider),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mySliderThemeData =
        widget.sliderThemeData ?? MySliderThemeData(context: context);
    return Listener(
      onPointerDown: (event) {
        final sliderBox =
            _sliderKey.currentContext?.findRenderObject() as RenderBox?;
        if (sliderBox == null ||
            widget.onThumbTextTap == null ||
            !mySliderThemeData.showThumbValue) {
          return;
        }

        final localOffset = sliderBox.globalToLocal(event.position);
        final themeData =
            widget.sliderThemeData ?? MySliderThemeData(context: context);
        final textRect = themeData.sliderMeasureData.thumbTextRect;

        if (textRect != null && textRect.contains(localOffset)) {
          widget.onThumbTextTap?.call(localOffset, value);
        }
      },
      child: Container(
        padding: EdgeInsets.only(
          top:
              (mySliderThemeData.showScaleValue ||
                      mySliderThemeData.showThumbValue
                  ? 16
                  : 0) +
              8,
          bottom: 8,
        ),
        decoration:
            widget.boxDecoration ??
            BoxDecoration(color: context.colorScheme.background),
        child: Row(
          children: [
            leadingLabel,
            const SizedBox(width: 8),
            Expanded(
              child: Listener(
                onPointerDown: (event) {
                  if (!enabled || widget.onTap == null) {
                    return;
                  }

                  final sliderBox =
                      _sliderKey.currentContext?.findRenderObject()
                          as RenderBox?;
                  if (sliderBox == null) {
                    return;
                  }

                  final tapOffset = sliderBox.globalToLocal(event.position);
                  widget.onTap?.call(tapOffset, value);
                },
                child: _labelled(
                  SliderTheme(
                    data: mySliderThemeData.sliderThemeData,
                    child: Slider(
                      key: _sliderKey,
                      semanticFormatterCallback:
                          widget.semanticFormatterCallback,
                      value: value,
                      min: mySliderThemeData.min,
                      max: mySliderThemeData.max,
                      divisions: mySliderThemeData.divisions,
                      onChangeStart: widget.onChangeStart,
                      onChangeEnd: widget.onChangeEnd,
                      onChanged: enabled
                          ? (slideValue) {
                              setState(() {
                                value = slideValue;
                                widget.onChanged?.call(slideValue);
                              });
                            }
                          : null,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            trailingLabel,
          ],
        ),
      ),
    );
  }
}

/// A slider for choosing a range of values with two thumbs.
///
/// The range, divisions, value texts and track style come from
/// [sliderThemeData]; by default the range is 0 to 1. The slider is disabled
/// when [onChanged] is null.
///
/// Each thumb is announced as its own adjustable slider with its value (as a
/// percentage unless [semanticFormatterCallback] is given).
///
/// ```dart
/// MyRangeSlider(
///   value: _range,
///   onChanged: (v) => setState(() => _range = v),
/// )
/// ```
class MyRangeSlider extends StatefulWidget {
  /// Creates a [MyRangeSlider] showing [value].
  const MyRangeSlider({
    required this.value,
    super.key,
    this.boxDecoration,
    this.onChanged,
    this.sliderThemeData,
    this.leadingLabel,
    this.trailingLabel,
    this.onChangeStart,
    this.onChangeEnd,
    this.onTap,
    this.onThumbTextTap,
    this.semanticFormatterCallback,
  });

  /// The currently selected range; it should lie within the range of
  /// [sliderThemeData].
  final RangeValues value;

  /// The decoration of the box around the slider; defaults to a box in the
  /// theme's background color.
  final Decoration? boxDecoration;

  /// Text shown before the slider, at the reading start (the left in LTR, the
  /// right in RTL); usually the minimum.
  final String? leadingLabel;

  /// Text shown after the slider, at the reading end (the right in LTR, the
  /// left in RTL); usually the maximum.
  final String? trailingLabel;

  /// Called while the user drags a thumb, with the new range.
  ///
  /// The slider is disabled when this is null.
  final ValueChanged<RangeValues>? onChanged;

  /// Called when the user starts a drag, with the range at that moment.
  final ValueChanged<RangeValues>? onChangeStart;

  /// Called when the user ends a drag, with the final range.
  final ValueChanged<RangeValues>? onChangeEnd;

  /// The range, divisions, value texts and track style of the slider.
  ///
  /// Defaults to the round style with the range 0 to 1.
  final MySliderThemeData? sliderThemeData;

  /// Called when the slider is touched while enabled.
  ///
  /// Receives the nearer thumb ([MySliderThumb.start] or [MySliderThumb.end]),
  /// the touch position relative to the slider, and that thumb's value (or,
  /// when the touch is not on a thumb, the value at the touch position,
  /// measured along the track from its reading start, so the right end is the
  /// minimum in RTL).
  final void Function(MySliderThumb position, Offset offset, double value)?
  onTap;

  /// Called when the value text above a thumb is touched.
  ///
  /// Only used when [MySliderThemeData.showThumbValue] of [sliderThemeData] is
  /// true. Receives the thumb, the touch position relative to the slider and
  /// the value of that thumb.
  final void Function(MySliderThumb position, Offset offset, double value)?
  onThumbTextTap;

  /// Formats each thumb's value for screen readers; defaults to a percentage
  /// of the range.
  final SemanticFormatterCallback? semanticFormatterCallback;

  @override
  State<StatefulWidget> createState() {
    return _MyRangeSliderState();
  }
}

class _MyRangeSliderState extends State<MyRangeSlider> {
  RangeValues rangeValues = const RangeValues(0, 100);
  final GlobalKey _sliderRangeKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    rangeValues = widget.value;
  }

  @override
  void didUpdateWidget(covariant MyRangeSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only follow the prop when it changed, so a dragged range survives a
    // parent rebuild with the same value.
    if (oldWidget.value != widget.value) rangeValues = widget.value;
  }

  bool get enabled => widget.onChanged != null;

  TextStyle get labelTextStyle => context.textTheme.bodyMedium.copyWith(
    fontSize: 16,
    color: enabled
        ? context.colorScheme.foreground
        : context.colorScheme.mutedForeground,
  );

  Widget get leadingLabel => widget.leadingLabel.isNotBlank
      ? Padding(
          padding: const EdgeInsetsDirectional.only(start: 16),
          child: MyText(widget.leadingLabel, style: labelTextStyle),
        )
      : const SizedBox.shrink();

  Widget get trailingLabel => widget.trailingLabel.isNotBlank
      ? Padding(
          padding: const EdgeInsetsDirectional.only(end: 16),
          child: MyText(widget.trailingLabel, style: labelTextStyle),
        )
      : const SizedBox.shrink();

  @override
  Widget build(BuildContext context) {
    final mySliderThemeData =
        widget.sliderThemeData ?? MySliderThemeData(context: context);
    // The range thumb shapes paint their value texts from these values.
    mySliderThemeData.sliderMeasureData.rangeValues = rangeValues;

    return Listener(
      onPointerDown: (event) {
        final sliderBox =
            _sliderRangeKey.currentContext?.findRenderObject() as RenderBox?;
        final localOffset =
            sliderBox?.globalToLocal(event.position) ?? Offset.zero;

        if (sliderBox == null ||
            widget.onThumbTextTap == null ||
            !mySliderThemeData.showThumbValue) {
          return;
        }

        final themeData =
            widget.sliderThemeData ?? MySliderThemeData(context: context);
        final startTextRect =
            themeData.sliderMeasureData.startRangeThumbTextRect;
        final endTextRect = themeData.sliderMeasureData.endRangeThumbTextRect;

        if (startTextRect?.contains(localOffset) ?? false) {
          widget.onThumbTextTap?.call(
            MySliderThumb.start,
            localOffset,
            rangeValues.start,
          );
        }
        if (endTextRect?.contains(localOffset) ?? false) {
          widget.onThumbTextTap?.call(
            MySliderThumb.end,
            localOffset,
            rangeValues.end,
          );
        }
      },
      child: Container(
        padding: EdgeInsets.only(
          top:
              (mySliderThemeData.showScaleValue ||
                      mySliderThemeData.showThumbValue
                  ? 16
                  : 0) +
              8,
          bottom: 8,
        ),
        decoration:
            widget.boxDecoration ??
            BoxDecoration(color: context.colorScheme.background),
        child: Row(
          children: [
            leadingLabel,
            const SizedBox(width: 8),
            Expanded(
              child: Listener(
                onPointerDown: (PointerDownEvent event) {
                  if (!enabled || widget.onTap == null) {
                    return;
                  }

                  final sliderBox =
                      _sliderRangeKey.currentContext?.findRenderObject()
                          as RenderBox?;
                  if (sliderBox == null) {
                    return;
                  }

                  final tapOffset = sliderBox.globalToLocal(event.position);
                  final themeData = mySliderThemeData.sliderThemeData;
                  final isDiscrete = mySliderThemeData.divisions != null;

                  // The SliderTheme below is not an ancestor of this
                  // context, so read the thumb shape from the theme data.
                  final thumbSize =
                      themeData.rangeThumbShape?.getPreferredSize(
                        enabled,
                        isDiscrete,
                      ) ??
                      const Size(20, 20);
                  final thumbRadius = thumbSize.width / 2;

                  // Map positions over the track the thumbs travel on (inset
                  // from the slider's edges), measured from the reading start.
                  final trackRect = _trackRect(
                    sliderBox,
                    themeData,
                    isDiscrete: isDiscrete,
                  );
                  final isRtl =
                      Directionality.maybeOf(context) == TextDirection.rtl;

                  // Same bounds as the RangeSlider below, also when no
                  // sliderThemeData is given.
                  final min = mySliderThemeData.min;
                  final max = mySliderThemeData.max;
                  double xForValue(double value) {
                    final ratio = max == min
                        ? 0.0
                        : (value - min) / (max - min);
                    return isRtl
                        ? trackRect.right - ratio * trackRect.width
                        : trackRect.left + ratio * trackRect.width;
                  }

                  final startCenterX = xForValue(rangeValues.start);
                  final endCenterX = xForValue(rangeValues.end);
                  final verticalCenter = sliderBox.size.height / 2;

                  final isStartTap =
                      (tapOffset.dx - startCenterX).abs() <= thumbRadius &&
                      (tapOffset.dy - verticalCenter).abs() <= thumbRadius;
                  final isEndTap =
                      (tapOffset.dx - endCenterX).abs() <= thumbRadius &&
                      (tapOffset.dy - verticalCenter).abs() <= thumbRadius;

                  MySliderThumb position;
                  double tappedValue;

                  if (isStartTap) {
                    position = MySliderThumb.start;
                    tappedValue = rangeValues.start;
                  } else if (isEndTap) {
                    position = MySliderThumb.end;
                    tappedValue = rangeValues.end;
                  } else {
                    var ratio = trackRect.width <= 0
                        ? 0.0
                        : ((tapOffset.dx - trackRect.left) / trackRect.width)
                              .clamp(0.0, 1.0);
                    if (isRtl) ratio = 1 - ratio;
                    tappedValue = ratio * (max - min) + min;
                    final startDistance = (tappedValue - rangeValues.start)
                        .abs();
                    final endDistance = (tappedValue - rangeValues.end).abs();
                    position = startDistance < endDistance
                        ? MySliderThumb.start
                        : MySliderThumb.end;
                  }
                  widget.onTap?.call(position, tapOffset, tappedValue);
                },
                child: SliderTheme(
                  data: mySliderThemeData.sliderThemeData,
                  child: RangeSlider(
                    key: _sliderRangeKey,
                    semanticFormatterCallback: widget.semanticFormatterCallback,
                    values: rangeValues,
                    min: mySliderThemeData.min,
                    max: mySliderThemeData.max,
                    divisions: mySliderThemeData.divisions,
                    onChanged: widget.onChanged == null
                        ? null
                        : (slideValue) {
                            setState(() {
                              rangeValues = slideValue;
                              widget.onChanged?.call(slideValue);
                            });
                          },
                    onChangeStart: widget.onChangeStart,
                    onChangeEnd: widget.onChangeEnd,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            trailingLabel,
          ],
        ),
      ),
    );
  }

  /// The track the thumbs travel on, in [sliderBox]'s coordinates.
  ///
  /// Uses the theme's range track shape like [RangeSlider] does; falls back
  /// to the whole box when the theme lacks the shapes needed to measure it.
  Rect _trackRect(
    RenderBox sliderBox,
    SliderThemeData themeData, {
    required bool isDiscrete,
  }) {
    final trackShape = themeData.rangeTrackShape;
    if (trackShape == null ||
        themeData.rangeThumbShape == null ||
        themeData.overlayShape == null ||
        themeData.trackHeight == null) {
      return Offset.zero & sliderBox.size;
    }
    return trackShape.getPreferredRect(
      parentBox: sliderBox,
      sliderTheme: themeData,
      isEnabled: enabled,
      isDiscrete: isDiscrete,
    );
  }
}
