import 'dart:async';

import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

const _tick = Duration(milliseconds: 20);

Future<void> _wait([Duration d = const Duration(milliseconds: 40)]) =>
    Future<void>.delayed(d);

void main() {
  group('MyDebouncer', () {
    test('defaults', () {
      expect(MyDebouncer().duration, const Duration(milliseconds: 300));
      expect(MyDebouncer().immediateFirstRun, isFalse);
      expect(MyDebouncer.immediate().immediateFirstRun, isTrue);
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
      expect(d.isRunning, isTrue);
      expect(calls, isEmpty);
      expect(await last, 'done');
      expect(calls, [3]);
      expect(d.isRunning, isFalse);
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
      await first;
      unawaited(d.run(() => calls.add(2)));
      final third = d.run(() => calls.add(3));
      expect(calls, [1]);
      await third;
      expect(calls, [1, 3]);
    });

    test('per-call immediateFirstRun overrides the instance setting', () {
      final d = MyDebouncer(_tick);
      var ran = false;
      unawaited(d.run(() => ran = true, immediateFirstRun: true));
      expect(ran, isTrue);
      d.cancel();
    });

    test('cancel prevents the scheduled call', () async {
      final d = MyDebouncer(_tick);
      var ran = false;
      unawaited(d.run(() => ran = true));
      d.cancel();
      expect(d.isRunning, isFalse);
      await _wait();
      expect(ran, isFalse);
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
    test('defaults', () {
      expect(MyThrottler().duration, const Duration(milliseconds: 300));
      expect(MyThrottler().immediateFirstRun, isFalse);
      expect(MyThrottler.immediate().immediateFirstRun, isTrue);
    });

    test('immediate: runs the first call and drops calls within the '
        'duration', () async {
      final t = MyThrottler.immediate(_tick);
      final calls = <int>[];
      await t.run(() => calls.add(1));
      unawaited(t.run(() => calls.add(2)));
      expect(t.isRunning, isTrue);
      await _wait();
      expect(t.isRunning, isFalse);
      await t(() async => calls.add(3));
      expect(calls, [1, 3]);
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

    test('randomId has the requested length and alphabet', () {
      expect(MyGuid.randomId(), matches(RegExp(r'^[A-Za-z0-9]{36}$')));
      expect(MyGuid.randomId(8), hasLength(8));
      expect(MyGuid.randomId(0), isEmpty);
      expect(MyGuid.randomId(), isNot(MyGuid.randomId()));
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

    test('uses the callback itself as key when none is given', () async {
      final cache = MyCache<int>(const Duration(seconds: 10));
      var calls = 0;
      Future<int> load() async => ++calls;

      expect(await cache.fetch(load), 1);
      expect(await cache.fetch(load), 1);
      expect(await cache.fetch(() async => 99), 99);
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
  });

  group('MyFaker', () {
    test('generateLoremIpsumWords returns the requested word count', () {
      expect(MyFaker.generateLoremIpsumWords(3), 'Lorem ipsum dolor');
      expect(MyFaker.generateLoremIpsumWords().split(' '), hasLength(50));
      expect(MyFaker.generateLoremIpsumWords(200).split(' '), hasLength(200));
      expect(MyFaker.generateLoremIpsumWords(0), isEmpty);
    });

    test('generateName is "First Last"', () {
      expect(
        MyFaker.generateName(),
        matches(RegExp(r'^[A-Z][a-z]+ [A-Z][a-z]+$')),
      );
    });

    test('generateEmail', () {
      expect(
        MyFaker.generateEmail('Jane Doe'),
        matches(RegExp(r'^janedoe@[a-z]+\.com$')),
      );
      expect(MyFaker.generateEmail(), matches(RegExp(r'^[a-z]+@[a-z]+\.com$')));
    });

    test('generatePhoneNumber is XXX-XXX-XXXX starting with 2-9', () {
      for (var i = 0; i < 20; i++) {
        expect(
          MyFaker.generatePhoneNumber(),
          matches(RegExp(r'^[2-9]\d{2}-\d{3}-\d{4}$')),
        );
      }
    });

    test('generateAddress', () {
      expect(
        MyFaker.generateAddress(),
        matches(RegExp(r'^[A-Za-z ]+, [A-Za-z ]+, [A-Z]{2} \d{5}$')),
      );
    });

    test('generateUser and generateUsers', () {
      final user = MyFaker.generateUser(30, 31);
      expect(
        user.keys,
        containsAll(<String>[
          'id',
          'name',
          'image',
          'age',
          'email',
          'phone',
          'address',
        ]),
      );
      expect(user['age'], inInclusiveRange(30, 31));
      expect(user['id'], hasLength(26));

      final users = MyFaker.generateUsers(3, 20, 20);
      expect(users, hasLength(3));
      expect(users.map((u) => u['age']), everyElement(20));
      expect(MyFaker.generateUsers(), hasLength(5));
    });
  });

  group('logger', () {
    test('all levels print without throwing', () {
      final printed = <String>[];
      runZoned(
        () {
          for (final details in [false, true]) {
            logger
              ..debug('debug', showDetails: details)
              ..trace('trace', showDetails: details)
              ..info('info', showDetails: details)
              ..warn('warn', showDetails: details)
              ..error('error', showDetails: details)
              ..fatal(
                'fatal',
                stackTrace: StackTrace.empty,
                showDetails: details,
              );
          }
        },
        zoneSpecification: ZoneSpecification(
          print: (self, parent, zone, line) => printed.add(line),
        ),
      );
      for (final level in [
        'TRACE',
        'DEBUG',
        'INFO',
        'WARN',
        'ERROR',
        'FATAL',
      ]) {
        expect(
          printed.any((line) => line.contains(level)),
          isTrue,
          reason: level,
        );
      }
    });

    test('showDetails prints the caller stack; a given trace is printed', () {
      final printed = <String>[];
      runZoned(
        () {
          logger
            ..info('plain')
            ..info('details', showDetails: true)
            ..error('failed', stackTrace: StackTrace.fromString('#0 here'));
        },
        zoneSpecification: ZoneSpecification(
          print: (self, parent, zone, line) => printed.add(line),
        ),
      );
      expect(printed[0], '[nexa] INFO plain');
      final details = printed[1].split('\n');
      expect(details.first, '[nexa] INFO details');
      expect(details.length, greaterThan(1));
      expect(details[1], isNot(contains('MyLogger')));
      expect(printed[2], '[nexa] ERROR failed\n#0 here');
    });
  });
}
