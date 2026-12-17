import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

// Accessibility helpers shared by nexa_ui widgets. Internal: not exported.

/// Whether non-essential motion should be skipped in [context], following the
/// platform's reduce-motion setting ([MediaQueryData.disableAnimations]).
bool myReduceMotionOf(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Whether interactive controls should grow their tap area to
/// [kMinInteractiveDimension] for [size], falling back to the ambient
/// [ThemeData.materialTapTargetSize] (padded on Android, iOS and Fuchsia,
/// shrink-wrapped on desktop).
bool padsTapTarget(BuildContext context, MaterialTapTargetSize? size) =>
    (size ?? Theme.of(context).materialTapTargetSize) ==
    MaterialTapTargetSize.padded;

/// Gives [child] a hit area of at least [kMinInteractiveDimension] square
/// when [enabled], centering it without changing its painted size.
///
/// Wrap it in the gesture detector and the [Semantics] of the control, so the
/// extra area is tappable and the semantics node covers it.
class MyMinTapTarget extends StatelessWidget {
  /// Creates a [MyMinTapTarget] around [child].
  const MyMinTapTarget({required this.child, this.enabled = true, super.key});

  /// Whether the minimum size applies; when false [child] is returned as is.
  final bool enabled;

  /// The visible content of the tap target.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: kMinInteractiveDimension,
        minHeight: kMinInteractiveDimension,
      ),
      // Sizes to the child, grown to the minimum, and centers the child.
      child: Align(widthFactor: 1, heightFactor: 1, child: child),
    );
  }
}

/// Paints a keyboard focus ring around [child] while [visible] is true.
///
/// The ring is drawn outside the child's bounds, so it never changes layout,
/// and is skipped when the theme turns focus outlines off
/// ([MyThemeData.enableFocusOutline]).
class MyFocusRing extends StatelessWidget {
  /// Creates a [MyFocusRing].
  const MyFocusRing({
    required this.visible,
    required this.child,
    super.key,
    this.borderRadius,
    this.color,
    this.width = 2,
    this.offset = 2,
  });

  /// Whether the ring is painted.
  final bool visible;

  /// The widget the ring surrounds.
  final Widget child;

  /// The corner radius of the ring, before [offset] is added.
  final BorderRadiusGeometry? borderRadius;

  /// The ring color. Defaults to the theme primary color.
  final Color? color;

  /// The stroke width of the ring.
  final double width;

  /// The gap between the child's bounds and the ring.
  final double offset;

  @override
  Widget build(BuildContext context) {
    final theme = MyTheme.maybeOf(context);
    final show = visible && (theme?.enableFocusOutline ?? true);
    final direction = Directionality.maybeOf(context) ?? TextDirection.ltr;

    return CustomPaint(
      foregroundPainter: show
          ? _FocusRingPainter(
              color:
                  color ??
                  theme?.colorScheme.primary ??
                  const Color(0xFF2563EB),
              radius:
                  borderRadius?.resolve(direction) ??
                  const BorderRadius.all(Radius.circular(6)),
              width: width,
              offset: offset,
            )
          : null,
      child: child,
    );
  }
}

class _FocusRingPainter extends CustomPainter {
  const _FocusRingPainter({
    required this.color,
    required this.radius,
    required this.width,
    required this.offset,
  });

  final Color color;
  final BorderRadius radius;
  final double width;
  final double offset;

  @override
  void paint(Canvas canvas, Size size) {
    final inflate = offset + width / 2;
    final rect = (Offset.zero & size).inflate(inflate);
    final rrect = radius
        .copyWith(
          topLeft: radius.topLeft + Radius.circular(inflate),
          topRight: radius.topRight + Radius.circular(inflate),
          bottomLeft: radius.bottomLeft + Radius.circular(inflate),
          bottomRight: radius.bottomRight + Radius.circular(inflate),
        )
        .toRRect(rect);
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _FocusRingPainter oldDelegate) {
    return color != oldDelegate.color ||
        radius != oldDelegate.radius ||
        width != oldDelegate.width ||
        offset != oldDelegate.offset;
  }
}
