import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// {@template MyKeyboardToolbar}
/// Renders a toolbar above the keyboard fully customizable.
/// {@endtemplate}
class MyKeyboardToolbar extends StatefulWidget {
  /// {@macro MyKeyboardToolbar}
  const MyKeyboardToolbar({
    required this.child,
    required this.focusNode,
    super.key,
    this.toolbarBuilder,
    this.hideThreshold,
  });

  /// {@template MyKeyboardToolbar.child}
  /// The child widget that will trigger the keyboard toolbar, typically and
  /// input field.
  /// {@endtemplate}
  final Widget child;

  /// {@template MyKeyboardToolbar.toolbarBuilder}
  /// A builder function that returns the toolbar widget.
  /// {@endtemplate}
  final WidgetBuilder? toolbarBuilder;

  /// {@template MyKeyboardToolbar.focusNode}
  /// The focus node of the child widget that will trigger the keyboard toolbar.
  /// {@endtemplate}
  final FocusNode focusNode;

  /// {@template MyKeyboardToolbar.hideThreshold}
  /// The threshold in pixels for hiding the toolbar when the keyboard is
  /// dismissed. Defaults to 20 pixels.
  /// {@endtemplate}
  final double? hideThreshold;

  @override
  State<MyKeyboardToolbar> createState() => _MyKeyboardToolbarState();
}

class _MyKeyboardToolbarState extends State<MyKeyboardToolbar>
    with WidgetsBindingObserver {
  final controller = OverlayPortalController();
  final keyboardHeight = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    if (keyboardSupported) {
      WidgetsBinding.instance.addObserver(this);
    }
  }

  @override
  void dispose() {
    if (keyboardSupported) {
      WidgetsBinding.instance.removeObserver(this);
    }
    keyboardHeight.dispose();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    if (!mounted || !keyboardSupported) return;
    // Read the view this widget is drawn in, not the platform's implicit
    // view, so the toolbar follows the right window (and test views).
    final view = View.maybeOf(context);
    final bottomInset = view?.viewInsets.bottom ?? 0.0;
    final devicePixelRatio = view?.devicePixelRatio ?? 1.0;

    // Convert from physical pixels to logical pixels
    final logicalBottomInset = bottomInset / devicePixelRatio;
    keyboardHeight.value = logicalBottomInset;
  }

  /// Checks if the current platform supports virtual keyboard.
  bool get keyboardSupported {
    if (widget.toolbarBuilder == null ||
        defaultTargetPlatform != TargetPlatform.iOS &&
            defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    if (!keyboardSupported) return widget.child;

    final effectiveHideThreshold = widget.hideThreshold ?? 20.0;

    return ValueListenableBuilder(
      valueListenable: keyboardHeight,
      builder: (context, height, child) {
        return ListenableBuilder(
          listenable: widget.focusNode,
          builder: (context, child) {
            // Shows or hides the toolbar based on the keyboard height and focus
            // state.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              if (height > effectiveHideThreshold &&
                  widget.focusNode.hasFocus) {
                controller.show();
              } else {
                controller.hide();
              }
            });
            return OverlayPortal(
              overlayChildBuilder: (context) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    widget.toolbarBuilder!(context),
                    SizedBox(height: height),
                  ],
                );
              },
              controller: controller,
              child: widget.child,
            );
          },
        );
      },
    );
  }
}
