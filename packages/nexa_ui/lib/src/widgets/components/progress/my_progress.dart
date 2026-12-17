import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../text/a11y_tappable.dart';
import '../text/my_text.dart';
import './my_progress_circular.dart';

/// The shape of a [MyProgress].
enum MyProgressType {
  /// A horizontal bar.
  linear,

  /// A ring with the label in its center.
  circular,

  /// A small ring, usually with an icon label; reacts to taps.
  micro,
}

/// Where the label of a linear [MyProgress] is placed.
enum MyProgressLabelPosition {
  /// Inside the filled part of the bar.
  inside,

  /// Before the bar, on its reading-start side (the left in left-to-right
  /// layouts, the right in right-to-left layouts).
  start,

  /// After the bar, on its reading-end side (the right in left-to-right
  /// layouts, the left in right-to-left layouts).
  end,
}

/// The status of a [MyProgress], which sets its color and default label.
enum MyProgressStatus {
  /// The default status; uses the theme's primary color.
  primary,

  /// A warning; uses the warning color.
  warning,

  /// An error; uses the destructive color.
  danger,

  /// A success; uses the success color.
  success,
}

/// Marks a widget that can be used as the label of a [MyProgress].
///
/// Implemented by [MyTextLabel] and [MyIconLabel].
mixin MyLabelWidget on Widget {}

/// A text label for a [MyProgress].
class MyTextLabel extends MyText with MyLabelWidget {
  /// Creates a [MyTextLabel] showing the given text.
  const MyTextLabel(super.text, {super.key, super.style});
}

/// An icon label for a [MyProgress].
///
/// The icon is drawn in the progress color and scaled to the progress size.
class MyIconLabel extends Icon with MyLabelWidget {
  /// Creates a [MyIconLabel] showing the given icon.
  const MyIconLabel(IconData super.icon, {super.key, super.size, super.color});
}

/// A progress indicator that shows how far a task has advanced.
///
/// Use [type] to choose between a linear bar, a ring
/// ([MyProgressType.circular]) and a small ring ([MyProgressType.micro]).
/// Changes of [value] are animated.
///
/// ```dart
/// MyProgress(
///   type: MyProgressType.linear,
///   value: 0.4,
///   progressStatus: MyProgressStatus.success,
/// )
/// ```
class MyProgress extends StatelessWidget {
  /// Creates a [MyProgress] of the given [type].
  ///
  /// A null [value] is treated as 0, and values outside 0.0 to 1.0 are clamped.
  /// Negative or zero [strokeWidth], [circleRadius] and `animationDuration`
  /// are treated as 0.
  MyProgress({
    required this.type,
    super.key,
    double? value,
    this.label,
    this.progressStatus = MyProgressStatus.primary,
    this.progressLabelPosition = MyProgressLabelPosition.inside,
    double? strokeWidth,
    this.color,
    this.backgroundColor,
    this.linearBorderRadius,
    double? circleRadius,
    this.showLabel = true,
    this.customProgressLabel,
    this.labelWidgetWidth,
    this.labelWidgetAlignment,
    this.onTap,
    this.onLongPress,
    int animationDuration = 300,
    this.semanticsLabel,
  }) : value = _validateProgress(value),
       strokeWidth = _validatePositiveDouble(strokeWidth),
       circleRadius = _validatePositiveDouble(circleRadius),
       animationDuration = _validatePositiveInt(animationDuration);

  /// The shape of the progress indicator.
  final MyProgressType type;

  /// What screen readers read as the indicator's name, such as
  /// "Upload progress".
  ///
  /// The indicator is one node whose value is the percentage ("40%"); the
  /// drawn label and status icons are not read separately.
  final String? semanticsLabel;

  /// Progress value (positive number between 0.0 and 1.0)
  final double? value;

  /// The label shown with the progress, such as a [MyTextLabel] or a
  /// [MyIconLabel].
  ///
  /// When null, a label is chosen from [progressStatus]: the percentage for the
  /// primary status, and status icons otherwise (except for linear bars with an
  /// inside label, which keep the percentage).
  final MyLabelWidget? label;

  /// The status that selects the default [color] and the default label.
  final MyProgressStatus progressStatus;

  /// Where the label of a linear bar is placed.
  ///
  /// Ignored for the circular and micro types.
  final MyProgressLabelPosition progressLabelPosition;

  /// Progress bar thickness (positive number)
  final double? strokeWidth;

  /// The color of the filled part.
  ///
  /// Defaults to a color derived from [progressStatus].
  final Color? color;

