import 'dart:math';

import 'converters.dart';
import 'validators.dart';

/// Ranges, loops and random values from nullable numbers.
extension MyNumHelpers on num? {
  /// The numbers from this value toward [end], leaving out [end].
  ///
  /// [step] is a size (its sign is ignored); the direction comes from
  /// whether [end] is above or below this value. Each value is
  /// `start + i * step`, rounded to the decimals of `start` and `step`, so
  /// decimal steps don't build up rounding errors. Throws an [ArgumentError]
  /// when [step] is `0`.
  ///
  /// ```dart
  /// 3.to(6); // (3, 4, 5)
  /// 8.to(3, step: 2); // (8, 6, 4)
  /// 0.to(1, step: 0.25); // (0, 0.25, 0.5, 0.75)
  /// 0.to(0.5, step: 0.1); // (0, 0.1, 0.2, 0.3, 0.4)
  /// ```
  Iterable<num> to(num end, {num? step}) sync* {
    if (isNull) return;
    final start = this!;
    final size = (step ?? 1).abs();
    if (size == 0) throw ArgumentError.value(step, 'step', 'cannot be zero');

    final stepSize = end >= start ? size : -size;
    final decimals = max(_decimalPlaces(start), _decimalPlaces(size));
    for (var i = 0; ; i++) {
      var value = start + i * stepSize;
      if (decimals > 0) value = double.parse(value.toStringAsFixed(decimals));
      if (stepSize > 0 ? value >= end : value <= end) return;
      yield value;
    }
  }

  /// The number of digits after the decimal point in [value]'s shortest
  /// form, or `0` for integers and exponent notation.
  static int _decimalPlaces(num value) {
    if (value is int) return 0;
    final text = value.toString();
    if (text.contains('e')) return 0;
    final dot = text.indexOf('.');
    if (dot == -1) return 0;
    final fraction = text.substring(dot + 1);
    return fraction == '0' ? 0 : fraction.length;
  }

  /// The whole numbers from this value to [n], including both ends, counting
  /// down when [n] is smaller.
  ///
  /// ```dart
  /// 1.rangeTo(4); // (1, 2, 3, 4)
  /// 3.rangeTo(1); // (3, 2, 1)
  /// ```
  Iterable<int> rangeTo(int n) {
    final value = toInt();
    final count = (n - value).abs() + 1;
    final direction = (n - value).sign;
    return Iterable.generate(count, (index) => value + index * direction);
  }

  /// Calls [action] this many times. Does nothing for zero, negative values
  /// and `null`.
  ///
  /// ```dart
  /// 3.times(() => print('hi'));
  /// ```
  void times(void Function() action) {
    for (var i = 0; i < toInt(); i++) {
      action();
    }
  }

  /// A list of this many values from [generator], called with each index
  /// from `0`, like [List.generate]. Empty for zero, negative values and
  /// `null`.
  ///
  /// ```dart
  /// 3.repeat((i) => i * 10); // [0, 10, 20]
  /// ```
  List<T> repeat<T>(T Function(int index) generator) =>
      List.generate(max(0, toInt()), generator);

  /// A list of this many random whole numbers from [min] up to, but not
  /// including, [max].
  ///
  /// Pass [random] for repeatable results. Empty for zero, negative values
  /// and `null`. Throws an [ArgumentError] when [min] is not below [max].
  ///
  /// ```dart
  /// 3.randomList(min: 1, max: 7, random: Random(42)); // three dice rolls
  /// ```
  List<int> randomList({int min = 0, int max = 100, Random? random}) {
    if (min >= max) {
      throw ArgumentError.value(max, 'max', 'max must be greater than min');
    }
    final count = toInt();
    if (count <= 0) return [];
    final generator = random ?? Random();
    return List.generate(count, (_) => generator.nextInt(max - min) + min);
  }

  /// Returns lorem-ipsum text with `toInt()` words.
  ///
  /// Returns empty string for `null` or non-positive values.
  String loremIpsum() {
    if (isNull) return '';
    final count = toInt();
    if (count <= 0) return '';

    final words = [
      'lorem',
      'ipsum',
      'dolor',
      'sit',
      'amet',
      'consectetur',
      'adipiscing',
      'elit',
      'sed',
      'do',
      'eiusmod',
      'tempor',
      'incididunt',
      'ut',
      'labore',
      'et',
      'dolore',
      'magna',
      'aliqua',
      'ut',
      'enim',
      'ad',
      'minim',
      'veniam',
      'quis',
      'nostrud',
      'exercitation',
      'ullamco',
      'laboris',
      'nisi',
      'ut',
      'aliquip',
      'ex',
      'ea',
      'commodo',
      'consequat',
      'duis',
      'aute',
      'irure',
      'dolor',
      'in',
      'reprehenderit',
      'in',
      'voluptate',
      'velit',
      'esse',
      'cillum',
      'dolore',
      'eu',
      'fugiat',
      'nulla',
      'pariatur',
      'excepteur',
      'sint',
      'occaecat',
      'cupidatat',
      'non',
      'proident',
      'sunt',
      'in',
      'culpa',
      'qui',
      'officia',
      'deserunt',
      'mollit',
      'anim',
      'id',
      'est',
      'laborum',
    ];

    final buffer = StringBuffer();

    for (var i = 0; i < count; i++) {
      buffer.write('${words[i % words.length]} ');
    }

    return buffer.toString().trimRight();
  }
}
