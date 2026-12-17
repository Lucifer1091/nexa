import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../../packages/gap/src/widgets/gap.dart';
import '../text/my_text.dart';
import './close_own_route.dart';
import './my_action_sheet.dart';
import './my_action_sheet_item_widget.dart';
import './sheet_button.dart';

/// The list layout of a [MyActionSheet]: one tappable row per item.
class MyActionSheetList extends StatelessWidget {
  /// Creates the list layout for [items].
  const MyActionSheetList({
    required this.items,
    super.key,
    this.align = MyActionSheetAlign.center,
    this.cancelText,
    this.description,
    this.showCancel = true,
    this.onCancel,
    this.onSelected,
    this.useSafeArea = true,
    this.radius = 32,
  });

  /// The actions to list.
  final List<MyActionSheetItem> items;

  /// How the row content and description are aligned.
  final MyActionSheetAlign align;

  /// The label of the cancel button.
  ///
  /// Defaults to [MyTranslations.cancel].
  final String? cancelText;

  /// Optional text shown above the items.
  final String? description;

  /// Whether a cancel button is shown below the items.
  final bool showCancel;

  /// Called when the cancel button is tapped.
  final VoidCallback? onCancel;

  /// Called with the item and its index when an enabled item is tapped.
  final MyActionSheetItemCallback? onSelected;

  /// Whether the sheet is padded by the bottom safe-area inset.
  final bool useSafeArea;

  /// The radius of the sheet's top corners.
  final double radius;

  @override
  Widget build(BuildContext context) {
    final borderRadius = Radius.circular(radius);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: borderRadius,
          topRight: borderRadius,
        ),
        color: context.colorScheme.secondary,
      ),
      clipBehavior: Clip.antiAlias,
      padding: useSafeArea
          ? EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom)
          : EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (description != null) _buildDescription(context),
          _buildOptionsList(context),
          if (showCancel) _buildCancelButton(context),
        ],
      ),
    );
  }

  Widget _buildDescription(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: context.colorScheme.background,
        border: Border(
          bottom: BorderSide(color: context.colorScheme.border, width: 0.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: getMainAxisAlignment(align),
        children: [
          MyText(
            description,
            fontSize: context.textTheme.bodyMedium.fontSize,
            textColor: context.colorScheme.mutedForeground,
          ),
        ],
      ),
    );
  }

  Widget _buildOptionsList(BuildContext context) {
    final route = ModalRoute.of(context);
    return ColoredBox(
      color: context.colorScheme.background,
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: items.length,
        padding: EdgeInsets.zero,
        itemBuilder: (context, index) {
          final item = items[index];
          return ActionSheetButton(
            onTap: item.disabled
                ? null
                : () {
                    // Close the sheet's own route first, so a route pushed by
                    // onSelected is not the one that gets popped.
                    closeActionSheetRoute(route);
                    onSelected?.call(item, index);
                  },
            child: Container(
              // A minimum, so the row grows with large text.
              constraints: const BoxConstraints(minHeight: 56),
              padding: EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: context.colorScheme.border,
                    width: 0.5,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: getMainAxisAlignment(align),
                children: [
                  if (item.icon != null) ...[
                    IconTheme(
                      data: IconThemeData(
                        color: item.disabled
                            ? context.colorScheme.mutedForeground.scaleAlpha(
                                0.8,
                              )
                            : (item.textStyle?.color ??
                                  context.colorScheme.foreground),
                        size: item.textStyle?.fontSize,
                      ),
                      child: SizedBox(
                        width: item.iconSize ?? 24,
                        height: item.iconSize ?? 24,
                        child: item.icon,
                      ),
                    ),
                    const MyGap(8),
                  ],
                  MyText(
                    item.label,
                    fontSize: context.textTheme.bodyLarge.fontSize,
                    textColor: item.disabled
                        ? context.colorScheme.mutedForeground.scaleAlpha(0.8)
                        : (item.textStyle?.color ??
                              context.colorScheme.foreground),
                    style: item.textStyle,
                  ),
                  if (item.badge != null) ...[const MyGap(8), item.badge!],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCancelButton(BuildContext context) {
    final route = ModalRoute.of(context);
    return Column(
      children: [
        const MyGap(8),
        ActionSheetButton(
          onTap: () {
            closeActionSheetRoute(route);
            onCancel?.call();
          },
          child: Container(
            color: context.colorScheme.background,
            constraints: const BoxConstraints(
              minHeight: kMinInteractiveDimension,
            ),
            alignment: Alignment.center,
            child: Center(
              child: MyText(
                cancelText ?? MyTranslations.of(context).cancel,
                fontSize: context.textTheme.bodyLarge.fontSize,
                textColor: context.colorScheme.foreground,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
