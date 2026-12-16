import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../../packages/gap/src/widgets/gap.dart';
import '../button/my_button.dart';
import './my_dialog_config.dart';
import './my_dialog_widget.dart';

/// Where the image of a [MyImageDialog] is placed relative to its text.
enum MyDialogImagePosition {
  /// The image is shown above the title and content.
  top,

  /// The image is shown between the content and the buttons.
  middle,
}

/// A dialog that shows an image together with a title, a body and two buttons.
///
/// The image is shown in a 160 logical pixel tall area. Without [title] and
/// [content], only the image and the buttons are shown.
class MyImageDialog extends StatelessWidget {
  /// Creates a [MyImageDialog] showing [image].
  const MyImageDialog({
    required this.image,
    super.key,
    this.height,
    this.width,
    this.imagePosition = MyDialogImagePosition.top,
    this.backgroundColor,
    this.radius,
    this.title,
    this.titleColor,
    this.titleAlignment,
    this.contentAlignment,
    this.contentWidget,
    this.content,
    this.contentColor,
    this.leadingBtn,
    this.trailingBtn,
    this.leadingBtnAction,
    this.trailingBtnAction,
    this.showCloseButton,
    this.padding,
    this.margin,
    this.buttonWidget,
  });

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

  /// The leading (reading-start) button, an outlined [MyTranslations.cancel] button by default.
  final MyDialogButtonOptions? leadingBtn;

  /// The trailing (reading-end) button, a strong [MyTranslations.confirm] button by default.
  final MyDialogButtonOptions? trailingBtn;

  /// The image shown in the dialog, covering a 160 pixel tall area.
  final Image image;

  /// Where the [image] is placed, defaults to [MyDialogImagePosition.top].
  final MyDialogImagePosition? imagePosition;

  /// Whether a close button is shown in the top end corner.
  final bool? showCloseButton;

  /// The padding around the title and content.
  final EdgeInsets? padding;

  /// The space around the dialog.
  final EdgeInsetsGeometry? margin;

  /// A widget that replaces the default button row.
  final Widget? buttonWidget;

  /// Called when the default leading button is pressed.
  ///
  /// Ignored when [leadingBtn] is set.
  final VoidCallback? leadingBtnAction;

  /// Called when the default trailing button is pressed.
  ///
  /// Ignored when [trailingBtn] is set.
  final VoidCallback? trailingBtnAction;

  Widget _buildImage(BuildContext context) {
    return SizedBox(
      width: width ?? 320,
      height: 160,
      child: FittedBox(fit: BoxFit.cover, child: image),
    );
  }

  Widget _buildTopImage(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius:
              radius ??
              BorderRadius.only(
                topLeft: Radius.circular(MyRadius.large),
                topRight: Radius.circular(MyRadius.large),
              ),
          child: _buildImage(context),
        ),
        MyDialogInfoWidget(
          title: title,
          padding: padding ?? const EdgeInsets.fromLTRB(24, 24, 24, 0),
          titleColor: titleColor,
          titleAlignment: titleAlignment,
          contentAlignment: contentAlignment,
          contentWidget: contentWidget,
          content: content,
          contentColor: contentColor,
        ),
        const MyGap(24),
        _horizontalButtons(context),
      ],
    );
  }

  Widget _buildMiddleImage(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MyDialogInfoWidget(
          padding: padding ?? const EdgeInsets.fromLTRB(24, 24, 24, 0),
          title: title,
          titleColor: titleColor,
          titleAlignment: titleAlignment,
          contentWidget: contentWidget,
          content: content,
          contentColor: contentColor,
        ),
        Container(
          padding: const EdgeInsets.only(top: 24),
          child: ClipRRect(child: _buildImage(context)),
        ),
        const MyGap(24),
        _horizontalButtons(context),
      ],
    );
  }

  Widget _buildOnlyImage(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius:
              radius ??
              BorderRadius.only(
                topLeft: Radius.circular(MyRadius.large),
                topRight: Radius.circular(MyRadius.large),
              ),
          child: _buildImage(context),
        ),
        const MyGap(24),
        _horizontalButtons(context),
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    if (title == null && content == null) {
      return _buildOnlyImage(context);
    } else if (imagePosition == MyDialogImagePosition.middle) {
      return _buildMiddleImage(context);
    } else {
      return _buildTopImage(context);
    }
  }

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
      body: _buildBody(context),
    );
  }

  Widget _horizontalButtons(BuildContext context) {
    if (buttonWidget != null) return buttonWidget!;

    final leading =
        leadingBtn ??
        MyDialogButtonOptions(
          title: MyTranslations.of(context).cancel,
          type: MyButtonType.outline,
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
