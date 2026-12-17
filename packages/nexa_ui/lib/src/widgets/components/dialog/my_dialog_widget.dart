import 'package:flutter/semantics.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../../../extensions/widget.dart';
import '../../packages/gap/src/widgets/gap.dart';
import '../button/my_button.dart';
import '../button/my_button_style.dart';
import '../text/my_text.dart';
import './my_dialog_config.dart';

/// The frame shared by the dialogs: a centered, bordered, rounded surface.
///
/// The surface is 320 logical pixels wide unless [width] is set, and shows an
/// optional close button in its top end corner.
///
/// The surface is kept clear of the on-screen keyboard: it is padded by
/// [MediaQuery.viewInsetsOf], animated like Material's `Dialog`, and the view
/// insets are removed for [body]. When [scrollable] is `true` the [body]
/// scrolls if it does not fit in the remaining space.
class MyDialogScaffold extends StatelessWidget {
  /// Creates a [MyDialogScaffold] around [body].
  const MyDialogScaffold({
    required this.body,
    super.key,
    this.height,
    this.width,
    this.margin,
    this.showCloseButton,
    this.backgroundColor,
    this.radius,
    this.scrollable = false,
  });

  /// The content of the dialog.
  final Widget body;

  /// Whether [body] is wrapped in a scroll view so it scrolls when it does not
  /// fit, for example above the keyboard on a small phone.
  ///
  /// Defaults to `false`, which gives [body] bounded constraints instead (for
  /// bodies that size themselves with `Flexible` or a [LayoutBuilder]).
  final bool scrollable;

  /// How long the dialog takes to move when the keyboard insets change.
  static const Duration insetAnimationDuration = Duration(milliseconds: 100);

  /// The height and width of the dialog.
  ///
  /// The width defaults to 320; the height defaults to the height of [body].
  final double? height, width;

  /// The space around the dialog, defaults to 24 logical pixels on all sides.
  final EdgeInsetsGeometry? margin;

  /// Whether a button that pops the dialog is shown in the top end corner.
  ///
  /// Defaults to `false` when `null`.
  final bool? showCloseButton;

  /// The background color, defaults to the theme popover color.
  final Color? backgroundColor;

  /// The corner radius, defaults to the large theme radius.
  final BorderRadius? radius;

  @override
  Widget build(BuildContext context) {
    // A dialog for assistive technologies, named by its title (see
    // [MyDialogTitle]).
    return Semantics(
      role: SemanticsRole.dialog,
      explicitChildNodes: true,
      child: AnimatedPadding(
        padding: MediaQuery.viewInsetsOf(context),
        duration: insetAnimationDuration,
        curve: Curves.decelerate,
        child: MediaQuery.removeViewInsets(
          removeLeft: true,
          removeTop: true,
          removeRight: true,
          removeBottom: true,
          context: context,
          child: _buildSurface(context),
        ),
      ),
    );
  }

