import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  const Either<String, int> r = Right(12);
  const Either<String, int> l = Left('boom');

  group('constructors', () {
    test('top-level helpers and factories', () {
      expect(right<String, int>(1), const Right<String, int>(1));
      expect(left<String, int>('x'), const Left<String, int>('x'));
      expect(Either<String, int>.of(3), const Right<String, int>(3));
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

    test('tryExcept turns the error into the left value', () {
      final failed = Either.tryExcept<FormatException, int>(
        () => int.parse('x'),
      );
      expect(failed.isLeft, isTrue);
      expect(failed.left, isA<FormatException>());
      expect(
        Either.tryExcept<FormatException, int>(() => 1),
        const Right<FormatException, int>(1),
      );
    });

    test('condition and conditionLazy', () {
      expect(Either.condition(true, 'l', 1), const Right<String, int>(1));
      expect(Either.condition(false, 'l', 1), const Left<String, int>('l'));

      var leftCalls = 0;
      var rightCalls = 0;
      final lazyRight = Either.conditionLazy<String, int>(
        true,
        () => '${++leftCalls}',
        () => ++rightCalls,
      );
      expect(lazyRight, const Right<String, int>(1));
      expect(leftCalls, 0);

      final lazyLeft = Either.conditionLazy<String, int>(
        false,
        () => 'l${++leftCalls}',
        () => ++rightCalls,
      );
      expect(lazyLeft, const Left<String, int>('l1'));
      expect(rightCalls, 1);
    });
  });

  group('accessors', () {
    test('isLeft / isRight / left / right', () {
      expect(r.isRight, isTrue);
      expect(r.isLeft, isFalse);
      expect(r.right, 12);
      expect(() => r.left, throwsException);
      expect(l.isLeft, isTrue);
      expect(l.left, 'boom');
      expect(() => l.right, throwsException);
    });

    test('orNull, getOrElse, getOrHandle', () {
      expect(r.orNull(), 12);
      expect(l.orNull(), isNull);
      expect(r.getOrElse(() => 17), 12);
      expect(l.getOrElse(() => 17), 17);
      expect(r.getOrHandle((v) => v.length), 12);
      expect(l.getOrHandle((v) => v.length), 4);
    });

    test('exists and all', () {
      expect(r.exists((v) => v > 10), isTrue);
      expect(r.exists((v) => v < 10), isFalse);
      expect(l.exists((v) => true), isFalse);
      expect(r.all((v) => v > 10), isTrue);
      expect(r.all((v) => v < 10), isFalse);
      expect(l.all((v) => false), isTrue);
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
      expect(const Right<String, int>(5).hashCode, 5.hashCode);
    });
  });

  group('transformations', () {
    test('either maps the present side', () {
      expect(
        r.either((a) => a.length, (b) => '$b'),
        const Right<int, String>('12'),
      );
      expect(
        l.either((a) => a.length, (b) => '$b'),
        const Left<int, String>(4),
      );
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

    test('alt, extend, orElse', () {
      expect(r.alt(() => const Right(0)), r);
      expect(l.alt(() => const Right(0)), const Right<String, int>(0));
      expect(r.extend((e) => e.isRight), const Right<String, bool>(true));
      expect(l.extend((e) => e.isRight), const Left<String, bool>('boom'));
      expect(
        r.orElse((v) => Left<int, int>(v.length)),
        const Right<int, int>(12),
      );
      expect(
        l.orElse((v) => Left<int, int>(v.length)),
        const Left<int, int>(4),
      );
    });

    test('when passes the branch itself', () {
      expect(r.when((left) => left.value, (right) => '${right.value}'), '12');
      expect(l.when((left) => left.value, (right) => '${right.value}'), 'boom');
    });

    test('handleErrorWith / handleError', () {
      const Either<int, int> r12 = Right(12);
      const Either<int, int> l12 = Left(12);
      expect(
        r12.handleErrorWith((v) => (v + 1).right<String>()),
        const Right<String, int>(12),
      );
      expect(
        l12.handleErrorWith((v) => (v + 1).right<String>()),
        const Right<String, int>(13),
      );
      expect(
        l12.handleErrorWith((v) => (v + 1).toString().left<int>()),
        const Left<String, int>('13'),
      );
      expect(l12.handleError((v) => v * 2), const Right<int, int>(24));
      expect(r12.handleError((v) => v * 2), r12);
    });

    test('redeem / redeemWith', () {
      expect(
        l.redeem(leftOperation: (v) => v.length, rightOperation: (v) => v * 2),
        const Right<String, int>(4),
      );
      expect(
        r.redeem(leftOperation: (v) => v.length, rightOperation: (v) => v * 2),
        const Right<String, int>(24),
      );
      expect(
        l.redeemWith<bool, int>(
          leftOperation: (v) => const Left(false),
          rightOperation: (v) => Right(v),
        ),
        const Left<bool, int>(false),
      );
      expect(
        r.redeemWith<bool, int>(
          leftOperation: (v) => const Left(false),
          rightOperation: (v) => Right(v + 1),
        ),
        const Right<bool, int>(13),
      );
    });
  });

  group('extensions', () {
    test('left() / right() on any value', () {
      expect(1.left<String>(), const Left<int, String>(1));
      expect('a'.right<int>(), const Right<int, String>('a'));
    });

    test('toFuture', () async {
      expect(await const Right<String, int>(10).toFuture(), 10);
      await expectLater(
        const Left<String, int>('err').toFuture(),
        throwsA('err'),
      );
    });

    test('Future<Either> combinators', () async {
      Future<Either<String, int>> fr() async => r;
      Future<Either<String, int>> fl() async => l;

      expect(await fr().isRight, isTrue);
      expect(await fl().isLeft, isTrue);
      expect(
        await fr().either((a) => a.length, (b) => b + 1),
        const Right<int, int>(13),
      );
      expect(
        await fr().mapRight((v) async => v * 2),
        const Right<String, int>(24),
      );
      expect(
        await fl().mapLeft((v) async => v.length),
        const Left<int, int>(4),
      );
      expect(
        await fr().thenRight((v) async => Left<String, int>('$v')),
        const Left<String, int>('12'),
      );
      expect(
        await fl().thenLeft((v) async => Right<int, int>(v.length)),
        const Right<int, int>(4),
      );
      expect(
        await fl().fold((a) => 'error: $a', (b) => 'ok: $b'),
        'error: boom',
      );
      expect(await fr().swap(), const Left<int, String>(12));
    });
  });
}
