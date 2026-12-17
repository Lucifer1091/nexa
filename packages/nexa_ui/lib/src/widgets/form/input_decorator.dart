import 'package:flutter/widgets.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../../extensions/widget.dart';
import '../common/my_border.dart';
import '../common/my_decoration.dart';

/// Lays out a label, [child], description and error message in a column.
///
/// The label, description and error styles come from [decoration] and fall
/// back to the theme. The error is a live region, so screen readers read it
/// when it appears.
class MyInputDecorator extends StatelessWidget {
  /// Creates a [MyInputDecorator].
  const MyInputDecorator({
    super.key,
    this.child,
    this.label,
    this.error,
    this.description,
    this.decoration,
  });

  /// The input widget shown below the label.
  final Widget? child;

  /// The widget shown above [child], usually a label text.
  final Widget? label;

  /// The widget shown below [child] when there is an error.
  final Widget? error;

  /// The widget shown below [child] to describe it.
  final Widget? description;

  /// The decoration that supplies the styles, paddings and error state.
  ///
  /// Defaults to a border of the theme border color.
  final MyDecoration? decoration;

  @override
  Widget build(BuildContext context) {
    final theme = MyTheme.of(context);
    final effectiveDecoration =
        decoration ??
        MyDecoration(border: MyBorder.all(color: theme.colorScheme.border));

    final hasError = effectiveDecoration.hasError ?? false;

    final defaultErrorStyle = theme.typography.bodyMedium.copyWith(
      fontWeight: FontWeight.w500,
      color: theme.colorScheme.destructive,
    );

    final defaultLabelStyle = theme.typography.bodyMedium.copyWith(
      fontWeight: FontWeight.w500,
      color: theme.colorScheme.foreground,
    );

    final effectiveErrorStyle =
        effectiveDecoration.errorStyle ?? defaultErrorStyle;

    final effectiveLabelStyle = switch (hasError) {
      true => effectiveDecoration.errorLabelStyle ?? defaultErrorStyle,
      false => effectiveDecoration.labelStyle ?? defaultLabelStyle,
    };

    final effectiveDescriptionStyle =
        (effectiveDecoration.descriptionStyle ?? theme.typography.bodyMedium)
            .fallback(color: theme.colorScheme.mutedForeground);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Padding(
            padding:
                effectiveDecoration.labelPadding ??
                const EdgeInsets.only(bottom: 8),
            child: DefaultTextStyle(style: effectiveLabelStyle, child: label!),
          ),
        ?child,
        if (description != null)
          Padding(
            padding:
                effectiveDecoration.descriptionPadding ??
                const EdgeInsets.only(top: 8),
            child: DefaultTextStyle(
              style: effectiveDescriptionStyle,
              child: description!,
            ),
          ),
        if (error != null)
          Padding(
            padding:
                effectiveDecoration.errorPadding ??
                const EdgeInsets.only(top: 8),
            // A live region, so TalkBack reads the error when it appears.
            child: Semantics(
              container: true,
              liveRegion: true,
              child: DefaultTextStyle(
                style: effectiveErrorStyle,
                child: error!,
              ),
            ),
          ),
      ],
    );
  }
}
