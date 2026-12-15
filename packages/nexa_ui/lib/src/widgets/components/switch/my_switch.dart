import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../loading/indicators/my_loader_options.dart';
import '../loading/my_loader.dart';
import '../text/my_text.dart';
import './my_cupertino_switch.dart';

/// Signature of the callback invoked when a [MySwitch] is toggled.
///
/// `value` is the requested new state. Return true if the change was handled
/// externally (for example by rebuilding with a new `isOn`), or false to let
/// the switch update itself.
typedef MyOnSwitchChanged = bool Function(bool value);

/// The size of a [MySwitch].
enum MySwitchSize {
  /// 52 by 32 logical pixels.
  large,

  /// 45 by 28 logical pixels; the default.
  medium,

  /// 39 by 24 logical pixels.
  small,
}

/// What a [MySwitch] shows on its thumb.
enum MySwitchType {
  /// Nothing; a plain switch.
  fill,

  /// The open or close text.
  text,

  /// A loading indicator; the switch is disabled while it shows.
  loading,

  /// A check mark when on, a cross when off.
  icon,
}

/// An on/off switch in the iOS style, with optional text, icon or loading
/// content on the thumb.
///
/// The switch follows [isOn] whenever the widget is rebuilt. Its
/// [onChanged] callback returns whether the change was handled externally.
///
/// ```dart
/// MySwitch(
///   isOn: _enabled,
///   onChanged: (value) {
///     setState(() => _enabled = value);
///     return true;
///   },
/// )
/// ```
class MySwitch extends StatefulWidget {
  /// Creates a [MySwitch].
  const MySwitch({
    super.key,
    this.enable = true,
    this.isOn = false,
    this.size = MySwitchSize.medium,
    this.type = MySwitchType.fill,
    this.trackOnColor,
    this.trackOffColor,
    this.thumbContentOnColor,
    this.thumbContentOffColor,
    this.thumbContentOnFont,
    this.thumbContentOffFont,
    this.onChanged,
    this.openText,
    this.closeText,
  });

  /// Whether the switch can be toggled; a disabled switch is drawn faded.
  final bool enable;

  /// Whether the switch is on.
  final bool isOn;

  /// The track color when on; defaults to the theme's primary color.
  final Color? trackOnColor;

  /// The track color when off; defaults to the theme's secondary color.
  final Color? trackOffColor;

  /// The color of the thumb content when on; defaults to the theme's primary
  /// color.
  final Color? thumbContentOnColor;

  /// The color of the thumb content when off; defaults to the theme's
  /// destructive color.
  final Color? thumbContentOffColor;

  /// The text style of the thumb text when on; defaults to a font size of 14.
  ///
  /// Only used by [MySwitchType.text].
  final TextStyle? thumbContentOnFont;

  /// The text style of the thumb text when off; defaults to a font size of 14.
  ///
  /// Only used by [MySwitchType.text].
  final TextStyle? thumbContentOffFont;

  /// The size of the switch; defaults to [MySwitchSize.medium].
  final MySwitchSize? size;

  /// The content shown on the thumb; defaults to [MySwitchType.fill].
  final MySwitchType? type;

  /// Called when the user toggles the switch.
  ///
  /// See [MyOnSwitchChanged] for the meaning of the return value.
  final MyOnSwitchChanged? onChanged;

  /// The thumb text shown when on; defaults to
  /// [MyTranslations.switchOn].
  ///
  /// Only used by [MySwitchType.text].
  final String? openText;

  /// The thumb text shown when off; defaults to
  /// [MyTranslations.switchOff].
  ///
  /// Only used by [MySwitchType.text].
  final String? closeText;

  @override
  State<StatefulWidget> createState() {
    return MySwitchState();
  }
}

/// The state of a [MySwitch].
class MySwitchState extends State<MySwitch> {
  /// Whether the switch is currently on.
  bool isOn = false;