  /// The color of the track behind the filled part.
  ///
  /// Defaults to the theme's secondary color.
  final Color? backgroundColor;

  /// The corner radius of a linear bar; defaults to a radius of 20.
  final BorderRadiusGeometry? linearBorderRadius;

  /// The size of a circular or micro indicator.
  ///
  /// Defaults to 100 for [MyProgressType.circular] and 25 for
  /// [MyProgressType.micro]. Not used by linear bars.
  final double? circleRadius;

  /// Whether the label is shown.
  final bool showLabel;

  /// A widget shown in place of the label next to a linear bar.
  ///
  /// Only used when [progressLabelPosition] is not
  /// [MyProgressLabelPosition.inside].
  final Widget? customProgressLabel;

  /// The minimum width reserved for the label beside a linear bar.
  ///
  /// Only used when [progressLabelPosition] is [MyProgressLabelPosition.start]
  /// or [MyProgressLabelPosition.end].
  final double? labelWidgetWidth;

  /// The alignment of the label inside the space reserved beside a linear bar.
  ///
  /// Defaults to the side of the bar facing the label.
  final AlignmentGeometry? labelWidgetAlignment;

  /// Called when the indicator is tapped.
  ///
  /// Only used by [MyProgressType.micro].
  final VoidCallback? onTap;

  /// Called when the indicator is long-pressed.
  ///
  /// Only used by [MyProgressType.micro].
  final VoidCallback? onLongPress;

  /// The duration in milliseconds of the animation played when [value]
  /// changes; defaults to 300.
  final int? animationDuration;

  static double? _validateProgress(double? value) =>
      value == null ? 0 : value.clamp(0.0, 1.0);

  static double? _validatePositiveDouble(double? value) => value == null
      ? null
      : value <= 0
      ? 0
      : value;

  static int _validatePositiveInt(int? value) =>
      value == null || value <= 0 ? 0 : value;

  @override
  Widget build(BuildContext context) {
    final defaultValues = _getDefaultValues(context, type);

    return MyProgressIndicator(
      value: value,
      label: label,
      progressStatus: progressStatus,
      progressLabelPosition: progressLabelPosition,
      strokeWidth: strokeWidth ?? defaultValues.strokeWidth,
      color: color,
      backgroundColor: backgroundColor ?? defaultValues.backgroundColor,
      linearBorderRadius:
          linearBorderRadius ?? defaultValues.linearBorderRadius,
      circleRadius: circleRadius ?? defaultValues.circleRadius,
      showLabel: showLabel,
      customProgressLabel: customProgressLabel,
      labelWidgetWidth: labelWidgetWidth,
      labelWidgetAlignment: labelWidgetAlignment,
      onTap: onTap,
      onLongPress: onLongPress,
      type: type,
      context: context,
      animationDuration: animationDuration ?? 300,
      semanticsLabel: semanticsLabel,
    );
  }

  _DefaultValues _getDefaultValues(BuildContext context, MyProgressType type) {
    switch (type) {
      case MyProgressType.linear:
        return _DefaultValues(
          strokeWidth: 20,
          backgroundColor: context.colorScheme.secondary,
          linearBorderRadius: BorderRadius.circular(20),
          circleRadius: 0,
        );
      case MyProgressType.circular:
        return _DefaultValues(
          strokeWidth: 5,
          backgroundColor: context.colorScheme.secondary,
          linearBorderRadius: BorderRadius.circular(20),
          circleRadius: 100,
        );
      case MyProgressType.micro:
        return _DefaultValues(
          strokeWidth: 2,
          backgroundColor: context.colorScheme.secondary,
          linearBorderRadius: BorderRadius.circular(20),
          circleRadius: 25,
        );
    }
  }
}

class _DefaultValues {
  _DefaultValues({
    required this.strokeWidth,
    required this.backgroundColor,
    required this.linearBorderRadius,
    required this.circleRadius,
  });

  final double strokeWidth;
  final Color backgroundColor;
  final BorderRadiusGeometry linearBorderRadius;
  final double circleRadius;
}

/// The widget behind [MyProgress] that draws and animates the indicator.
///
/// Prefer [MyProgress], which fills in the default sizes and colors.
class MyProgressIndicator extends StatefulWidget {
  /// Creates a [MyProgressIndicator].
  const MyProgressIndicator({
    required this.strokeWidth,
    required this.linearBorderRadius,
    required this.circleRadius,
    required this.backgroundColor,
    required this.type,
    super.key,
    this.value,
    this.label,
    this.progressLabelPosition = MyProgressLabelPosition.inside,
    this.color,
    this.progressStatus = MyProgressStatus.primary,
    this.showLabel = true,
    this.customProgressLabel,
    this.labelWidgetWidth,
    this.labelWidgetAlignment,
    this.onTap,
    this.onLongPress,
    this.animationDuration = 300,
    this.context,
    this.semanticsLabel,
  });

