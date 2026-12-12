import 'operators.dart';

/// Checks on nullable numbers. Every check is `false` for `null`.
extension MyNumValidators on num? {
  /// `true` when this value is `null`.
  bool get isNull => this == null;

  /// `true` when this value is not `null`.
  bool get isNotNull => this != null;

  /// `true` for a whole number divisible by 2. `2.5` is neither even nor odd.
  bool get isEven => isWhole && this! % 2 == 0;

  /// `true` for a whole number not divisible by 2. `2.5` is neither even nor
  /// odd.
  bool get isOdd => isWhole && this! % 2 != 0;

  /// `true` when this value is greater than zero.
  bool get isPositive => isNotNull && this! > 0;

  /// `true` when this value is less than zero.
  bool get isNegative => isNotNull && this! < 0;

  /// `true` when this value has no fractional part, such as `3` or `3.0`.
  ///
  /// `false` for `null`, `NaN` and infinity.
  bool get isWhole => isNotNull && this!.isFinite && this!.truncate() == this;

  /// `true` when this value is zero.
  bool get isZero => isNotNull && this! == 0;

  /// `true` when this value is a [double].
  ///
  /// On the web every number is a JavaScript number, so `1.isDouble` is also
  /// `true` there.
  bool get isDouble => this is double;

  /// `true` when this value is between [min] and [max].
  ///
  /// Both bounds are included when [inclusive] is `true` and both are left
  /// out when it is `false`.
  ///
  /// ```dart
  /// 5.between(1, 5); // true
  /// 5.between(1, 5, inclusive: false); // false
  /// 1.between(1, 5, inclusive: false); // false
  /// ```
  bool between(num min, num max, {bool inclusive = true}) {
    assert(
      min <= max,
      'Invalid bounds: $min and $max, min cannot be greater than max',
    );
    if (isNull) return false;
    final value = this!;
    return inclusive
        ? min <= value && value <= max
        : min < value && value < max;
  }

  /// `true` when this value is not [between] [min] and [max].
  ///
  /// With [inclusive] `true`, the bounds count as inside; with `false`, they
  /// count as outside.
  ///
  /// ```dart
  /// 0.outside(1, 5); // true
  /// 1.outside(1, 5); // false
  /// 1.outside(1, 5, inclusive: false); // true
  /// ```
  bool outside(num min, num max, {bool inclusive = true}) =>
      isNotNull && !between(min, max, inclusive: inclusive);

  /// `true` when this value is within [precision] of [other].
  bool isCloseTo(double other, {double precision = 1.0e-8}) =>
      isNotNull && (this! - other).abs() <= precision;

  /// `true` when this value, as a year, is a leap year.
  ///
  /// ```dart
  /// 2024.isLeapYear; // true
  /// 1900.isLeapYear; // false
  /// ```
  bool get isLeapYear {
    if (!isWhole) return false;
    final year = this!.toInt();
    if (year <= 0) return false;
    return (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
  }

  /// `true` when this value is divisible by [divider].
  ///
  /// Throws an [ArgumentError] when [divider] is `0`.
  bool isDivisibleBy(int divider) {
    if (divider == 0) {
      throw ArgumentError.value(divider, 'divider', 'cannot be zero');
    }
    if (isNull) return false;
    return this! % divider == 0;
  }

  /// `true` when this value is divisible by every one of [dividers].
  ///
  /// Throws an [ArgumentError] when [dividers] contains `0`.
  bool isDivisibleByAll(List<int> dividers) {
    if (dividers.contains(0)) {
      throw ArgumentError.value(dividers, 'dividers', 'cannot contain zero');
    }
    if (isNull) return false;
    return dividers.every((divider) => this! % divider == 0);
  }

  /// `true` for a whole prime number. Fractions such as `7.5` are not prime.
  ///
  /// ```dart
  /// 7.isPrime(); // true
  /// ```
  bool isPrime() {
    if (!isWhole) return false;
    final value = this!.toInt();
    if (value <= 1) return false;
    for (var i = 2; i * i <= value; i++) {
      if (value % i == 0) return false;
    }
    return true;
  }

  /// `true` when this value is the square of a whole number.
  ///
  /// ```dart
  /// 49.isPerfectSquare(); // true
  /// 4.7.isPerfectSquare(); // false
  /// ```
  bool isPerfectSquare() => isWhole && MyNumbers.isPerfectSquare(this!.toInt());

  /// `true` when this value is the cube of a whole number, including negative
  /// cubes such as `-8`.
  bool isPerfectCube() {
    if (!isWhole) return false;
    final n = this!.toInt().abs();
    var root = 0;
    while (root * root * root < n) {
      root++;
    }
    return root * root * root == n;
  }

  /// `true` when this value is a Fibonacci number.
  ///
  /// ```dart
  /// 21.isFibonacci(); // true
  /// ```
  bool isFibonacci() {
    if (!isWhole) return false;
    final value = this!.toInt();
    if (value < 0) return false;
    final square = 5 * value * value;
    return MyNumbers.isPerfectSquare(square + 4) ||
        MyNumbers.isPerfectSquare(square - 4);
  }

  /// `true` when this value is a whole power of [base], including `1`
  /// (`base⁰`).
  ///
  /// Throws an [ArgumentError] when [base] is less than 2.
  ///
  /// ```dart
  /// 8.isPowerOf(2); // true
  /// 8.5.isPowerOf(2); // false
  /// ```
  bool isPowerOf(int base) {
    if (base <= 1) {
      throw ArgumentError.value(base, 'base', 'must be greater than 1');
    }
    if (!isWhole) return false;
    var n = this!.toInt();
    if (n <= 0) return false;
    while (n % base == 0) {
      n ~/= base;
    }
    return n == 1;
  }
}
