import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../button/my_button.dart';
import './my_dialog_config.dart';
import './my_dialog_widget.dart';

/// A dialog with a title, a body, a text input and two buttons.
///
/// The text entered is held by [textEditingController]; read it in the button
/// callbacks.
class MyInputDialog extends StatelessWidget {
  /// Creates a [MyInputDialog] that edits [textEditingController].
  const MyInputDialog({
    required this.textEditingController,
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
    this.hintText = '',
    this.contentColor,
    this.leadingBtn,
    this.trailingBtn,
    this.leadingBtnAction,
    this.trailingBtnAction,
    this.showCloseButton,
    this.padding,
    this.margin,
    this.buttonWidget,
    this.customInputWidget,
  }) : assert((title != null || content != null || contentWidget != null), '');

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

  /// The hint shown while the input is empty.
  final String? hintText;

  /// The color of the [content].
  final Color? contentColor;

  /// The controller of the built-in text input.
  final TextEditingController textEditingController;

  /// The leading (reading-start) button, an outlined [MyTranslations.cancel] button by default.
  final MyDialogButtonOptions? leadingBtn;

  /// The trailing (reading-end) button, a strong [MyTranslations.confirm] button by default.
  final MyDialogButtonOptions? trailingBtn;

  /// Called when the default leading button is pressed.
  ///
  /// Ignored when [leadingBtn] is set.
  final VoidCallback? leadingBtnAction;

  /// Called when the default trailing button is pressed.
  ///
  /// Ignored when [trailingBtn] is set.
  final VoidCallback? trailingBtnAction;

  /// Whether a close button is shown in the top end corner.
  final bool? showCloseButton;

  /// The padding around the title and content.
  final EdgeInsetsGeometry? padding;

  /// The space around the dialog.
  final EdgeInsetsGeometry? margin;

  /// A widget that replaces the default button row.
  final Widget? buttonWidget;

  /// A widget that replaces the built-in text input.
  final Widget? customInputWidget;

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
            padding: padding,
          ),
          if (customInputWidget != null)
            customInputWidget!
          else
            Container(
              height: 48,
              decoration: BoxDecoration(
                color: context.colorScheme.secondary,
                borderRadius: MyBorderRadius.medium,
              ),
              margin: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: TextField(
                controller: textEditingController,
                autofocus: true,
                cursorColor: context.colorScheme.primary,
                style: TextStyle(
                  color: context.colorScheme.secondaryForeground,
                ),
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                  border: OutlineInputBorder(
                    borderRadius: MyBorderRadius.medium,
                    borderSide: BorderSide.none,
                  ),
                  hintText: hintText,
                  hintStyle: TextStyle(
                    color: context.colorScheme.mutedForeground,
                  ),
                  fillColor: context.colorScheme.secondary,
                  filled: true,
                ),
              ),
            ),
          _horizontalButtons(context),
        ],
      ),
    );
  }

  Widget _horizontalButtons(BuildContext context) {
    if (buttonWidget != null) return buttonWidget!;

    final leading =
        leadingBtn ??
        MyDialogButtonOptions(
          title: MyTranslations.of(context).cancel,
          type: MyButtonType.outline,
          titleColor: context.colorScheme.popoverForeground,
          action: leadingBtnAction,
        );

    final trailing =
        trailingBtn ??
        MyDialogButtonOptions(
          title: MyTranslations.of(context).confirm,
          titleColor: context.colorScheme.primaryForeground,
          action: trailingBtnAction,
        );

    return MyDialogExpandedButtons(leadingBtn: leading, trailingBtn: trailing);
  }
}