  Widget _buildSurface(BuildContext context) {
    return Center(
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          width: width ?? 320,
          height: height,
          margin: margin ?? const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: backgroundColor ?? context.colorScheme.popover,
            borderRadius: radius ?? MyBorderRadius.large,
            border: Border.all(color: context.colorScheme.border),
          ),
          child: Stack(
            children: [
              if (scrollable)
                SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: body,
                )
              else
                body,
              if (showCloseButton ?? false)
                // A 48 by 48 tap target around the 38 pixel close icon box,
                // centred where the box was.
                PositionedDirectional(
                  top: 1,
                  end: 1,
                  child: Semantics(
                    button: true,
                    label: MaterialLocalizations.of(context).closeButtonTooltip,
                    child: InkWell(
                      onTap: () => Navigator.pop(context),
                      customBorder: const CircleBorder(),
                      splashFactory: NoSplash.splashFactory,
                      highlightColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      child: SizedBox.square(
                        dimension: kMinInteractiveDimension,
                        child: Center(
                          child: Icon(
                            LucideIcons.x,
                            size: 22,
                            color: context.colorScheme.popoverForeground,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A centered, semi-bold dialog title.
class MyDialogTitle extends StatelessWidget {
  /// Creates a [MyDialogTitle].
  const MyDialogTitle({super.key, this.title, this.titleColor});

  /// The color of the [title].
  final Color? titleColor;

  /// The text of the title.
  final String? title;

  @override
  Widget build(BuildContext context) {
    // The heading that names the dialog route for screen readers.
    return Semantics(
      header: true,
      namesRoute: true,
      container: true,
      child: MyText(
        title,
        textColor: titleColor,
        fontWeight: FontWeight.w600,
        fontSize: 16,
        textAlign: TextAlign.center,
      ),
    );
  }
}

/// A centered body text for a dialog.
class MyDialogContent extends StatelessWidget {
  /// Creates a [MyDialogContent].
  const MyDialogContent({
    super.key,
    this.content,
    this.contentColor,
    this.contentAlignment,
  });

  /// How the [content] is aligned.
  ///
  /// [AlignmentDirectional.centerStart] and [AlignmentDirectional.centerEnd]
  /// align the text to the reading start or end; [Alignment.centerLeft] and
  /// [Alignment.centerRight] align it to a physical side. Anything else
  /// centers it.
  final AlignmentGeometry? contentAlignment;

  /// The color of the [content].
  final Color? contentColor;

  /// The text of the body.
  final String? content;

  @override
  Widget build(BuildContext context) {
    return MyText(
      content,
      textColor: contentColor,
      fontSize: 14,
      textAlign: switch (contentAlignment) {
        AlignmentDirectional.centerStart => TextAlign.start,
        AlignmentDirectional.centerEnd => TextAlign.end,
        Alignment.centerLeft => TextAlign.left,
        Alignment.centerRight => TextAlign.right,
        _ => TextAlign.center,
      },
    );
  }
}

/// The title and content block of a dialog.
///
/// At least one of [title], [content] or [contentWidget] must be provided.
class MyDialogInfoWidget extends StatelessWidget {
  /// Creates a [MyDialogInfoWidget].
  const MyDialogInfoWidget({
    super.key,
    this.title,
    this.titleColor,
    this.titleAlignment,
    this.contentAlignment,
    this.contentWidget,
    this.content,
    this.contentColor,
    this.contentMaxHeight = 0,
    this.padding,
    this.fullscreen = false,
  });

  /// The title shown at the top.
  final String? title;

  /// The color of the [title], defaults to the theme popover foreground.
  final Color? titleColor;

  /// How the [title] and the [content] are aligned; both default to centered.
  final AlignmentGeometry? titleAlignment, contentAlignment;

  /// The body text, shown below the title.
  ///
  /// Ignored when [contentWidget] is set.
  final String? content;

  /// The color of the [content], defaults to the theme muted foreground.
  final Color? contentColor;

  /// A widget shown as the body instead of [content].
  final Widget? contentWidget;

  /// The maximum height of the content; `0` (the default) means no limit.
  final double contentMaxHeight;

  /// The padding around the block.
  ///
  /// Defaults to 24 logical pixels on both sides and the top.
  final EdgeInsetsGeometry? padding;

  /// Whether the content expands to fill the available height.
  final bool fullscreen;

  @override
  Widget build(BuildContext context) {
    assert((title != null || content != null || contentWidget != null), '');

    return Padding(
      padding: padding ?? const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null)
            Align(
              alignment: titleAlignment ?? Alignment.center,
              // The heading that names the dialog route for screen readers.
              child: Semantics(
                header: true,
                namesRoute: true,
                container: true,
                child: MyText(
                  title,
                  textColor:
                      titleColor ?? context.colorScheme.popoverForeground,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          if (contentWidget != null || content != null)
            Container(
              padding: EdgeInsets.fromLTRB(
                0,
                (title != null && content != null) ? 8.0 : 0,
                0,
                0,
              ),
              constraints: contentMaxHeight > 0
                  ? BoxConstraints(maxHeight: contentMaxHeight)
                  : null,
              child:
                  contentWidget ??
                  SingleChildScrollView(
                    child: Align(
                      alignment: contentAlignment ?? Alignment.center,
                      child: MyDialogContent(
                        content: content,
                        contentAlignment: contentAlignment,
                        contentColor:
                            contentColor ?? context.colorScheme.mutedForeground,
                      ),
                    ),
                  ),
            ).expanded(enabled: fullscreen),
        ],
      ),
    );
  }
}

/// A row of dialog buttons aligned to the end, each sized to its label.
class MyDialogShrinkButtons extends StatelessWidget {
  /// Creates a [MyDialogShrinkButtons] row.
  const MyDialogShrinkButtons({
    required this.trailingBtn,
    this.leadingBtn,
    this.padding,
    super.key,
  });

  /// The optional leading (reading-start) button.
  final MyDialogButtonOptions? leadingBtn;

  /// The trailing (reading-end) button.
  final MyDialogButtonOptions trailingBtn;

  /// The padding around the row.
  ///
  /// Defaults to 24 logical pixels on both sides and the bottom.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (leadingBtn != null)
            MyDialogButton(
              buttonText: leadingBtn!.title,
              buttonTextColor: leadingBtn!.titleColor,
              buttonTextSize: leadingBtn!.titleSize,
              buttonStyle: leadingBtn!.style,
              buttonType: leadingBtn!.type,
              height: leadingBtn!.height,
              buttonTextFontWeight: leadingBtn!.fontWeight,
              isExpanded: false,
              onPressed: () {
                if (leadingBtn!.action != null) {
                  leadingBtn!.action!();
                } else {
                  Navigator.pop(context);
                }
              },
            ),
          const MyGap(12),
          MyDialogButton(
            buttonText: trailingBtn.title,
            buttonTextColor: trailingBtn.titleColor,
            buttonTextSize: trailingBtn.titleSize,
            buttonStyle: trailingBtn.style,
            buttonType: trailingBtn.type,
            height: trailingBtn.height,
            buttonTextFontWeight: trailingBtn.fontWeight,
            isExpanded: false,
            onPressed: () {
              if (trailingBtn.action != null) {
                trailingBtn.action!();
              } else {
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }
}

/// A row of two dialog buttons that share the available width equally.
class MyDialogExpandedButtons extends StatelessWidget {
  /// Creates a [MyDialogExpandedButtons] row.
  const MyDialogExpandedButtons({
    required this.leadingBtn,
    required this.trailingBtn,
    this.padding,
    super.key,
  });

  /// The leading (reading-start) button.
  final MyDialogButtonOptions leadingBtn;

  /// The trailing (reading-end) button.
  final MyDialogButtonOptions trailingBtn;

  /// The padding around the row.
  ///
  /// Defaults to 24 logical pixels on both sides and the bottom.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: MyDialogButton(
              buttonText: leadingBtn.title,
              buttonTextColor: leadingBtn.titleColor,
              buttonTextSize: leadingBtn.titleSize,
              buttonStyle: leadingBtn.style,
              buttonType: leadingBtn.type,
              height: leadingBtn.height,
              buttonTextFontWeight: leadingBtn.fontWeight,
              onPressed: () {
                if (leadingBtn.action != null) {
                  leadingBtn.action!();
                } else {
                  Navigator.pop(context);
                }
              },
            ),
          ),
          const MyGap(12),
          Expanded(
            child: MyDialogButton(
              buttonText: trailingBtn.title,
              buttonTextColor: trailingBtn.titleColor,
              buttonTextSize: trailingBtn.titleSize,
              buttonStyle: trailingBtn.style,
              buttonType: trailingBtn.type,
              height: trailingBtn.height,
              buttonTextFontWeight: trailingBtn.fontWeight,
              onPressed: () {
                if (trailingBtn.action != null) {
                  trailingBtn.action!();
                } else {
                  Navigator.pop(context);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// A button styled for use inside a dialog.
class MyDialogButton extends StatelessWidget {
  /// Creates a [MyDialogButton] that calls [onPressed] when tapped.
  const MyDialogButton({
    required this.onPressed,
    super.key,
    this.buttonText,
    this.buttonTextColor,
    this.buttonTextSize,
    this.buttonTextFontWeight,
    this.buttonStyle,
    this.buttonType,
    this.height,
    this.width,
    this.isExpanded = true,
  });

  /// The label of the button.
  final String? buttonText;

  /// The color of the label.
  final Color? buttonTextColor;

  /// The font size of the label, defaults to 14.
  final double? buttonTextSize;

  /// The font weight of the label, defaults to [FontWeight.w400].
  final FontWeight? buttonTextFontWeight;

  /// A style that overrides the style of the button.
  final MyButtonStyle? buttonStyle;

  /// The type of the button, defaults to [MyButtonType.primary].
  final MyButtonType? buttonType;

  /// The width of the button.
  final double? width;

  /// The height of the button, defaults to 36.
  final double? height;

  /// Whether the button expands to fill the available width.
  final bool isExpanded;

  /// Called when the button is tapped.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return MyButton(
      onTap: onPressed,
      style: buttonStyle != null ? (states) => buttonStyle! : null,
      type: buttonType ?? MyButtonType.primary,
      text: buttonText,
      textStyle: TextStyle(
        fontWeight: buttonTextFontWeight ?? FontWeight.w400,
        color: buttonTextColor,
        fontSize: buttonTextSize ?? 14,
      ),
      width: width,
      height: height ?? 36,
      isExpanded: isExpanded,
      margin: EdgeInsets.zero,
    );
  }
}
