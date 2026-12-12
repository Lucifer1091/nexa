import 'dart:math' as math;

import './converters.dart';

/// Arithmetic helpers for nullable numbers. `null` counts as `0`.
extension MyNumOperators on num? {
  /// Divides this value by [b], with set results for division by zero.
  ///
  /// See [MyNumbers.safeDivide].
  ///
  /// ```dart
  /// 10.safeDivide(0, whenDivByZero: -1); // -1.0
  /// ```
  double safeDivide(
    num b, {
    num whenBothZero = 0,
    num whenDivByZero = double.infinity,
    bool returnNaNOnDivByZero = false,
  }) => MyNumbers.safeDivide(
    getOr(),
    b,
    whenDivByZero: whenDivByZero,
    whenBothZero: whenBothZero,
    returnNaNOnDivByZero: returnNaNOnDivByZero,
  );

  /// Rounds this value to the nearest multiple of [multiple].
  ///
  /// Throws an [ArgumentError] when [multiple] is `0`.
  ///
  /// ```dart
  /// 17.roundToNearestMultiple(5); // 15
  /// ```
  num roundToNearestMultiple(double multiple) {
    if (multiple == 0) {
      throw ArgumentError.value(multiple, 'multiple', 'cannot be zero');
    }
    return (getOr() / multiple).round() * multiple;
  }

  /// Rounds this value up to a multiple of [multiple].
  ///
  /// Throws an [ArgumentError] when [multiple] is `0`.
  num roundUpToMultiple(double multiple) {
    if (multiple == 0) {
      throw ArgumentError.value(multiple, 'multiple', 'cannot be zero');
    }
    return (getOr() / multiple).ceil() * multiple;
  }

  /// Rounds this value down to a multiple of [multiple].
  ///
  /// Throws an [ArgumentError] when [multiple] is `0`.
  num roundDownToMultiple(double multiple) {
    if (multiple == 0) {
      throw ArgumentError.value(multiple, 'multiple', 'cannot be zero');
    }
    return (getOr() / multiple).floor() * multiple;
  }

  /// The prime factors of this value's whole part, ignoring the sign, in
  /// ascending order.
  ///
  /// Returns an empty list for `-1` to `1`, `null`, `NaN` and infinity.
  ///
  /// ```dart
  /// 12.primeFactors(); // [2, 2, 3]
  /// (-12).primeFactors(); // [2, 2, 3]
  /// ```
  List<int> primeFactors() {
    var n = toInt().abs();
    final factors = <int>[];
    for (var i = 2; i * i <= n; i++) {
      while (n % i == 0) {
        factors.add(i);
        n ~/= i;
      }
    }
    if (n > 1) factors.add(n);
    return factors;
  }

  /// The factorial of this value's whole part.
  ///
  /// Throws an [ArgumentError] for negative values, and above `20`, whose
  /// factorial does not fit in an `int`.
  ///
  /// ```dart
  /// 5.factorial(); // 120
  /// ```
  int factorial() {
    final value = toInt();
    if (value < 0 || value > 20) {
      throw ArgumentError.value(value, 'value', 'must be between 0 and 20');
    }
    var result = 1;
    for (var i = 2; i <= value; i++) {
      result *= i;
    }
    return result;
  }

  /// The greatest common divisor of this value's whole part and [other].
  ///
  /// ```dart
  /// 12.gcd(18); // 6
  /// ```
  int gcd(int other) => MyNumbers.gcd(toInt(), other);

  /// The least common multiple of this value's whole part and [other], or `0`
  /// when either is `0`.
  ///
  /// ```dart
  /// 4.lcm(6); // 12
  /// ```
  int lcm(int other) {
    final a = toInt();
    if (a == 0 || other == 0) return 0;
    return (a ~/ MyNumbers.gcd(a, other) * other).abs();
  }

  /// Where this value sits in the range [min]–[max], as `0` at [min] and `1`
  /// at [max].
  ///
  /// Values outside the range give results outside `0`–`1`. Throws an
  /// [ArgumentError] when [min] equals [max].
  ///
  /// ```dart
  /// 15.scaleBetween(10, 20); // 0.5
  /// ```
  num scaleBetween(num min, num max) {
    if (min == max) throw ArgumentError('Min and max cannot be the same.');
    return (getOr() - min) / (max - min);
  }
}

/// Numeric helpers that are not tied to a receiver.
abstract final class MyNumbers {
  /// Divides [a] by [b], with set results for division by zero.
  ///
  /// - Returns [whenBothZero] when both are zero.
  /// - Returns [whenDivByZero] when only [b] is zero, or `NaN` when
  ///   [returnNaNOnDivByZero] is `true`.
  /// - Otherwise returns `a / b`.
  ///
  /// ```dart
  /// MyNumbers.safeDivide(0, 0); // 0.0
  /// MyNumbers.safeDivide(10, 0); // Infinity
  /// MyNumbers.safeDivide(10, 0, whenDivByZero: -1); // -1.0
  /// MyNumbers.safeDivide(10, 2); // 5.0
  /// ```
  static double safeDivide(
    num a,
    num b, {
    num whenBothZero = 0,
    num whenDivByZero = double.infinity,
    bool returnNaNOnDivByZero = false,
  }) {
    if (a == 0 && b == 0) return whenBothZero.toDouble();
    if (b == 0) {
      return (returnNaNOnDivByZero ? double.nan : whenDivByZero).toDouble();
    }
    return a / b;
  }

  /// The greatest common divisor of [a] and [b], always zero or positive.
  ///
  /// ```dart
  /// MyNumbers.gcd(-12, 18); // 6
  /// ```
  static int gcd(int a, int b) {
    var x = a.abs();
    var y = b.abs();
    while (y != 0) {
      (x, y) = (y, x % y);
    }
    return x;
  }

  /// Whether [n] is the square of a whole number.
  ///
  /// ```dart
  /// MyNumbers.isPerfectSquare(49); // true
  /// ```
  static bool isPerfectSquare(int n) {
    if (n < 0) return false;
    final root = math.sqrt(n).round();
    return root * root == n;
  }
}