  /// What screen readers read as the indicator's name; see
  /// [MyProgress.semanticsLabel].
  final String? semanticsLabel;

  /// The progress between 0.0 and 1.0; changes are animated.
  final double? value;

  /// The label to show; when null, a default is chosen from [progressStatus].
  final MyLabelWidget? label;

  /// Where the label of a linear bar is placed.
  final MyProgressLabelPosition progressLabelPosition;

  /// The thickness of the bar or ring.
  final double strokeWidth;

  /// The size of a circular or micro indicator.
  final double circleRadius;

  /// The corner radius of a linear bar.
  final BorderRadiusGeometry linearBorderRadius;

  /// The color of the filled part; defaults to one derived from
  /// [progressStatus].
  final Color? color;

  /// The color of the track behind the filled part.
  final Color backgroundColor;

  /// The shape of the indicator.
  final MyProgressType type;

  /// The status that selects the default color and label.
  final MyProgressStatus progressStatus;

  /// Whether the label is shown.
  final bool showLabel;

  /// A widget shown in place of the label next to a linear bar.
  final Widget? customProgressLabel;

  /// The minimum width reserved for the label beside a linear bar.
  final double? labelWidgetWidth;

  /// The alignment of the label inside the space reserved beside a linear bar.
  final AlignmentGeometry? labelWidgetAlignment;

  /// Called when the indicator is tapped.
  ///
  /// Only used by [MyProgressType.micro].
  final VoidCallback? onTap;

  /// Called when the indicator is long-pressed.
  ///
  /// Only used by [MyProgressType.micro].
  final VoidCallback? onLongPress;

  /// The duration in milliseconds of the animation played when [value]
  /// changes.
  final int animationDuration;

  /// The context passed in by the creator; not used by the indicator itself.
  final BuildContext? context;

  @override
  State<MyProgressIndicator> createState() => _ProgressIndicatorState();
}

