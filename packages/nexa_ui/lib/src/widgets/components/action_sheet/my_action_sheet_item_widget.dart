import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../../common/my_gesture_detector.dart';
import '../../packages/gap/src/widgets/gap.dart';
import '../text/my_text.dart';
import './my_action_sheet.dart';

class MyActionSheetItemWidget extends StatefulWidget {
  const MyActionSheetItemWidget({
    required this.index,
    super.key,
    this.item,
    this.onSelected,
  });

  final ActionSheetItem? item;
  final int index;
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

  ActionSheetItem? get item => widget.item;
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

    return MyGestureDetector(
      onTap: item!.disabled
          ? null
          : () {
              onSelected?.call(item!, index);
              unawaited(Navigator.maybePop(context));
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
                      return Positioned(
                        key: offsetKey,
                        right: value[0],
                        top: value[1],
                        child: item!.badge!,
                      );
                    },
                  ),
              ],
            ),
            const Gap(8),
          ],
          MyText(
            item!.label,
            fontSize: context.bodySmall.fontSize,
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
      final right = -size.width / 2;
      final top = -size.height / 2;
      if (offsetValue.value[0] != right || offsetValue.value[1] != top) {
        offsetValue.value = [right, top];
      }
    });
  }
}

MainAxisAlignment getMainAxisAlignment(MyActionSheetAlign align) {
  switch (align) {
    case MyActionSheetAlign.left:
      return MainAxisAlignment.start;
    case MyActionSheetAlign.right:
      return MainAxisAlignment.end;
    case MyActionSheetAlign.center:
      return MainAxisAlignment.center;
  }
}

Widget buildCancelButton(
  BuildContext context,
  bool showPagination,
  String cancelText,
  VoidCallback? onCancel,
) {
  return Padding(
    padding: EdgeInsets.only(top: showPagination ? 16 : 8),
    child: MyGestureDetector(
      onTap: () {
        onCancel?.call();
        unawaited(Navigator.maybePop(context));
      },
      child: Container(
        decoration: BoxDecoration(
          color: context.colorScheme.background,
          border: Border(
            top: BorderSide(color: context.colorScheme.border, width: 0.5),
          ),
        ),
        height: 48,
        child: Center(
          child: MyText(
            cancelText,
            fontSize: context.bodyLarge.fontSize,
            textColor: context.colorScheme.foreground,
          ),
        ),
      ),
    ),
  );
}
