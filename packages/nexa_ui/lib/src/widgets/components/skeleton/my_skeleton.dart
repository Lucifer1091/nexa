import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import './my_skeleton_rowcol.dart';
import './my_skeleton_shimmer.dart';

/// The animation played by a [MySkeleton].
enum MySkeletonAnimation {
  /// A highlight sweeps across the placeholders.
  gradient,

  /// The placeholders are static.
  none,
}

/// The preset layouts of a [MySkeleton].
enum MySkeletonTheme {
  /// A single circle.
  avatar,

  /// A single 72 by 72 rectangle.
  image,

  /// A row with a short and a long line, then a full-width line.
  text,

  /// Three full-width lines and a shorter last line.
  paragraph,
}

/// The direction in which the highlight of a [MySkeleton] moves.
///
/// The horizontal directions follow the ambient [Directionality].
enum MySkeletonDirection {
  /// From the reading start to the reading end (left to right in
  /// left-to-right layouts, right to left in right-to-left layouts).
  startToEnd,

  /// From the reading end to the reading start.
  endToStart,

  /// From top to bottom.
  ttb,

  /// From bottom to top.
  btt,
}

/// A placeholder shown while content is loading, drawn as grey shapes with an
/// optional moving highlight.
///
/// The default constructor builds one of the presets of [MySkeletonTheme];
/// [MySkeleton.lines] and [MySkeleton.card] build common layouts and
/// [MySkeleton.fromRowCol] draws a custom layout.
///
/// ```dart
/// MySkeleton.card(mediaHeight: 120)
/// ```
///
/// All skeletons share one animation clock and lay the highlight out in a
/// shared space, so the bands line up across placeholders. Wrap a loading
/// layout in a [MySkeletonScope] to use its bounds as that space; without a
/// scope the screen is used.
class MySkeleton extends StatefulWidget {
  /// Creates a [MySkeleton] with the preset layout of [theme].
  factory MySkeleton({
    Key? key,
    MySkeletonAnimation animation = MySkeletonAnimation.gradient,
    MySkeletonTheme theme = MySkeletonTheme.text,
    MySkeletonStyle style = const MySkeletonStyle(),
    String? semanticsLabel,
    bool excludeFromSemantics = false,
  }) {
    switch (theme) {
      case MySkeletonTheme.avatar:
        return MySkeleton.fromRowCol(
          key: key,
          animation: animation,
          style: style,
          semanticsLabel: semanticsLabel,
          excludeFromSemantics: excludeFromSemantics,
          rowCol: MySkeletonRowCol(
            objects: const [
              [MySkeletonItem.circle()],
            ],
          ),
        );
      case MySkeletonTheme.image:
        return MySkeleton.fromRowCol(
          key: key,
          animation: animation,
          style: style,
          semanticsLabel: semanticsLabel,
          excludeFromSemantics: excludeFromSemantics,
          rowCol: MySkeletonRowCol(
            objects: const [
              [MySkeletonItem.rect(width: 72, height: 72, flex: null)],
            ],
          ),
        );
      case MySkeletonTheme.text:
        return MySkeleton.fromRowCol(
          key: key,
          animation: animation,
          style: style,
          semanticsLabel: semanticsLabel,
          excludeFromSemantics: excludeFromSemantics,
          rowCol: MySkeletonRowCol(
            objects: const [
              [
                MySkeletonItem.text(flex: 24),
                MySkeletonItem.spacer(width: 16),
                MySkeletonItem.text(flex: 76),
              ],
              [MySkeletonItem.text()],
            ],
          ),
        );
      case MySkeletonTheme.paragraph:
        return MySkeleton.fromRowCol(
          key: key,
          animation: animation,
          style: style,
          semanticsLabel: semanticsLabel,
          excludeFromSemantics: excludeFromSemantics,
          rowCol: MySkeletonRowCol(
            objects: [
              for (int i = 0; i < 3; i++) [const MySkeletonItem.text()],
              const [
                MySkeletonItem.text(flex: 55),
                MySkeletonItem.spacer(flex: 45),
              ],
            ],
          ),
        );
    }
  }

