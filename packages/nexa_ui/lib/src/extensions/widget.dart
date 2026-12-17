import 'dart:ui' show ImageFilter;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/common/my_gesture_detector.dart';

/// Fluent widget wrappers for quick composition.
extension MyWidgetExtension on Widget {
  /// Wraps this widget with [RepaintBoundary].
  RepaintBoundary get repaintBoundary => RepaintBoundary(child: this);

  /// Wraps this widget with a clickable [MouseRegion].
  MouseRegion get mouseRegion {
    return MouseRegion(cursor: SystemMouseCursors.click, child: this);
  }

  /// Wraps this widget in a [PreferredSize] with default toolbar height.
  PreferredSize get preferredSize {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: this,
    );
  }

  /// Wraps this widget in [Center].
  ///
  /// When [enabled] is `false` the wrapper lays this widget out as if it were
  /// not there. The wrapper stays in the tree either way, so toggling
  /// [enabled] keeps this widget's state.
  Widget center({
    Key? key,
    double? widthFactor,
    double? heightFactor,
    bool enabled = true,
  }) {
    return _ToggleableCenter(
      key: key,
      enabled: enabled,
      widthFactor: widthFactor,
      heightFactor: heightFactor,
      child: this,
    );
  }

  /// Wraps this widget in [Expanded].
  ///
  /// Returns this widget unchanged when [enabled] is `false`. Unlike the other
  /// helpers this cannot wrap with a no-op, because [Expanded] is only valid
  /// directly inside a [Flex]; toggling [enabled] therefore remounts this
  /// widget.
  Widget expanded({int flex = 1, bool enabled = true}) {
    if (!enabled) return this;
    return Expanded(flex: flex, child: this);
  }

  /// Wraps this widget in [Flexible].
  ///
  /// Returns this widget unchanged when [enabled] is `false`. Unlike the other
  /// helpers this cannot wrap with a no-op, because [Flexible] is only valid
  /// directly inside a [Flex]; toggling [enabled] therefore remounts this
  /// widget.
  Widget flexible({
    int flex = 1,
    FlexFit fit = FlexFit.loose,
    bool enabled = true,
  }) {
    if (!enabled) return this;
    return Flexible(flex: flex, fit: fit, child: this);
  }

  /// Wraps this widget in [Padding].
  ///
  /// You can provide [all], axis-level ([vertical]/[horizontal]), or side-level
  /// values; axis values override side values, which override [all].
  ///
  /// [start] and [end] follow the reading direction ([EdgeInsetsDirectional]):
  /// [start] is the left in left-to-right text and the right in right-to-left
  /// text.
  /// Applies no padding when [enabled] is `false`; the [Padding] stays in the
  /// tree so toggling [enabled] keeps this widget's state.
  Widget padding({
    double? all,
    double? start,
    double? top,
    double? end,
    double? bottom,
    double? vertical,
    double? horizontal,
    bool enabled = true,
    Key? key,
  }) {
    final base = all ?? 0;
    return Padding(
      key: key,
      padding: !enabled
          ? EdgeInsets.zero
          : EdgeInsetsDirectional.fromSTEB(
              horizontal ?? start ?? base,
              vertical ?? top ?? base,
              horizontal ?? end ?? base,
              vertical ?? bottom ?? base,
            ),
      child: this,
    );
  }

  /// Wraps this widget with [ColoredBox].
  Widget colored({required Color color}) {
    return ColoredBox(color: color, child: this);
  }

  /// Wraps this widget in [Opacity].
  ///
  /// Uses full opacity when [enabled] is `false`; the [Opacity] stays in the
  /// tree so toggling [enabled] keeps this widget's state.
  Widget opacity({required double opacity, bool enabled = true}) {
    return Opacity(opacity: enabled ? opacity : 1, child: this);
  }

  /// Wraps this widget in [Align].
  Widget align({AlignmentGeometry? align}) {
    return Align(alignment: align ?? Alignment.center, child: this);
  }

  /// Wraps this widget in [Transform.rotate].
  Widget rotate({
    required double angle,
    bool transformHitTests = true,
    Offset? origin,
  }) {
    return Transform.rotate(
      origin: origin,
      angle: angle,
      transformHitTests: transformHitTests,
      child: this,
    );
  }

  /// Wraps this widget in [Transform.scale].
  Widget scale({
    required double scale,
    Offset? origin,
    AlignmentGeometry? alignment,
    bool transformHitTests = true,
  }) {
    return Transform.scale(
      scale: scale,
      origin: origin,
      alignment: alignment,
      transformHitTests: transformHitTests,
      child: this,
    );
  }

  /// Wraps this widget in [Transform.translate].
  Widget translate({
    required Offset offset,
    bool transformHitTests = true,
    Key? key,
  }) {
    return Transform.translate(
      offset: offset,
      transformHitTests: transformHitTests,
      key: key,
      child: this,
    );
  }

  /// Wraps this widget in [SizedBox].
  ///
  /// Applies no size when [enabled] is `false`; the [SizedBox] stays in the
  /// tree so toggling [enabled] keeps this widget's state.
  Widget sizedBox({
    double? width,
    double? height,
    bool enabled = true,
    Key? key,
  }) {
    return SizedBox(
      key: key,
      width: enabled ? width : null,
      height: enabled ? height : null,
      child: this,
    );
  }

  /// Wraps this widget in [FittedBox].
  Widget fit({BoxFit? fit, AlignmentGeometry? alignment}) {
    return FittedBox(
      fit: fit ?? BoxFit.contain,
      alignment: alignment ?? Alignment.center,
      child: this,
    );
  }

  /// Returns a widget that is shown conditionally based on the [condition].
  /// If [condition] is true, returns this widget; otherwise `null`.
  Widget? showIfOrNull(bool condition) {
    if (condition) return this;

    return null;
  }

  /// Returns a widget that is shown conditionally based on the [condition].
  /// If [condition] is true, returns this widget; otherwise an empty
  /// [SizedBox].
  Widget showIfOrEmpty(bool condition) {
    if (condition) return this;

    return const SizedBox.shrink();
  }

  /// Returns a widget that is disabled based on the [disable] parameter.
  /// If [disable] is true, the widget is rendered with reduced opacity using the [Opacity] widget.
  /// If [disable] is false, the widget is rendered normally.
  Widget disabled({bool disable = true, double opacity = 0.2}) => IgnorePointer(
    ignoring: disable,
    child: Opacity(opacity: disable ? opacity : 1, child: this),
  );

  /// Wraps this widget in a [ConstrainedBox].
  ConstrainedBox constrained({
    double maxWidth = 450,
    double maxHeight = double.infinity,
    double? minHeight,
    double? minWidth,
  }) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        minHeight: minHeight ?? 0,
        minWidth: minWidth ?? 0,
      ),
      child: this,
    );
  }

  /// Wraps the widget in a [GestureDetector] to handle tap and double-tap events.
  /// The [onTap] and [onDoubleTap] callbacks are optional.
  /// The [opaque] parameter determines the hit test behavior.
  ///
  /// With neither callback the detector stays in the tree but is inert (no
  /// click cursor, hit testing deferred to this widget), so adding or removing
  /// the callbacks keeps this widget's state.
  ///
  /// Set [focusable] to let keyboard users focus the widget and press Enter or
  /// Space for [onTap], and [semanticsLabel] to mark it as a labelled button
  /// for screen readers (for example when it only shows an icon). See
  /// [MyGestureDetector.focusable].
  Widget clickable({
    VoidCallback? onTap,
    VoidCallback? onDoubleTap,
    Key? key,
    bool opaque = true,
    bool focusable = false,
    String? semanticsLabel,
  }) {
    final active = onTap != null || onDoubleTap != null;

    return MyGestureDetector(
      key: key,
      onTap: onTap,
      onDoubleTap: onDoubleTap,
      focusable: focusable,
      semanticsButton: semanticsLabel != null,
      semanticsLabel: semanticsLabel,
      cursor: active ? SystemMouseCursors.click : MouseCursor.defer,
      behavior: active && opaque
          ? HitTestBehavior.opaque
          : HitTestBehavior.deferToChild,
      child: this,
    );
  }

  /// Applies foreground blur to this widget using [ImageFiltered].
  Widget blur({double? x, double? y}) => ImageFiltered(
    imageFilter: ImageFilter.blur(sigmaX: x ?? 3, sigmaY: y ?? 3),
    child: this,
  );

  /// Applies backdrop blur behind this widget.
  Widget bgBlur({double blurRadius = 10, double? sigmaX, double? sigmaY}) {
    return BackdropFilter(
      filter: ImageFilter.blur(
        sigmaX: sigmaX ?? blurRadius,
        sigmaY: sigmaY ?? blurRadius,
      ),
      child: this,
    );
  }

  /// Applies a [ShaderMask] with [gradient] to this widget.
  ///
  /// Directional gradients (e.g. with [AlignmentDirectional] begin/end) are
  /// resolved with the ambient [Directionality].
  Widget gradient(Gradient gradient, [BlendMode? blendMode]) => Builder(
    builder: (context) => ShaderMask(
      shaderCallback: (Rect bounds) {
        return gradient.createShader(
          bounds,
          textDirection: Directionality.maybeOf(context),
        );
      },
      blendMode: blendMode ?? BlendMode.dstIn,
      child: this,
    ),
  );

  /// Wraps this widget in [SliverToBoxAdapter].
  SliverToBoxAdapter get sliverToBoxAdapter => SliverToBoxAdapter(child: this);

  /// Wraps this widget in [SliverFillViewport].
  SliverFillViewport get sliverFillViewPort =>
      SliverFillViewport(delegate: SliverChildListDelegate([this]));

  /// Wraps this widget in [SliverFillRemaining] with overscroll fill enabled.
  SliverFillRemaining get sliverFillRemaining =>
      SliverFillRemaining(fillOverscroll: true, child: this);
}

