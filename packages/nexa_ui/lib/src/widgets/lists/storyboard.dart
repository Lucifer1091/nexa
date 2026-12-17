import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../common/a11y.dart';

/// Builder for the stories.
typedef MyStoryBuilder = Widget Function(
  BuildContext context,
  AnimationController controller,
  double headerHeight,
);

/// A customizable widget for creating Instagram-like storyboards in Flutter.
///
/// The `Storyboard` widget allows for the display of a series of stories,
/// each represented by a custom widget. It provides functionality for
/// auto-play, manual navigation between stories, and displaying
/// an optional header.
///
/// Tapping the reading-end half (the right half in left-to-right text, the
/// left half in right-to-left text) shows the next story; the other half
/// shows the previous one. The progress bars fill from the reading start.
///
/// ## Accessibility
///
/// * Screen readers get "Next" and "Previous" custom actions
///   (`MyTranslations.next` / `previous`) on the story, and the progress bars
///   are hidden from them.
/// * The storyboard takes keyboard focus: the reading-direction arrow keys
///   move between stories and Space pauses or resumes auto-play.
/// * Auto-play is held, so stories only change when the user asks, while a
///   screen reader is running ([MediaQueryData.accessibleNavigation]) or the
///   platform asks to reduce motion ([MediaQueryData.disableAnimations]).
class MyStoryboard extends StatefulWidget {
  /// Default and only constructor
  const MyStoryboard({
    required this.stories,
    this.storyDuration = const Duration(seconds: 3),
    this.unselectedIndicatorDecoration = const BoxDecoration(
      color: Colors.white24,
    ),
    this.selectedIndicatorDecoration = const BoxDecoration(color: Colors.white),
    this.indicatorHeight = 3.0,
    this.indicatorGap = 6.0,
    this.autoPlay = true,
    super.key,
    this.header,
    this.onEnd,
  }) : assert(stories.length > 0, 'stories must not be empty'),
       assert(storyDuration > Duration.zero, 'storyDuration must be positive'),
       assert(indicatorHeight >= 0, 'indicatorHeight cannot be negative'),
       assert(indicatorGap >= 0, 'indicatorGap cannot be negative');

  /// A list of `StoryBuilder` functions that define each story's content.
  final List<MyStoryBuilder> stories;

  /// The duration each story is displayed during auto-play.
  ///
  /// Defaults to 3 seconds.
  final Duration storyDuration;

  /// The decoration for unselected story indicators.
  ///
  /// Defaults to a white24 color.
  final BoxDecoration unselectedIndicatorDecoration;

  /// The decoration for the currently selected story indicator.
  ///
  /// Defaults to white color.
  final BoxDecoration selectedIndicatorDecoration;

  /// - [indicatorHeight]: The height of the story indicators. Defaults to 3.0.
  final double indicatorHeight;

  /// - [indicatorGap]: The gap between story indicators. Defaults to 6.0.
  final double indicatorGap;

  /// - [autoPlay]: A boolean value that controls if stories should play
  /// automatically.
  ///
  /// Defaults to true.
  final bool autoPlay;

  /// - [header]: An optional `PreferredSize` widget to display above the
  /// stories, such as a custom app bar.
  final PreferredSize? header;

  /// - [onEnd]: An optional callback that is called when the last story ends.
  final VoidCallback? onEnd;

  @override
  State<MyStoryboard> createState() => _MyStoryboardState();
}

