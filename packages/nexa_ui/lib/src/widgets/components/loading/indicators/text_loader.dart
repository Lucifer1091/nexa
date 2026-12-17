part of 'my_loader_icon.dart';

class _TextLoader extends StatefulWidget {
  const _TextLoader({required this.options, this.size, this.style});

  final double? size;
  final TextStyle? style;
  final MyLoaderOptions options;

  @override
  State<_TextLoader> createState() => _TextLoaderState();
}

class _TextLoaderState extends State<_TextLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> animation;

  @override
  void initState() {
    super.initState();

    _animationController =
        AnimationController(duration: widget.options.duration, vsync: this)
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) {
              _animationController.reset();
            }
            if (status == AnimationStatus.dismissed) {
              unawaited(_animationController.forward());
            }
          });

    // Only the arc painter listens to the animation, so the texts around it
    // are not rebuilt on every frame.
    animation = Tween<double>(
      begin: 0,
      end: 2 * pi,
    ).animate(_animationController);

    unawaited(_animationController.forward());
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Color get main => widget.options.color ?? context.colorScheme.foreground;
  Color get secondary =>
      widget.options.secondaryColor ?? context.colorScheme.primary;

  double get size => widget.size ?? widget.options.size!.value;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // The letters are part of the drawing, sized by [size] like the arc
          // between them, so they ignore the text scale.
          Text(
            'L',
            textScaler: TextScaler.noScaling,
            style:
                widget.style ??
                context.textTheme.bodyMedium.copyWith(
                  fontSize: size,
                  fontWeight: FontWeight.w600,
                  color: main,
                  fontStyle: FontStyle.normal,
                ),
            textHeightBehavior: TextHeightBehavior(
              applyHeightToFirstAscent: false,
              applyHeightToLastDescent: false,
            ),
          ),
          CustomPaint(
            size: Size.square(size),
            painter: _TextLoaderPainter(animation, size / 2.9, main, secondary),
          ),
          Text(
            'ADING',
            textScaler: TextScaler.noScaling,
            style:
                widget.style ??
                context.textTheme.bodyMedium.copyWith(
                  fontSize: size,
                  fontWeight: FontWeight.w600,
                  color: main,
                  fontStyle: FontStyle.normal,
                ),
            textHeightBehavior: TextHeightBehavior(
              applyHeightToFirstAscent: false,
              applyHeightToLastDescent: false,
            ),
          ),
          Text(
            '...',
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontSize: size * 0.85,
              fontWeight: FontWeight.w700,
              color: secondary,
              fontStyle: FontStyle.normal,
              fontFamily: 'sans-serif',
            ),
            textHeightBehavior: TextHeightBehavior(
              applyHeightToFirstAscent: false,
              applyHeightToLastDescent: false,
            ),
          ),
        ],
      ),
    );
  }
}

class _TextLoaderPainter extends CustomPainter {
  _TextLoaderPainter(
    this.animation,
    this.size,
    this.mainColor,
    this.secondaryColor,
  ) : super(repaint: animation);

  final Animation<double> animation;
  final double size;
  final Color mainColor;
  final Color secondaryColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double angle = animation.value;
    final painter = Paint()..style = PaintingStyle.fill;

    final Offset c = Offset(size.width / 2, size.height / 2);

    canvas
      ..drawArc(
        Rect.fromCircle(center: c, radius: this.size),
        7 * pi / 4 + angle,
        3 * pi / 4,
        false,
        painter
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..color = secondaryColor
          ..strokeWidth = this.size / 3.5,
      )
      ..drawArc(
        Rect.fromCircle(center: c, radius: this.size),
        3 * pi / 4 + angle,
        3 * pi / 4,
        false,
        painter
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..color = mainColor
          ..strokeWidth = this.size / 3.5,
      );
  }

  @override
  bool shouldRepaint(covariant _TextLoaderPainter oldDelegate) {
    return oldDelegate.animation != animation ||
        oldDelegate.size != size ||
        oldDelegate.mainColor != mainColor ||
        oldDelegate.secondaryColor != secondaryColor;
  }
}
