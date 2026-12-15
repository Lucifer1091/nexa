import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

/// The robohash image set, see [MyRandomImage.randomImage].
enum MyRandomImageSet {
  /// Any set.
  any,

  /// Robots.
  set1,

  /// Monsters.
  set2,

  /// Robot heads.
  set3,

  /// Cats.
  set4,

  /// Humans.
  set5,
}

/// The file type of a generated image URL.
enum MyRandomImageFormat {
  /// PNG image.
  png,

  /// GIF image.
  gif,

  /// JPG image.
  jpg,

  /// BMP image.
  bmp,

  /// JPEG image.
  jpeg,

  /// PPM image.
  ppm,
}

/// The robohash background set, see [MyRandomImage.randomImage].
enum MyRandomImageBackground {
  /// The first background set.
  bg1,

  /// Sent as the `bgset` value `bgt2`.
  bgt2,

  /// Any background set.
  any,
}

/// The color of a robohash image, see [MyRandomImage.randomImage].
enum MyRandomImageColor {
  /// Red.
  red,

  /// Green.
  green,

  /// Blue.
  blue,

  /// Yellow.
  yellow,

  /// Orange.
  orange,

  /// Purple.
  purple,

  /// Pink.
  pink,

  /// Brown.
  brown,

  /// Grey.
  grey,

  /// Black.
  black,

  /// White.
  white,
}

/// Builds URLs of random placeholder images from public image services.
abstract final class MyRandomImage {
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
    MyRandomImageSet set = MyRandomImageSet.any,
    MyRandomImageBackground bg = MyRandomImageBackground.any,
    MyRandomImageFormat imageType = MyRandomImageFormat.png,
    String category = 'photo',
    MyRandomImageColor? color,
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
    MyRandomImageFormat imageType = MyRandomImageFormat.png,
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
