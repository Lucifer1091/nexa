import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../text/my_text.dart';

/// Shows a row of icons, such as stars, that displays and edits a rating.
///
/// The rating is between 0 and [maxRating], and supports half steps when
/// [allowHalfRating] is true. Changes are reported to [onRatingChanged].
class MyRatingBar extends StatefulWidget {
  /// Creates a [MyRatingBar].
  const MyRatingBar({
    super.key,
    this.initialRating = 0.0,
    this.maxRating = 5,
    this.iconSize = 24.0,
    this.onRatingChanged,
    this.activeIcon = Icons.star_rounded,
    this.inactiveIcon = Icons.star_border_rounded,
    this.activeColor,
    this.inactiveColor,
    this.spacing = 4.0,
    this.allowHalfRating = true,
    this.isInteractive = true,
    this.showRatingText = false,
    this.ratingTextStyle,
    this.animationDuration = const Duration(milliseconds: 300),
    this.itemBuilder,
    this.direction = Axis.horizontal,
  });

  /// Initial rating value
  final double initialRating;

  /// Maximum possible rating
  final int maxRating;

  /// Size of each rating icon
  final double iconSize;

  /// Function called when rating changes
  final ValueChanged<double>? onRatingChanged;

  /// Icon to display for rating
  final IconData activeIcon;

  /// Icon to display for unrated portion
  final IconData inactiveIcon;

  /// Color of the active rating icons
  final Color? activeColor;

  /// Color of the inactive rating icons
  final Color? inactiveColor;

  /// Spacing between icons
  final double spacing;

  /// Whether half ratings are allowed
  final bool allowHalfRating;

  /// Whether the rating can be updated by user interaction
  final bool isInteractive;

  /// Whether to show rating text
  final bool showRatingText;

  /// Text style for rating text
  final TextStyle? ratingTextStyle;

  /// Animation duration for rating changes
  final Duration animationDuration;

  /// Custom content builder for rating items
  final Widget Function(BuildContext, int, bool, double)? itemBuilder;

  /// Direction of the rating bar
  final Axis direction;

  @override
  State<MyRatingBar> createState() => _MyRatingBarState();
}

