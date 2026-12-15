import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../../packages/gap/src/widgets/gap.dart';
import './my_dialog_widget.dart';

/// A popup control with only one button
///
/// Button styles support plain and text
/// A dialog with a title, a body and a single button.
///
/// The button is labeled [MyTranslations.ok] by default and pops the dialog
/// unless [action] is given.
class MyInfoDialog extends StatelessWidget {
  /// Creates a [MyInfoDialog]. At least one of [title], [content] or
  /// [contentWidget] is required.
  const MyInfoDialog({
    super.key,
    this.action,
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
    this.buttonText,
    this.buttonTextColor,
    this.showCloseButton,
    this.padding,
    this.margin,
    this.buttonWidget,
  }) : assert(
         (title != null || content != null || contentWidget != null),
         'Title, content or contentWidget cannot be empty at the same time',
       );

  /// The height and width of the dialog; the width defaults to 320.
  final double? height, width;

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

  /// The maximum height of the content, which scrolls beyond it.
  ///
  /// When `0` (the default), 60% of the available height is used.
  final double contentMaxHeight;

  /// The label of the button, defaults to [MyTranslations.ok].
  final String? buttonText;

  /// The color of the button label, defaults to the theme primary foreground.
  final Color? buttonTextColor;

  /// Called when the button is pressed.
  ///
  /// When `null`, the button pops the dialog.
  final VoidCallback? action;

  /// The background color, defaults to the theme popover color.
  final Color? backgroundColor;

  /// The corner radius, defaults to the large theme radius.
  final BorderRadius? radius;

  /// Whether a close button is shown in the top right corner.
  final bool? showCloseButton;

  /// The padding around the title and content.
  final EdgeInsets? padding;

  /// The space around the dialog.
  final EdgeInsetsGeometry? margin;

  /// A widget that replaces the default button row.
  final Widget? buttonWidget;

  @override
  Widget build(BuildContext context) {
    return MyDialogScaffold(
      height: height,
      width: width,
      margin: margin,
      showCloseButton: showCloseButton,
      backgroundColor: backgroundColor,
      radius: radius,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: MyDialogInfoWidget(
                    title: title,
                    titleColor: titleColor,
                    titleAlignment: titleAlignment,
                    contentAlignment: contentAlignment,
                    contentWidget: contentWidget,
                    content: content,
                    contentColor: contentColor,
                    // When contentMaxHeight is not set, use 60% of the screen
                    // as the maximum height and allow scrolling
                    contentMaxHeight: contentMaxHeight > 0
                        ? contentMaxHeight
                        : constraints.maxHeight * 0.6,
                    padding: padding,
                  ),
                ),
              ),
              const MyGap(24),
              _buildButton(context),
            ],
          );
        },
      ),
    );
  }

  Widget _buildButton(BuildContext context) {
    if (buttonWidget != null) return buttonWidget!;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: MyDialogButton(
        buttonText: buttonText ?? MyTranslations.of(context).ok,
        buttonTextColor:
            buttonTextColor ?? context.colorScheme.primaryForeground,
        onPressed: () {
          if (action != null) {
            action!();
          } else {
            Navigator.pop(context);
          }
        },
      ),
    );
  }
}
