import 'package:material_ui/material_ui.dart';

/// Gives [child] a tap area of at least [kMinInteractiveDimension] square,
/// centering it without changing its size.
///
/// Internal to the swiper arrows; not exported.
class SwiperTapTarget extends StatelessWidget {
  /// Creates a [SwiperTapTarget] around [child].
  const SwiperTapTarget({required this.child, super.key});

  /// The visible content of the tap target.
  final Widget child;

  @override
  Widget build(BuildContext context) {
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
