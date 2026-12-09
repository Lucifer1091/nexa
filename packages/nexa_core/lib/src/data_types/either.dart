import 'dart:async';

/// Map [error] and [stackTrace] to a [T] value.
typedef ErrorMapper<T> = T Function(Object error, StackTrace stackTrace);

/// Represents a value of one of two possible types.
/// Instances of [Either] are either an instance of [Left] or [Right].
///
/// By convention:
/// - [Left] is used for failures/errors.
/// - [Right] is used for successes/values.
///
/// [Either] is sealed, so a `switch` can match on it exhaustively:
/// ```dart
/// final message = switch (result) {
///   Left(:final value) => 'failed: $value',
///   Right(:final value) => 'got $value',
/// };
/// ```
sealed class Either<L, R> {
  const Either();

  /// Create a [Left].
  const factory Either.left(L left) = Left;

  /// Create a [Right].
  const factory Either.right(R right) = Right;

  /// Evaluates [block] and wraps the result in a [Right].
  ///
  /// If [block] throws, [error] is called with the thrown object and its stack
  /// trace, and its value is wrapped in a [Left].
  ///
  /// Everything thrown is caught, including [Error]s such as a [StateError] or
  /// [TypeError] that usually point to a bug. Use [Either.tryCatch] to catch
  /// only one type and let everything else propagate.
  ///
  /// Example:
  /// ```dart
  /// final a = Either<Object, int>.catchError(
  ///   (e, s) => e,
  ///   () => throw Exception('boom'),
  /// ); // Left(Exception('boom'))
  ///
  /// final b = Either<Object, String>.catchError(
  ///   (e, s) => e,
  ///   () => 'ok',
  /// ); // Right('ok')
  /// ```
  factory Either.catchError(ErrorMapper<L> error, R Function() block) {
    try {
      return Right(block());
    } catch (e, s) {
      return Left(error(e, s));
    }
  }

  /// If calling [predicate] with [r] returns `true`, returns `Right(r)`.
  /// Otherwise returns [Left] containing the result of [onFalse].
  ///
  /// Example:
  /// ```dart
  /// final a = Either<String, int>.fromPredicate(10, (v) => v > 0, (_) => 'bad');
  /// final b = Either<String, int>.fromPredicate(-1, (v) => v > 0, (_) => 'bad');
  /// // a = Right(10), b = Left('bad')
  /// ```
  factory Either.fromPredicate(
    R r,
    bool Function(R r) predicate,
    L Function(R r) onFalse,
  ) => predicate(r) ? Right(r) : Left(onFalse(r));

  /// Returns a [Right] if [value] is not `null`,
  /// otherwise returns a [Left] created by [onNull].
  ///
  /// Example:
  /// ```dart
  /// final a = Either.fromNullable<String, int>(
  ///   null,
  ///   onNull: () => 'value is null',
  /// ); // Left('value is null')
  ///
  /// final b = Either.fromNullable<String, int>(
  ///   42,
  ///   onNull: () => 'value is null',
  /// ); // Right(42)
  /// ```
  static Either<L, R> fromNullable<L, R extends Object>(
    R? value, {
    required L Function() onNull,
  }) => value == null ? Left(onNull()) : Right(value);

  /// Constructs a new [Either] from a function that might throw [Err].
  ///
  /// Only an [Err] is caught and mapped through [onError]; anything else
  /// propagates. The stack trace is not passed on, use [Either.catchError] when
  /// you need it.
  ///
  /// Example:
  /// ```dart
  /// final parsed = Either.tryCatch<FormatException, int, FormatException>(
  ///   (e) => e,
  ///   () => int.parse('x'),
  /// ); // Left(FormatException(...))
  /// ```
  static Either<L, R> tryCatch<L, R, Err extends Object>(
    L Function(Err err) onError,
    R Function() fnR,
  ) {
    try {
      return Right(fnR());
    } on Err catch (e) {
      return Left(onError(e));
    }
  }

  /// Returns `true` when this value is [Left].
  bool get isLeft => this is Left<L, R>;

  /// Returns `true` when this value is [Right].
  bool get isRight => this is Right<L, R>;

