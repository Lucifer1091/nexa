import 'dart:async';
import 'dart:math';

import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

const _tick = Duration(milliseconds: 20);

Future<void> _wait([Duration d = const Duration(milliseconds: 40)]) =>
    Future<void>.delayed(d);

void main() {
  group('MyDebouncer', () {
    test('constructors', () {
      expect(MyDebouncer(_tick).duration, _tick);
      expect(MyDebouncer(_tick).immediateFirstRun, isFalse);
      expect(MyDebouncer(_tick).maxWait, isNull);
      expect(MyDebouncer.immediate(_tick).immediateFirstRun, isTrue);
    });

    test('runs only the last call after the duration', () async {
      final d = MyDebouncer(_tick);
      final calls = <int>[];
      unawaited(d.run(() => calls.add(1)));
      unawaited(d.run(() => calls.add(2)));
      final last = d.run(() {
        calls.add(3);
        return 'done';
      });
      expect(d.isPending, isTrue);
      expect(d.isActive, isTrue);
      expect(calls, isEmpty);
      expect(await last, 'done');
      expect(calls, [3]);
      expect(d.isPending, isFalse);
      expect(d.isActive, isFalse);
    });

    test('call() is an alias of run and supports async actions', () async {
      final d = MyDebouncer(_tick);
      expect(await d(() async => 42), 42);
    });

    test('immediate runs the first call at once, then debounces', () async {
      final d = MyDebouncer.immediate(_tick);
      final calls = <int>[];
      final first = d.run(() => calls.add(1));
      expect(calls, [1]);
      expect(d.isActive, isTrue);
      expect(d.isPending, isFalse, reason: 'the burst is open, nothing waits');
      await first;
      unawaited(d.run(() => calls.add(2)));
      final third = d.run(() => calls.add(3));
      expect(calls, [1]);
      await third;
      expect(calls, [1, 3]);
    });

    test('maxWait runs a call that keeps being replaced', () async {
      final d = MyDebouncer(
        const Duration(milliseconds: 30),
        maxWait: const Duration(milliseconds: 60),
      );
      final calls = <int>[];
      // A call every 10 ms never lets the 30 ms debounce settle.
      for (var i = 1; i <= 10; i++) {
        unawaited(d.run(() => calls.add(i)).catchError((_) {}));
        await _wait(const Duration(milliseconds: 10));
      }
      expect(calls, isNotEmpty, reason: 'maxWait forced a run');
      expect(calls.first, lessThan(10));
      await _wait(const Duration(milliseconds: 60));
      expect(calls.last, 10);
    });

    test('flush runs the waiting call now and closes the burst', () async {
      final d = MyDebouncer(const Duration(seconds: 10));
      final calls = <int>[];
      final waiting = d.run(() {
        calls.add(1);
        return 1;
      });
      await d.flush();
      expect(calls, [1]);
      expect(await waiting, 1);
      expect(d.isActive, isFalse);
      expect(d.isPending, isFalse);
      await d.flush(); // nothing waiting
      expect(calls, [1]);
    });

    test('flush reports the call error', () async {
      final d = MyDebouncer(const Duration(seconds: 10));
      final waiting = d.run<int>(() => throw StateError('x'));
      await expectLater(d.flush(), throwsStateError);
      await expectLater(waiting, throwsStateError);
    });

    test('cancel prevents the scheduled call', () async {
      final d = MyDebouncer(_tick);
      var ran = false;
      final pending = d.run(() => ran = true);
      d.cancel();
      expect(d.isPending, isFalse);
      expect(d.isActive, isFalse);
      await expectLater(pending, throwsA(isA<MyCallCanceled>()));
      await _wait();
      expect(ran, isFalse);
    });

    test(
      'a replaced call fails with MyCallCanceled instead of hanging',
      () async {
        final d = MyDebouncer(_tick);
        final first = d.run(() => 1);
        final second = d.run(() => 2);
        await expectLater(first, throwsA(isA<MyCallCanceled>()));
        expect(await second, 2);
      },
    );

    test('unawaited replaced calls do not report unhandled errors', () async {
      final d = MyDebouncer(_tick);
      for (var i = 0; i < 5; i++) {
        unawaited(d.run(() => i));
      }
      await _wait();
    });

    test('errors complete the returned future with the error', () async {
      final d = MyDebouncer(_tick);
      await expectLater(
        d.run<int>(() async => throw StateError('async')),
        throwsStateError,
      );
      await expectLater(
        d.run<int>(() => throw StateError('sync')),
        throwsStateError,
      );
      await expectLater(
        MyDebouncer.immediate(_tick).run<int>(() => throw StateError('now')),
        throwsStateError,
      );
    });
  });

  group('MyThrottler', () {
    test('constructors', () {
      expect(MyThrottler(_tick).duration, _tick);
      expect(MyThrottler(_tick).immediateFirstRun, isFalse);
      expect(MyThrottler(_tick).trailing, isTrue);
      expect(MyThrottler.immediate(_tick).immediateFirstRun, isTrue);
      expect(MyThrottler.immediate(_tick).trailing, isFalse);
    });

    test('immediate + trailing runs the latest dropped call', () async {
      final t = MyThrottler.immediate(_tick, trailing: true);
      final calls = <int>[];
      await t.run(() => calls.add(1));
      final second = t.run(() => 2);
      final third = t.run(() {
        calls.add(3);
        return 3;
      });
      expect(t.isPending, isTrue);
      await expectLater(second, throwsA(isA<MyCallCanceled>()));
      expect(await third, 3);
      expect(calls, [1, 3]);
      expect(t.isActive, isTrue, reason: 'the trailing run opens a window');
      await expectLater(t.run(() => 4), completion(4));
      expect(calls, [1, 3], reason: '4 waited for the window');
    });

    test('flush runs the waiting call and closes the window', () async {
      final t = MyThrottler(const Duration(seconds: 10));
      final waiting = t.run(() => 'now');
      await t.flush();
      expect(await waiting, 'now');
      expect(t.isActive, isFalse);
      expect(t.isPending, isFalse);
    });

    test('immediate: runs the first call and drops calls within the '
        'duration', () async {
      final t = MyThrottler.immediate(_tick);
      final calls = <int>[];
      await t.run(() => calls.add(1));
      unawaited(t.run(() => calls.add(2)));
      expect(t.isActive, isTrue);
      expect(t.isPending, isFalse, reason: 'dropped, not waiting');
      await _wait();
      expect(t.isActive, isFalse);
      await t(() async => calls.add(3));
      expect(calls, [1, 3]);
    });

    test('immediate: a dropped call fails with MyCallCanceled', () async {
      final t = MyThrottler.immediate(_tick);
      expect(await t.run(() => 1), 1);
      await expectLater(t.run(() => 2), throwsA(isA<MyCallCanceled>()));
    });

    test('default: runs the latest call at the end of the window', () async {
      final t = MyThrottler(_tick);
      final calls = <String>[];
      final first = t.run(() {
        calls.add('first');
        return 'first';
      });
      final second = t.run(() {
        calls.add('second');
        return 'second';
      });
      expect(calls, isEmpty);
      await expectLater(first, throwsA(isA<MyCallCanceled>()));
      expect(await second, 'second');
      expect(calls, ['second']);
    });

    test('cancel drops the pending call', () async {
      final t = MyThrottler(_tick);
      final pending = t.run(() => 1);
      t.cancel();
      expect(t.isActive, isFalse);
      await expectLater(pending, throwsA(isA<MyCallCanceled>()));
    });

    test('cancel makes it available again', () async {
      final t = MyThrottler.immediate(const Duration(seconds: 10));
      expect(await t.run(() => 1), 1);
      t.cancel();
      expect(await t.run(() => 2), 2);
      t.cancel();
    });

    test('errors complete the returned future with the error', () async {
      final t = MyThrottler(_tick);
      await expectLater(
        t.run<int>(() => throw StateError('x')),
        throwsStateError,
      );
    });
  });

  group('MyGuid', () {
    test('uuid is an RFC 4122 version 4 UUID', () {
      final v4 = RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      );
      for (var i = 0; i < 100; i++) {
        expect(MyGuid.uuid(), matches(v4));
      }
      expect(MyGuid.uuid(), isNot(MyGuid.uuid()));
    });

    test('uuid with a seeded random is repeatable', () {
      expect(MyGuid.uuid(random: Random(1)), MyGuid.uuid(random: Random(1)));
    });

    test('uuidV7 has version 7, the current time, and sorts', () {
      final v7 = RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      );
      final before = DateTime.now().millisecondsSinceEpoch;
      final ids = [for (var i = 0; i < 5000; i++) MyGuid.uuidV7()];
      final after = DateTime.now().millisecondsSinceEpoch;

      for (final id in ids) {
        expect(id, matches(v7));
      }
      final time = int.parse(
        ids.first.replaceAll('-', '').substring(0, 12),
        radix: 16,
      );
      expect(time, inInclusiveRange(before, after + 2));
      // Many fall in the same millisecond; the counter keeps them in order.
      expect([...ids]..sort(), ids);
      expect(ids.toSet(), hasLength(ids.length));
    });

    test('randomId has the requested length and alphabet', () {
      expect(MyGuid.randomId(), matches(RegExp(r'^[A-Za-z0-9]{21}$')));
      expect(MyGuid.randomId(length: 8), hasLength(8));
      expect(MyGuid.randomId(length: 0), isEmpty);
      expect(MyGuid.randomId(), isNot(MyGuid.randomId()));
      expect(
        MyGuid.randomId(length: 6, alphabet: '0123456789'),
        matches(RegExp(r'^\d{6}$')),
      );
      expect(MyGuid.randomId(length: 4, alphabet: 'é'), 'éééé');
      expect(() => MyGuid.randomId(length: -1), throwsArgumentError);
      expect(() => MyGuid.randomId(alphabet: ''), throwsArgumentError);
    });

    test('ulid is 26 Crockford base32 chars encoding the current time', () {
      const alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
      final before = DateTime.now().millisecondsSinceEpoch;
      final id = MyGuid.ulid();
      final after = DateTime.now().millisecondsSinceEpoch;

      expect(id, matches(RegExp('^[$alphabet]{26}\$')));
      var time = 0;
      for (final char in id.substring(0, 10).split('')) {
        time = time * 32 + alphabet.indexOf(char);
      }
      expect(time, inInclusiveRange(before, after));
    });

    test('ulids made in the same millisecond still sort in order', () {
      final ids = [for (var i = 0; i < 5000; i++) MyGuid.ulid()];
      expect([...ids]..sort(), ids);
      expect(ids.toSet(), hasLength(ids.length));
    });

    test('ulids from later times sort after earlier ones', () async {
      final a = MyGuid.ulid();
      await _wait(const Duration(milliseconds: 5));
      final b = MyGuid.ulid();
      expect(a.compareTo(b), lessThan(0));
    });
  });

  group('MyCache', () {
    test('returns the cached value within the duration per key', () async {
      final cache = MyCache<int>(const Duration(seconds: 10));
      var calls = 0;
      Future<int> load() async => ++calls;

      expect(await cache.fetch(load, key: 'a'), 1);
      expect(await cache.fetch(load, key: 'a'), 1);
      expect(await cache.fetch(load, key: 'b'), 2);
      expect(calls, 2);
    });

    test('inline closures share the cache through their key', () async {
      final cache = MyCache<int>(const Duration(seconds: 10));
      var calls = 0;
      for (var i = 0; i < 3; i++) {
        await cache.fetch(() async => ++calls, key: 'k');
      }
      expect(calls, 1);
    });

    test('concurrent fetches share one call', () async {
      final cache = MyCache<int>(const Duration(seconds: 10));
      var calls = 0;
      final results = await Future.wait([
        cache.fetch(() async => ++calls, key: 'k'),
        cache.fetch(() async => ++calls, key: 'k'),
      ]);
      expect(results, [1, 1]);
      expect(calls, 1);
    });

    test('invalidate and clear forget values', () async {
      final cache = MyCache<int>(const Duration(seconds: 10));
      var calls = 0;
      Future<int> load() async => ++calls;
      expect(await cache.fetch(load, key: 'a'), 1);
      cache.invalidate('a');
      expect(await cache.fetch(load, key: 'a'), 2);
      expect(await cache.fetch(load, key: 'b'), 3);
      cache.clear();
      expect(await cache.fetch(load, key: 'a'), 4);
      expect(await cache.fetch(load, key: 'b'), 5);
    });

    test('a fetch invalidated while running is not cached', () async {
      final cache = MyCache<int>(const Duration(seconds: 10));
      final gate = Completer<int>();
      final running = cache.fetch(() => gate.future, key: 'k');
      cache.invalidate('k');
      gate.complete(1);
      expect(await running, 1);
      expect(await cache.fetch(() async => 2, key: 'k'), 2);
    });

    test('refreshes after the duration expires', () async {
      final cache = MyCache<int>(const Duration(milliseconds: 5));
      var calls = 0;
      Future<int> load() async => ++calls;

      expect(await cache.fetch(load, key: 'k'), 1);
      await _wait(const Duration(milliseconds: 20));
      expect(await cache.fetch(load, key: 'k'), 2);
    });

    test('does not cache failures', () async {
      final cache = MyCache<int>(const Duration(seconds: 10));
      await expectLater(
        cache.fetch(() async => throw StateError('x'), key: 'k'),
        throwsStateError,
      );
      expect(await cache.fetch(() async => 3, key: 'k'), 3);
    });

    group('with a fake clock', () {
      late Duration now;
      Duration clock() => now;
      setUp(() => now = Duration.zero);

      test('expires exactly at the duration', () async {
        final cache = MyCache<int>(const Duration(seconds: 10), clock: clock);
        var calls = 0;
        Future<int> load() async => ++calls;

        expect(await cache.fetch(load, key: 'k'), 1);
        now = const Duration(seconds: 9);
        expect(await cache.fetch(load, key: 'k'), 1);
        now = const Duration(seconds: 10);
        expect(await cache.fetch(load, key: 'k'), 2);
      });

      test('ttl overrides the duration per call', () async {
        final cache = MyCache<String>(const Duration(hours: 1), clock: clock);
        await cache.fetch(() => 'short', key: 's', ttl: Duration(seconds: 1));
        await cache.fetch(() => 'long', key: 'l');
        now = const Duration(seconds: 2);
        expect(cache.peek('s'), isNull);
        expect(cache.peek('l'), 'long');
      });

      test('Duration.zero caches nothing but still shares a fetch', () async {
        final cache = MyCache<int>(Duration.zero, clock: clock);
        var calls = 0;
        final gate = Completer<int>();
        final a = cache.fetch(() => gate.future, key: 'k');
        final b = cache.fetch(() => ++calls, key: 'k');
        gate.complete(7);
        expect(await a, 7);
        expect(await b, 7);
        expect(await cache.fetch(() => ++calls, key: 'k'), 1);
      });

      test('put stores a value and peek reads it without fetching', () async {
        final cache = MyCache<int>(const Duration(seconds: 5), clock: clock);
        expect(cache.peek('k'), isNull);
        cache.put('k', 1);
        expect(cache.peek('k'), 1);
        expect(await cache.fetch(() => 99, key: 'k'), 1);
        cache.put('k', 2, ttl: const Duration(seconds: 1));
        now = const Duration(seconds: 1);
        expect(cache.peek('k'), isNull);
      });
    });

    test('maxEntries drops the least recently used value', () async {
      final cache = MyCache<int>(const Duration(hours: 1), maxEntries: 2)
        ..put('a', 1)
        ..put('b', 2);
      expect(cache.peek('a'), 1); // a is now the most recently used
      cache.put('c', 3);
      expect(cache.peek('b'), isNull);
      expect(cache.peek('a'), 1);
      expect(cache.peek('c'), 3);
      await cache.fetch(() => 4, key: 'd');
      expect(cache.peek('a'), isNull);
      expect(cache.peek('c'), 3);
      expect(cache.peek('d'), 4);
    });

    test('refresh fetches again, but joins a fetch already running', () async {
      final cache = MyCache<int>(const Duration(hours: 1));
      var calls = 0;
      Future<int> load() async => ++calls;

      expect(await cache.fetch(load, key: 'k'), 1);
      expect(await cache.fetch(load, key: 'k', refresh: true), 2);
      expect(await cache.fetch(load, key: 'k'), 2);

      final gate = Completer<int>();
      final running = cache.fetch(() => gate.future, key: 'x');
      final refreshed = cache.fetch(load, key: 'x', refresh: true);
      expect(identical(running, refreshed), isTrue);
      gate.complete(10);
      expect(await refreshed, 10);
    });

    test('put wins over a fetch that was already running', () async {
      final cache = MyCache<int>(const Duration(hours: 1));
      final gate = Completer<int>();
      final running = cache.fetch(() => gate.future, key: 'k');
      cache.put('k', 5);
      gate.complete(1);
      expect(await running, 1);
      expect(cache.peek('k'), 5);
    });

    test('rejects invalid settings', () {
      expect(
        () => MyCache<int>(const Duration(seconds: -1)),
        throwsArgumentError,
      );
      expect(
        () => MyCache<int>(Duration.zero, maxEntries: 0),
        throwsArgumentError,
      );
      final cache = MyCache<int>(Duration.zero);
      expect(
        () => cache.put('k', 1, ttl: const Duration(seconds: -1)),
        throwsArgumentError,
      );
      expect(
        () => cache.fetch(() => 1, key: 'k', ttl: const Duration(seconds: -1)),
        throwsArgumentError,
      );
    });
  });

  group('MyFaker', () {
    late Random saved;
    setUp(() => saved = MyFaker.random);
    tearDown(() => MyFaker.random = saved);

    test('loremIpsum returns the requested word count', () {
      expect(MyFaker.loremIpsum(words: 3), 'Lorem ipsum dolor');
      expect(MyFaker.loremIpsum().split(' '), hasLength(50));
      expect(MyFaker.loremIpsum(words: 200).split(' '), hasLength(200));
      expect(MyFaker.loremIpsum(words: 0), isEmpty);
    });

    test('sentence and paragraph', () {
      expect(
        MyFaker.sentence(words: 4),
        matches(RegExp(r'^[A-Z][a-z]*( [a-z]+){3}\.$')),
      );
      expect(MyFaker.sentence(words: 0), isEmpty);
      for (var i = 0; i < 20; i++) {
        final words = MyFaker.sentence().split(' ').length;
        expect(words, inInclusiveRange(6, 12));
      }
      final p = MyFaker.paragraph(sentences: 3);
      expect(RegExp(r'\.').allMatches(p), hasLength(3));
      expect(MyFaker.paragraph(sentences: 0), isEmpty);
    });

    test('name is "First Last"', () {
      for (var i = 0; i < 20; i++) {
        expect(MyFaker.name().split(' '), hasLength(2));
      }
    });

    test('email uses reserved domains only', () {
      for (var i = 0; i < 50; i++) {
        expect(
          MyFaker.email(),
          matches(RegExp(r'^[a-z]+\.[a-z]+\d{1,3}@example\.(com|org|net)$')),
        );
      }
      expect(
        MyFaker.email(name: 'Jane Doe'),
        matches(RegExp(r'^jane\.doe\d{1,3}@example\.(com|org|net)$')),
      );
      expect(
        MyFaker.email(name: 'Анна'),
        matches(RegExp(r'^user\d{1,3}@example\.(com|org|net)$')),
      );
    });

    test('emails rarely repeat', () {
      MyFaker.random = Random(3);
      final emails = MyFaker.users(count: 20).map((u) => u['email']).toSet();
      expect(emails, hasLength(20));
    });

    test('phoneNumber is a fictional NXX-555-01XX number', () {
      for (var i = 0; i < 50; i++) {
        expect(
          MyFaker.phoneNumber(),
          matches(RegExp(r'^[2-9]\d{2}-555-01\d{2}$')),
        );
      }
    });

    test('address has a matching city, state and zip code', () {
      const valid = {
        'New York, NY 10001',
        'Los Angeles, CA 90001',
        'Chicago, IL 60601',
        'Houston, TX 77001',
        'Phoenix, AZ 85001',
        'Seattle, WA 98101',
        'Denver, CO 80202',
        'Boston, MA 02108',
      };
      for (var i = 0; i < 50; i++) {
        final address = MyFaker.address();
        expect(address, matches(RegExp(r'^\d{1,4} [A-Za-z ]+, ')));
        expect(valid.contains(address.split(', ').skip(1).join(', ')), isTrue);
      }
    });

    test('imageUrl', () {
      expect(
        MyFaker.imageUrl(width: 10, height: 20, seed: 'a'),
        'https://picsum.photos/seed/a/10/20',
      );
      expect(
        MyFaker.imageUrl(),
        matches(RegExp(r'^https://picsum\.photos/seed/[0-9a-f-]{36}/300/300$')),
      );
    });

    test('user and users', () {
      final user = MyFaker.user(minAge: 30, maxAge: 31);
      expect(user.keys, [
        'id',
        'name',
        'image',
        'age',
        'birthday',
        'email',
        'phone',
        'address',
      ]);
      expect(user['age'], inInclusiveRange(30, 31));
      expect(
        user['id'],
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      );
      expect(user['image'], 'https://picsum.photos/seed/${user['id']}/300/300');
      expect(() => MyFaker.user(minAge: 40, maxAge: 30), throwsArgumentError);

      final users = MyFaker.users(count: 3, minAge: 20, maxAge: 20);
      expect(users, hasLength(3));
      expect(users.map((u) => u['age']), everyElement(20));
      expect(MyFaker.users(), hasLength(5));
    });

    test('birthday matches age', () {
      final today = DateTime.now();
      for (var i = 0; i < 200; i++) {
        final user = MyFaker.user(minAge: 0, maxAge: 90);
        final born = DateTime.parse(user['birthday'] as String);
        var age = today.year - born.year;
        if (today.month < born.month ||
            (today.month == born.month && today.day < born.day)) {
          age--;
        }
        expect(age, user['age'], reason: '${user['birthday']}');
      }
    });

    test('a seeded random repeats every field, ids included', () {
      MyFaker.random = Random(7);
      final a = MyFaker.users(count: 3);
      MyFaker.random = Random(7);
      final b = MyFaker.users(count: 3);
      expect(a, b);
    });
  });

  group('logs', () {
    /// Runs [body] with the print sink, capturing printed lines.
    List<String> printed(void Function() body) {
      final lines = <String>[];
      runZoned(
        body,
        zoneSpecification: ZoneSpecification(
          print: (self, parent, zone, line) => lines.add(line),
        ),
      );
      return lines;
    }

    /// Captures records with a custom sink and restores every setting.
    List<MyLogRecord> recorded(void Function() body) {
      final records = <MyLogRecord>[];
      final saved = MyLogger.sink;
      MyLogger.sink = records.add;
      try {
        body();
      } finally {
        MyLogger.sink = saved;
      }
      return records;
    }

    setUp(() {
      MyLogger.colors = false;
      MyLogger.icons = false;
    });

    tearDown(() {
      MyLogger.colors = true;
      MyLogger.icons = true;
      MyLogger.minLevel = MyLogLevel.trace;
      MyLogger.tag = 'nexa';
      MyLogger.showTime = false;
      MyLogger.enabled = true;
      MyLogger.sink = MyLogger.printSink;
    });

    test('every level is printed as [tag] LEVEL message', () {
      final lines = printed(
        () => logs
          ..trace('t')
          ..debug('d')
          ..info('i')
          ..warn('w')
          ..error('e')
          ..fatal('f'),
      );
      expect(lines, [
        '[nexa] TRACE t',
        '[nexa] DEBUG d',
        '[nexa] INFO i',
        '[nexa] WARN w',
        '[nexa] ERROR e',
        '[nexa] FATAL f',
      ]);
    });

    test('error and stack trace are printed on their own lines', () {
      final lines = printed(
        () => logs.error(
          'Upload failed',
          error: const FormatException('bad'),
          stackTrace: StackTrace.fromString('#0 here'),
        ),
      );
      expect(lines, [
        '[nexa] ERROR Upload failed',
        'FormatException: bad',
        '#0 here',
      ]);
    });

    test('withStack records the caller stack without logger frames', () {
      final records = recorded(() => logs.info('details', withStack: true));
      final frames = records.single.stackTrace.toString().split('\n');
      expect(frames, isNotEmpty);
      expect(frames.length, lessThanOrEqualTo(MyLogger.stackFrames));
      expect(frames.first, isNot(contains('MyLogger')));
      expect(recorded(() => logs.info('plain')).single.stackTrace, isNull);
    });

    test('minLevel skips less severe messages without building them', () {
      MyLogger.minLevel = MyLogLevel.warn;
      var built = 0;
      final records = recorded(
        () => logs
          ..info(() => '${++built}')
          ..warn(() => 'kept ${++built}')
          ..error('kept too'),
      );
      expect(records.map((r) => r.message), ['kept 1', 'kept too']);
      expect(built, 1);
    });

    test('enabled = false logs nothing', () {
      MyLogger.enabled = false;
      expect(recorded(() => logs.fatal('x')), isEmpty);
    });

    test('the sink receives the full record', () {
      final error = StateError('boom');
      final trace = StackTrace.fromString('#0 s');
      final record = recorded(
        () => logs.fatal('down', error: error, stackTrace: trace, tag: 'Auth'),
      ).single;
      expect(record.level, MyLogLevel.fatal);
      expect(record.message, 'down');
      expect(record.tag, 'Auth');
      expect(record.error, same(error));
      expect(record.stackTrace, same(trace));
      expect(
        record.time.difference(DateTime.now()).abs(),
        lessThan(const Duration(seconds: 5)),
      );
    });

    test('tag can be set globally or per call', () {
      MyLogger.tag = 'App';
      expect(
        printed(
          () => logs
            ..info('a')
            ..info('b', tag: 'Auth'),
        ),
        ['[App] INFO a', '[Auth] INFO b'],
      );
    });

    test('showTime prefixes the time of day', () {
      MyLogger.showTime = true;
      expect(
        printed(() => logs.info('x')).single,
        matches(RegExp(r'^\d{2}:\d{2}:\d{2}\.\d{3} \[nexa\] INFO x$')),
      );
    });

    test('colors: level colour, bold level name, dimmed stack', () {
      MyLogger.colors = true;
      final lines = printed(
        () => logs
          ..info('hi')
          ..error(
            'failed',
            error: 'oops',
            stackTrace: StackTrace.fromString('#0 here'),
          ),
      );
      expect(lines, [
        '\x1B[32m[nexa] \x1B[1mINFO\x1B[0m\x1B[32m hi\x1B[0m',
        '\x1B[31m[nexa] \x1B[1mERROR\x1B[0m\x1B[31m failed\x1B[0m',
        '\x1B[31moops\x1B[0m',
        '\x1B[2m#0 here\x1B[0m',
      ]);
    });

    test('icons start the first line of each message', () {
      MyLogger.icons = true;
      final lines = printed(
        () => logs
          ..trace('t')
          ..debug('d')
          ..info('i')
          ..warn('w')
          ..error('e', stackTrace: StackTrace.fromString('#0 here'))
          ..fatal('f'),
      );
      expect(lines, [
        '🔎 [nexa] TRACE t',
        '🐛 [nexa] DEBUG d',
        '💡 [nexa] INFO i',
        '⚠️ [nexa] WARN w',
        '⛔ [nexa] ERROR e',
        '#0 here',
        '💀 [nexa] FATAL f',
      ]);
    });

    test('icons go before the colour codes', () {
      MyLogger.icons = true;
      MyLogger.colors = true;
      expect(
        printed(() => logs.info('hi')).single,
        '💡 \x1B[32m[nexa] \x1B[1mINFO\x1B[0m\x1B[32m hi\x1B[0m',
      );
    });

    test('a custom sink never receives colour codes or icons', () {
      MyLogger.colors = true;
      MyLogger.icons = true;
      final record = recorded(() => logs.warn('plain')).single;
      expect(record.toString(), '[nexa] WARN plain');
    });

    test('long coloured lines are split before styling', () {
      MyLogger.colors = true;
      final long = 'x' * (MyLogger.maxLineLength + 5);
      final lines = printed(() => logs.info(long));
      expect(lines, hasLength(2));
      for (final line in lines) {
        expect(line, startsWith('\x1B[32m'));
        expect(line, endsWith('\x1B[0m'));
      }
    });

    test('long lines are split for logcat', () {
      final long = 'x' * (MyLogger.maxLineLength * 2 + 5);
      final lines = printed(() => logs.info(long));
      expect(lines.length, 3);
      expect(lines.every((l) => l.length <= MyLogger.maxLineLength), isTrue);
      expect(lines.join(), '[nexa] INFO $long');
    });
  });
}
