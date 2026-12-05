import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../text/my_text.dart';
import './my_cell.dart';
import './my_cell_inherited.dart';
import './my_cell_style.dart';

/// Signature of a function that builds the widget for a cell of a
/// [MyCellGroup].
///
/// Receives the original [cell] and its [index] in the group.
typedef MyCellBuilder = Widget Function(
  BuildContext context,
  MyCell cell,
  int index,
);

/// The look of a [MyCellGroup].
enum MyCellGroupTheme {
  /// Cells are laid out edge to edge.
  defaults,

  /// Cells are inset in a card with rounded corners.
  card,
}

/// A vertical list of [MyCell]s with an optional title, border and separators.
///
/// The group gives its cells a shared [MyCellStyle] and draws a separator
/// between them (unless a cell's [MyCell.bordered] is false).
///
/// ```dart
/// MyCellGroup(
///   title: 'Account',
///   theme: MyCellGroupTheme.card,
///   cells: const [
///     MyCell(title: 'Profile', arrow: true),
///     MyCell(title: 'Security', arrow: true),
///   ],
/// )
/// ```
class MyCellGroup extends StatefulWidget {
  /// Creates a group of [cells].
  const MyCellGroup({
    required this.cells,
    super.key,
    this.bordered = false,
    this.theme = MyCellGroupTheme.defaults,
    this.title,
    this.builder,
    this.style,
    this.titleWidget,
    this.scrollable = false,
    this.showLastBorder = false,
  });

  /// Whether an outline is drawn around the group.
  final bool? bordered;

  /// The look of the group.
  final MyCellGroupTheme? theme;

  /// A heading shown above the cells.
  ///
  /// Ignored when [titleWidget] is set.
  final String? title;

  /// A custom heading widget shown above the cells instead of [title].
  final Widget? titleWidget;

  /// The cells shown in the group.
  final List<MyCell> cells;

  /// Builds the widget shown for each cell, e.g. to wrap or replace it.
  ///
  /// When null the cells are shown as they are.
  final MyCellBuilder? builder;

  /// The style shared by the cells and the title of the group.
  ///
  /// Defaults to the theme's default cell style.
  final MyCellStyle? style;

  /// Whether the cells scroll inside the group.
  ///
  /// When false the group is as tall as its cells and does not scroll.
  final bool? scrollable;

  /// Whether a separator is also drawn below the last cell.
  final bool? showLastBorder;

  @override
  State<MyCellGroup> createState() => _MyCellGroupState();
}

class _MyCellGroupState extends State<MyCellGroup> {
  @override
  Widget build(BuildContext context) {
    final style = widget.style ?? MyCellStyle.style(context);
    final itemCount = widget.cells.length;
    final radius = _getBorderRadius(style);

    return MyCellInherited(
      style: style,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.title != null || widget.titleWidget != null)
            Container(
              width: double.infinity,
              color: style.titleBackgroundColor,
              padding: style.titlePadding,
              child:
                  widget.titleWidget ??
                  MyText(widget.title, style: style.groupTitleStyle),
            ),
          Flexible(
            child: Container(
              padding: widget.theme == MyCellGroupTheme.card
                  ? style.cardPadding
                  : EdgeInsets.zero,
              decoration: BoxDecoration(
                border: _getBordered(style),
                borderRadius: radius,
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: ListView.separated(
                  padding: EdgeInsets.zero,
                  shrinkWrap: widget.scrollable == false,
                  physics: widget.scrollable == false
                      ? const NeverScrollableScrollPhysics()
                      : null,
                  itemCount: itemCount,
                  itemBuilder: (context, index) {
                    final item = widget.cells[index];
                    final cell = widget.builder == null
                        ? item
                        : widget.builder!(context, item, index);
                    if (itemCount - 1 == index &&
                        (widget.showLastBorder ?? false)) {
                      return Column(children: [cell, _borderWidget(style)]);
                    }
                    return cell;
                  },
                  separatorBuilder: (context, index) {
                    if (!(widget.cells[index].bordered ?? true)) {
                      return const SizedBox.shrink();
                    }
                    return _borderWidget(style);
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  BoxBorder? _getBordered(MyCellStyle style) {
    if (!(widget.bordered ?? false)) return null;

    final color = style.groupBorderedColor ?? context.colorScheme.border;
    return Border.all(color: color);
  }

  BorderRadiusGeometry _getBorderRadius(MyCellStyle style) {
    if (widget.theme == MyCellGroupTheme.card) {
      return style.cardBorderRadius ?? BorderRadius.zero;
    }
    return BorderRadius.zero;
  }

  Widget _borderWidget(MyCellStyle style) {
    return Row(
      children: [
        Container(height: 0.5, width: 16, color: style.backgroundColor),
        Expanded(
          child: Container(
            height: 0.5,
            color: style.borderedColor ?? context.colorScheme.border,
          ),
        ),
      ],
    );
  }
}