  /// Returns the [Left] value.
  ///
  /// Throws a [StateError] when this is a [Right]; check [isLeft] first.
  L get left => switch (this) {
    Left(:final value) => value,
    Right() => throw StateError('Called left on a Right. Check isLeft first.'),
  };

  /// Returns the [Right] value.
  ///
  /// Throws a [StateError] when this is a [Left]; check [isRight] first.
  R get right => switch (this) {
    Left() => throw StateError('Called right on a Left. Check isRight first.'),
    Right(:final value) => value,
  };

  /// Folds [Left] and [Right] into a value of one type.
  T fold<T>(T Function(L left) fnL, T Function(R right) fnR) => switch (this) {
    Left(:final value) => fnL(value),
    Right(:final value) => fnR(value),
  };

  /// Maps both sides into a new [Either]: [fnL] for a [Left], [fnR] for a
  /// [Right].
  Either<TL, TR> bimap<TL, TR>(
    TL Function(L left) fnL,
    TR Function(R right) fnR,
  ) => switch (this) {
    Left(:final value) => Left(fnL(value)),
    Right(:final value) => Right(fnR(value)),
  };

  /// Maps [Right] value.
  Either<L, TR> map<TR>(TR Function(R right) fnR) => switch (this) {
    Left(:final value) => Left(value),
    Right(:final value) => Right(fnR(value)),
  };

  /// Maps [Left] value.
  Either<TL, R> mapLeft<TL>(TL Function(L left) fnL) => switch (this) {
    Left(:final value) => Left(fnL(value)),
    Right(:final value) => Right(value),
  };

  /// Flat-maps [Right] into another [Either].
  Either<L, TR> then<TR>(Either<L, TR> Function(R right) fnR) => switch (this) {
    Left(:final value) => Left(value),
    Right(:final value) => fnR(value),
  };

  /// Flat-maps [Left] into another [Either].
  ///
  /// Use it to recover from a failure, for example by trying a fallback that
  /// returns an [Either] itself.
  Either<TL, R> thenLeft<TL>(Either<TL, R> Function(L left) fnL) =>
      switch (this) {
        Left(:final value) => fnL(value),
        Right(:final value) => Right(value),
      };

  /// Async map of [Right] value.
  Future<Either<L, TR>> mapAsync<TR>(
    FutureOr<TR> Function(R right) fnR,
  ) async => switch (this) {
    Left(:final value) => Left(value),
    Right(:final value) => Right(await fnR(value)),
  };

  /// Async map of [Left] value.
  Future<Either<TL, R>> mapLeftAsync<TL>(
    FutureOr<TL> Function(L left) fnL,
  ) async => switch (this) {
    Left(:final value) => Left(await fnL(value)),
    Right(:final value) => Right(value),
  };

  /// Async flat-map of [Right] into another [Either].
  Future<Either<L, TR>> thenAsync<TR>(
    FutureOr<Either<L, TR>> Function(R right) fnR,
  ) async => switch (this) {
    Left(:final value) => Left(value),
    Right(:final value) => await fnR(value),
  };

  /// Async flat-map of [Left] into another [Either].
  Future<Either<TL, R>> thenLeftAsync<TL>(
    FutureOr<Either<TL, R>> Function(L left) fnL,
  ) async => switch (this) {
    Left(:final value) => await fnL(value),
    Right(:final value) => Right(value),
  };

  /// Swaps [Left] and [Right].
  Either<R, L> swap() => switch (this) {
    Left(:final value) => Right(value),
    Right(:final value) => Left(value),
  };

  /// Returns `false` for [Left], otherwise evaluates [predicate] for [Right].
  ///
  /// Example:
  /// ```dart
  /// Right<int, int>(12).exists((v) => v > 10); // Result: true
  /// Right<int, int>(7).exists((v) => v > 10);  // Result: false
  /// Left<int, int>(12).exists((v) => v > 10);  // Result: false
  /// ```
  bool exists(bool Function(R value) predicate) => switch (this) {
    Left() => false,
    Right(:final value) => predicate(value),
  };

  /// Returns the [Right] value, or the result of [orElse] called with the
  /// [Left] value.
  ///
  /// Example:
  /// ```dart
  /// Right<int, int>(12).getOrElse((left) => 17);     // Result: 12
  /// Left<int, int>(12).getOrElse((left) => left + 5); // Result: 17
  /// ```
  R getOrElse(R Function(L left) orElse) => switch (this) {
    Left(:final value) => orElse(value),
    Right(:final value) => value,
  };

