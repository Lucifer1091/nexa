import 'package:material_ui/material_ui.dart';
import 'package:nexa_core/nexa_core.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../../packages/gap/src/widgets/gap.dart';
import '../text/my_text.dart';
import './my_action_sheet.dart';
import './my_action_sheet_item_widget.dart';

/// The grid layout of a [MyActionSheet].
///
/// Items can be laid out in a plain grid, split into pages when
/// [showPagination] is true, or scrolled horizontally when [scrollable] is
/// true.
class MyActionSheetGrid extends StatefulWidget {
  /// Creates the grid layout for [items].
  const MyActionSheetGrid({
    required this.items,
    super.key,
    this.description,
    this.align = MyActionSheetAlign.center,
    this.count = 8,
    this.rows = 2,
    this.cancelText,
    this.showCancel = true,
    this.showPagination = false,
    this.scrollable = false,
    this.onCancel,
    this.onSelected,
    this.itemHeight = 96.0,
    this.itemMinWidth = 80.0,
    this.useSafeArea = true,
  });

  /// The actions to show.
  final List<MyActionSheetItem> items;

  /// Optional text shown above the grid.
  final String? description;

  /// How the description is aligned.
  final MyActionSheetAlign align;

  /// The number of items per page.
  ///
  /// Only used when [showPagination] is true.
  final int count;

  /// The number of rows of items.
  final int rows;

  /// The label of the cancel button.
  ///
  /// Defaults to [MyTranslations.cancel].
  final String? cancelText;

  /// Whether a cancel button is shown below the grid.
  final bool showCancel;

  /// Whether the items are split into pages with a dot indicator.
  final bool showPagination;

  /// Whether the grid scrolls horizontally.
  ///
  /// Only used when [showPagination] is false.
  final bool scrollable;

  /// Called when the cancel button is tapped.
  final VoidCallback? onCancel;

  /// Called with the item and its index when an enabled item is tapped.
  final MyActionSheetItemCallback? onSelected;

  /// The height of each row of items.
  final double itemHeight;

  /// The minimum width of each item when [scrollable] is true.
  final double itemMinWidth;

  /// Whether the sheet is padded by the bottom safe-area inset.
  final bool useSafeArea;

  @override
  State<MyActionSheetGrid> createState() => _MyActionSheetGridState();
}

class _MyActionSheetGridState extends State<MyActionSheetGrid> {
  int currentPage = 0;

  @override
  Widget build(BuildContext context) {
    final borderRadius = Radius.circular(30);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: borderRadius,
          topRight: borderRadius,
        ),
        color: context.colorScheme.background,
      ),
      clipBehavior: Clip.antiAlias,
      padding: widget.useSafeArea
          ? EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom)
          : EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MyGap(8),
          if (widget.description != null) _buildDescription(context),
          if (widget.showPagination) ...[
            _buildPaginationGrid(context),
            _buildPaginationDots(context),
          ] else if (widget.scrollable)
            _buildScrollGrid(context)
          else
            _buildGrid(context),
          if (widget.showCancel)
            buildCancelButton(
              context,
              widget.showPagination,
              widget.cancelText,
              widget.onCancel,
            ),
        ],
      ),
    );
  }

  Widget _buildDescription(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 16, right: 16, top: 4),
      child: Row(
        mainAxisAlignment: getMainAxisAlignment(widget.align),
        children: [
          MyText(
            widget.description,
            fontSize: context.textTheme.bodyMedium.fontSize,
            textColor:
                context.textTheme.bodyMedium.color ??
                context.colorScheme.mutedForeground,
          ),
        ],
      ),
    );
  }

  Widget _gridWrap(Widget child) {
    return SizedBox(height: widget.rows * widget.itemHeight, child: child);
  }

  Widget _buildPaginationGrid(BuildContext context) {
    return _gridWrap(
      PageView.builder(
        itemCount: (widget.items.length / widget.count).ceil(),
        onPageChanged: widget.showPagination
            ? (index) {
                setState(() {
                  currentPage = index;
                });
              }
            : null,
        itemBuilder: (context, pageIndex) {
          final pageItems = widget.items
              .skip(pageIndex * widget.count)
              .take(widget.count)
              .toList();
          return _buildGrid(context, items: pageItems, pageIndex: pageIndex);
        },
      ),
    );
  }

  Widget _buildScrollGrid(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();

    final chunks = widget.items
        .chunks((widget.items.length / widget.rows).ceil())
        .toList();
    final itemCount = chunks[0].length;

    return _gridWrap(
      ListView.builder(
        itemCount: itemCount,
        padding: EdgeInsets.zero,
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, col) {
          return Column(
            children: List.generate(chunks.length, (row) {
              final index = itemCount * row + col;
              return SizedBox(
                width: widget.itemMinWidth,
                height: widget.itemHeight,
                child: MyActionSheetItemWidget(
                  item: chunks[row].elementAtOrNull(col),
                  index: index,
                  onSelected: widget.onSelected,
                ),
              );
            }),
          );
        },
      ),
    );
  }

  Widget _buildGrid(
    BuildContext context, {
    List<MyActionSheetItem>? items,
    int pageIndex = 0,
  }) {
    final itemsPerRow = widget.count ~/ widget.rows;
    final screenWidth = MediaQuery.of(context).size.width;
    final childAspectRatio = screenWidth / itemsPerRow / widget.itemHeight;

    return _gridWrap(
      GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: (items ?? widget.items).length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: itemsPerRow,
          childAspectRatio: childAspectRatio,
        ),
        itemBuilder: (context, index) {
          final item = (items ?? widget.items)[index];
          return MyActionSheetItemWidget(
            item: item,
            index: pageIndex * widget.count + index,
            onSelected: widget.onSelected,
          );
        },
      ),
    );
  }

  Widget _buildPaginationDots(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate((widget.items.length / widget.count).ceil(), (
        index,
      ) {
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 4),
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: currentPage == index
                ? context.colorScheme.primary
                : context.colorScheme.mutedForeground,
          ),
        );
      }),
    );
  }
}