  @override
  void initState() {
    super.initState();
    isOn = widget.isOn;
  }

  @override
  void didUpdateWidget(covariant MySwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only follow the prop when it changed, so an uncontrolled switch keeps
    // the user's choice when the parent rebuilds with the same value.
    if (oldWidget.isOn != widget.isOn) isOn = widget.isOn;
  }

  @override
  Widget build(BuildContext context) {
    final switchEnable = widget.enable && widget.type != MySwitchType.loading;
    final trackOnColor = widget.trackOnColor ?? context.colorScheme.primary;
    final trackOffColor = widget.trackOffColor ?? context.colorScheme.secondary;
    final thumbContentOnColor =
        widget.thumbContentOnColor ?? context.colorScheme.primary;
    final thumbContentOffColor =
        widget.thumbContentOffColor ?? context.colorScheme.destructive;
    final thumbContentOnFont =
        widget.thumbContentOnFont ?? const TextStyle(fontSize: 14);
    final thumbContentOffFont =
        widget.thumbContentOffFont ?? const TextStyle(fontSize: 14);
    Widget current = MyCupertinoSwitch(
      value: isOn,
      activeColor: trackOnColor,
      trackColor: trackOffColor,
      thumbColor: context.colorScheme.background,
      onChanged: (value) {
        final process = widget.onChanged?.call(value) ?? false;
        // If the external has not been processed, you need to customize the
        // refresh switch. If it has been processed, no refresh is needed
        if (!process) {
          isOn = value;
          setState(() {});
        }
      },
      thumbView: _getThumbView(
        thumbContentOnColor,
        thumbContentOffColor,
        thumbContentOnFont,
        thumbContentOffFont,
      ),
    );
    if (!switchEnable) {
      current = Opacity(
        opacity: 0.4,
        child: IgnorePointer(ignoring: !switchEnable, child: current),
      );
    }
    return SizedBox(
      width: _getWidth(),
      height: _getHeight(),
      child: FittedBox(child: current),
    );
    // return ConstrainedBox( _getWidth(), height: _getHeight(), child: current);
  }

  double _getWidth() {
    switch (widget.size) {
      case MySwitchSize.large:
        return 52;
      case MySwitchSize.medium:
      case null:
        return 45;
      case MySwitchSize.small:
        return 39;
    }
  }

  double _getHeight() {
    switch (widget.size) {
      case MySwitchSize.large:
        return 32;
      case MySwitchSize.medium:
      case null:
        return 28;
      case MySwitchSize.small:
        return 24;
    }
  }

  Widget? _getThumbView(
    Color thumbContentOnColor,
    Color thumbContentOffColor,
    TextStyle thumbContentOnFont,
    TextStyle thumbContentOffFont,
  ) {
    switch (widget.type) {
      case MySwitchType.text:
        return Stack(
          children: [
            Container(
              alignment: Alignment.center,
              width: 16,
              child: MyText(
                isOn
                    ? (widget.openText ?? MyTranslations.of(context).switchOn)
                    : (widget.closeText ??
                          MyTranslations.of(context).switchOff),
                textColor: isOn ? thumbContentOnColor : thumbContentOffColor,
                maxLines: 1,
                style: isOn ? thumbContentOnFont : thumbContentOffFont,
              ),
            ),
          ],
        );
      case MySwitchType.loading:
        return Align(
          alignment: Alignment.centerLeft,
          child: MyLoader(
            options: MyLoaderOptions(
              color: thumbContentOnColor,
              strokeWidth: 2,
              size: MyLoaderSize.extraSmall,
            ),
          ),
        );
      case MySwitchType.icon:
        return Container(
          alignment: Alignment.centerLeft,
          child: Icon(
            isOn ? Icons.check_rounded : Icons.close_rounded,
            size: 16,
            color: isOn ? thumbContentOnColor : thumbContentOffColor,
          ),
        );
      case MySwitchType.fill:
      case null:
        return null;
    }
  }
}