  /// Returns the [Right] value, or `null` for a [Left].
  ///
  /// Example:
  /// ```dart
  /// Right<int, int>(12).orNull(); // Result: 12
  /// Left<int, int>(12).orNull();  // Result: null
  /// ```
  R? orNull() => switch (this) {
    Left() => null,
    Right(:final value) => value,
  };
}

/// The failure branch of [Either].
final class Left<L, R> extends Either<L, R> {
  /// Creates a [Left] holding [value].
  const Left(this.value);

  /// The failure value held by this [Left].
  final L value;

  @override
  bool operator ==(Object other) => other is Left && other.value == value;

  @override
  int get hashCode => Object.hash(Left, value);

  @override
  String toString() => 'Left($value)';
}

/// The success branch of [Either].
final class Right<L, R> extends Either<L, R> {
  /// Creates a [Right] holding [value].
  const Right(this.value);

  /// The success value held by this [Right].
  final R value;

  @override
  bool operator ==(Object other) => other is Right && other.value == value;

  @override
  int get hashCode => Object.hash(Right, value);

  @override
  String toString() => 'Right($value)';
}

/// Converts [Either] values into [Future]s.
extension AsFutureEitherExtension<L extends Object, R> on Either<L, R> {
  /// Convert this [Either] to a [Future].
  ///
  /// If this is `Right`, the returned future completes with that value.
  /// If this is `Left`, the returned future completes with that value as error.
  ///
  /// Example:
  /// ```dart
  /// final value = await Either<String, int>.right(10).toFuture(); // 10
  /// ```
  Future<R> toFuture() => fold(Future.error, Future.value);
}

/// Async combinators for [Future] values that resolve to [Either].
///
/// These methods let you work with `Future<Either<L, R>>` without repeatedly
/// writing nested `then(... fold(...))` chains.
extension FutureEither<L, R> on Future<Either<L, R>> {
  /// Resolves to `true` when the underlying [Either] is `Left`.
  Future<bool> get isLeft => then((either) => either.isLeft);

  /// Resolves to `true` when the underlying [Either] is `Right`.
  Future<bool> get isRight => then((either) => either.isRight);

  /// Maps both sides of the resolved [Either].
  ///
  /// Equivalent to calling `either.bimap(fnL, fnR)` after awaiting.
  Future<Either<TL, TR>> bimap<TL, TR>(
    TL Function(L left) fnL,
    TR Function(R right) fnR,
  ) => then((either) => either.bimap(fnL, fnR));

  /// Maps only the right value, keeping the left type unchanged.
  Future<Either<L, TR>> mapRight<TR>(FutureOr<TR> Function(R right) fnR) =>
      then((either) => either.mapAsync(fnR));

  /// Maps only the left value, keeping the right type unchanged.
  Future<Either<TL, R>> mapLeft<TL>(FutureOr<TL> Function(L left) fnL) =>
      then((either) => either.mapLeftAsync(fnL));

  /// Flat-maps the right value into another [Either] asynchronously.
  Future<Either<L, TR>> thenRight<TR>(
    FutureOr<Either<L, TR>> Function(R right) fnR,
  ) => then((either) => either.thenAsync(fnR));

  /// Flat-maps the left value into another [Either] asynchronously.
  Future<Either<TL, R>> thenLeft<TL>(
    FutureOr<Either<TL, R>> Function(L left) fnL,
  ) => then((either) => either.thenLeftAsync(fnL));

  /// Folds the resolved [Either] into a single value.
  ///
  /// Example:
  /// ```dart
  /// final message = await Future.value(Either<String, int>.right(7)).fold(
  ///   (left) => 'error: $left',
  ///   (right) => 'ok: $right',
  /// );
  /// ```
  Future<T> fold<T>(
    FutureOr<T> Function(L left) fnL,
    FutureOr<T> Function(R right) fnR,
  ) {
    return then((either) => either.fold(fnL, fnR));
  }

  /// Swaps the left and right side of the resolved [Either].
  Future<Either<R, L>> swap() => then((either) => either.swap());
}
