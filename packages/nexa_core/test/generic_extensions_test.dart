import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

/// Hides the static type so the value is nullable.
T? nullable<T>(T? value) => value;

void main() {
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

  group('MyScopeFunctions', () {
    test('let keeps a non-null result type', () {
      final int doubled = 5.let((it) => it * 2);
      expect(doubled, 10);
      expect(5.let((it) => 'Number is $it'), 'Number is 5');
    });

    test('?. skips the call on null', () {
      var called = false;
      expect(
        nullable<int>(null)?.let((it) {
          called = true;
          return it;
        }),
        isNull,
      );
      expect(nullable<int>(null)?.also((_) => called = true), isNull);
      expect(called, isFalse);
      expect(nullable('Hi')?.let((it) => it.length), 2);
    });

    test('also returns the receiver', () {
      final list = <int>[1, 2, 3];
      final List<int> same0 = list.also((it) => it.add(4));
      expect(same0, same(list));
      expect(list, [1, 2, 3, 4]);
    });

    test('takeIf / takeUnless', () {
      expect(5.takeIf((it) => it > 3), 5);
      expect(5.takeIf((it) => it > 6), isNull);
      expect(5.takeUnless((it) => it > 6), 5);
      expect(5.takeUnless((it) => it > 3), isNull);
      expect(nullable<int>(null)?.takeIf((_) => true), isNull);
    });
  });

  group('runCatching', () {
    late MyLogSink saved;
    setUp(() {
      saved = MyLogger.sink;
      MyLogger.sink = (
        _,
      ) {}; // Caught exceptions are logged; keep output quiet.
    });
    tearDown(() => MyLogger.sink = saved);

    test('returns the result or null on an Exception', () {
      final int? ok = runCatching(() => int.parse('123'));
      expect(ok, 123);
      expect(runCatching(() => int.parse('abc')), isNull);
      expect(runCatching(() => int.parse('abc'), onError: (e, s) => 0), 0);
    });

    test('onError receives the exception', () {
      Exception? seen;
      runCatching<int>(
        () => int.parse('abc'),
        onError: (e, s) {
          seen = e;
          return null;
        },
      );
      expect(seen, isA<FormatException>());
    });

    test('errors and onError failures reach the caller', () {
      expect(
        () => runCatching<int>(() => throw StateError('bug')),
        throwsStateError,
      );
      expect(
        () => runCatching<int>(
          () => int.parse('abc'),
          onError: (e, s) => throw ArgumentError('b'),
        ),
        throwsArgumentError,
      );
    });
  });

  group('runCatchingAsync', () {
    late MyLogSink saved;
    setUp(() {
      saved = MyLogger.sink;
      MyLogger.sink = (
        _,
      ) {}; // Caught exceptions are logged; keep output quiet.
    });
    tearDown(() => MyLogger.sink = saved);

    test('returns the result or null on an Exception', () async {
      expect(await runCatchingAsync(() async => 5), 5);
      expect(await runCatchingAsync(() => 5), 5);
      expect(
        await runCatchingAsync<int>(
          () async => throw const FormatException('x'),
        ),
        isNull,
      );
      expect(
        await runCatchingAsync<int>(
          () async => throw const FormatException('x'),
          onError: (e, s) async => -1,
        ),
        -1,
      );
    });

    test('errors and onError failures reach the caller', () async {
      await expectLater(
        runCatchingAsync<int>(() async => throw StateError('bug')),
        throwsStateError,
      );
      await expectLater(
        runCatchingAsync<int>(
          () async => throw const FormatException('x'),
          onError: (e, s) async => throw ArgumentError('b'),
        ),
        throwsArgumentError,
      );
    });
  });

  group('runCatching logging and checks', () {
    late List<MyLogRecord> records;
    late MyLogSink saved;
    setUp(() {
      records = [];
      saved = MyLogger.sink;
      MyLogger.sink = records.add;
    });
    tearDown(() => MyLogger.sink = saved);

    test('logs a caught exception with its label', () {
      runCatching(() => int.parse('abc'), label: 'parse price');
      expect(records.single.level, MyLogLevel.warn);
      expect(records.single.message, 'parse price failed');
      expect(records.single.error, isA<FormatException>());
      expect(records.single.stackTrace, isNotNull);

      runCatching(() => int.parse('abc'));
      expect(records.last.message, 'Caught an exception');
    });

    test('log: false and successful runs log nothing', () async {
      runCatching(() => int.parse('abc'), log: false);
      runCatching(() => 1);
      await runCatchingAsync<int>(
        () async => throw const FormatException('x'),
        log: false,
      );
      expect(records, isEmpty);
    });

    test('runCatchingAsync logs too', () async {
      await runCatchingAsync<int>(
        () async => throw const FormatException('x'),
        label: 'load',
      );
      expect(records.single.message, 'load failed');
    });

    test('runCatching rejects a Future in debug builds', () {
      expect(
        () => runCatching(() => Future<int>.error(const FormatException('x'))),
        throwsA(isA<AssertionError>()),
      );
    });

    test('Future.orNull', () async {
      expect(await Future.value(5).orNull(), 5);
      expect(
        await Future<int>.error(const FormatException('x')).orNull(),
        isNull,
      );
      expect(
        await Future<int>.error(const FormatException('x'))
            .orNull(onError: (e, s) => -1, log: false),
        -1,
      );
      await expectLater(
        Future<int>.error(StateError('bug')).orNull(),
        throwsStateError,
      );
      expect(records, hasLength(1));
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

    test('a reviver error reaches the caller', () {
      expect(
        () =>
            tryJsonDecode('{"a": 1}', reviver: (k, v) => throw StateError('r')),
        throwsStateError,
      );
    });
  });
}
