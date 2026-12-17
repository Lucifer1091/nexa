import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../widgets/components/dialog/my_dialog.dart';

/// Enum representing types of bottom sheet dialogs.
enum MyBottomSheetDialog {
  /// Shows the content in a dialog.
  dialog,

  /// Shows the content in a bottom sheet.
  bottomSheet,
}

/// Helpers for showing bottom sheets.
abstract final class MyBottomSheet {
  /// Shows a modal bottom sheet with [bottomSheet] as its body and returns the
  /// value it is popped with.
  ///
  /// The sheet has a drag handle ([showTopBar]), an optional [header] and
  /// [title], and a divider below them ([showDivider]). Its background is
  /// [color], its size is limited to [maxHeight] and [maxWidth] (both 500 when
  /// null) and [isScrollControlled] and [isDismissible] behave as in
  /// [showModalBottomSheet]. [duration] sets how long the sheet takes to
  /// slide in and out; when null the Material bottom sheet default is used.
  static Future<T?> show<T>(
    BuildContext context, {
    required Widget bottomSheet,
    String? title,
    Widget? header,
    Color? color,
    Duration? duration,
    bool isScrollControlled = false,
    double? maxHeight,
    double? maxWidth,
    bool showDivider = true,
    bool isDismissible = true,
    bool showTopBar = true,
  }) async {
    return showModalBottomSheet<T>(
      isDismissible: isDismissible,
      context: context,
      isScrollControlled: isScrollControlled,
      backgroundColor: color ?? context.colorScheme.background,
      sheetAnimationStyle: duration == null
          ? null
          : AnimationStyle(duration: duration, reverseDuration: duration),
      constraints: BoxConstraints(
        maxHeight: maxHeight ?? 500,
        maxWidth: maxWidth ?? 500,
      ),
      elevation: 8,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      builder: (context) => buildBottomSheetContent(
        context,
        title: title,
        header: header,
        showDivider: showDivider,
        bottomSheet: bottomSheet,
        showTopBar: showTopBar,
        color: color,
      ),
    );
  }

  /// Builds the rounded content of a bottom sheet used by [show].
  ///
  /// It stacks the optional drag handle ([showTopBar]), [header], [title] and
  /// divider ([showDivider]) above [bottomSheet]. The background is [color],
  /// or the theme's background colour when null.
  ///
  /// The [title] is marked as a heading for screen readers and the drag
  /// handle is hidden from them.
  static ClipRRect buildBottomSheetContent(
    BuildContext context, {
    required Widget bottomSheet,
    Widget? header,
    String? title,
    bool showDivider = true,
    bool showTopBar = true,
    Color? color,
  }) => ClipRRect(
    borderRadius: const BorderRadius.only(
      topLeft: Radius.circular(30),
      topRight: Radius.circular(30),
    ),
    child: ColoredBox(
      color: color ?? context.colorScheme.background,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: context.colorScheme.foreground),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            // The drag handle is decorative; the sheet is dismissed with
            // the barrier or the screen reader's escape gesture.
            if (showTopBar)
              ExcludeSemantics(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10, top: 2),
                  height: 4,
                  width: 50,
                  decoration: BoxDecoration(
                    color: context.colorScheme.mutedForeground,
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            header ?? const SizedBox(),
            if (title != null)
              Semantics(
                header: true,
                child: Text(title, style: context.textTheme.titleLarge),
              )
            else
              const SizedBox(),
            if (showDivider) ...[
              const SizedBox(height: 12),
              Divider(color: context.colorScheme.border, height: 1),
            ],
            Expanded(child: bottomSheet),
          ],
        ),
      ),
    ),
  );

  /// Shows a bottom sheet or a dialog based on the specified type.
  static Future<dynamic> showBottomSheetOrDialog({
    required BuildContext context,
    required Widget child,
    MyBottomSheetDialog bottomSheetDialog = MyBottomSheetDialog.dialog,
    bool floating = false,
  }) {
    if (bottomSheetDialog == MyBottomSheetDialog.bottomSheet) {
      if (floating) {
        return MyBottomSheet.floating(context: context, builder: (_) => child);
      }
      return showModalBottomSheet(context: context, builder: (_) => child);
    } else {
      // Show a dialog.
      return MyDialog.show(context: context, builder: (_) => child);
    }
  }

  /// Shows a bottom sheet that floats above the content, with a transparent
  /// background so [builder] decides its look.
  ///
  /// The barrier fades between [MyColors.lightScrim] and [MyColors.darkScrim]
  /// depending on the theme. The remaining parameters behave as in
  /// [showModalBottomSheet].
  static Future<T?> floating<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    String? barrierLabel,
    ShapeBorder? shape,
    Clip? clipBehavior,
    BoxConstraints? constraints,
    bool isScrollControlled = false,
    bool useRootNavigator = false,
    bool isDismissible = true,
    bool enableDrag = true,
    bool useSafeArea = false,
    RouteSettings? routeSettings,
  }) {
    final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
    final localizations = MaterialLocalizations.of(context);

    return navigator.push(
      MyBottomSheetRoute<T>(
        builder: builder,
        capturedThemes: InheritedTheme.capture(
          from: context,
          to: navigator.context,
        ),
        isScrollControlled: isScrollControlled,
        barrierLabel: barrierLabel ?? localizations.scrimLabel,
        barrierOnTapHint: localizations.scrimOnTapHint(
          localizations.bottomSheetLabel,
        ),
        shape: shape,
        clipBehavior: clipBehavior,
        constraints: constraints,
        isDismissible: isDismissible,
        enableDrag: enableDrag,
        useSafeArea: useSafeArea,
        settings: routeSettings,
      ),
    );
  }
}

/// A modal bottom sheet route with a transparent background and a themed,
/// fading barrier.
///
/// It is the route pushed by [MyBottomSheet.floating].
class MyBottomSheetRoute<T> extends ModalBottomSheetRoute<T> {
  /// Creates a [MyBottomSheetRoute] that shows the sheet built by [builder].
  MyBottomSheetRoute({
    required super.builder,
    required super.isScrollControlled,
    super.capturedThemes,
    super.barrierLabel,
    super.barrierOnTapHint,
    super.shape,
    super.clipBehavior,
    super.constraints,
    super.isDismissible = true,
    super.enableDrag = true,
    super.useSafeArea = false,
    super.settings,
  }) : super(
         backgroundColor: Colors.transparent,
         sheetAnimationStyle: const AnimationStyle(
           duration: Duration(milliseconds: 200),
           reverseDuration: Duration(milliseconds: 200),
         ),
       );

  @override
  Widget buildModalBarrier() {
    return Builder(
      builder: (context) {
        final barrierColor = context.themed(
          MyColors.lightScrim,
          MyColors.darkScrim,
        );

        final color = animation!.drive(
          ColorTween(
            begin: barrierColor.withAlpha(0),
            end: barrierColor,
          ).chain(CurveTween(curve: barrierCurve)),
        );

        return AnimatedModalBarrier(
          color: color,
          dismissible: barrierDismissible,
          semanticsLabel: barrierLabel,
          barrierSemanticsDismissible: semanticsDismissible,
        );
      },
    );
  }
}
