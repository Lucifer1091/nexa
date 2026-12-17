import 'package:material_ui/material_ui.dart';

import '../text/a11y_tappable.dart';
import './my_tag.dart';
import './my_tag_styles.dart';

/// A label that toggles between a selected and an unselected style when
/// tapped.
///
/// Use [onSelectChanged] to react to the new state.
///
/// ```dart
/// MySelectTag(
///   'Sale',
///   onSelectChanged: (selected) {},
/// )
/// ```
class MySelectTag extends StatefulWidget {
  /// Creates a [MySelectTag] that shows [text].
  const MySelectTag(
    this.text, {
    this.theme,
    this.icon,
    this.iconWidget,
    this.selectStyle,
    this.unSelectStyle,
    this.disableSelectStyle,
    this.onSelectChanged,
    this.isSelected = false,
    this.enable = true,
    this.size = MyTagSize.medium,
    this.padding,
    this.isOutline = false,
    this.shape = MyTagShape.square,
    this.needCloseIcon = false,
    this.onCloseTap,
    this.fixedWidth,
    this.closeSemanticLabel,
    super.key,
  });

  /// The text shown in the tag.
  final String text;

  /// The color theme of the selected tag.
  ///
  /// Defaults to the neutral theme. Unselected tags always use the neutral
  /// theme.
  final MyTagTheme? theme;

  /// The icon shown before the text.
  ///
  /// Ignored when [iconWidget] is set.
  final IconData? icon;

  /// A widget shown before the text, instead of [icon].
  final Widget? iconWidget;

  /// The style used while the tag is selected.
  ///
  /// Defaults to a style generated from [theme], [isOutline] and [shape].
  final MyTagStyle? selectStyle;

  /// The style used while the tag is not selected.
  ///
  /// Defaults to the neutral style.
  final MyTagStyle? unSelectStyle;

  /// The style used while the tag is disabled.
  ///
  /// Defaults to the standard disabled style.
  final MyTagStyle? disableSelectStyle;

  /// Called with the new selection state when the user taps the tag.
  final ValueChanged<bool>? onSelectChanged;

  /// Whether the tag is initially selected.
  ///
  /// The selection is reset to this value whenever the widget is updated.
  final bool isSelected;

  /// Whether the tag can be tapped.
  ///
  /// Defaults to true.
  final bool enable;

  /// The size of the tag.
  ///
  /// Defaults to [MyTagSize.medium].
  final MyTagSize size;

  /// The padding inside the tag.
  ///
  /// Defaults to a padding that depends on [size].
  final EdgeInsetsGeometry? padding;

  /// Whether the generated styles are outlined instead of filled.
  ///
  /// Defaults to false.
  final bool isOutline;

  /// The corner shape of the tag.
  ///
  /// Defaults to [MyTagShape.square].
  final MyTagShape shape;

  /// Whether a close icon is shown after the text.
  ///
  /// Defaults to false.
  final bool needCloseIcon;

  /// Called when the close icon is tapped.
  final VoidCallback? onCloseTap;

  /// The fixed width of the tag.
  ///
  /// When null the tag sizes itself to its content.
  final double? fixedWidth;

  /// The screen reader label of the close button; see
  /// [MyTag.closeSemanticLabel].
  final String? closeSemanticLabel;

  @override
  State<MySelectTag> createState() => _MyClickTagState();
}

class _MyClickTagState extends State<MySelectTag> {
  bool _isSelected = false;

  @override
  void initState() {
    super.initState();
    _isSelected = widget.isSelected;
  }

  @override
  Widget build(BuildContext context) {
    final Widget result = MyTag(
      widget.text,
      icon: widget.icon,
      iconWidget: widget.iconWidget,
      style: _getStyle(),
      size: widget.size,
      padding: widget.padding,
      needCloseIcon: widget.needCloseIcon,
      onCloseTap: widget.onCloseTap,
      fixedWidth: widget.fixedWidth,
      closeSemanticLabel: widget.closeSemanticLabel,
    );

    // A focusable toggle button that reports its selected state. The hit
    // area is at least kMinInteractiveDimension tall.
    return A11yTappable(
      onTap: widget.enable
          ? () {
              setState(() {
                _isSelected = !_isSelected;
                widget.onSelectChanged?.call(_isSelected);
              });
            }
          : null,
      selected: _isSelected,
      borderRadius: _getStyle()?.getBorderRadius,
      child: result,
    );
  }

  MyTagStyle? _getStyle() {
    if (!widget.enable) return _getDisableSelectStyle();

    return _isSelected ? _getSelectStyle() : _getUnSelectStyle();
  }

  MyTagStyle _getDisableSelectStyle() {
    if (widget.disableSelectStyle != null) return widget.disableSelectStyle!;

    return MyTagStyle.generateDisableSelectStyle(
      context,
      widget.isOutline,
      widget.shape,
    );
  }

  MyTagStyle _getSelectStyle() {
    if (widget.selectStyle != null) return widget.selectStyle!;

    return widget.isOutline
        ? MyTagStyle.generateOutlineStyleByTheme(
            context,
            widget.theme,
            widget.shape,
          )
        : MyTagStyle.generateFillStyleByTheme(
            context,
            widget.theme,
            widget.shape,
          );
  }

  MyTagStyle _getUnSelectStyle() {
    if (widget.unSelectStyle != null) return widget.unSelectStyle!;

    return widget.isOutline
        ? MyTagStyle.generateOutlineStyleByTheme(
            context,
            MyTagTheme.defaults,
            widget.shape,
          )
        : MyTagStyle.generateFillStyleByTheme(
            context,
            MyTagTheme.defaults,
            widget.shape,
          );
  }

  @override
  void didUpdateWidget(covariant MySelectTag oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only follow the prop when it changed, so an uncontrolled tag keeps the
    // user's choice when the parent rebuilds with the same value.
    if (oldWidget.isSelected != widget.isSelected) {
      _isSelected = widget.isSelected;
    }
  }
}
