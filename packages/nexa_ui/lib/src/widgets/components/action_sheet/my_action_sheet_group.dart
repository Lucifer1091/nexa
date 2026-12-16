import 'package:material_ui/material_ui.dart';
import 'package:nexa_core/nexa_core.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../text/my_text.dart';
import './my_action_sheet.dart';
import './my_action_sheet_item_widget.dart';

/// The group layout of a [MyActionSheet]: one titled row of items per group.
///
/// Items whose [MyActionSheetItem.group] is null are not shown.
class MyActionSheetGroup extends StatelessWidget {
  /// Creates the group layout for [items].
  const MyActionSheetGroup({
    required this.items,
    super.key,
    this.align = MyActionSheetAlign.start,
    this.cancelText,
    this.showCancel = true,
    this.onCancel,
    this.onSelected,
    this.itemHeight = 96.0,
    this.itemMinWidth = 80.0,
    this.radius = 32.0,
    this.useSafeArea = true,
  });

  /// The actions to show, grouped by [MyActionSheetItem.group].
  final List<MyActionSheetItem> items;

  /// How the group titles are aligned.
  final MyActionSheetAlign align;

  /// The label of the cancel button.
  ///
  /// Defaults to [MyTranslations.cancel].
  final String? cancelText;

  /// Whether a cancel button is shown below the groups.
  final bool showCancel;

  /// Called when the cancel button is tapped.
  final VoidCallback? onCancel;

  /// Called with the item and its index when an enabled item is tapped.
  final MyActionSheetItemCallback? onSelected;

  /// The height of each group's row of items.
  final double itemHeight;

  /// The minimum width of each item.
  final double itemMinWidth;

  /// The radius of the sheet's top corners.
  final double radius;

  /// Whether the sheet is padded by the bottom safe-area inset.
  final bool useSafeArea;

  @override
  Widget build(BuildContext context) {
    final borderRadius = Radius.circular(radius);
    final groupItems = items.groupBy<String?, MyActionSheetItem>(
      (item) => item.group,
    );
    final groupKeys = groupItems.keys.where(
      (k) => k != null && (groupItems[k]?.isNotEmpty ?? false),
    );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: borderRadius,
          topRight: borderRadius,
        ),
        color: context.colorScheme.background,
      ),
      clipBehavior: Clip.antiAlias,
      padding: useSafeArea
          ? EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom)
          : EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...groupKeys.mapIndexed((i, k) {
            final list = groupItems[k]!;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    mainAxisAlignment: getMainAxisAlignment(align),
                    children: [
                      MyText(
                        k,
                        fontSize: context.textTheme.bodyMedium.fontSize,
                        textColor: context.colorScheme.mutedForeground,
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: itemHeight,
                  child: ListView.builder(
                    itemCount: list.length,
                    padding: EdgeInsets.zero,
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, row) {
                      return SizedBox(
                        width: itemMinWidth,
                        child: MyActionSheetItemWidget(
                          item: list[row],
                          onSelected: onSelected,
                          index: items.indexOf(list[row]),
                        ),
                      );
                    },
                  ),
                ),
                if (i != groupKeys.length - 1)
                  Container(
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: context.colorScheme.border,
                          width: 0.5,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          }),
          if (showCancel)
            buildCancelButton(context, false, cancelText, onCancel),
        ],
      ),
    );
  }
}