/// A [Center] that lays its child out as if it were absent while disabled.
class _ToggleableCenter extends SingleChildRenderObjectWidget {
  const _ToggleableCenter({
    required this.enabled,
    super.key,
    this.widthFactor,
    this.heightFactor,
    super.child,
  });

  final bool enabled;
  final double? widthFactor;
  final double? heightFactor;

  @override
  _RenderToggleableCenter createRenderObject(BuildContext context) {
    return _RenderToggleableCenter(
      enabled,
      widthFactor: widthFactor,
      heightFactor: heightFactor,
      textDirection: Directionality.maybeOf(context),
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderToggleableCenter renderObject,
  ) {
    renderObject
      ..enabled = enabled
      ..widthFactor = widthFactor
      ..heightFactor = heightFactor
      ..textDirection = Directionality.maybeOf(context);
  }
}

class _RenderToggleableCenter extends RenderPositionedBox {
  _RenderToggleableCenter(
    this._enabled, {
    super.widthFactor,
    super.heightFactor,
    super.textDirection,
  });

  bool get enabled => _enabled;
  bool _enabled;
  set enabled(bool value) {
    if (_enabled == value) return;
    _enabled = value;
    markNeedsLayout();
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    if (_enabled) return super.computeDryLayout(constraints);
    return child?.getDryLayout(constraints) ?? constraints.smallest;
  }

