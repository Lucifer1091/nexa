/// Combines predicates that take no arguments.
///
/// Each method returns a new function; nothing runs until it is called.
/// `and` and `or` short-circuit like `&&` and `||`.
///
/// ```dart
/// bool isSunny() => true;
/// bool isWeekend() => false;
///
/// final isGoodDay = isSunny.and(isWeekend);
/// isGoodDay(); // false
/// ```
extension MyPredicate on bool Function() {
  /// A function returning the opposite of this one.
  bool Function() get negate =>
      () => !this();

  /// A function returning `true` when both this and [other] do.
  bool Function() and(bool Function() other) =>
      () => this() && other();

  /// A function returning `true` when this or [other] does.
  bool Function() or(bool Function() other) =>
      () => this() || other();

  /// A function returning `true` when exactly one of this and [other] does.
  bool Function() xor(bool Function() other) =>
      () => this() ^ other();
}

/// Combines predicates that take one argument.
///
/// Each method returns a new function; nothing runs until it is called.
/// `and` and `or` short-circuit like `&&` and `||`.
///
/// ```dart
/// bool isEven(int n) => n.isEven;
/// bool isPositive(int n) => n > 0;
///
/// final isPositiveEven = isEven.and(isPositive);
/// isPositiveEven(4); // true
/// isPositiveEven(-4); // false
/// isEven.negate(3); // true
/// ```
extension MyUnaryPredicate<P> on bool Function(P) {
  /// A function returning the opposite of this one.
  bool Function(P) get negate =>
      (p) => !this(p);

  /// A function returning `true` when both this and [other] do.
  bool Function(P) and(bool Function(P) other) =>
      (p) => this(p) && other(p);

  /// A function returning `true` when this or [other] does.
  bool Function(P) or(bool Function(P) other) =>
      (p) => this(p) || other(p);

  /// A function returning `true` when exactly one of this and [other] does.
  bool Function(P) xor(bool Function(P) other) =>
      (p) => this(p) ^ other(p);

  /// Reuses this predicate on another type by first converting the argument
  /// with [map].
  ///
  /// ```dart
  /// bool isEven(int n) => n.isEven;
  /// final hasEvenLength = isEven.contramap<String>((s) => s.length);
  /// hasEvenLength('hello'); // false
  /// ```
  bool Function(A) contramap<A>(P Function(A a) map) =>
      (a) => this(map(a));
}
