import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../models/sliding_toast_setting.dart';
import '../models/toast_style.dart';

/// A bar that shrinks to show how much time is left until a toast is
/// dismissed.
class ToastProgressBarWidget extends StatelessWidget {
  /// Creates a [ToastProgressBarWidget] driven by [animation].
  const ToastProgressBarWidget({
    required this.animation,
    required this.toastStyle,
    required this.toastSetting,
    super.key,
  });

  /// The animation from 1 to 0 that sets the remaining width of the bar.
  final Animation<double> animation;

  /// The style that provides the color of the bar.
  ///
  /// The color defaults to the theme primary color.
  final MyToastStyle toastStyle;

  /// The setting that provides the height of the bar, clamped between 2 and 8.
  final MySlidingToastSetting toastSetting;

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = context.colorScheme.primary;
    final Color color = toastStyle.progressBarColor ?? primaryColor;
    double height = toastSetting.progressBarHeight;
    height = height.clamp(2, 8);

    // Defining the height of the size transition
    // Otherwise it will take available height (maxHeight)
    return SizedBox(
      height: height,
      child: SizeTransition(
        sizeFactor: animation,
        axis: Axis.horizontal,
        alignment: AlignmentDirectional.topStart,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color, color.withAlpha(179), color.withAlpha(102)],
            ),
          ),
        ),
      ),
    );
  }
}
