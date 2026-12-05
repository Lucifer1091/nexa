import 'dart:async';

import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

/// Hides the static type so the nullable scope functions are used.
T? nullable<T>(T? value) => value;

void main() {
  group('ToEitherObjectExtension', () {
    test('left and right wrap the value', () {
      final l = 1.left<String>();
      final r = 'ok'.right<int>();
      expect(l, isA<Left<int, String>>());
      expect(l.isLeft, isTrue);
      expect(r, isA<Right<int, String>>());
      expect(r.isRight, isTrue);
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

    test('either maps both sides', () async {
      final r = await right(2).either((l) => l.length, (r) => r * 10);
      expect(r.fold((l) => null, (r) => r), 20);
      final l = await left('abc').either((l) => l.length, (r) => r * 10);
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

  group('predicate extensions', () {
    bool yes() => true;
    bool no() => false;

    test('nullary', () {
      expect(yes.negate(), isFalse);
      expect(yes.and(no)(), isFalse);
      expect(yes.and(yes)(), isTrue);
      expect(yes.or(no)(), isTrue);
      expect(no.or(no)(), isFalse);
      expect(yes.xor(yes)(), isFalse);
      expect(yes.xor(no)(), isTrue);
    });

    test('nullary and/or short-circuit', () {
      var called = false;
      bool track() => called = true;
      no.and(track)();
      yes.or(track)();
      expect(called, isFalse);
    });

    test('unary', () {
      bool isEven(int v) => v.isEven;
      bool isNegative(int v) => v < 0;

      expect(isEven.negate(3), isTrue);
      expect(isEven.and(isNegative)(-4), isTrue);
      expect(isEven.and(isNegative)(4), isFalse);
      expect(isEven.or(isNegative)(-3), isTrue);
      expect(isEven.or(isNegative)(3), isFalse);
      expect(isEven.xor(isNegative)(4), isTrue);
      expect(isEven.xor(isNegative)(-3), isTrue);
      expect(isEven.xor(isNegative)(-4), isFalse);

      final isEvenLength = isEven.contramap<String>((s) => s.length);
      expect(isEvenLength('hello'), isFalse);
      expect(isEvenLength('world!'), isTrue);
    });
  });

  group('ScopeFunction', () {
    test('isTruthy / isFalsy', () {
      final cases = <Object?, bool>{
        true: true,
        false: false,
        0: false,
        1: true,
        -0.5: true,
        '': false,
        'a': true,
        const <int>[]: false,
        const [1]: true,
        const <int, int>{}: false,
        const {1: 2}: true,
        null: false,
      };
      cases.forEach((value, expected) {
        expect(value.isTruthy, expected, reason: '$value');
        expect(value.isFalsy, !expected, reason: '$value');
      });
      expect(<int>{1}.isTruthy, isTrue);
      expect(Object().isTruthy, isFalse);
    });

    test('orDefault', () {
      expect(nullable<String>(null).orDefault('guest'), 'guest');
      expect(nullable('bob').orDefault('guest'), 'bob');
    });

    test('let / run', () {
      expect(nullable(5).let((it) => 'Number is $it'), 'Number is 5');
      expect(nullable<int>(null).let((it) => 'x'), isNull);
      expect(nullable('Hello').run((it) => '$it World'), 'Hello World');
      expect(nullable<String>(null).run((it) => 'x'), isNull);
    });

    test('also / apply return the receiver', () {
      final list = <int>[1, 2, 3];
      expect(list.also((it) => it.add(4)), same(list));
      expect(list, [1, 2, 3, 4]);
      expect(list.apply((it) => it.add(5)), same(list));
      expect(list, [1, 2, 3, 4, 5]);

      var called = false;
      expect(nullable<int>(null).also((_) => called = true), isNull);
      expect(nullable<int>(null).apply((_) => called = true), isNull);
      expect(called, isFalse);
    });

    test('takeIf / takeUnless', () {
      expect(5.takeIf((it) => it > 3), 5);
      expect(5.takeIf((it) => it > 6), isNull);
      expect(5.takeUnless((it) => it > 6), 5);
      expect(5.takeUnless((it) => it > 3), isNull);
      expect(nullable<int>(null).takeIf((_) => true), isNull);
      expect(nullable<int>(null).takeUnless((_) => false), isNull);
    });

    test('cast', () {
      expect('Hello'.cast<int>(), isNull);
      expect(42.cast<num>(), 42);
      expect(nullable<int>(null).cast<int>(), isNull);
    });
  });

  group('throwIf / throwIfNot', () {
    test('throwIf', () {
      expect(() => throwIf(true, () => StateError('x')), throwsStateError);
      throwIf(false, () => StateError('x'));
    });

    test('throwIfNot', () {
      expect(() => throwIfNot(false, () => StateError('x')), throwsStateError);
      throwIfNot(true, () => StateError('x'));
    });
  });

  group('runCaching', () {
    test('sync success and failure', () {
      expect(runCaching(() => int.parse('123')), 123);
      expect(runCaching(() => int.parse('abc')), isNull);
      expect(runCaching(() => int.parse('abc'), onError: (e, s) => 0), 0);
    });

    test('onError that throws is swallowed', () {
      expect(
        runCaching<int>(
          () => throw StateError('a'),
          onError: (e, s) => throw StateError('b'),
        ),
        isNull,
      );
    });

    test('onError receives the error', () async {
      Object? seen;
      await runCaching<int>(
        () => throw StateError('a'),
        onError: (e, s) {
          seen = e;
          return null;
        },
      );
      expect(seen, isA<StateError>());
    });

    test('async success and failure', () async {
      expect(await runCaching(() async => 5), 5);
      expect(await runCaching<int>(() async => throw StateError('x')), isNull);
      expect(
        await runCaching<int>(
          () async => throw StateError('x'),
          onError: (e, s) => -1,
        ),
        -1,
      );
    });
  });

  group('tryJsonDecode', () {
    test('valid and invalid input', () {
      final data = tryJsonDecode('{"name": "John"}') as Map<String, dynamic>;
      expect(data['name'], 'John');
      expect(tryJsonDecode('invalid json'), isNull);
      expect(tryJsonDecode('[1,2]'), [1, 2]);
    });

    test('reviver', () {
      final data = tryJsonDecode(
        '{"a": 1}',
        reviver: (key, value) => value is int ? value * 2 : value,
      );
      expect(data, {'a': 2});
    });
  });

  test('FutureOr is usable with runCaching result type', () {
    final FutureOr<int?> result = runCaching(() => 1);
    expect(result, 1);
  });
}
