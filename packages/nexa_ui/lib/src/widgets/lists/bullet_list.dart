import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

/// The kind of symbol shown before each item of a [MyBulletList].
enum MySymbolType {
  /// A bullet point.
  bullet,

  /// The position of the item, starting at 1, such as `1.`.
  numbered,

  /// A widget provided as [MyBulletList.customSymbol].
  custom,
}

/// Shows widgets as a list with a symbol before each item.
///
/// The symbol is a bullet, an ordinal number or a custom widget, see
/// [MySymbolType].
///
/// Bullets and custom symbols are decorative and hidden from screen readers;
/// numbers are read before each item.
class MyBulletList extends StatelessWidget {
  /// Creates a [MyBulletList].
  ///
  /// A [customSymbol] is required when [symbolType] is [MySymbolType.custom].
  const MyBulletList({
    this.children,
    this.padding = 8,
    this.spacing = 8,
    this.symbolType = MySymbolType.bullet,
    this.symbolColor,
    this.textColor,
    this.customSymbol,
    this.prefixText,
    this.rowPadding,
    this.symbolCrossAxisAlignment,
    super.key,
  }) : assert(padding >= 0, 'padding must be greater than or equal to 0.'),
       assert(spacing >= 0, 'spacing must be greater than or equal to 0.'),
       assert(
         symbolType != MySymbolType.custom || customSymbol != null,
         'customSymbol must be provided when symbolType is SymbolType.custom.',
       );

  /// The items of the list. Nothing is shown when null or empty.
  final List<Widget>? children;

  /// The space between the symbol and its item, in logical pixels.
  final double padding;

  /// The space between consecutive items, in logical pixels.
  ///
  /// Ignored when [rowPadding] is set.
  final double spacing;

  /// The kind of symbol shown before each item.
  final MySymbolType symbolType;

  /// The color of the symbols.
  ///
  /// Defaults to the theme primary color.
  final Color? symbolColor;

  /// The text color applied to the items.
  final Color? textColor;

  /// The padding around each row, replacing the default [spacing].
  final EdgeInsets? rowPadding;

  /// The symbol shown before each item when [symbolType] is
  /// [MySymbolType.custom].
  final Widget? customSymbol;

  /// How the symbol is aligned with its item. Defaults to
  /// [CrossAxisAlignment.start].
  final CrossAxisAlignment? symbolCrossAxisAlignment;

  /// Text placed before the number of a numbered list, for example `Step`.
  final String? prefixText;

  @override
  Widget build(BuildContext context) {
    final children = this.children;
    if (children == null || children.isEmpty) {
      return const SizedBox.shrink();
    }

    final symbolStyle = context.textTheme.bodyMedium.copyWith(
      color: symbolColor ?? context.colorScheme.primary,
    );
    final crossAxisAlignment =
        symbolCrossAxisAlignment ?? CrossAxisAlignment.start;

    final childTextStyle = textColor == null
        ? null
        : context.textTheme.bodyMedium.copyWith(color: textColor);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List<Widget>.generate(children.length, (index) {
        final child = childTextStyle == null
            ? children[index]
            : DefaultTextStyle.merge(
                style: childTextStyle,
                child: children[index],
              );

        final effectivePadding =
            rowPadding ??
            EdgeInsets.only(bottom: index == children.length - 1 ? 0 : spacing);

        return Padding(
          padding: effectivePadding,
          child: Row(
            crossAxisAlignment: crossAxisAlignment,
            children: [
              _buildSymbol(index, symbolStyle),
              SizedBox(width: padding),
              Expanded(child: child),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSymbol(int index, TextStyle symbolStyle) {
    switch (symbolType) {
      case MySymbolType.bullet:
        // Decorative: screen readers would otherwise read "bullet" per row.
        return ExcludeSemantics(child: Text('\u2022', style: symbolStyle));
      case MySymbolType.numbered:
        final prefix = prefixText;
        final label = prefix == null || prefix.isEmpty
            ? '${index + 1}.'
            : '$prefix ${index + 1}.';
        return Text(label, style: symbolStyle);
      case MySymbolType.custom:
        // Treated as decorative, like the bullet.
        return ExcludeSemantics(child: customSymbol ?? const SizedBox.shrink());
    }
  }
}
