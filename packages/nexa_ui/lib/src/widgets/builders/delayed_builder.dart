import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../themes/my_ui_defaults.dart';

/// Delays showing [builder] and fades from [placeholder] to the built content.
///
/// [delay], [fadeDuration] and [placeholder] default to the
/// `delayedBuilder...` fields of the nearest [MyUIDefaults].
class MyDelayedBuilder extends StatefulWidget {
  /// Creates a [MyDelayedBuilder].
  const MyDelayedBuilder({
    required this.builder,
    super.key,
    this.delay,
    this.placeholder,
    this.fadeDuration,
    this.stillLoading = false,
    this.alwaysTransition = false,
  });

  /// Builds the content that is shown once the delay has passed.
  final WidgetBuilder builder;

  /// How long to show [placeholder] before showing the content.
  ///
  /// Defaults to [MyUIDefaults.delayedBuilderDelay] (200 ms).
  final Duration? delay;

  /// The duration of the cross-fade between placeholder and content.
  ///
  /// Defaults to [MyUIDefaults.delayedBuilderFadeDuration] (300 ms).
  final Duration? fadeDuration;

  /// The widget shown until the content is ready.
  ///
  /// Defaults to [MyUIDefaults.delayedBuilderPlaceholder], or an empty box if
  /// that is null.
  final Widget? placeholder;

  /// Whether to keep showing [placeholder] regardless of the delay.
  final bool stillLoading;

  /// Whether the placeholder is shown first even when [stillLoading] is false.
  ///
  /// When false, the content is shown immediately on first build.
  final bool alwaysTransition;

  @override
  State<MyDelayedBuilder> createState() => _DelayedBuilderState();
}

class _DelayedBuilderState extends State<MyDelayedBuilder> {
  Timer? _delayTimer;
  bool _showContent = false;

  @override
  void initState() {
    super.initState();
    _showContent = !widget.alwaysTransition && !widget.stillLoading;
    if (!_showContent) _startDelay();
  }

  @override
  void didUpdateWidget(covariant MyDelayedBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.stillLoading) return;

    final delayChanged = oldWidget.delay != widget.delay;
    final transitionEnabled = !_showContent && widget.alwaysTransition;
    if (delayChanged || transitionEnabled) _startDelay();
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showPlaceholder = widget.stillLoading || !_showContent;
    final defaults = MyUIDefaults.of(context);
    final child = showPlaceholder
        ? widget.placeholder ??
              defaults.delayedBuilderPlaceholder ??
              const SizedBox.shrink()
        : Builder(builder: widget.builder);

    return AnimatedSwitcher(
      duration: widget.fadeDuration ?? defaults.delayedBuilderFadeDuration,
      transitionBuilder: _fadeTransition,
      layoutBuilder: _asLayoutBuilder,
      child: child,
    );
  }

  void _startDelay() {
    _delayTimer?.cancel();

    final delay =
        widget.delay ??
        MyUIDefaults.of(context, listen: false).delayedBuilderDelay;
    if (delay <= Duration.zero) {
      _showDelayedContent();
      return;
    }

    _delayTimer = Timer(delay, _showDelayedContent);
  }

  void _showDelayedContent() {
    if (!mounted || _showContent) return;
    setState(() {
      _showContent = true;
    });
  }

  static Widget _fadeTransition(Widget child, Animation<double> animation) {
    return FadeTransition(opacity: animation, child: child);
  }

  static Widget _asLayoutBuilder(
    Widget? currentChild,
    List<Widget> previousChildren,
  ) {
    return Stack(children: [...previousChildren, ?currentChild]);
  }
}
