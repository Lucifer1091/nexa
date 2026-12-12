/// Helpers for nullable booleans.
///
/// [not], [and], [or] and [xor] use three-valued (Kleene) logic, where `null`
/// means "unknown": a result is `null` only when the unknown value could
/// change it.
extension MyBoolHelpers on bool? {
  /// Returns this value, or [value] when `null`.
  ///
  /// ```dart
  /// final bool? remoteFlag = null;
  /// remoteFlag.getOr(true); // true
  /// ```
  bool getOr([bool value = false]) => this ?? value;

  /// Returns `1` for `true`, and `0` for `false` or `null`.
  ///
  /// ```dart
  /// true.toInt(); // 1
  /// ```
  int toInt() => this == true ? 1 : 0;

  /// Returns the opposite value, treating `null` as `false`.
  ///
  /// ```dart
  /// true.toggled; // false
  /// (null as bool?).toggled; // true
  /// ```
  bool get toggled => this != true;

  /// Returns the logical inverse, or `null` when this is `null`.
  ///
  /// ```dart
  /// true.not(); // false
  /// (null as bool?).not(); // null
  /// ```
  bool? not() => this == null ? null : !this!;

  /// Logical `AND`.
  ///
  /// `false` on either side gives `false`, even when the other is `null`.
  ///
  /// ```dart
  /// true.and(true); // true
  /// false.and(null); // false
  /// true.and(null); // null
  /// ```
  bool? and(bool? other) {
    if (this == false || other == false) return false;
    if (this == null || other == null) return null;
    return true;
  }

  /// Logical `OR`.
  ///
  /// `true` on either side gives `true`, even when the other is `null`.
  ///
  /// ```dart
  /// false.or(false); // false
  /// true.or(null); // true
  /// false.or(null); // null
  /// ```
  bool? or(bool? other) {
    if (this == true || other == true) return true;
    if (this == null || other == null) return null;
    return false;
  }

  /// Logical `XOR`, or `null` when either side is `null`.
  ///
  /// ```dart
  /// true.xor(false); // true
  /// true.xor(null); // null
  /// ```
  bool? xor(bool? other) {
    if (this == null || other == null) return null;
    return this != other;
  }
}
