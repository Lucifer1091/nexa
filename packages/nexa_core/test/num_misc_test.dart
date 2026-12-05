import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

/// Returns [value] typed as `num?` so the nullable extensions are used
/// instead of the members of [num] with the same name.
num? n(num? value) => value;

void main() {
  group('NumHelper', () {
    test('range', () {
      expect(n(5).range, [0, 1, 2, 3, 4]);
      expect(n(0).range, isEmpty);
      expect(n(-3).range, isEmpty);
      expect(n(null).range, isEmpty);
    });

    test('to', () {
      expect(n(3).to(6), [3, 4, 5]);
      expect(n(8).to(3, step: 2), [8, 6, 4]);
      expect(n(8).to(3, step: -2), [8, 6, 4]);
      expect(n(1).to(10, step: 3), [1, 4, 7]);
      expect(n(3).to(3), isEmpty);
      expect(n(null).to(3), isEmpty);
      expect(() => n(1).to(3, step: 0).toList(), throwsArgumentError);
    });

    test('rangeTo and until', () {
      expect(n(0).rangeTo(5), [0, 1, 2, 3, 4, 5]);
      expect(n(3).rangeTo(1), [3, 2, 1]);
      expect(n(2).rangeTo(2), [2]);
      expect(n(0).until(5), [0, 1, 2, 3, 4]);
      expect(n(3).until(1), [3, 2]);
      expect(n(3).until(3), isEmpty);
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

    test('repeat', () {
      expect(n(3).repeat((i) => i * 2), [2, 4, 6]);
      expect(n(-2).repeat((i) => i), [1, 2]);
      expect(n(0).repeat((i) => i), isEmpty);
    });

    test('randomList', () {
      final values = n(50).randomList(min: 5, max: 10);
      expect(values, hasLength(50));
      expect(
        values,
        everyElement(allOf(greaterThanOrEqualTo(5), lessThan(10))),
      );
      expect(n(null).randomList(), isEmpty);
      expect(n(0).randomList(), isEmpty);
      expect(() => n(3).randomList(min: 5, max: 5), throwsArgumentError);
    });

    test('loremIpsum', () {
      expect(n(3).loremIpsum(), 'lorem ipsum dolor');
      expect(n(100).loremIpsum().split(' '), hasLength(100));
      expect(n(0).loremIpsum(), '');
      expect(n(null).loremIpsum(), '');
    });
  });

  group('NumSanitizers', () {
    test('sign and fractions', () {
      expect(n(5).swapSign(), -5);
      expect(n(-5).swapSign(), 5);
      expect(n(10).half, 5);
      expect(n(9).third, 3);
      expect(n(8).quarter, 2);
      expect(n(10).fifth, 2);
      expect(n(10).tenth, 1);
      expect(n(-3.5).absolute, 3.5);
      expect(n(null).half, 0);
    });

    test('multiples', () {
      expect(n(3).doubled, 6);
      expect(n(3).tripled, 9);
      expect(n(3).quadrupled, 12);
      expect(n(-3).squared, 9);
    });

    test('sumOfDigits', () {
      expect(n(1234).sumOfDigits(), 10);
      expect(n(-12.5).sumOfDigits(), 8);
      expect(n(0).sumOfDigits(), 0);
    });

    test('digit slicing', () {
      expect(n(123456).digitsBetween(2, 5), 34);
      expect(n(123456).digitsBetween(9, 5), 0);
      expect(n(123456).digitsBetween(5, 2), 0);
      expect(n(1231).digitsBeforeFirst(3), 12);
      expect(n(1231).digitsBeforeFirst(9), 0);
      expect(n(12312).digitsAfterFirst(1), 2312);
      expect(n(12312).digitsAfterFirst(9), 0);
      expect(n(12312).digitsBeforeLast(1), 123);
      expect(n(12312).digitsBeforeLast(9), 0);
      expect(n(12312).digitsAfterLast(1), 2);
      expect(n(12312).digitsAfterLast(9), 0);
      // A match at the very end leaves nothing to parse.
      expect(n(123).digitsAfterLast(3), 0);
    });
  });

  group('Currency', () {
    test('num toPrice', () {
      expect(n(12.5).toPrice(), '12.50');
      expect(n(12.5).toPrice(withSymbol: true), r'$ 12.50');
      expect(n(12).toPrice(withSymbol: true, unit: '€', dp: 0), '€ 12');
      expect(n(null).toPrice(), '0.00');
      expect(n(null).toPrice(dp: 0), '0');
    });

    test('num toPercentage', () {
      expect(n(12.4).toPercentage(), '12 %');
      expect(n(12.45).toPercentage(dp: 1, withSymbol: false), '12.4');
      expect(n(null).toPercentage(), '0 %');
      expect(n(null).toPercentage(dp: 2, withSymbol: false), '0.00');
    });

    test('String toPrice and toPercentage', () {
      expect('12.5'.toPrice(withSymbol: true), r'$ 12.50');
      expect('x'.toPrice(withSymbol: true), r'$ 0.00');
      expect('x'.toPrice(dp: 0), '0');
      expect('7'.toPercentage(), '7 %');
      expect('x'.toPercentage(dp: 1), '0.0 %');
      expect((null as String?).toPrice(), '0.00');
    });
  });
}