class _MyRatingBarState extends State<MyRatingBar>
    with SingleTickerProviderStateMixin {
  late double _rating;
  late AnimationController _controller;
  late CurvedAnimation _curve;
  late Animation<double> _animation;
  final List<GlobalKey> _starKeys = [];

  @override
  void initState() {
    super.initState();
    _rating = widget.initialRating.clamp(0.0, widget.maxRating.toDouble());

    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );

    // One curve shared by every tween; creating a new CurvedAnimation per
    // change leaked them.
    _curve = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _animation = Tween<double>(begin: 0, end: _rating).animate(_curve);

    unawaited(_controller.forward());

    // Initialize star keys
    _updateStarKeys();
  }

  void _updateStarKeys() {
    _starKeys.clear();
    for (int i = 0; i < widget.maxRating; i++) {
      _starKeys.add(GlobalKey());
    }
  }

  @override
  void didUpdateWidget(MyRatingBar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.maxRating != widget.maxRating) {
      _updateStarKeys();
    }

    final max = widget.maxRating.toDouble();
    if (oldWidget.initialRating != widget.initialRating || _rating > max) {
      // A changed initialRating wins; otherwise a lowered maxRating re-clamps
      // the user's rating.
      _rating = oldWidget.initialRating != widget.initialRating
          ? widget.initialRating.clamp(0.0, max)
          : max;
      _animation = Tween<double>(
        begin: _animation.value,
        end: _rating,
      ).animate(_curve);
      unawaited(_controller.forward(from: 0));
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Whether horizontal stars fill from the right (right-to-left reading).
  bool get _fillsFromRight =>
      widget.direction == Axis.horizontal &&
      Directionality.maybeOf(context) == TextDirection.rtl;

  /// The fraction (0 to 1) of a star at [globalPosition], measured from the
  /// side the star fills from: the reading start for horizontal bars, the top
  /// for vertical ones.
  double _fractionInStar(
    Offset globalPosition,
    Offset starPosition,
    Size starSize,
  ) {
    if (widget.direction != Axis.horizontal) {
      return (globalPosition.dy - starPosition.dy) / starSize.height;
    }
    final fromLeft = (globalPosition.dx - starPosition.dx) / starSize.width;
    return _fillsFromRight ? 1 - fromLeft : fromLeft;
  }

  /// Accurately determine which star was touched and whether it was a half or full rating
  double _calculateRatingFromTouch(Offset globalPosition) {
    // Identify which star was touched by checking bounds of each star widget
    for (int i = 0; i < _starKeys.length; i++) {
      final key = _starKeys[i];
      final box = key.currentContext?.findRenderObject() as RenderBox?;

      if (box != null) {
        final starPosition = box.localToGlobal(Offset.zero);
        final starSize = box.size;

        // Check if touch is within this star's bounds
        final touchWithinStarX =
            globalPosition.dx >= starPosition.dx &&
            globalPosition.dx <= starPosition.dx + starSize.width;
        final touchWithinStarY =
            globalPosition.dy >= starPosition.dy &&
            globalPosition.dy <= starPosition.dy + starSize.height;

        if (touchWithinStarX && touchWithinStarY) {
          // Calculate where within the star the touch occurred, from the
          // side the star fills from.
          final positionInStar = _fractionInStar(
            globalPosition,
            starPosition,
            starSize,
          );

          // Determine if it's a half or full rating
          if (widget.allowHalfRating) {
            return positionInStar < 0.5 ? i + 0.5 : i + 1.0;
          } else {
            return (i + 1).toDouble();
          }
        }
      }
    }

    // If we couldn't find a star that was directly touched,
    // find the closest star based on position
    return _findClosestRating(globalPosition);
  }

  double _findClosestRating(Offset globalPosition) {
    // Determine the position relative to the entire rating bar
    double closestDistance = double.infinity;
    double closestRating = 0;

    for (int i = 0; i < _starKeys.length; i++) {
      final key = _starKeys[i];
      final box = key.currentContext?.findRenderObject() as RenderBox?;

      if (box != null) {
        final starPosition = box.localToGlobal(Offset.zero);
        final starSize = box.size;
        final starCenter = Offset(
          starPosition.dx + starSize.width / 2,
          starPosition.dy + starSize.height / 2,
        );

        // Calculate distance to star center
        final distance = (globalPosition - starCenter).distance;

        if (distance < closestDistance) {
          closestDistance = distance;

          // If we allow half ratings, check if we're in the first or second
          // half of the closest star (from the side it fills from).
          if (widget.allowHalfRating) {
            final positionInStar = _fractionInStar(
              globalPosition,
              starPosition,
              starSize,
            );
            closestRating = positionInStar < 0.5 ? i + 0.5 : i + 1.0;
          } else {
            closestRating = (i + 1).toDouble();
          }
        }
      }
    }

    return closestRating.clamp(0.0, widget.maxRating.toDouble());
  }

  void _updateRating(double newRating) {
    // Ensure the rating stays in bounds
    newRating = newRating.clamp(0.0, widget.maxRating.toDouble());

    if (_rating != newRating) {
      setState(() {
        _rating = newRating;
        _animation = Tween<double>(
          begin: _animation.value,
          end: _rating,
        ).animate(_curve);
        unawaited(_controller.forward(from: 0));
      });

      widget.onRatingChanged?.call(_rating);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onHorizontalDragStart:
                  widget.isInteractive && widget.direction == Axis.horizontal
                  ? (details) {
                      _updateRating(
                        _calculateRatingFromTouch(details.globalPosition),
                      );
                    }
                  : null,
              onHorizontalDragUpdate:
                  widget.isInteractive && widget.direction == Axis.horizontal
                  ? (details) {
                      _updateRating(
                        _calculateRatingFromTouch(details.globalPosition),
                      );
                    }
                  : null,
              onVerticalDragStart:
                  widget.isInteractive && widget.direction == Axis.vertical
                  ? (details) {
                      _updateRating(
                        _calculateRatingFromTouch(details.globalPosition),
                      );
                    }
                  : null,
              onVerticalDragUpdate:
                  widget.isInteractive && widget.direction == Axis.vertical
                  ? (details) {
                      _updateRating(
                        _calculateRatingFromTouch(details.globalPosition),
                      );
                    }
                  : null,
              onTapDown: widget.isInteractive
                  ? (details) {
                      _updateRating(
                        _calculateRatingFromTouch(details.globalPosition),
                      );
                    }
                  : null,
              child: MouseRegion(
                cursor: widget.isInteractive
                    ? SystemMouseCursors.click
                    : MouseCursor.defer,
                child: Flex(
                  direction: widget.direction,
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(widget.maxRating, (index) {
                    return Container(
                      key: _starKeys[index],
                      margin: EdgeInsets.symmetric(
                        horizontal: widget.direction == Axis.horizontal
                            ? widget.spacing / 2
                            : 0,
                        vertical: widget.direction == Axis.vertical
                            ? widget.spacing / 2
                            : 0,
                      ),
                      child: _buildRatingItem(index + 1),
                    );
                  }),
                ),
              ),
            ),
            if (widget.showRatingText)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: MyText(
                  _animation.value.toStringAsFixed(
                    widget.allowHalfRating ? 1 : 0,
                  ),
                  style: widget.ratingTextStyle ?? context.textTheme.bodyLarge,
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildRatingItem(int position) {
    final double fillLevel = (_animation.value - (position - 1)).clamp(
      0.0,
      1.0,
    );
    final bool isActive = position <= _animation.value;

    if (widget.itemBuilder != null) {
      return SizedBox(
        width: widget.iconSize,
        height: widget.iconSize,
        child: widget.itemBuilder!(context, position, isActive, fillLevel),
      );
    }

    return SizedBox(
      width: widget.iconSize,
      height: widget.iconSize,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Icon(
            widget.inactiveIcon,
            size: widget.iconSize,
            color: widget.inactiveColor ?? context.colorScheme.border,
          ),
          ClipRect(
            clipper: _RatingClipper(
              fillLevel,
              widget.direction,
              fromRight: _fillsFromRight,
            ),
            child: Icon(
              widget.activeIcon,
              size: widget.iconSize,
              color: widget.activeColor ?? Colors.amber,
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingClipper extends CustomClipper<Rect> {
  _RatingClipper(this.fillLevel, this.direction, {this.fromRight = false});

  final double fillLevel;
  final Axis direction;

  /// Whether a horizontal star fills from its right edge (RTL).
  final bool fromRight;

  @override
  Rect getClip(Size size) {
    if (direction == Axis.horizontal) {
      return fromRight
          ? Rect.fromLTRB(
              size.width * (1 - fillLevel),
              0,
              size.width,
              size.height,
            )
          : Rect.fromLTRB(0, 0, size.width * fillLevel, size.height);
    } else {
      return Rect.fromLTRB(0, 0, size.width, size.height * fillLevel);
    }
  }

  @override
  bool shouldReclip(_RatingClipper oldClipper) {
    return fillLevel != oldClipper.fillLevel ||
        direction != oldClipper.direction ||
        fromRight != oldClipper.fromRight;
  }
}
