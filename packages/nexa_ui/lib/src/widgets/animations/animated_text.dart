import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../common/a11y.dart';

/// Animated Text that displays a [Text] element as if it is being typed one
/// character at a time. Similar to [MyAnimatedTypewriter], but shows a cursor.
///
/// ![Typewriter example](https://raw.githubusercontent.com/aagarwal1012/Animated-Text-Kit/master/display/typewriter.gif)
class MyAnimatedTypewriter extends MyAnimatedText {
  /// Creates an [MyAnimatedTypewriter] that types out [text].
  ///
  /// The total duration is [speed] times the number of characters plus a few
  /// extra steps in which the cursor keeps blinking.
  MyAnimatedTypewriter(
    String text, {
    super.textAlign,
    super.textStyle,
    this.speed = const Duration(milliseconds: 30),
    this.curve = Curves.linear,
    this.cursor = '_',
  }) : super(
         text: text,
         duration: speed * (text.characters.length + extraLengthForBlinks),
       );

  // The text length is padded to cause extra cursor blinking after typing.
  /// The number of extra steps appended to the animation so that the cursor
  /// blinks after the text has been typed.
  static const extraLengthForBlinks = 8;

  /// The [Duration] of the delay between the apparition of each characters
  ///
  /// By default it is set to 30 milliseconds.
  final Duration speed;

  /// The [Curve] of the rate of change of animation over time.
  ///
  /// By default it is set to Curves.linear.
  final Curve curve;

  /// Cursor text. Defaults to underscore.
  final String cursor;

  late Animation<double> _typewriterText;

  @override
  Duration get remaining =>
      speed *
      ((textCharacters.length + extraLengthForBlinks) *
          (1 - _typewriterText.value.clamp(0, 1)));

  @override
  void initAnimation(AnimationController controller) {
    _typewriterText = CurveTween(curve: curve).animate(controller);
  }

  @override
  Widget completeText(BuildContext context) => RichText(
    text: TextSpan(
      children: [
        TextSpan(text: text),
        TextSpan(
          text: cursor,
          style: const TextStyle(color: Colors.transparent),
        ),
      ],
      style: DefaultTextStyle.of(context).style.merge(textStyle),
    ),
    textAlign: textAlign,
  );

  /// Widget showing partial text
  @override
  Widget animatedBuilder(BuildContext context, Widget? child) {
    /// Output of CurveTween is in the range [0, 1] for majority of the curves.
    /// It is converted to [0, textCharacters.length + extraLengthForBlinks].
    final textLen = textCharacters.length;
    final typewriterValue =
        (_typewriterText.value.clamp(0, 1) *
                (textCharacters.length + extraLengthForBlinks))
            .round();

    var showCursor = true;
    var visibleString = text;

    if (typewriterValue == 0) {
      visibleString = '';
      showCursor = false;
    } else if (typewriterValue > textLen) {
      showCursor = (typewriterValue - textLen).isEven;
    } else {
      visibleString = textCharacters.take(typewriterValue).toString();
    }

    return RichText(
      text: TextSpan(
        children: [
          TextSpan(text: visibleString),
          TextSpan(
            text: cursor,
            style: showCursor
                ? null
                : const TextStyle(color: Colors.transparent),
          ),
        ],
        style: DefaultTextStyle.of(context).style.merge(textStyle),
      ),
      textAlign: textAlign,
    );
  }
}

/// Animated text that scrambles unrevealed characters and gradually resolves
/// them into the final message.
class MyAnimatedTextReveal extends MyAnimatedText {
  /// Creates an [MyAnimatedTextReveal] that resolves [text] over [duration].
  ///
  /// [characters] must not be empty.
  MyAnimatedTextReveal(
    String text, {
    super.textAlign,
    super.textStyle,
    this.curve = Curves.linear,
    this.characters = _defaultRevealCharacters,
    this.keepWhitespace = true,
    super.duration = const Duration(milliseconds: 800),
  }) : assert(characters.isNotEmpty, 'characters must not be empty'),
       _sourceCharacters = text.characters.toList(growable: false),
       _scrambleCharacters = characters.characters.toList(growable: false),
       super(text: text);

  static const String _defaultRevealCharacters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

  /// Curve controlling how quickly the final text is revealed.
  final Curve curve;

  /// Character set used for scrambling unrevealed positions.
  final String characters;

  /// Whether whitespace should remain stable during the scramble.
  final bool keepWhitespace;

  final List<String> _sourceCharacters;
  final List<String> _scrambleCharacters;

  late Animation<double> _revealAnimation;

  @override
  Duration get remaining => duration * (1 - _revealAnimation.value.clamp(0, 1));

  @override
  void initAnimation(AnimationController controller) {
    _revealAnimation = CurveTween(curve: curve).animate(controller);
  }

