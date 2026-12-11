/// Kotlin-style scope functions on any non-null value.
///
/// They are defined on non-null types, so results keep their types:
/// `5.let((it) => it * 2)` is an `int`. On a nullable value, use `?.`, which
/// skips the call and gives `null` when the value is `null`.
///
/// ```dart
/// String? name;
/// final length = name?.let((it) => it.length); // null
/// ```
extension MyScopeFunctions<T extends Object> on T {
  /// Calls [transform] with this value and returns its result.
  ///
  /// ```dart
  /// final label = 5.let((it) => 'Number $it'); // 'Number 5'
  /// ```
  R let<R>(R Function(T it) transform) => transform(this);

  /// Calls [action] with this value and returns this value, for side effects
  /// in the middle of a chain.
  ///
  /// ```dart
  /// final numbers = <int>[1, 2, 3].also((it) => it.add(4)); // [1, 2, 3, 4]
  /// ```
  T also(void Function(T it) action) {
    action(this);
    return this;
  }

  /// Returns this value when [test] is `true` for it, otherwise `null`.
  ///
  /// ```dart
  /// 5.takeIf((it) => it > 3); // 5
  /// 5.takeIf((it) => it > 6); // null
  /// ```
  T? takeIf(bool Function(T it) test) => test(this) ? this : null;

  /// Returns this value when [test] is `false` for it, otherwise `null`.
  ///
  /// ```dart
  /// 5.takeUnless((it) => it > 6); // 5
  /// 5.takeUnless((it) => it > 3); // null
  /// ```
  T? takeUnless(bool Function(T it) test) => test(this) ? null : this;
}
