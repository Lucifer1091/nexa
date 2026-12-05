/// An image of a gallery together with its position and hero animation tag.
class MyImageModel {
  /// Creates a [MyImageModel].
  MyImageModel({
    required this.heroTag,
    required this.source,
    required this.index,
  });

  /// The position of the image in the gallery list.
  final int index;

  /// The tag used to match the image in a hero animation.
  final String heroTag;

  /// The image to show, in any form accepted by `MyImage.source`.
  final Object? source;
}
