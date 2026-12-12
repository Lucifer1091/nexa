import 'dart:math';

import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

/// Returns [value] typed as `num?` so the nullable extensions are used
/// instead of the members of [num] with the same name.
num? n(num? value) => value;

void main() {
  group('MyNumHelpers', () {
    test('to', () {
      expect(n(3).to(6), [3, 4, 5]);
      expect(n(8).to(3, step: 2), [8, 6, 4]);
      expect(n(8).to(3, step: -2), [8, 6, 4]);
      expect(n(1).to(10, step: 3), [1, 4, 7]);
      expect(n(3).to(3), isEmpty);
      expect(n(null).to(3), isEmpty);
      expect(() => n(1).to(3, step: 0).toList(), throwsArgumentError);
    });

    test('to with a decimal step does not build up rounding errors', () {
      expect(n(0).to(1, step: 0.1), [
        0,
        0.1,
        0.2,
        0.3,
        0.4,
        0.5,
        0.6,
        0.7,
        0.8,
        0.9,
      ]);
      expect(n(1).to(0, step: 0.25), [1, 0.75, 0.5, 0.25]);
      expect(n(0.5).to(2), [0.5, 1.5]);
    });

    test('rangeTo', () {
      expect(n(0).rangeTo(5), [0, 1, 2, 3, 4, 5]);
      expect(n(3).rangeTo(1), [3, 2, 1]);
      expect(n(2).rangeTo(2), [2]);
    });

    test('rangeTo can be iterated more than once', () {
      final range = n(0).rangeTo(3);
      expect(range.toList(), [0, 1, 2, 3]);
      expect(range.toList(), [0, 1, 2, 3]);
      expect(range.last, 3);
    });

    test('times', () {
      var calls = 0;
      n(3).times(() => calls++);
      expect(calls, 3);
      n(0).times(() => calls++);
      n(-2).times(() => calls++);
      n(null).times(() => calls++);
      expect(calls, 3);
    });

    test('repeat passes indexes from 0, like List.generate', () {
      expect(n(3).repeat((i) => i * 2), [0, 2, 4]);
      expect(n(-2).repeat((i) => i), isEmpty);
      expect(n(0).repeat((i) => i), isEmpty);
      expect(n(null).repeat((i) => i), isEmpty);
    });

    test('randomList', () {
      final List<int> values = n(50).randomList(min: 5, max: 10);
      expect(values, hasLength(50));
      expect(
        values,
        everyElement(allOf(greaterThanOrEqualTo(5), lessThan(10))),
      );
      expect(n(null).randomList(), isEmpty);
      expect(n(0).randomList(), isEmpty);
      expect(() => n(3).randomList(min: 5, max: 5), throwsArgumentError);
      expect(
        n(5).randomList(random: Random(1)),
        n(5).randomList(random: Random(1)),
      );
    });

    test('loremIpsum', () {
      expect(n(3).loremIpsum(), 'lorem ipsum dolor');
      expect(n(100).loremIpsum().split(' '), hasLength(100));
      expect(n(0).loremIpsum(), '');
      expect(n(null).loremIpsum(), '');
    });
  });

  group('MyNumSanitizers', () {
    test('sumOfDigits', () {
      expect(n(1234).sumOfDigits(), 10);
      expect(n(-12.5).sumOfDigits(), 8);
      expect(n(0).sumOfDigits(), 0);
      expect(n(null).sumOfDigits(), 0);
    });
  });

  group('Currency', () {
    test('num toPrice', () {
      expect(n(12.5).toPrice(), '12.50');
      expect(n(12.5).toPrice(withSymbol: true), r'$12.50');
      expect(n(12).toPrice(withSymbol: true, unit: '€', dp: 0), '€12');
      expect(n(null).toPrice(), '0.00');
      expect(n(null).toPrice(dp: 0), '0');
      expect(n(double.nan).toPrice(), '0.00');
      expect(n(double.infinity).toPercentage(), '0%');
    });

    test('num toPercentage', () {
      expect(n(12.4).toPercentage(), '12%');
      expect(n(12.45).toPercentage(dp: 1, withSymbol: false), '12.4');
      expect(n(null).toPercentage(), '0%');
      expect(n(null).toPercentage(dp: 2, withSymbol: false), '0.00');
    });

    test('String toPrice and toPercentage', () {
      expect('12.5'.toPrice(withSymbol: true), r'$12.50');
      expect('x'.toPrice(withSymbol: true), r'$0.00');
      expect('x'.toPrice(dp: 0), '0');
      expect('7'.toPercentage(), '7%');
      expect('x'.toPercentage(dp: 1), '0.0%');
      expect((null as String?).toPrice(), '0.00');
    });
  });
}
