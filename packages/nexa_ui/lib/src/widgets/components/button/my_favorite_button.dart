import 'package:material_ui/material_ui.dart';

import 'package:nexa_core/nexa_core.dart';

import '../../form/focusable.dart';
import './my_button.dart';

/// Creates a button that shows favorite state.
///
/// It displays favorite icon for in favorite and favorite_border for else.
class MyFavoriteButton extends StatefulWidget {
  /// Creates a favorite button.
  const MyFavoriteButton({
    super.key,
    this.enabled = true,
    this.selected = false,
    this.onChanged,
    this.icon,
    this.iconColor = Colors.red,
    this.selectedIcon,
    this.selectedIconColor = Colors.red,
    this.duration = const Duration(milliseconds: 350),
    this.iconSize,
    this.focus = const MyFocusableParams(),
    this.width,
    this.height,
    this.size = MyButtonSize.medium,
    this.type = MyButtonType.ghost,
    this.shape = MyButtonShape.circle,
    this.padding,
  });

  /// Whether the button reacts to taps.
  final bool enabled;

  /// Whether the item is in favorites.
  ///
  /// Tapping the button toggles its state and reports it to [onChanged].
  /// When the parent rebuilds with a different value, the button shows the
  /// new value.
  final bool selected;

  /// The icon shown while the item is not in favorites.
  ///
  /// Defaults to [Icons.favorite_border_rounded].
  final IconData? icon;

  /// Color of icon when the item is not in favorites.
  final Color iconColor;

  /// The icon shown while the item is in favorites.
  ///
  /// Defaults to [Icons.favorite_rounded].
  final IconData? selectedIcon;

  /// Color of icon when the item in favorites.
  final Color selectedIconColor;

  /// Duration for switching between favorite's states animation.
  final Duration duration;

  /// Callback for changes in favorite state.
  final BoolCallback? onChanged;

  /// Size for the icon.
  final double? iconSize;

  /// The width of the button; see [MyButton.width].
  final double? width;

  /// The height of the button; see [MyButton.height].
  final double? height;

  /// The size preset of the underlying [MyButton].
  final MyButtonSize size;

  /// The visual variant of the underlying [MyButton].
  final MyButtonType type;

  /// The shape of the underlying [MyButton].
  final MyButtonShape shape;

  /// The padding of the underlying [MyButton].
  final EdgeInsetsGeometry? padding;

  /// Focus behavior of the underlying [MyButton].
  final MyFocusableParams focus;

  @override
  State<MyFavoriteButton> createState() => _MyFavoriteButtonState();
}

class _MyFavoriteButtonState extends State<MyFavoriteButton> {
  bool isInFavorite = false;

  @override
  void initState() {
    super.initState();
    isInFavorite = widget.selected;
  }

  @override
  void didUpdateWidget(covariant MyFavoriteButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected) {
      isInFavorite = widget.selected;
    }
  }

  void _onChange() {
    setState(() {
      isInFavorite = !isInFavorite;
      widget.onChanged?.call(isInFavorite);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MyButton(
      enabled: widget.enabled,
      focus: widget.focus,
      width: widget.width,
      height: widget.height,
      size: widget.size,
      type: widget.type,
      shape: widget.shape,
      padding: widget.padding,
      onTap: _onChange,
      iconWidget: AnimatedSwitcher(
        duration: widget.duration,
        transitionBuilder: (child, anim) {
          return ScaleTransition(scale: anim, child: child);
        },
        child: isInFavorite
            ? Icon(
                widget.selectedIcon ?? Icons.favorite_rounded,
                color: widget.selectedIconColor,
                key: const ValueKey('icon1'),
                size: widget.iconSize ?? _getSize(),
              )
            : Icon(
                widget.icon ?? Icons.favorite_border_rounded,
                color: widget.iconColor,
                key: const ValueKey('icon2'),
                size: widget.iconSize ?? _getSize(),
              ),
      ),
    );
  }

  double _getSize() {
    return switch (widget.size) {
      MyButtonSize.extraLarge => 24,
      MyButtonSize.large => 20,
      MyButtonSize.medium => 20,
      MyButtonSize.small => 18,
      MyButtonSize.extraSmall => 18,
    };
  }
}
