import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

/// The corner of its child where a [MyBanner] ribbon is placed.
///
/// The corners follow the ambient [Directionality].
enum MyBannerPosition {
  /// The top reading-end corner (top-right in left-to-right layouts,
  /// top-left in right-to-left layouts).
  topEnd,

  /// The top reading-start corner (top-left in left-to-right layouts,
  /// top-right in right-to-left layouts).
  topStart,
}

/// A corner ribbon laid over the top corner of a [child].
///
/// The ribbon only appears when [label] is not empty.
///
/// ```dart
/// MyBanner(
///   label: 'NEW',
///   position: MyBannerPosition.topEnd,
///   child: Card(child: Text('Item')),
/// )
/// ```
class MyBanner extends StatelessWidget {
  /// Creates a banner over the corner of [child].
  const MyBanner({
    required this.child,
    super.key,
    this.bannerColor,
    this.labelColor,
    this.label,
    this.bannerWidth = 100.0,
    this.position = MyBannerPosition.topStart,
  }) : assert(bannerWidth >= 100.0, 'bannerWidth cannot be less than 100');

  /// The text on the ribbon; the ribbon is hidden when null or empty.
  final String? label;

  /// The widget the ribbon is laid over.
  final Widget child;

  /// The color of the ribbon; defaults to the theme's primary color.
  final Color? bannerColor;

  /// The color of the label; defaults to white.
  final Color? labelColor;

  /// The width (and height) of the square area the diagonal ribbon is drawn
  /// in; must be at least 100. A larger value gives a longer, more inset
  /// ribbon.
  final double bannerWidth;

  /// The corner of [child] that carries the ribbon.
  final MyBannerPosition position;

  /// Whether the ribbon sits on the physical right corner, given the ambient
  /// text direction.
  bool _onRight(BuildContext context) {
    final rtl = Directionality.maybeOf(context) == TextDirection.rtl;
    return (position == MyBannerPosition.topEnd) != rtl;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: position == MyBannerPosition.topEnd ? 4 : 20,
        top: 10,
        bottom: 10,
        end: position == MyBannerPosition.topEnd ? 20 : 4,
      ),
      child: Column(
        children: [
          Center(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                child,
                if (label?.isNotEmpty ?? false) buildBanner(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the positioned ribbon for the configured [position].
  Positioned buildBanner(BuildContext context) {
    // The clip paths and rotations below are physical, so resolve the
    // directional position to a physical side first.
    switch (_onRight(context)) {
      case true:
        return Positioned(
          top: -25,
          right: -20,
          child: ClipPath(
            clipper: _CustomRightBannerClipper(),
            child: _buildBannerContent(context),
          ),
        );

      case false:
        return Positioned(
          top: -25,
          left: -20,
          child: ClipPath(
            clipper: _CustomLeftBannerClipper(),
            child: _buildBannerContent(context),
          ),
        );
    }
  }

  Stack _buildBannerContent(BuildContext context) {
    final bg = bannerColor ?? context.colorScheme.primary;
    final fg = labelColor ?? Colors.white;
    final onRight = _onRight(context);
    return Stack(
      children: [
        Container(
          color: bg,
          height: bannerWidth,
          width: bannerWidth,
          child: Transform.rotate(
            angle: onRight ? 0.72 : -0.72,
            child: Align(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  label!,
                  style: context.textTheme.bodySmall.copyWith(color: fg),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -10.5,
          left: onRight ? null : 10.0,
          right: onRight ? 10.0 : null,
          child: Transform.rotate(
            angle: onRight ? -2.4 : -2.25,
            child: Container(height: 20, width: 20, color: bg.darken(0.2)),
          ),
        ),
        Positioned(
          top: 22,
          right: onRight ? null : -9.5,
          left: onRight ? -9.5 : null,
          child: Transform.rotate(
            angle: 2.35,
            child: Container(height: 20, width: 20, color: bg.darken(0.2)),
          ),
        ),
      ],
    );
  }
}

class _CustomLeftBannerClipper extends CustomClipper<Path> {
  _CustomLeftBannerClipper();

  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..moveTo(size.width - 13, 0)
      ..lineTo(0, size.height - 25)
      ..lineTo(6, size.height - 3)
      ..lineTo(20, size.height)
      ..lineTo(20, size.height - 12)
      ..lineTo(size.width - 7, 25)
      ..lineTo(size.width, 25)
      ..lineTo(size.width, 19)
      ..lineTo(size.width - 22.3, 8)
      ..lineTo(size.width - 13, 0)
      ..lineTo(0, 0)
      ..close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => oldClipper != this;
}

class _CustomRightBannerClipper extends CustomClipper<Path> {
  _CustomRightBannerClipper();

  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..moveTo(13, 0)
      ..lineTo(size.width, size.height - 25)
      ..lineTo(size.width - 6, size.height - 3)
      ..lineTo(size.width - 20, size.height)
      ..lineTo(size.width - 20, size.height - 12)
      ..lineTo(7, 25)
      ..lineTo(0, 25)
      ..lineTo(0, 19)
      ..lineTo(22.3, 8)
      ..lineTo(13, 0)
      ..lineTo(0, 0)
      ..close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => oldClipper != this;
}
