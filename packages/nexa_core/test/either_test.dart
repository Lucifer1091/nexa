import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  const Either<String, int> r = Right(12);
  const Either<String, int> l = Left('boom');

  group('constructors', () {
    test('factories', () {
      expect(const Either<String, int>.left('a').isLeft, isTrue);
      expect(const Either<String, int>.right(1).isRight, isTrue);
    });

    test('catchError wraps result or mapped error', () {
      final ok = Either<Object, String>.catchError((e, s) => e, () => 'ok');
      expect(ok, const Right<Object, String>('ok'));

      final failed = Either<String, int>.catchError(
        (e, s) => 'caught $e',
        () => throw StateError('bad'),
      );
      expect(failed.left, 'caught Bad state: bad');
    });

    test('fromPredicate', () {
      final a = Either<String, int>.fromPredicate(10, (v) => v > 0, (_) => 'b');
      final b = Either<String, int>.fromPredicate(
        -1,
        (v) => v > 0,
        (v) => '$v',
      );
      expect(a, const Right<String, int>(10));
      expect(b, const Left<String, int>('-1'));
    });

    test('fromNullable', () {
      expect(
        Either.fromNullable<String, int>(null, onNull: () => 'null'),
        const Left<String, int>('null'),
      );
      expect(
        Either.fromNullable<String, int>(42, onNull: () => 'null'),
        const Right<String, int>(42),
      );
    });

    test('tryCatch only catches the given error type', () {
      final ok = Either.tryCatch<String, int, FormatException>(
        (e) => e.message,
        () => int.parse('7'),
      );
      expect(ok, const Right<String, int>(7));

      final failed = Either.tryCatch<String, int, FormatException>(
        (e) => 'format',
        () => int.parse('x'),
      );
      expect(failed, const Left<String, int>('format'));

      expect(
        () => Either.tryCatch<String, int, FormatException>(
          (e) => 'format',
          () => throw StateError('other'),
        ),
        throwsStateError,
      );
    });

    test('tryCatch can keep the error itself as the left value', () {
      final failed = Either.tryCatch<FormatException, int, FormatException>(
        (e) => e,
        () => int.parse('x'),
      );
      expect(failed.left, isA<FormatException>());
    });
  });

  group('accessors', () {
    test('isLeft / isRight / left / right', () {
      expect(r.isRight, isTrue);
      expect(r.isLeft, isFalse);
      expect(r.right, 12);
      expect(() => r.left, throwsStateError);
      expect(l.isLeft, isTrue);
      expect(l.left, 'boom');
      expect(() => l.right, throwsStateError);
    });

    test('orNull and getOrElse', () {
      expect(r.orNull(), 12);
      expect(l.orNull(), isNull);
      expect(r.getOrElse((left) => left.length), 12);
      expect(l.getOrElse((left) => left.length), 4);
    });

    test('exists', () {
      expect(r.exists((v) => v > 10), isTrue);
      expect(r.exists((v) => v < 10), isFalse);
      expect(l.exists((v) => true), isFalse);
    });

    test('equality and hashCode', () {
      expect(const Right<String, int>(1), const Right<String, int>(1));
      expect(const Right<String, int>(1), isNot(const Right<String, int>(2)));
      expect(const Left<int, int>(1), isNot(const Right<int, int>(1)));
      expect(const Right<int, int>(1), isNot(const Left<int, int>(1)));
      expect(
        const Left<String, int>('a').hashCode,
        const Left<String, int>('a').hashCode,
      );
      expect(
        const Left<int, int>(1).hashCode,
        isNot(const Right<int, int>(1).hashCode),
      );
    });

    test('toString shows the side and value', () {
      expect(const Left<String, int>('bad').toString(), 'Left(bad)');
      expect(const Right<String, int>(10).toString(), 'Right(10)');
    });

    test('switch matches exhaustively on Left and Right', () {
      String describe(Either<String, int> e) => switch (e) {
        Left(:final value) => 'L$value',
        Right(:final value) => 'R$value',
      };
      expect(describe(r), 'R12');
      expect(describe(l), 'Lboom');
    });
  });

  group('async methods fail the Future instead of throwing', () {
    Never boom(Object _) => throw StateError('boom');

    test('mapAsync, thenAsync, mapLeftAsync, thenLeftAsync', () async {
      // Calling must not throw; the error arrives through the Future.
      final futures = [
        r.mapAsync<int>(boom),
        r.thenAsync<int>(boom),
        l.mapLeftAsync<int>(boom),
        l.thenLeftAsync<int>(boom),
      ];
      for (final future in futures) {
        await expectLater(future, throwsStateError);
      }
    });
  });

  group('transformations', () {
    test('bimap maps the present side', () {
      expect(
        r.bimap((a) => a.length, (b) => '$b'),
        const Right<int, String>('12'),
      );
      expect(l.bimap((a) => a.length, (b) => '$b'), const Left<int, String>(4));
    });

    test('then / thenLeft', () {
      expect(
        r.then((v) => Right<String, int>(v * 2)),
        const Right<String, int>(24),
      );
      expect(
        r.then((v) => const Left<String, int>('no')),
        const Left<String, int>('no'),
      );
      expect(l.then((v) => Right<String, int>(v * 2)), l);
      expect(
        l.thenLeft((v) => Left<int, int>(v.length)),
        const Left<int, int>(4),
      );
      expect(
        l.thenLeft((v) => const Right<int, int>(0)),
        const Right<int, int>(0),
      );
      expect(
        r.thenLeft((v) => Left<int, int>(v.length)),
        const Right<int, int>(12),
      );
    });

    test('map / mapLeft', () {
      expect(r.map((v) => v + 1), const Right<String, int>(13));
      expect(l.map((v) => v + 1), l);
      expect(
        l.mapLeft((v) => v.toUpperCase()),
        const Left<String, int>('BOOM'),
      );
      expect(r.mapLeft((v) => v.toUpperCase()), r);
    });

    test('async variants', () async {
      expect(
        await r.thenAsync((v) async => Right<String, int>(v + 1)),
        const Right<String, int>(13),
      );
      expect(await l.thenAsync((v) async => Right<String, int>(v + 1)), l);
      expect(
        await l.thenLeftAsync((v) async => Left<int, int>(v.length)),
        const Left<int, int>(4),
      );
      expect(
        await r.thenLeftAsync((v) async => Left<int, int>(v.length)),
        const Right<int, int>(12),
      );
      expect(
        await r.mapAsync((v) async => v * 3),
        const Right<String, int>(36),
      );
      expect(await l.mapAsync((v) async => v * 3), l);
      expect(
        await l.mapLeftAsync((v) async => '$v!'),
        const Left<String, int>('boom!'),
      );
      expect(await r.mapLeftAsync((v) async => '$v!'), r);
    });

    test('fold and swap', () {
      expect(r.fold((a) => 'L$a', (b) => 'R$b'), 'R12');
      expect(l.fold((a) => 'L$a', (b) => 'R$b'), 'Lboom');
      expect(r.swap(), const Left<int, String>(12));
      expect(l.swap(), const Right<int, String>('boom'));
    });
  });

  group('AsFutureEitherExtension.toFuture', () {
    test('Right completes with value', () async {
      expect(await Either<String, int>.right(10).toFuture(), 10);
    });

    test('Left completes with error', () async {
      await expectLater(
        Either<String, int>.left('boom').toFuture(),
        throwsA('boom'),
      );
    });
  });

  group('FutureEither', () {
    Future<Either<String, int>> right(int v) async => Right(v);
    Future<Either<String, int>> left(String v) async => Left(v);

    test('isLeft / isRight', () async {
      expect(await right(1).isRight, isTrue);
      expect(await right(1).isLeft, isFalse);
      expect(await left('e').isLeft, isTrue);
      expect(await left('e').isRight, isFalse);
    });

    test('bimap maps both sides', () async {
      final r = await right(2).bimap((l) => l.length, (r) => r * 10);
      expect(r.fold((l) => null, (r) => r), 20);
      final l = await left('abc').bimap((l) => l.length, (r) => r * 10);
      expect(l.fold((l) => l, (r) => null), 3);
    });

    test('mapRight / mapLeft', () async {
      final r = await right(2).mapRight((v) async => '$v!');
      expect(r.fold((l) => null, (r) => r), '2!');
      final untouched = await left('e').mapRight((v) => v + 1);
      expect(untouched.fold((l) => l, (r) => null), 'e');

      final l = await left('e').mapLeft((v) => v.toUpperCase());
      expect(l.fold((l) => l, (r) => null), 'E');
      final untouchedR = await right(5).mapLeft((v) => v.length);
      expect(untouchedR.fold((l) => null, (r) => r), 5);
    });

    test('thenRight / thenLeft', () async {
      final r = await right(2)
          .thenRight((v) async => Right<String, int>(v * 3));
      expect(r.fold((l) => null, (r) => r), 6);
      final failed = await right(2).thenRight((v) => Left<String, int>('nope'));
      expect(failed.fold((l) => l, (r) => null), 'nope');

      final recovered = await left('e')
          .thenLeft((v) => Right<int, int>(v.length));
      expect(recovered.fold((l) => null, (r) => r), 1);
    });

    test('fold and swap', () async {
      expect(await right(7).fold((l) => 'error: $l', (r) => 'ok: $r'), 'ok: 7');
      expect(
        await left('x').fold((l) => 'error: $l', (r) => 'ok: $r'),
        'error: x',
      );
      final swapped = await right(7).swap();
      expect(swapped.isLeft, isTrue);
      expect(swapped.fold((l) => l, (r) => null), 7);
    });
  });
}
