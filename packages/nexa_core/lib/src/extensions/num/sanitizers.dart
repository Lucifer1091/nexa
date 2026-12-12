/// Digit helpers for nullable numbers.
extension MyNumSanitizers on num? {
  /// The sum of the decimal digits of this value, ignoring the sign and the
  /// decimal point. `0` for `null`.
  ///
  /// ```dart
  /// 1234.sumOfDigits(); // 10
  /// (-12.5).sumOfDigits(); // 8
  /// ```
  int sumOfDigits() {
    if (this == null) return 0;
    var sum = 0;
    for (final unit in this!.toString().codeUnits) {
      if (unit >= 0x30 && unit <= 0x39) sum += unit - 0x30;
    }
    return sum;
  }
}