  @override
  void performLayout() {
    if (_enabled) return super.performLayout();
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints, parentUsesSize: true);
    size = child.size;
    (child.parentData! as BoxParentData).offset = Offset.zero;
  }
}

/// Extra text-style helpers.
extension MyTextStyleExtension on TextStyle {
  /// A method to underline a text with a customizable [distance] between the text
  /// and underline. The [color], [thickness] and [style] can be set
  /// as the decorations of a [TextStyle].
  TextStyle underlined({
    bool enabled = true,
    Color? color,
    double distance = 1,
    double thickness = 1,
    TextDecorationStyle style = TextDecorationStyle.solid,
  }) {
    return enabled
        ? copyWith(
            shadows: [
              Shadow(
                color: this.color ?? Colors.black,
                offset: Offset(0, -distance),
              ),
            ],
            color: Colors.transparent,
            decoration: TextDecoration.underline,
            decorationThickness: thickness,
            decorationColor: color ?? this.color,
            decorationStyle: style,
          )
        : this;
  }

  /// Returns a new TextStyle where any null property is replaced by the
  /// corresponding property if passed as a parameter. If both are null, the
  /// property remains null.
  TextStyle fallback({
    Color? color,
    Color? backgroundColor,
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    double? letterSpacing,
    double? wordSpacing,
    TextBaseline? textBaseline,
    double? height,
    TextLeadingDistribution? leadingDistribution,
    Locale? locale,
    Paint? foreground,
    Paint? background,
    List<Shadow>? shadows,
    List<FontFeature>? fontFeatures,
    List<FontVariation>? fontVariations,
    TextDecoration? decoration,
    Color? decorationColor,
    TextDecorationStyle? decorationStyle,
    double? decorationThickness,
    String? debugLabel,
    String? fontFamily,
    List<String>? fontFamilyFallback,
    TextOverflow? overflow,
  }) {
    // Only fills properties that are null here. Built on copyWith so the
    // style keeps its package-relative font family (rebuilding it with the
    // already-prefixed family and no package let a later merge with a
    // packaged style prefix it twice), its inherit flag and its package.
    T? fill<T>(T? currentValue, T? newValue) =>
        currentValue == null ? newValue : null;

    return copyWith(
      color: fill(this.color, color),
      backgroundColor: fill(this.backgroundColor, backgroundColor),
      fontSize: fill(this.fontSize, fontSize),
      fontWeight: fill(this.fontWeight, fontWeight),
      fontStyle: fill(this.fontStyle, fontStyle),
      letterSpacing: fill(this.letterSpacing, letterSpacing),
      wordSpacing: fill(this.wordSpacing, wordSpacing),
      textBaseline: fill(this.textBaseline, textBaseline),
      height: fill(this.height, height),
      leadingDistribution: fill(this.leadingDistribution, leadingDistribution),
      locale: fill(this.locale, locale),
      foreground: fill(this.foreground, foreground),
      background: fill(this.background, background),
      shadows: fill(this.shadows, shadows),
      fontFeatures: fill(this.fontFeatures, fontFeatures),
      fontVariations: fill(this.fontVariations, fontVariations),
      decoration: fill(this.decoration, decoration),
      decorationColor: fill(this.decorationColor, decorationColor),
      decorationStyle: fill(this.decorationStyle, decorationStyle),
      decorationThickness: fill(this.decorationThickness, decorationThickness),
      debugLabel: fill(this.debugLabel, debugLabel),
      fontFamily: fill(this.fontFamily, fontFamily),
      fontFamilyFallback: fill(this.fontFamilyFallback, fontFamilyFallback),
      overflow: fill(this.overflow, overflow),
    );
  }
}

