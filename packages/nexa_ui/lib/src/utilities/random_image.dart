import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

enum ImageSet { any, set1, set2, set3, set4, set5 }

enum ImageType { png, gif, jpg, bmp, jpeg, ppm }

enum ImageBg { bg1, bgt2, any }

enum ImageColor {
  red,
  green,
  blue,
  yellow,
  orange,
  purple,
  pink,
  brown,
  grey,
  black,
  white,
}

class MyRandomImage {
  MyRandomImage._();

  /// Get a random image from Picsum with the specified dimensions.
  ///
  /// Returns a URL string pointing to a random image on Picsum with the given [width] and [height].
  ///
  /// Example:
  /// ```dart
  /// // Get a random image URL with default dimensions (200x200).
  /// String imageUrl = RandomImage.picsumImage();
  ///
  /// // Get a random image URL with custom dimensions (300x400).
  /// String customImageUrl = RandomImage.picsumImage(300, 400);
  /// ```
  static String picsumImage([int width = 200, int height = 200]) {
    return 'https://picsum.photos/$width/$height';
  }

  /// Generates a random image URL from robohash with the specified dimensions and category filter.
  /// https://robohash.org/
  ///
  /// The [size] parameter specify the dimensions of the image.
  /// The [category] parameter specifies the category of the image.
  ///
  /// Returns a string representing the URL of the random image.
  static String randomImage({
    String slug = 'my',
    Size size = const Size(300, 300),
    ImageSet set = ImageSet.any,
    ImageBg bg = ImageBg.any,
    ImageType imageType = ImageType.png,
    String category = 'photo',
    ImageColor? color,
  }) {
    final imageColor = color != null ? '&color=${color.name}' : '';
    final data =
        'https://robohash.org/$slug.${imageType.name}?size=${size.width.toInt()}x${size.height.toInt()}&set=${set.name}&bgset=${bg.name}$imageColor';
    return data;
  }

  /// Generates a random image URL from dummy image with the specified dimensions .
  /// The [size] parameter specify the dimensions of the image.
  /// Returns a string representing the URL of the random image.
  static String dummyImage({
    String? text,
    Size size = const Size(300, 300),
    ImageType imageType = ImageType.png,
    Color bgColor = Colors.grey,
    Color fgColor = Colors.black,
  }) {
    final imageSize = '${size.width.toInt()}x${size.height.toInt()}';
    final imageText = text ?? imageSize;
    final data =
        'https://dummyimage.com/$imageSize.${imageType.name}/${bgColor.toHex(leadingHashSign: false)}/${fgColor.toHex(leadingHashSign: false)}&text=$imageText';
    return data;
  }
}
