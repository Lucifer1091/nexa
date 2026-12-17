import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

/// How [MyReadMoreText] decides where to cut the collapsed text.
enum MyTrimMode {
  /// Cut after [MyReadMoreText.trimLength] characters.
  length,

  /// Cut after [MyReadMoreText.trimLines] lines.
  line,
}

/// Text that is collapsed when it is long and can be expanded with a
/// trailing "read more" link.
///
/// The text is collapsed by [trimLength] characters or [trimLines] lines,
/// depending on [trimMode]. [MyTrimMode.line] needs a bounded width; its
/// measurement is cached while the text, style, width and line count stay the
/// same, so rebuilds and toggling the link don't measure again.
///
/// The text is selectable by default; set [selectable] to false to render a
/// lighter [Text.rich], for example in long lists.
///
/// ```dart
/// MyReadMoreText(longText, trimMode: MyTrimMode.line, trimLines: 3)
/// ```
class MyReadMoreText extends StatefulWidget {
  /// Creates a [MyReadMoreText] for [data].
  const MyReadMoreText(
    this.data, {
    super.key,
    this.trimExpandedText,
    this.trimCollapsedText,
    this.colorClickableText,
    this.trimLength = 240,
    this.trimLines = 2,
    this.trimMode = MyTrimMode.length,
    this.style,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.textScaleFactor,
    this.semanticsLabel,
    this.selectable = true,
  });

  /// The full text.
  final String data;

  /// The link text shown after the expanded text.
  ///
  /// Defaults to [MyTranslations.readLess] after a space.
  final String? trimExpandedText;

  /// The link text shown after the collapsed text.
  ///
  /// Defaults to [MyTranslations.readMore] after ` ...`.
  final String? trimCollapsedText;

  /// The color of the link.
  ///
  /// Defaults to the theme secondary color.
  final Color? colorClickableText;

  /// The number of characters shown when collapsed, for [MyTrimMode.length].
  ///
  /// Defaults to 240.
  final int trimLength;

  /// The number of lines shown when collapsed, for [MyTrimMode.line].
  ///
  /// Defaults to 2.
  final int trimLines;

  /// How the collapsed text is cut.
  ///
  /// Defaults to [MyTrimMode.length].
  final MyTrimMode trimMode;

  /// The text style, merged with the ambient [DefaultTextStyle] when it
  /// inherits.
  final TextStyle? style;

  /// How the text is aligned horizontally.
  final TextAlign? textAlign;

  /// The text direction.
  ///
  /// Defaults to the ambient directionality.
  final TextDirection? textDirection;

  /// The locale used to choose among glyph variants.
  final Locale? locale;

  /// The text scaler.
  ///
  /// Defaults to the ambient text scaler.
  final TextScaler? textScaleFactor;

  /// An alternative semantics label for the text.
  ///
  /// When the text is trimmed, the whole widget is announced as a button with
  /// an expanded state ("collapsed" or "expanded") whose action reads the
  /// toggle text ("read more" or "read less"); it can be focused and toggled
  /// with Enter or Space. The label defaults to the visible text.
  final String? semanticsLabel;

  /// Whether the text can be selected.
  ///
  /// When true (the default) the text is a [SelectableText]; when false it is
  /// a [Text.rich], which is cheaper to build and lay out. The link is
  /// tappable either way.
  final bool selectable;

  @override
  MyReadMoreTextState createState() => MyReadMoreTextState();
}

const String _kEllipsis = '\u2026';

const String _kLineSeparator = '\u2028';

/// What a [MyTrimMode.line] measurement depends on.
typedef _MeasureKey = ({
  String data,
  TextStyle? style,
  TextSpan link,
  TextAlign textAlign,
  TextDirection textDirection,
  TextScaler textScaler,
  int maxLines,
  String? ellipsis,
  Locale? locale,
  double minWidth,
  double maxWidth,
});

/// Where [MyTrimMode.line] cuts the text.
typedef _Measurement = ({
  int? endIndex,
  bool linkLongerThanLine,
  bool didExceedMaxLines,
});

/// The state of a [MyReadMoreText].
class MyReadMoreTextState extends State<MyReadMoreText> {
  bool _readMore = true;
  bool _focusHighlight = false;
  late final TapGestureRecognizer _linkRecognizer = TapGestureRecognizer()
    ..onTap = _onTapLink;

