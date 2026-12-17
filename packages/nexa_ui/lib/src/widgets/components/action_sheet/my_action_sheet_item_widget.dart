import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../../packages/gap/src/widgets/gap.dart';
import '../text/my_text.dart';
import './close_own_route.dart';
import './my_action_sheet.dart';
import './sheet_button.dart';

/// An icon-and-label tile used by the grid and group action sheet layouts.
///
/// Tapping an enabled item calls [onSelected] and then pops the enclosing
/// route.
class MyActionSheetItemWidget extends StatefulWidget {
  /// Creates a tile for [item] at position [index].
  const MyActionSheetItemWidget({
    required this.index,
    super.key,
    this.item,
    this.onSelected,
  });

  /// The item to display; nothing is shown when null.
  final MyActionSheetItem? item;

  /// The position of [item], passed to [onSelected].
  final int index;

  /// Called with [item] and [index] when the tile is tapped.
  final MyActionSheetItemCallback? onSelected;

  @override
  State<MyActionSheetItemWidget> createState() =>
      _MyActionSheetItemWidgetState();
}

class _MyActionSheetItemWidgetState extends State<MyActionSheetItemWidget> {
  // Owned here (not created in build) so the notifier is disposed.
  final ValueNotifier<List<double>> offsetValue = ValueNotifier(const [
    0.0,
    0.0,
  ]);
  final GlobalKey offsetKey = GlobalKey();

  MyActionSheetItem? get item => widget.item;
  int get index => widget.index;
  MyActionSheetItemCallback? get onSelected => widget.onSelected;

  @override
  void dispose() {
    offsetValue.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (item == null) return const SizedBox.shrink();
    final route = ModalRoute.of(context);

    return ActionSheetButton(
      onTap: item!.disabled
          ? null
          : () {
              // Close the sheet's own route first, so a route pushed by
              // onSelected is not the one that gets popped.
              closeActionSheetRoute(route);
              onSelected?.call(item!, index);
            },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (item!.icon != null) ...[
            Stack(
              clipBehavior: Clip.none,
              children: [
                SizedBox(
                  width: item!.iconSize ?? 40,
                  height: item!.iconSize ?? 40,
                  child: FittedBox(child: item!.icon),
                ),
                if (item!.badge != null)
                  ValueListenableBuilder(
                    valueListenable: offsetValue,
                    builder: (context, value, child) {
                      _setOffsetValue(offsetKey, offsetValue);
                      // The badge straddles the icon's top end corner.
                      return PositionedDirectional(
                        key: offsetKey,
                        end: value[0],
                        top: value[1],
                        child: item!.badge!,
                      );
                    },
                  ),
              ],
            ),
            const MyGap(8),
          ],
          MyText(
            item!.label,
            fontSize: context.textTheme.bodySmall.fontSize,
            textColor: context.colorScheme.foreground,
            style: item!.textStyle,
          ),
        ],
      ),
    );
  }

  void _setOffsetValue(
    GlobalKey<State<StatefulWidget>> offsetKey,
    ValueNotifier<List<double>> offsetValue,
  ) {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (!mounted) return;
      final renderBox =
          offsetKey.currentContext!.findRenderObject()! as RenderBox;
      final size = renderBox.size;
      final end = -size.width / 2;
      final top = -size.height / 2;
      if (offsetValue.value[0] != end || offsetValue.value[1] != top) {
        offsetValue.value = [end, top];
      }
    });
  }
}

/// Returns the row main-axis alignment that corresponds to [align].
MainAxisAlignment getMainAxisAlignment(MyActionSheetAlign align) {
  switch (align) {
    case MyActionSheetAlign.start:
      return MainAxisAlignment.start;
    case MyActionSheetAlign.end:
      return MainAxisAlignment.end;
    case MyActionSheetAlign.center:
      return MainAxisAlignment.center;
  }
}

/// Builds the cancel button shown below the grid and group layouts.
///
/// The top padding is larger when [showPagination] is true. Tapping the button
/// closes the enclosing sheet route and then calls [onCancel]. [cancelText] defaults
/// to [MyTranslations.cancel].
Widget buildCancelButton(
  BuildContext context,
  bool showPagination,
  String? cancelText,
  VoidCallback? onCancel,
) {
  final route = ModalRoute.of(context);
  return Padding(
    padding: EdgeInsets.only(top: showPagination ? 16 : 8),
    child: ActionSheetButton(
      onTap: () {
        closeActionSheetRoute(route);
        onCancel?.call();
      },
      child: Container(
        decoration: BoxDecoration(
          color: context.colorScheme.background,
          border: Border(
            top: BorderSide(color: context.colorScheme.border, width: 0.5),
          ),
        ),
        // A minimum, so the button grows with large text.
        constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
        child: Center(
          child: MyText(
            cancelText ?? MyTranslations.of(context).cancel,
            fontSize: context.textTheme.bodyLarge.fontSize,
            textColor: context.colorScheme.foreground,
          ),
        ),
      ),
    ),
  );
}