/// Helper to create an [Icon] directly from [IconData].
extension MyIconExtension on IconData {
  /// Creates an Icon widget using the current IconData with optional size and color.
  ///
  /// This extension simplifies the creation of Icon widgets with the given IconData, size, and color.
  ///
  /// Parameters:
  ///   - size: The size of the icon. If not provided, it uses the default size defined in the Icon widget.
  ///   - color: The color of the icon. If not provided, it uses the default color defined in the Icon widget.
  ///
  /// Example:
  /// ```dart
  /// final editIcon = Icons.edit.edit(size: 24, color: Colors.blue);
  /// ```
  Icon edit({double? size, Color? color}) {
    return Icon(this, size: size, color: color);
  }
}

/// EdgeInsets copy helper with selective overrides.
extension MyEdgeInsetsExtension on EdgeInsets {
  /// Returns a copy with selected side/axis values replaced.
  ///
  /// Axis values ([vertical]/[horizontal]) take precedence over side values.
  EdgeInsets except({
    double? left,
    double? top,
    double? right,
    double? bottom,
    double? vertical,
    double? horizontal,
  }) {
    return copyWith(
      top: vertical ?? top ?? this.top,
      bottom: vertical ?? bottom ?? this.bottom,
      left: horizontal ?? left ?? this.left,
      right: horizontal ?? right ?? this.right,
    );
  }
}