  _MeasureKey? _measureKey;
  _Measurement? _measurement;

  static int _measureCount = 0;

  /// How many times any [MyReadMoreText] measured its text with
  /// [TextPainter]s.
  @visibleForTesting
  static int get debugMeasureCount => _measureCount;

  @override
  void dispose() {
    _linkRecognizer.dispose();
    super.dispose();
  }

  void _onTapLink() {
    setState(() => _readMore = !_readMore);
  }

  /// Exposes trimmed text as a focusable disclosure button reading [shown],
  /// toggled by Enter, Space or the screen reader's tap. Pointer taps still
  /// go through the link span only.
  Widget _withToggle(Widget text, String shown, String linkText) {
    return Semantics(
      container: true,
      button: true,
      expanded: !_readMore,
      label: widget.semanticsLabel ?? shown,
      textDirection: widget.textDirection,
      onTapHint: linkText.trim(),
      onTap: _onTapLink,
      child: FocusableActionDetector(
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _onTapLink();
              return null;
            },
          ),
        },
        onShowFocusHighlight: (value) {
          if (value != _focusHighlight) {
            setState(() => _focusHighlight = value);
          }
        },
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: _focusHighlight
              ? BoxDecoration(
                  border: Border.all(color: context.colorScheme.ring, width: 2),
                  borderRadius: MyBorderRadius.small,
                )
              : const BoxDecoration(),
          child: ExcludeSemantics(child: text),
        ),
      ),
    );
  }

  /// Finds where to cut the text so the collapsed link fits on the last
  /// line, reusing the last result while [key] is unchanged.
  _Measurement _measure(_MeasureKey key) {
    final _Measurement? cached = _measurement;
    if (cached != null && _measureKey == key) return cached;
    _measureCount++;

    // Layout and measure link at its natural width (a tight minWidth would
    // make it as wide as the line).
    final TextPainter textPainter = TextPainter(
      text: key.link,
      textAlign: key.textAlign,
      textDirection: key.textDirection,
      textScaler: key.textScaler,
      maxLines: key.maxLines,
      ellipsis: key.ellipsis,
      locale: key.locale,
    )..layout(maxWidth: key.maxWidth);

    final linkSize = textPainter.size;

    // Layout and measure text
    textPainter
      ..text = TextSpan(style: key.style, text: key.data)
      ..layout(minWidth: key.minWidth, maxWidth: key.maxWidth);

    final textSize = textPainter.size;

    // Get the endIndex of data
    bool linkLongerThanLine = false;
    int? endIndex;

    // The link replaces the reading end of the last visible line. Find where
    // that line ends logically, then step inward from its caret by the link
    // width: to the left when the line runs left-to-right, to the right when
    // it runs right-to-left (whatever the paragraph direction is).
    final double lastLineY = textSize.height - 1;
    final TextRange lastLine = textPainter.getLineBoundary(
      textPainter.getPositionForOffset(Offset(0, lastLineY)),
    );
    final double startX = textPainter
        .getOffsetForCaret(TextPosition(offset: lastLine.start), Rect.zero)
        .dx;
    final double endX = textPainter
        .getOffsetForCaret(
          TextPosition(offset: lastLine.end, affinity: TextAffinity.upstream),
          Rect.zero,
        )
        .dx;
    final bool lineRunsLeftward = endX < startX;
    if (linkSize.width < key.maxWidth) {
      final pos = textPainter.getPositionForOffset(
        Offset(
          lineRunsLeftward
              ? endX + linkSize.width
              : max(0, endX - linkSize.width),
          lastLineY,
        ),
      );
      endIndex = textPainter.getOffsetBefore(pos.offset);
    } else {
      endIndex = lastLine.start;
      linkLongerThanLine = true;
    }

    final didExceedMaxLines = textPainter.didExceedMaxLines;
    textPainter.dispose();

    _measureKey = key;
    return _measurement = (
      endIndex: endIndex,
      linkLongerThanLine: linkLongerThanLine,
      didExceedMaxLines: didExceedMaxLines,
    );
  }

  @override
  Widget build(BuildContext context) {
    final DefaultTextStyle defaultTextStyle = DefaultTextStyle.of(context);
    TextStyle? effectiveTextStyle = widget.style;

    if (widget.style == null || widget.style!.inherit) {
      effectiveTextStyle = defaultTextStyle.style.merge(widget.style);
    }

    final textAlign =
        widget.textAlign ?? defaultTextStyle.textAlign ?? TextAlign.start;
    final textDirection = widget.textDirection ?? Directionality.of(context);
    final textScaleFactor =
        widget.textScaleFactor ?? MediaQuery.maybeTextScalerOf(context);
    final overflow = defaultTextStyle.overflow;
    final locale = widget.locale ?? Localizations.maybeLocaleOf(context);

    final colorClickableText =
        widget.colorClickableText ?? Theme.of(context).colorScheme.secondary;
    final TextStyle linkStyle = effectiveTextStyle!.copyWith(
      color: colorClickableText,
    );
    final String collapsedText =
        widget.trimCollapsedText ??
        ' ...${MyTranslations.of(context).readMore}';

    final String linkText = _readMore
        ? collapsedText
        : widget.trimExpandedText ?? ' ${MyTranslations.of(context).readLess}';
    final TextSpan link = TextSpan(
      text: linkText,
      style: linkStyle,
      recognizer: _linkRecognizer,
    );

    // Untrimmed text, read as is or as [MyReadMoreText.semanticsLabel].
    Widget plain(Widget text) {
      if (widget.semanticsLabel == null) return text;
      return Semantics(
        textDirection: widget.textDirection,
        label: widget.semanticsLabel,
        child: ExcludeSemantics(child: text),
      );
    }

    Widget display(TextSpan textSpan) {
      if (widget.selectable) {
        return SelectableText.rich(
          textSpan,
          textAlign: textAlign,
          textDirection: textDirection,
          // The scaler the trim point was measured with.
          textScaler: textScaleFactor,
        );
      }
      return Text.rich(
        textSpan,
        textAlign: textAlign,
        textDirection: textDirection,
        locale: locale,
        // The scaler the trim point was measured with.
        textScaler: textScaleFactor,
      );
    }

    Widget result;
    switch (widget.trimMode) {
      case MyTrimMode.length:
        // No measuring needed. Count and cut whole characters (grapheme
        // clusters), so an emoji or other surrogate pair is never split in
        // half.
        final Characters characters = widget.data.characters;
        if (widget.trimLength < characters.length) {
          final String shown = _readMore
              ? characters.take(widget.trimLength).toString()
              : widget.data;
          return _withToggle(
            display(
              TextSpan(
                style: effectiveTextStyle,
                text: shown,
                children: <TextSpan>[link],
              ),
            ),
            _readMore ? '$shown$_kEllipsis' : shown,
            linkText,
          );
        } else {
          result = plain(
            display(TextSpan(style: effectiveTextStyle, text: widget.data)),
          );
        }
      case MyTrimMode.line:
        result = LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            assert(
              constraints.hasBoundedWidth,
              'ReadMoreText requires a bounded width to properly calculate text layout.',
            );
            // Always measured with the collapsed link: only the collapsed
            // text is cut, so expanding and collapsing reuse the result.
            final _Measurement measurement = _measure((
              data: widget.data,
              style: effectiveTextStyle,
              link: TextSpan(text: collapsedText, style: linkStyle),
              textAlign: textAlign,
              textDirection: textDirection,
              textScaler: textScaleFactor ?? TextScaler.noScaling,
              maxLines: widget.trimLines,
              ellipsis: overflow == TextOverflow.ellipsis ? _kEllipsis : null,
              locale: locale,
              minWidth: constraints.minWidth,
              maxWidth: constraints.maxWidth,
            ));
            if (!measurement.didExceedMaxLines) {
              return plain(
                display(TextSpan(style: effectiveTextStyle, text: widget.data)),
              );
            }
            final String shown = _readMore
                ? widget.data.substring(0, measurement.endIndex)
                : widget.data;
            return _withToggle(
              display(
                TextSpan(
                  style: effectiveTextStyle,
                  text:
                      shown +
                      (_readMore && measurement.linkLongerThanLine
                          ? _kLineSeparator
                          : ''),
                  children: <TextSpan>[link],
                ),
              ),
              _readMore ? '$shown$_kEllipsis' : shown,
              linkText,
            );
          },
        );
    }

    return result;
  }
}
