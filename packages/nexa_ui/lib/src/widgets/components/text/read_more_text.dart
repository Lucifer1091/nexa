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

/// Selectable text that is collapsed when it is long and can be expanded
/// with a trailing "read more" link.
///
/// The text is collapsed by [trimLength] characters or [trimLines] lines,
/// depending on [trimMode]. It needs a bounded width.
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
  final String? semanticsLabel;

  @override
  MyReadMoreTextState createState() => MyReadMoreTextState();
}

const String _kEllipsis = '\u2026';

const String _kLineSeparator = '\u2028';

/// The state of a [MyReadMoreText].
class MyReadMoreTextState extends State<MyReadMoreText> {
  bool _readMore = true;
  late final TapGestureRecognizer _linkRecognizer = TapGestureRecognizer()
    ..onTap = _onTapLink;

  @override
  void dispose() {
    _linkRecognizer.dispose();
    super.dispose();
  }

  void _onTapLink() {
    setState(() => _readMore = !_readMore);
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

    final TextSpan link = TextSpan(
      text: _readMore
          ? widget.trimCollapsedText ??
                ' ...${MyTranslations.of(context).readMore}'
          : widget.trimExpandedText ??
                ' ${MyTranslations.of(context).readLess}',
      style: effectiveTextStyle!.copyWith(color: colorClickableText),
      recognizer: _linkRecognizer,
    );

    Widget result = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        assert(
          constraints.hasBoundedWidth,
          'ReadMoreText requires a bounded width to properly calculate text layout.',
        );
        final double maxWidth = constraints.maxWidth;

        // Create a TextSpan with data
        final text = TextSpan(style: effectiveTextStyle, text: widget.data);

        // Layout and measure link
        final TextPainter textPainter = TextPainter(
          text: link,
          textAlign: textAlign,
          textDirection: textDirection,
          textScaler: textScaleFactor ?? TextScaler.noScaling,
          maxLines: widget.trimLines,
          ellipsis: overflow == TextOverflow.ellipsis ? _kEllipsis : null,
          locale: locale,
        )..layout(minWidth: constraints.minWidth, maxWidth: maxWidth);

        final linkSize = textPainter.size;

        // Layout and measure text
        textPainter
          ..text = text
          ..layout(minWidth: constraints.minWidth, maxWidth: maxWidth);

        final textSize = textPainter.size;

        // Get the endIndex of data
        bool linkLongerThanLine = false;
        int? endIndex;

        if (linkSize.width < maxWidth) {
          final pos = textPainter.getPositionForOffset(
            Offset(textSize.width - linkSize.width, textSize.height),
          );
          endIndex = textPainter.getOffsetBefore(pos.offset);
        } else {
          final pos = textPainter.getPositionForOffset(
            textSize.bottomLeft(Offset.zero),
          );
          endIndex = pos.offset;
          linkLongerThanLine = true;
        }

        final didExceedMaxLines = textPainter.didExceedMaxLines;
        textPainter.dispose();

        final TextSpan textSpan;

        switch (widget.trimMode) {
          case MyTrimMode.length:
            // Count and cut whole characters (grapheme clusters), so an emoji
            // or other surrogate pair is never split in half.
            final Characters characters = widget.data.characters;
            if (widget.trimLength < characters.length) {
              textSpan = TextSpan(
                style: effectiveTextStyle,
                text: _readMore
                    ? characters.take(widget.trimLength).toString()
                    : widget.data,
                children: <TextSpan>[link],
              );
            } else {
              textSpan = TextSpan(style: effectiveTextStyle, text: widget.data);
            }
          case MyTrimMode.line:
            if (didExceedMaxLines) {
              textSpan = TextSpan(
                style: effectiveTextStyle,
                text: _readMore
                    ? widget.data.substring(0, endIndex) +
                          (linkLongerThanLine ? _kLineSeparator : '')
                    : widget.data,
                children: <TextSpan>[link],
              );
            } else {
              textSpan = TextSpan(style: effectiveTextStyle, text: widget.data);
            }
        }

        return SelectableText.rich(
          textSpan,
          textAlign: textAlign,
          textDirection: textDirection,
          // The scaler the trim point was measured with.
          textScaler: textScaleFactor,
        );
      },
    );

    if (widget.semanticsLabel != null) {
      result = Semantics(
        textDirection: widget.textDirection,
        label: widget.semanticsLabel,
        child: ExcludeSemantics(child: result),
      );
    }
    return result;
  }
}
