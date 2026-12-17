import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../text/my_text.dart';

/// The visual style of a [MyBackTop].
enum MyBackTopStyle {
  /// A circular button.
  circle,

  /// A button rounded on its reading-start side, meant to sit against the
  /// reading-end edge of the screen (the right edge in a left-to-right
  /// layout, the left edge in right-to-left).
  halfCircle,
}

/// A button that scrolls a scrollable back to its top.
///
/// Pair it with the [controller] of the scrollable, and usually show it only
/// once the user has scrolled down.
class MyBackTop extends StatelessWidget {
  /// Creates a back-to-top button.
  const MyBackTop({
    super.key,
    this.controller,
    this.style = MyBackTopStyle.circle,
    this.showText = false,
    this.duration,
    this.onTap,
    this.color,
    this.foreground,
    this.semanticLabel,
  });

  /// The controller of the scrollable to animate to offset 0 on tap.
  ///
  /// Nothing is scrolled when null or not attached to a scrollable.
  final ScrollController? controller;

  /// The visual style of the button.
  final MyBackTopStyle style;

  /// Whether a text label is shown below (circle) or beside (half circle) the
  /// icon.
  final bool showText;

  /// Called when the button is tapped, after scrolling has started.
  final VoidCallback? onTap;

  /// The duration of the scroll animation; defaults to [Durations.medium2].
  final Duration? duration;

  /// The background color; defaults to the theme's secondary color.
  final Color? color;

  /// The color of the icon and label; defaults to the theme's secondary
  /// foreground color.
  final Color? foreground;

  /// The name screen readers announce for the button.
  ///
  /// Defaults to "Back to top" in English, else to the localized
  /// [MyTranslations.top].
  final String? semanticLabel;

  String _label(BuildContext context) {
    if (semanticLabel != null) return semanticLabel!;
    final String top = MyTranslations.of(context).top;
    return top == 'Top' ? 'Back to top' : top;
  }

  void _handleTap(BuildContext context) {
    final controller = this.controller;
    if (controller != null && controller.hasClients) {
      if (MediaQuery.disableAnimationsOf(context)) {
        // Reduced motion: go to the top at once.
        controller.jumpTo(0);
      } else {
        unawaited(
          controller.animateTo(
            0,
            duration: duration ?? Durations.medium2,
            curve: Curves.easeIn,
          ),
        );
      }
    }

    onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    // One labelled, focusable button (Enter and Space press it) with a tap
    // area of at least 48 by 48 logical pixels.
    return Semantics(
      button: true,
      label: _label(context),
      onTap: () => _handleTap(context),
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => _handleTap(context),
          customBorder: const StadiumBorder(),
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: kMinInteractiveDimension,
              minHeight: kMinInteractiveDimension,
            ),
            child: Align(
              widthFactor: 1,
              heightFactor: 1,
              alignment: style == MyBackTopStyle.circle
                  ? Alignment.center
                  : AlignmentDirectional.centerEnd,
              child: style == MyBackTopStyle.circle
                  ? _buildCircleWidget(context)
                  : _buildHalfCircleWidget(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCircleWidget(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      padding: EdgeInsets.symmetric(vertical: showText ? 6 : 13),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: context.colorScheme.border, width: 0.5),
        color: _getColor(context),
        boxShadow: MyBoxShadows.lg2,
      ),
      // The fixed-size circle scales its content down at large text sizes
      // rather than clipping it; the button is read by its label.
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              Icon(
                LucideIcons.arrowUpToLine,
                size: 20,
                color: _getForeground(context),
              ),
              Visibility(
                visible: showText,
                child: MyText(
                  MyTranslations.of(context).top,
                  maxLines: 1,
                  overflow: TextOverflow.visible,
                  style: TextStyle(
                    fontSize: 10,
                    color: _getForeground(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHalfCircleWidget(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 38),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: _getColor(context),
          borderRadius: const BorderRadiusDirectional.only(
            topStart: Radius.circular(999),
            bottomStart: Radius.circular(999),
          ),
          border: Border.all(color: context.colorScheme.border, width: 0.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              LucideIcons.arrowUpToLine,
              size: 22,
              color: _getForeground(context),
            ),
            const SizedBox(width: 2),
            Visibility(
              visible: showText,
              child: SizedBox(
                height: 32,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      MyText(
                        MyTranslations.of(context).back,
                        style: TextStyle(
                          height: 1.2,
                          fontSize: 10,
                          color: _getForeground(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      MyText(
                        MyTranslations.of(context).top,
                        style: TextStyle(
                          height: 1.2,
                          fontSize: 10,
                          color: _getForeground(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getColor(BuildContext context) {
    return color ?? context.colorScheme.secondary;
  }

  Color _getForeground(BuildContext context) {
    return foreground ?? context.colorScheme.secondaryForeground;
  }
}