  /// Creates a [MySkeleton] with [count] text lines, the last one shorter.
  ///
  /// [rowSpacing] is the vertical gap between lines. [count] must be positive
  /// and [rowSpacing] must not be negative.
  factory MySkeleton.lines({
    Key? key,
    int count = 3,
    double rowSpacing = 8,
    MySkeletonAnimation animation = MySkeletonAnimation.gradient,
    MySkeletonStyle style = const MySkeletonStyle(),
    String? semanticsLabel,
    bool excludeFromSemantics = false,
  }) {
    assert(count > 0, '');
    assert(rowSpacing >= 0, '');

    final rows = <List<MySkeletonItem>>[];
    if (count == 1) {
      rows.add(const [MySkeletonItem.text()]);
    } else {
      for (int i = 0; i < count - 1; i++) {
        rows.add(const [MySkeletonItem.text()]);
      }
      rows.add(const [
        MySkeletonItem.text(flex: 70),
        MySkeletonItem.spacer(flex: 30),
      ]);
    }

    return MySkeleton.fromRowCol(
      key: key,
      animation: animation,
      style: style,
      semanticsLabel: semanticsLabel,
      excludeFromSemantics: excludeFromSemantics,
      rowCol: MySkeletonRowCol(
        style: MySkeletonRowColStyle(rowSpacing: (_) => rowSpacing),
        objects: rows,
      ),
    );
  }

  /// Creates a [MySkeleton] shaped like a card: a media block of [mediaHeight]
  /// followed by a full-width line and a shorter line.
  ///
  /// [rowSpacing] is the vertical gap between the rows. [mediaHeight] must be
  /// positive and [rowSpacing] must not be negative.
  factory MySkeleton.card({
    Key? key,
    double mediaHeight = 140,
    double rowSpacing = 12,
    MySkeletonAnimation animation = MySkeletonAnimation.gradient,
    MySkeletonStyle style = const MySkeletonStyle(),
    String? semanticsLabel,
    bool excludeFromSemantics = false,
  }) {
    assert(mediaHeight > 0, '');
    assert(rowSpacing >= 0, '');

    return MySkeleton.fromRowCol(
      key: key,
      animation: animation,
      style: style,
      semanticsLabel: semanticsLabel,
      excludeFromSemantics: excludeFromSemantics,
      rowCol: MySkeletonRowCol(
        style: MySkeletonRowColStyle(rowSpacing: (_) => rowSpacing),
        objects: [
          [MySkeletonItem.rect(height: mediaHeight)],
          const [MySkeletonItem.text()],
          const [
            MySkeletonItem.text(flex: 60),
            MySkeletonItem.spacer(flex: 40),
          ],
        ],
      ),
    );
  }

  /// Creates a [MySkeleton] that draws the layout described by [rowCol].
  const MySkeleton.fromRowCol({
    required this.rowCol,
    super.key,
    this.animation = MySkeletonAnimation.gradient,
    this.style = const MySkeletonStyle(),
    this.semanticsLabel,
    this.excludeFromSemantics = false,
  });

  /// What screen readers read for the placeholder; defaults to the
  /// translated "Loading…".
  ///
  /// The placeholder shapes themselves are never read: the skeleton is one
  /// node with this label.
  final String? semanticsLabel;

  /// Whether the skeleton is hidden from screen readers, for example when a
  /// list shows many skeletons and one loading message is announced
  /// elsewhere.
  final bool excludeFromSemantics;

  /// Whether a highlight sweeps across the placeholders.
  ///
  /// No animation runs when this is [MySkeletonAnimation.none], when
  /// [MySkeletonStyle.enabled] is false or when the platform asks to reduce
  /// motion ([MediaQueryData.disableAnimations]); the placeholders are then
  /// drawn in their plain background color.
  final MySkeletonAnimation animation;

  /// The timing, direction and colors of the highlight.
  final MySkeletonStyle style;

  /// The rows of placeholder items to draw.
  final MySkeletonRowCol rowCol;

  @override
  State<MySkeleton> createState() => _MySkeletonState();
}

class _MySkeletonState extends State<MySkeleton> {
  MySkeletonClock? _clock;
  bool _tickerEnabled = true;
  bool _disableAnimations = false;