  @override
  Widget animatedBuilder(BuildContext context, Widget? child) {
    if (_sourceCharacters.isEmpty) {
      return textWidget('');
    }

    final clampedProgress = _revealAnimation.value.clamp(0, 1);
    final revealProgress = clampedProgress * _sourceCharacters.length;
    final revealedCount = revealProgress.floor();
    final scrambleFrame = (clampedProgress * _sourceCharacters.length * 12)
        .floor();

    final buffer = StringBuffer();

    for (var index = 0; index < _sourceCharacters.length; index++) {
      final char = _sourceCharacters[index];
      if (keepWhitespace && char.trim().isEmpty) {
        buffer.write(char);
      } else if (index < revealedCount || clampedProgress >= 1) {
        buffer.write(char);
      } else {
        buffer.write(_scrambledCharacter(index, scrambleFrame));
      }
    }

    return textWidget(buffer.toString());
  }

  String _scrambledCharacter(int index, int frame) {
    final scrambleIndex =
        (index * 17 + frame * 31 + _sourceCharacters.length) %
        _scrambleCharacters.length;
    return _scrambleCharacters[scrambleIndex];
  }
}

/// Abstract base class for text animations.
abstract class MyAnimatedText {
  /// Creates an [MyAnimatedText] showing [text] for the given [duration].
  MyAnimatedText({
    required this.text,
    required this.duration,
    this.textAlign = TextAlign.start,
    this.textStyle,
  }) : textCharacters = text.characters;

  /// Text for [Text] widget.
  final String text;

  /// [TextAlign] property for [Text] widget.
  ///
  /// By default it is set to [TextAlign.start]
  final TextAlign textAlign;

  /// [TextStyle] property for [Text] widget.
  final TextStyle? textStyle;

  /// The Duration for the Animation Controller.
  ///
  /// This will set the total duration for the animated widget.
  /// For example, if you want the text animation to take 3 seconds,
  /// then you have to set [duration] to 3 seconds.
  final Duration duration;

  /// Same as [text] but as [Characters].
  ///
  /// Need to use character length, not String length, to propertly support
  /// Unicode and Emojis.
  final Characters textCharacters;

  /// Return the remaining Duration for the Animation (when applicable).
  Duration? get remaining => null;

  /// Initialize the Animation.
  void initAnimation(AnimationController controller);

  /// Utility method to create a styled [Text] widget using the [textAlign] and
  /// [textStyle], but you can specify the [data].
  Widget textWidget(String data) =>
      Text(data, textAlign: textAlign, style: textStyle);

  /// Widget showing the complete text (when animation is complete or paused).
  /// By default, it shows a Text widget, but this may be overridden.
  Widget completeText(BuildContext context) => textWidget(text);

  /// Widget showing animated text, based on animation value(s).
  Widget animatedBuilder(BuildContext context, Widget? child);
}

/// Base class for Animated Text widgets.
///
/// Screen readers always read the whole current text, not the partly typed
/// or revealed frames. When the platform asks to reduce motion
/// ([MediaQueryData.disableAnimations]) each text is shown complete for its
/// duration plus [pause] instead of being animated.
class MyAnimatedTextKit extends StatefulWidget {
  /// Creates an [MyAnimatedTextKit] that plays [texts] one after the other.
  ///
  /// [texts] must not be empty. [onFinished] must be null when [repeatForever]
  /// is true.
  const MyAnimatedTextKit({
    required this.texts,
    super.key,
    this.pause = const Duration(milliseconds: 1000),
    this.displayFullTextOnTap = false,
    this.stopPauseOnTap = false,
    this.onTap,
    this.onNext,
    this.onNextBeforePause,
    this.onFinished,
    this.isRepeatingAnimation = true,
    this.totalRepeatCount = 3,
    this.repeatForever = false,
  }) : assert(texts.length > 0, 'animatedTexts must not be empty'),
       assert(
         !isRepeatingAnimation || totalRepeatCount > 0 || repeatForever,
         'totalRepeatCount must be greater than 0 if isRepeatingAnimation is true and repeatForever is false',
       ),
       assert(
         null == onFinished || !repeatForever,
         'onFinished must be null if repeatForever is true',
       );

  /// List of [MyAnimatedText] to display subsequently in the animation.
  final List<MyAnimatedText> texts;

  /// Define the [Duration] of the pause between texts
  ///
  /// By default it is set to 1000 milliseconds.
  final Duration pause;

  /// Should the animation ends up early and display full text if you tap on it?
  ///
  /// By default it is set to false.
  final bool displayFullTextOnTap;

  /// If on pause, should a tap remove the remaining pause time ?
  ///
  /// By default it is set to false.
  final bool stopPauseOnTap;

  /// Adds the onTap [VoidCallback] to the animated widget.
  final VoidCallback? onTap;

  /// Adds the onFinished [VoidCallback] to the animated widget.
  ///
  /// This method will run only if [isRepeatingAnimation] is set to false.
  final VoidCallback? onFinished;

  /// Adds the onNext callback to the animated widget.
  ///
  /// Will be called right before the next text, after the pause parameter
  final void Function(int, bool)? onNext;

