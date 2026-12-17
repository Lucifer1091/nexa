import 'package:material_ui/material_ui.dart';

import 'package:nexa_core/nexa_core.dart';

import '../../animations/animated_value_builder.dart';
import '../text/my_text.dart';

/// Builds the widget for the current, animated [number], with the optional
/// [child] that was passed to [MyNumberTicker.builder].
typedef MyNumberTickerBuilder = Widget Function(
  BuildContext context,
  num number,
  Widget? child,
);

/// Animates from one number to another.
///
/// When [number] changes, the displayed value is animated over [duration] along
/// [curve]. Use the default constructor to show the value as text, or
/// [MyNumberTicker.builder] to build any widget from it.
///
/// Screen readers read the final value, not the numbers passed through while
/// animating: the default constructor announces `formatter(number)`, and
/// [MyNumberTicker.builder] announces [semanticsLabel] when given. When the
/// platform asks for reduced motion ([MediaQuery.disableAnimations]) the
/// value changes at once.
///
/// ```dart
/// MyNumberTicker(
///   number: total,
///   formatter: (value) => value.toStringAsFixed(2),
/// )
/// ```
class MyNumberTicker extends StatelessWidget {
  /// Creates a ticker that shows the animated number as text produced by
  /// [formatter].
  const MyNumberTicker({
    required this.number,
    required this.formatter,
    super.key,
    this.initialNumber,
    this.duration,
    this.curve,
    this.style,
  }) : builder = null,
       child = null,
       semanticsLabel = null;

  /// Creates a ticker that builds its content with [builder] from the animated
  /// number.
  const MyNumberTicker.builder({
    required this.number,
    required this.builder,
    super.key,
    this.initialNumber,
    this.child,
    this.duration,
    this.curve,
    this.semanticsLabel,
  }) : formatter = null,
       style = null;

  /// The number to start from on the first build.
  ///
  /// If null, the first build shows [number] without animating.
  final num? initialNumber;

  /// The number to animate to.
  final num number;

  /// Builds the content from the animated number.
  ///
  /// Only set by [MyNumberTicker.builder].
  final MyNumberTickerBuilder? builder;

  /// A subtree passed to [builder] that does not depend on the animated number.
  final Widget? child;

  /// Converts the animated number to the displayed text.
  ///
  /// Only set by the default constructor.
  final Transformer<num, String>? formatter;

  /// The duration of the animation. Defaults to 500 milliseconds.
  final Duration? duration;

  /// The curve of the animation. Defaults to [Curves.easeInOut].
  final Curve? curve;

  /// The text style of the displayed text.
  ///
  /// Only used by the default constructor.
  final TextStyle? style;

  /// What screen readers announce in place of the content built by
  /// [builder], usually the final value as text.
  ///
  /// Only set by [MyNumberTicker.builder]. When null the built content is
  /// read as it is.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.maybeDisableAnimationsOf(context) ?? false
        ? Duration.zero
        : this.duration ?? const Duration(milliseconds: 500);
    final curve = this.curve ?? Curves.easeInOut;

    if (formatter != null) {
      final textStyle = style;
      return _finalValueSemantics(
        formatter!(number),
        MyAnimatedValueBuilder(
          value: number.toDouble(),
          duration: duration,
          curve: curve,
          initialValue: initialNumber?.toDouble(),
          builder: (context, value, child) {
            return MyText(formatter!(value), style: textStyle);
          },
        ),
      );
    }

    final animated = MyAnimatedValueBuilder(
      value: number.toDouble(),
      duration: duration,
      curve: curve,
      initialValue: initialNumber?.toDouble(),
      builder: (context, value, child) {
        return builder!(context, value, child);
      },
      child: child,
    );
    final label = semanticsLabel;
    return label == null ? animated : _finalValueSemantics(label, animated);
  }

  static Widget _finalValueSemantics(String label, Widget child) {
    return Semantics(
      container: true,
      label: label,
      excludeSemantics: true,
      child: child,
    );
  }
}