class _ProgressIndicatorState extends State<MyProgressIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  late Color _effectiveColor;
  late Widget _effectiveLabel;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.animationDuration),
    );
    _updateAnimation();
    _updateEffectiveLabel();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    // With reduced motion the bar jumps to its value instead of sliding.
    if (_reduceMotion && _animationController.isAnimating) {
      _animationController.value = 1;
    }
  }

  @override
  void didUpdateWidget(MyProgressIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _updateAnimation(oldWidgetValue: oldWidget.value);
    }
    // The default label shows the value (e.g. "40%"), so it follows value.
    if (oldWidget.label != widget.label ||
        oldWidget.progressStatus != widget.progressStatus ||
        oldWidget.value != widget.value ||
        oldWidget.type != widget.type ||
        oldWidget.progressLabelPosition != widget.progressLabelPosition) {
      _updateEffectiveLabel();
    }
  }

  void _updateEffectiveColor() {
    _effectiveColor =
        widget.color ?? _getColorFromStatus(widget.progressStatus);
  }

  void _updateEffectiveLabel() {
    _effectiveLabel =
        widget.label ?? _getDefaultLabelFromStatus(widget.progressStatus);
  }

  void _updateAnimation({double? oldWidgetValue}) {
    _animation = Tween<double>(
      begin: oldWidgetValue ?? _animationController.value,
      end: widget.value,
    ).animate(_animationController);
    if (_reduceMotion) {
      _animationController.value = 1;
    } else {
      unawaited(_animationController.forward(from: 0));
    }
  }

  Widget _getDefaultLabelFromStatus(MyProgressStatus status) {
    final showAutoText = widget.value != null;

    final showInsideLabel =
        widget.progressLabelPosition == MyProgressLabelPosition.inside &&
        widget.type != MyProgressType.circular;

    final showIconBorder = widget.type == MyProgressType.linear;

    Widget getAutoText() => showAutoText && widget.type != MyProgressType.micro
        ? Text('${(widget.value! * 100).round()}%')
        : const Text('');

    final statusWidgets = {
      MyProgressStatus.primary: getAutoText(),
      MyProgressStatus.warning: showInsideLabel
          ? getAutoText()
          : showIconBorder
          ? const Icon(Icons.error_rounded)
          : const Icon(CupertinoIcons.exclamationmark),
      MyProgressStatus.danger: showInsideLabel
          ? getAutoText()
          : showIconBorder
          ? const Icon(CupertinoIcons.xmark_circle_fill)
          : const Icon(Icons.close_rounded),
      MyProgressStatus.success: showInsideLabel
          ? getAutoText()
          : showIconBorder
          ? const Icon(CupertinoIcons.check_mark_circled_solid)
          : const Icon(Icons.check_rounded),
    };

    return statusWidgets[status] ?? getAutoText();
  }

  Color _getColorFromStatus(MyProgressStatus status) {
    switch (status) {
      case MyProgressStatus.primary:
        return context.colorScheme.primary;
      case MyProgressStatus.warning:
        return MyColors.warning;
      case MyProgressStatus.danger:
        return context.colorScheme.destructive;
      case MyProgressStatus.success:
        return MyColors.success;
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _updateEffectiveColor();

    final Widget indicator = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.type == MyProgressType.linear)
          _buildLinearProgress()
        else if (widget.type == MyProgressType.circular)
          _buildCircularProgress()
        else if (widget.type == MyProgressType.micro)
          _buildMicroProgress(),
      ],
    );
    final value = widget.value;
    final String? semanticsValue = value == null
        ? null
        : '${(value.clamp(0.0, 1.0) * 100).round()}%';

    if (widget.type == MyProgressType.micro &&
        (widget.onTap != null || widget.onLongPress != null)) {
      return A11yTappable(
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        label: widget.semanticsLabel,
        value: semanticsValue,
        excludeChildSemantics: true,
        shape: BoxShape.circle,
        child: indicator,
      );
    }

    // One node with the percentage as its value, like Flutter's own
    // progress indicators.
    return Semantics(
      container: true,
      label: widget.semanticsLabel,
      value: semanticsValue,
      child: ExcludeSemantics(child: indicator),
    );
  }

  Widget _buildLinearProgress() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;

        if (widget.value != null &&
            widget.progressLabelPosition == MyProgressLabelPosition.inside) {
          return _buildInsideLabel(maxWidth);
        } else {
          return _buildOutsideLabel(maxWidth);
        }
      },
    );
  }

  Widget _buildInsideLabel(double maxWidth) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final progressWidth = _animation.value * maxWidth;
        return Stack(
          children: [
            _buildBackgroundContainer(),
            if (widget.value! > 0.1)
              _buildProgressContainerWithLabel(progressWidth)
            else
              _buildProgressContainerWithLabelOutside(progressWidth),
          ],
        );
      },
    );
  }

  Widget _buildOutsideLabel(double maxWidth) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        // The Row and the Stack follow the ambient Directionality, so the
        // bar fills from the reading start and a start label leads it. The
        // fill is a fraction of the track, not of the whole row.
        return Row(
          children: [
            if (widget.progressLabelPosition == MyProgressLabelPosition.start)
              Container(
                padding: const EdgeInsetsDirectional.only(end: 8),
                alignment:
                    widget.labelWidgetAlignment ??
                    AlignmentDirectional.centerEnd,
                constraints: BoxConstraints(
                  minWidth:
                      widget.labelWidgetWidth ??
                      (maxWidth * 0.1 > 70 ? maxWidth * 0.04 : maxWidth * 0.1),
                ),
                child:
                    widget.customProgressLabel ??
                    _buildLabelWidget(context.colorScheme.foreground),
              ),
            Expanded(
              child: Stack(
                children: [
                  _buildBackgroundContainer(),
                  FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: _animation.value.clamp(0.0, 1.0),
                    child: Container(
                      height: widget.strokeWidth,
                      decoration: BoxDecoration(
                        color: _effectiveColor,
                        borderRadius: widget.linearBorderRadius,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (widget.progressLabelPosition == MyProgressLabelPosition.end)
              Container(
                padding: const EdgeInsetsDirectional.only(start: 8),
                alignment:
                    widget.labelWidgetAlignment ??
                    AlignmentDirectional.centerStart,
                constraints: BoxConstraints(
                  minWidth:
                      widget.labelWidgetWidth ??
                      (maxWidth * 0.1 > 70 ? maxWidth * 0.04 : maxWidth * 0.1),
                ),
                child:
                    widget.customProgressLabel ??
                    _buildLabelWidget(context.colorScheme.foreground),
              ),
          ],
        );
      },
    );
  }

  Widget _buildBackgroundContainer() {
    return Container(
      height: widget.strokeWidth,
      decoration: BoxDecoration(
        borderRadius: widget.linearBorderRadius,
        color: widget.backgroundColor,
      ),
    );
  }

  Widget _buildProgressContainerWithLabel(double progressWidth) {
    return Container(
      height: widget.strokeWidth,
      width: progressWidth,
      decoration: BoxDecoration(
        color: _effectiveColor,
        borderRadius: widget.linearBorderRadius,
      ),
      child: widget.showLabel
          ? Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: _buildLabelWidget(context.colorScheme.primaryForeground),
              ),
            )
          : null,
    );
  }

  Widget _buildProgressContainerWithLabelOutside(double progressWidth) {
    // The leading (start) corners keep the full radius and the trailing
    // (end) corners, where the label follows, are halved.
    final bool rtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final BorderRadius radius = widget.linearBorderRadius.resolve(
      rtl ? TextDirection.rtl : TextDirection.ltr,
    );
    Radius half(Radius r) => Radius.circular(r.x / 2);
    return Row(
      children: [
        Container(
          height: widget.strokeWidth,
          width: progressWidth,
          decoration: BoxDecoration(
            color: _effectiveColor,
            borderRadius: BorderRadius.only(
              topLeft: rtl ? half(radius.topLeft) : radius.topLeft,
              bottomLeft: rtl ? half(radius.bottomLeft) : radius.bottomLeft,
              topRight: rtl ? radius.topRight : half(radius.topRight),
              bottomRight: rtl ? radius.bottomRight : half(radius.bottomRight),
            ),
          ),
        ),
        // if (widget.showLabel)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: _buildLabelWidget(context.colorScheme.foreground),
        ),
      ],
    );
  }

  Widget _buildLabelWidget(Color labelColor) {
    late double iconSize;
    late double fontSize;
    late FontWeight fontWeight;

    switch (widget.type) {
      case MyProgressType.linear:
        if (widget.progressLabelPosition != MyProgressLabelPosition.inside) {
          fontSize = widget.strokeWidth > 14 ? widget.strokeWidth : 14;
          iconSize = widget.strokeWidth > 20 ? widget.strokeWidth : 20;
        } else {
          fontSize = widget.strokeWidth * 0.6;
          iconSize = widget.strokeWidth;
        }
        fontWeight = _animation.value <= 0.1
            ? FontWeight.bold
            : FontWeight.normal;
      case MyProgressType.circular:
        iconSize = widget.circleRadius * 0.4;
        fontSize = widget.circleRadius * 0.15;
        fontWeight = FontWeight.bold;
      case MyProgressType.micro:
        iconSize = widget.circleRadius * 0.5;
        fontSize = widget.circleRadius * 0.2;
        fontWeight = FontWeight.normal;
    }

    return IconTheme(
      data: IconThemeData(color: _effectiveColor, size: iconSize),
      child: DefaultTextStyle(
        style: context.textTheme.bodyMedium.copyWith(
          color: labelColor,
          fontSize: fontSize,
          fontWeight: fontWeight,
        ),
        child: _effectiveLabel,
      ),
    );
  }

  Widget _buildCircularProgress() {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              height: widget.circleRadius,
              width: widget.circleRadius,
              child: Padding(
                padding: EdgeInsets.all(widget.strokeWidth / 2),
                child: MyProgressCircular(
                  strokeWidth: widget.strokeWidth,
                  circleRadius: widget.circleRadius,
                  value: _animation.value,
                  backgroundColor: widget.backgroundColor,
                  valueColor: AlwaysStoppedAnimation<Color>(_effectiveColor),
                ),
              ),
            ),
            if (widget.showLabel)
              _buildLabelWidget(context.colorScheme.foreground),
          ],
        );
      },
    );
  }

  Widget _buildMicroProgress() {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        // Taps are handled around the whole indicator in build.
        return Stack(
          alignment: Alignment.center,
          children: [
            _buildMicroOutline(),
            if (widget.showLabel)
              _buildLabelWidget(context.colorScheme.foreground),
          ],
        );
      },
    );
  }

  Widget _buildMicroOutline() {
    return SizedBox(
      height: widget.circleRadius,
      width: widget.circleRadius,
      child: Padding(
        padding: EdgeInsets.all(widget.strokeWidth / 2),
        child: MyProgressCircular(
          strokeWidth: widget.strokeWidth,
          circleRadius: widget.circleRadius,
          value: _animation.value,
          backgroundColor: widget.backgroundColor,
          valueColor: AlwaysStoppedAnimation<Color>(_effectiveColor),
        ),
      ),
    );
  }
}
