import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../../packages/gap/src/widgets/gap.dart';
import '../button/my_button.dart';
import './my_dialog_config.dart';
import './my_dialog_widget.dart';

/// An alert dialog with a title, a body and one or two action buttons.
///
/// The default constructor lays the buttons out horizontally (at most two);
/// [MyAlertDialog.vertical] stacks any number of buttons. Show it with
/// [MyDialog.show]:
///
/// ```dart
/// MyDialog.show<void>(
///   context: context,
///   builder: (context) => MyAlertDialog(
///     title: 'Delete item?',
///     content: 'This cannot be undone.',
///     rightBtnAction: () => Navigator.pop(context),
///   ),
/// );
/// ```
class MyAlertDialog extends StatelessWidget {
  /// Creates an alert dialog with the buttons arranged horizontally.
  ///
  /// If [leftBtn] and [rightBtn] are not passed, a weak [MyTranslations.cancel]
  /// button is shown on the left and a strong [MyTranslations.confirm] button
  /// on the right. At least one of [title], [content] or [contentWidget] is
  /// required.
  const MyAlertDialog({
    super.key,
    this.height,
    this.width,
    this.backgroundColor,
    this.radius,
    this.title,
    this.titleColor,
    this.content,
    this.contentColor,
    this.titleAlignment,
    this.contentAlignment,
    this.contentWidget,
    this.contentMaxHeight = 0,
    this.leftBtn,
    this.rightBtn,
    this.leftBtnAction,
    this.rightBtnAction,
    this.showCloseButton,
    this.padding,
    this.margin,
    this.buttonWidget,
  }) : assert((title != null || content != null || contentWidget != null), ''),
       _vertical = false,
       _buttons = null;

  /// Creates an alert dialog with the buttons stacked vertically.
  ///
  /// Each entry of the required `buttons` list becomes one button; a button
  /// without an action pops the dialog. At least one of [title], [content] or
  /// [contentWidget] is required.
  const MyAlertDialog.vertical({
    required List<MyDialogButtonOptions> this._buttons,
    super.key,
    this.height,
    this.width,
    this.backgroundColor,
    this.radius,
    this.title,
    this.titleColor,
    this.titleAlignment,
    this.contentAlignment,
    this.contentWidget,
    this.content,
    this.contentColor,
    this.contentMaxHeight = 0,
    this.showCloseButton,
    this.padding,
    this.margin,
    this.buttonWidget,
  }) : assert((title != null || content != null || contentWidget != null), ''),
       _vertical = true,
       leftBtn = null,
       rightBtn = null,
       leftBtnAction = null,
       rightBtnAction = null;

  /// The height and width of the dialog; the width defaults to 320.
  final double? height, width;

  /// The background color, defaults to the theme popover color.
  final Color? backgroundColor;

  /// The corner radius, defaults to the large theme radius.
  final BorderRadius? radius;

  /// The title shown at the top.
  final String? title;

  /// The color of the [title].
  final Color? titleColor;

  /// How the [title] and the [content] are aligned; both default to centered.
  final AlignmentGeometry? titleAlignment, contentAlignment;

  /// A widget shown as the body instead of [content].
  final Widget? contentWidget;

  /// The body text, shown below the title.
  final String? content;

  /// The color of the [content].
  final Color? contentColor;

  /// The maximum height of the content; `0` (the default) means no limit.
  final double contentMaxHeight;

  /// The left button, a weak [MyTranslations.cancel] button by default.
  final MyDialogButtonOptions? leftBtn;

  /// The right button, a strong [MyTranslations.confirm] button by default.
  final MyDialogButtonOptions? rightBtn;

  /// Called when the default left button is pressed.
  ///
  /// Ignored when [leftBtn] is set.
  final VoidCallback? leftBtnAction;

  /// Called when the default right button is pressed.
  ///
  /// Ignored when [rightBtn] is set.
  final VoidCallback? rightBtnAction;

  /// Whether a close button is shown in the top right corner.
  final bool? showCloseButton;

  /// Whether the option is arranged vertically, the default is left and right
  final bool _vertical;

  /// Vertically arranged button list
  final List<MyDialogButtonOptions>? _buttons;

  /// The padding around the title and content.
  final EdgeInsetsGeometry? padding;

  /// The space around the dialog.
  final EdgeInsetsGeometry? margin;

  /// A widget that replaces the default horizontal button row.
  final Widget? buttonWidget;

  @override
  Widget build(BuildContext context) {
    return MyDialogScaffold(
      scrollable: true,
      height: height,
      width: width,
      margin: margin,
      showCloseButton: showCloseButton,
      backgroundColor: backgroundColor,
      radius: radius,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MyDialogInfoWidget(
            title: title,
            titleColor: titleColor,
            titleAlignment: titleAlignment,
            contentAlignment: contentAlignment,
            contentWidget: contentWidget,
            content: content,
            contentColor: contentColor,
            contentMaxHeight: contentMaxHeight,
            padding: padding,
          ),
          const MyGap(24),
          if (_vertical)
            _verticalButtons(context)
          else
            _horizontalButtons(context),
        ],
      ),
    );
  }

  Widget _horizontalButtons(BuildContext context) {
    if (buttonWidget != null) return buttonWidget!;

    final left =
        leftBtn ??
        MyDialogButtonOptions(
          title: MyTranslations.of(context).cancel,
          type: MyButtonType.outline,
          action: leftBtnAction,
        );

    final right =
        rightBtn ??
        MyDialogButtonOptions(
          title: MyTranslations.of(context).confirm,
          titleColor: context.colorScheme.primaryForeground,
          action: rightBtnAction,
        );

    return MyDialogExpandedButtons(leftBtn: left, rightBtn: right);
  }

  Widget _verticalButtons(BuildContext context) {
    final widgets = <Widget>[];

    _buttons!.asMap().forEach((index, value) {
      final Widget btn = MyDialogButton(
        buttonText: value.title,
        buttonTextColor: value.titleColor,
        buttonTextSize: value.titleSize,
        height: value.height,
        buttonTextFontWeight: value.fontWeight,
        buttonStyle: value.style,
        buttonType: value.type,
        onPressed: () {
          if (value.action != null) {
            value.action!();
          } else {
            Navigator.pop(context);
          }
        },
      );

      widgets.add(btn);
      if (index < _buttons.length - 1) {
        widgets.add(const MyGap(12));
      }
    });

    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, bottom: 24),
      child: Column(children: widgets),
    );
  }
}