class _MyStoryboardState extends State<MyStoryboard>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  late final ValueNotifier<int> index;
  final FocusNode _focusNode = FocusNode(debugLabel: 'MyStoryboard');
  bool _showFocusRing = false;

  /// Whether auto-play is held by the platform's accessibility settings.
  bool _holdAutoPlay = false;

  /// Whether the user paused auto-play with the keyboard.
  bool _userPaused = false;

  bool get _shouldPlay => widget.autoPlay && !_holdAutoPlay && !_userPaused;

  int get _storyCount => widget.stories.length;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: widget.storyDuration,
    )..addStatusListener(_onControllerStatusChanged);
    index = ValueNotifier(0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final mediaQuery = MediaQuery.maybeOf(context);
    _holdAutoPlay =
        (mediaQuery?.accessibleNavigation ?? false) ||
        myReduceMotionOf(context);
    _syncPlayback();
  }

  void _syncPlayback() {
    if (_shouldPlay) {
      if (!controller.isAnimating) unawaited(controller.forward());
    } else {
      controller.stop();
    }
  }

  @override
  void didUpdateWidget(covariant MyStoryboard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.storyDuration != oldWidget.storyDuration) {
      controller.duration = widget.storyDuration;
    }

    if (_storyCount != oldWidget.stories.length && index.value >= _storyCount) {
      index.value = _storyCount - 1;
      controller.value = 0;
    }

    if (widget.autoPlay != oldWidget.autoPlay) _syncPlayback();
  }

  void _onControllerStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      nextStory();
    }
  }

  void onEnd() {
    widget.onEnd?.call();
  }

  void nextStory() {
    final nextValue = (index.value + 1).clamp(0, _storyCount - 1);
    if (index.value == nextValue) return onEnd();
    index.value = nextValue;
    _restartCurrent();
  }

  /// Shows the previous story, or restarts the current one when it has
  /// played for a while, unless [force] is true.
  void prevStory({bool force = false}) {
    final shouldChangeStory = force || controller.value < .2;
    if (shouldChangeStory) {
      index.value = (index.value - 1).clamp(0, _storyCount - 1);
    }
    _restartCurrent();
  }

  void _restartCurrent() {
    if (_shouldPlay) {
      unawaited(controller.forward(from: 0));
    } else {
      controller.value = 0;
    }
  }

  void pause() {
    controller.stop();
  }

  void play() {
    if (!_shouldPlay) return;
    unawaited(controller.forward());
  }

  void restart() => _restartCurrent();

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final rtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final key = event.logicalKey;
    final forward = rtl
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    final backward = rtl
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;
    if (key == forward) {
      nextStory();
      return KeyEventResult.handled;
    }
    if (key == backward) {
      prevStory(force: true);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.space && event is KeyDownEvent) {
      setState(() => _userPaused = !_userPaused);
      _syncPlayback();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    _focusNode.dispose();
    index.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final headerHeight =
        (kToolbarHeight / 2) +
        MediaQuery.viewPaddingOf(context).top +
        (widget.header?.preferredSize.height ?? 0);

    final t = MyTranslations.of(context);

    return Stack(
      children: [
        Positioned.fill(
          child: Semantics(
            container: true,
            customSemanticsActions: <CustomSemanticsAction, VoidCallback>{
              CustomSemanticsAction(label: t.next): nextStory,
              CustomSemanticsAction(label: t.previous): () =>
                  prevStory(force: true),
            },
            child: Focus(
              focusNode: _focusNode,
              onKeyEvent: _handleKey,
              onFocusChange: (focused) {
                final highlight =
                    focused &&
                    FocusManager.instance.highlightMode ==
                        FocusHighlightMode.traditional;
                if (highlight != _showFocusRing) {
                  setState(() => _showFocusRing = highlight);
                }
              },
              child: MyFocusRing(
                visible: _showFocusRing,
                offset: -2,
                borderRadius: BorderRadius.zero,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return ValueListenableBuilder(
                      valueListenable: index,
                      builder: (context, value, child) {
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          // A semantic tap has no position; screen readers use the
                          // Next and Previous custom actions instead.
                          excludeFromSemantics: true,
                          onTapUp: (details) {
                            // The reading-end half advances: the right half in
                            // left-to-right text, the left half in right-to-left.
                            final midWidth = constraints.maxWidth * .5;
                            final rtl =
                                Directionality.maybeOf(context) ==
                                TextDirection.rtl;
                            final inEndHalf = rtl
                                ? details.localPosition.dx < midWidth
                                : details.localPosition.dx > midWidth;
                            if (inEndHalf) {
                              nextStory();
                            } else {
                              prevStory();
                            }
                          },
                          onLongPressDown: (details) {
                            pause();
                          },
                          onLongPressUp: play,
                          child: widget.stories[value](
                            context,
                            controller,
                            headerHeight,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: headerHeight,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              bottom: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: Row(
                      children: List.generate(
                        _storyCount,
                        (i) => Expanded(
                          child: Container(
                            decoration: widget.unselectedIndicatorDecoration,
                            alignment: AlignmentDirectional.centerStart,
                            height: widget.indicatorHeight,
                            child: DecoratedBox(
                              decoration: widget.selectedIndicatorDecoration,
                              child: AnimatedBuilder(
                                animation: controller,
                                builder: (context, child) {
                                  final value = switch (index.value) {
                                    _ when i == index.value => controller.value,
                                    _ when i < index.value => 1.0,
                                    _ => 0.0,
                                  };
                                  return FractionallySizedBox(
                                    widthFactor: value,
                                    heightFactor: 1,
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (widget.header != null) widget.header!,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