  /// Whether the highlight is shown. With reduced motion the placeholders
  /// are static.
  bool get _animates =>
      widget.animation == MySkeletonAnimation.gradient &&
      widget.style.enabled &&
      !_disableAnimations;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final MySkeletonClock clock = MySkeletonClock.of(context);
    if (!identical(clock, _clock)) {
      _clock?.setActive(this, active: false);
      _clock = clock;
    }
    _tickerEnabled = TickerMode.valuesOf(context).enabled;
    _disableAnimations = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _syncClock();
  }

  @override
  void didUpdateWidget(covariant MySkeleton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncClock();
  }

  void _syncClock() {
    _clock?.setActive(this, active: _animates && _tickerEnabled);
  }

  Widget _buildObj(
    BuildContext context,
    MySkeletonItem obj,
    MySkeletonShimmer? shimmer,
  ) {
    final baseColor = obj.style.background(context);

    // A childless Container (unlike a SizedBox) expands to fill a flexible
    // slot when it has no width, which is how text lines get their length.
    // ignore: sized_box_for_whitespace
    Widget skeletonObj = Container(width: obj.width, height: obj.height);
    if (baseColor.a > 0) {
      skeletonObj = MySkeletonItemBox(
        color: baseColor,
        borderRadius: BorderRadius.circular(obj.style.borderRadius(context)),
        shimmer: shimmer,
        child: skeletonObj,
      );
    }
    if (obj.margin != EdgeInsets.zero) {
      skeletonObj = Padding(padding: obj.margin, child: skeletonObj);
    }

    return obj.flex == null
        ? skeletonObj
        : Flexible(flex: obj.flex!, child: skeletonObj);
  }

  /// Labels [skeleton] as loading, keeping a [Flexible] around it outermost.
  Widget _withSemantics(BuildContext context, Widget skeleton) {
    Widget label(Widget child) => widget.excludeFromSemantics
        ? ExcludeSemantics(child: child)
        : Semantics(
            container: true,
            label: widget.semanticsLabel ?? MyTranslations.of(context).loading,
            child: ExcludeSemantics(child: child),
          );
    if (skeleton is Flexible) {
      return Flexible(
        key: skeleton.key,
        flex: skeleton.flex,
        fit: skeleton.fit,
        child: label(skeleton.child),
      );
    }
    return label(skeleton);
  }

  @override
  Widget build(BuildContext context) =>
      _withSemantics(context, _buildSkeleton(context));

  Widget _buildSkeleton(BuildContext context) {
    final MySkeletonShimmer? shimmer = _animates
        ? MySkeletonShimmer(
            clock: _clock!,
            style: widget.style,
            colors: widget.style.resolveColors(context),
            screenSize: MediaQuery.sizeOf(context),
            textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
          )
        : null;
    // One repaint boundary per animated skeleton keeps the per-frame repaint
    // of its placeholders from repainting the page around it.
    Widget isolate(Widget child) =>
        shimmer == null ? child : RepaintBoundary(child: child);

    if (widget.rowCol.objects.length == 1) {
      return widget.rowCol.objects.first.length == 1
          ? _buildObj(context, widget.rowCol.objects.first.first, shimmer)
          : Flexible(
              child: isolate(
                Row(
                  children: widget.rowCol.objects.first
                      .map((obj) => _buildObj(context, obj, shimmer))
                      .toList(),
                ),
              ),
            );
    }

    final rowSpacing = widget.rowCol.style.rowSpacing(context);
    List<Widget> skeletonRows = widget.rowCol.objects
        .map(
          (row) => Row(
            children: row
                .map((obj) => _buildObj(context, obj, shimmer))
                .toList(),
          ),
        )
        .toList();
    if (rowSpacing > 0) {
      skeletonRows =
          skeletonRows
              .expand((row) => [row, SizedBox(height: rowSpacing)])
              .toList()
            ..removeLast();
    }
    final skeletonRowCol = isolate(Column(children: skeletonRows));

    return widget.rowCol.objects.any(
          (row) => row.any((obj) => obj.flex != null),
        )
        ? Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxHeight: widget.rowCol.visualHeight(context),
              ),
              child: skeletonRowCol,
            ),
          )
        : skeletonRowCol;
  }

  @override
  void dispose() {
    _clock?.setActive(this, active: false);
    super.dispose();
  }
}