  /// Adds the onNextBeforePause callback to the animated widget.
  ///
  /// Will be called at the end of n-1 animation, before the pause parameter
  final void Function(int, bool)? onNextBeforePause;

  /// Whether the animation repeats after the last text.
  ///
  /// By default it is set to true.
  final bool isRepeatingAnimation;

  /// Sets if the animation should repeat forever. [isRepeatingAnimation] also
  /// needs to be set to true if you want to repeat forever.
  ///
  /// By default it is set to false. If true, [totalRepeatCount] is ignored.
  final bool repeatForever;

  /// Sets the number of times animation should repeat
  ///
  /// By default it is set to 3
  final int totalRepeatCount;

  @override
  State<MyAnimatedTextKit> createState() => _AnimatedTextKitState();
}

class _AnimatedTextKitState extends State<MyAnimatedTextKit>
    with TickerProviderStateMixin {
  late AnimationController _controller;

  late MyAnimatedText _currentAnimatedText;

  int _currentRepeatCount = 0;

  int _index = 0;

  bool _isCurrentlyPausing = false;

  Timer? _timer;

  bool _reduceMotion = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Takes effect from the next text when it changes later.
    _reduceMotion = myReduceMotionOf(context);
    if (!_initialized) {
      _initialized = true;
      _initAnimation();
    }
  }

  @override
  void didUpdateWidget(MyAnimatedTextKit oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The list got shorter than the current position: start over from the
    // first text instead of indexing past the end.
    if (_index >= widget.texts.length) {
      _timer?.cancel();
      _controller.dispose();
      _index = 0;
      _isCurrentlyPausing = false;
      _initAnimation();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final completeText = _currentAnimatedText.completeText(context);
    final tappable = widget.onTap != null || widget.displayFullTextOnTap;

    // Read the whole text once instead of every animation frame.
    return Semantics(
      label: _currentAnimatedText.text,
      onTap: tappable ? _onTap : null,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _onTap,
        child: _isCurrentlyPausing || !_controller.isAnimating
            ? completeText
            : AnimatedBuilder(
                animation: _controller,
                builder: _currentAnimatedText.animatedBuilder,
                child: completeText,
              ),
      ),
    );
  }

  bool get _isLast => _index == widget.texts.length - 1;

  void _nextAnimation() {
    final isLast = _isLast;

    _isCurrentlyPausing = false;

    // Handling onNext callback
    widget.onNext?.call(_index, isLast);

    if (isLast) {
      if (widget.isRepeatingAnimation &&
          (widget.repeatForever ||
              _currentRepeatCount != (widget.totalRepeatCount - 1))) {
        _index = 0;
        if (!widget.repeatForever) {
          _currentRepeatCount++;
        }
      } else {
        widget.onFinished?.call();
        return;
      }
    } else {
      _index++;
    }

    if (mounted) setState(() {});

    _controller.dispose();

    // Re-initialize animation
    _initAnimation();
  }

  void _initAnimation() {
    _currentAnimatedText = widget.texts[_index];

    _controller = AnimationController(
      duration: _currentAnimatedText.duration,
      vsync: this,
    );

    _currentAnimatedText.initAnimation(_controller);

    if (_reduceMotion) {
      // Show the text complete for as long as the animation and pause last.
      _controller.value = 1;
      _controller.addStatusListener(_animationEndCallback);
      _isCurrentlyPausing = true;
      widget.onNextBeforePause?.call(_index, _isLast);
      _timer?.cancel();
      _timer = Timer(
        _currentAnimatedText.duration + widget.pause,
        _nextAnimation,
      );
      return;
    }

    _controller.addStatusListener(_animationEndCallback);
    unawaited(_controller.forward());
  }

  void _setPause() {
    final isLast = _isLast;

    _isCurrentlyPausing = true;
    if (mounted) setState(() {});

    // Handle onNextBeforePause callback
    widget.onNextBeforePause?.call(_index, isLast);
  }

  void _animationEndCallback(AnimationStatus state) {
    if (state == AnimationStatus.completed) {
      _setPause();
      assert(
        null == _timer || !_timer!.isActive,
        'Timer should not be active when animation completes',
      );
      _timer = Timer(widget.pause, _nextAnimation);
    }
  }

  void _onTap() {
    if (widget.displayFullTextOnTap) {
      if (_isCurrentlyPausing) {
        if (widget.stopPauseOnTap) {
          _timer?.cancel();
          _nextAnimation();
        }
      } else {
        final left =
            (_currentAnimatedText.remaining ?? _currentAnimatedText.duration)
                .inMilliseconds;

        _controller.stop();

        _setPause();

        assert(
          null == _timer || !_timer!.isActive,
          'Timer should not be active when onTap is called',
        );
        _timer = Timer(
          Duration(milliseconds: max(widget.pause.inMilliseconds, left)),
          _nextAnimation,
        );
      }
    }

    widget.onTap?.call();
  }
}
