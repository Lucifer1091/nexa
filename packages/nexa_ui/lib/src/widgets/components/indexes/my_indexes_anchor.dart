import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../../../extensions/widget.dart';
import '../text/my_text.dart';

/// The header of one section of a [MyIndexes] list.
///
/// It is highlighted while its [text] is the [activeIndex].
class MyIndexesAnchor extends StatelessWidget {
  /// Creates a [MyIndexesAnchor] labeled [text].
  const MyIndexesAnchor({
    required this.sticky,
    required this.text,
    required this.capsuleTheme,
    required this.activeIndex,
    super.key,
    this.anchorBuilder,
  });

  /// Whether the header sticks to the top of the list.
  final bool sticky;

  /// The index label shown in the header.
  final String text;

  /// Whether the header is drawn as a rounded capsule.
  final bool capsuleTheme;

  /// The currently active index; this header is highlighted when it equals
  /// [text].
  final ValueNotifier<String> activeIndex;

  /// Builds a custom header.
  ///
  /// Receives the index label and whether the header is the active one. When
  /// it returns `null`, the default header is used.
  final Widget? Function(
    BuildContext context,
    String index,
    bool isPinnedToTop,
  )?
  anchorBuilder;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: activeIndex,
      builder: (context, value, child) {
        final isPinned = value == text;
        final customAnchor = anchorBuilder?.call(context, text, isPinned);
        // Section headers are announced as headings, so screen reader users
        // can jump between sections.
        return Semantics(
          header: true,
          container: true,
          child:
              customAnchor ??
              Container(
                padding: EdgeInsets.symmetric(vertical: 4, horizontal: 16),
                margin: capsuleTheme
                    ? EdgeInsets.symmetric(horizontal: 8).except(top: 8)
                    : null,
                decoration: BoxDecoration(
                  color: isPinned
                      ? context.colorScheme.primary
                      : context.colorScheme.secondary,
                  borderRadius: capsuleTheme ? MyBorderRadius.round : null,
                  border: isPinned
                      ? capsuleTheme
                            ? Border.all(color: context.colorScheme.border)
                            : Border(
                                bottom: BorderSide(
                                  color: context.colorScheme.border,
                                ),
                              )
                      : null,
                ),
                child: MyText(
                  text,
                  textColor: isPinned
                      ? context.colorScheme.primaryForeground
                      : null,
                  style: (isPinned
                      ? context.textTheme.labelMedium
                      : context.textTheme.titleSmall),
                ),
              ),
        );
      },
    );
  }
}
