import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

/// Returns [value] typed as `num?` so the nullable extensions are used
/// instead of the members of [num] with the same name.
num? n(num? value) => value;

void main() {
  group('MyNumValidators', () {
    test('null checks', () {
      expect(n(null).isNull, isTrue);
      expect(n(null).isNotNull, isFalse);
      expect(n(0).isNotNull, isTrue);
    });

    test('sign and parity are false for null', () {
      final nul = n(null);
      expect([
        nul.isEven,
        nul.isOdd,
        nul.isPositive,
        nul.isNegative,
        nul.isZero,
        nul.isWhole,
      ], everyElement(isFalse));
    });

    test('parity, sign, zero', () {
      expect(n(4).isEven, isTrue);
      expect(n(3).isEven, isFalse);
      expect(n(3).isOdd, isTrue);
      expect(n(-3).isOdd, isTrue);
      expect(n(2.5).isOdd, isFalse, reason: 'fractions are neither');
      expect(n(2.5).isEven, isFalse);
      expect(n(4.0).isEven, isTrue);
      expect(n(double.nan).isOdd, isFalse);
      expect(n(2).isPositive, isTrue);
      expect(n(0).isPositive, isFalse);
      expect(n(-2).isNegative, isTrue);
      expect(n(0).isNegative, isFalse);
      expect(n(0).isZero, isTrue);
      expect(n(0.1).isZero, isFalse);
    });

    test('isWhole / isDouble', () {
      expect(n(3).isWhole, isTrue);
      expect(n(3.5).isWhole, isFalse);
      expect(n(double.infinity).isWhole, isFalse);
      expect(n(double.negativeInfinity).isWhole, isFalse);
      expect(n(double.nan).isWhole, isFalse);
      expect(n(3.0).isWhole, isTrue);
      expect(n(3.5).isDouble, isTrue);
    });

    test('between and outside', () {
      expect(n(5).between(1, 10), isTrue);
      expect(n(10).between(1, 10), isTrue);
      expect(n(10).between(1, 10, inclusive: false), isFalse);
      expect(n(1).between(1, 10, inclusive: false), isFalse);
      expect(n(5).between(1, 10, inclusive: false), isTrue);
      expect(n(0).between(1, 10), isFalse);
      expect(n(null).between(1, 10), isFalse);

      expect(n(0).outside(1, 10), isTrue);
      expect(n(11).outside(1, 10), isTrue);
      expect(n(10).outside(1, 10), isFalse);
      expect(n(10).outside(1, 10, inclusive: false), isTrue);
      expect(n(1).outside(1, 10, inclusive: false), isTrue);
      expect(n(5).outside(1, 10, inclusive: false), isFalse);
      expect(n(null).outside(1, 10), isFalse);
    });

    test('isCloseTo', () {
      expect(n(0.1 + 0.2).isCloseTo(0.3), isTrue);
      expect(n(1).isCloseTo(1.1), isFalse);
      expect(n(1).isCloseTo(1.1, precision: 0.2), isTrue);
      expect(n(null).isCloseTo(0), isFalse);
    });

    test('isLeapYear', () {
      final cases = <num?, bool>{
        2024: true,
        2023: false,
        1900: false,
        2000: true,
        0: false,
        -4: false,
        null: false,
      };
      cases.forEach((year, expected) {
        expect(n(year).isLeapYear, expected, reason: '$year');
      });
    });

    test('divisibility', () {
      expect(n(10).isDivisibleBy(5), isTrue);
      expect(n(10).isDivisibleBy(3), isFalse);
      expect(n(null).isDivisibleBy(3), isFalse);
      expect(() => n(10).isDivisibleBy(0), throwsArgumentError);
      expect(n(30).isDivisibleByAll([2, 3, 5]), isTrue);
      expect(n(30).isDivisibleByAll([2, 4]), isFalse);
      expect(n(null).isDivisibleByAll([2]), isFalse);
      expect(() => n(30).isDivisibleByAll([2, 0]), throwsArgumentError);
    });

    test('isPrime', () {
      const primes = [2, 3, 5, 7, 11, 13, 97];
      const nonPrimes = [-7, 0, 1, 4, 9, 15, 100];
      for (final p in primes) {
        expect(n(p).isPrime(), isTrue, reason: '$p');
      }
      for (final p in nonPrimes) {
        expect(n(p).isPrime(), isFalse, reason: '$p');
      }
      expect(n(null).isPrime(), isFalse);
      expect(n(7.5).isPrime(), isFalse);
      expect(n(7.0).isPrime(), isTrue);
    });

    test('perfect squares and cubes', () {
      expect(n(16).isPerfectSquare(), isTrue);
      expect(n(0).isPerfectSquare(), isTrue);
      expect(n(15).isPerfectSquare(), isFalse);
      expect(n(-4).isPerfectSquare(), isFalse);
      expect(n(null).isPerfectSquare(), isFalse);
      expect(n(4.7).isPerfectSquare(), isFalse);
      expect(MyNumbers.isPerfectSquare(-4), isFalse);
      expect(MyNumbers.isPerfectSquare(49), isTrue);

      expect(n(27).isPerfectCube(), isTrue);
      expect(n(-8).isPerfectCube(), isTrue);
      expect(n(0).isPerfectCube(), isTrue);
      expect(n(26).isPerfectCube(), isFalse);
      expect(n(null).isPerfectCube(), isFalse);
    });

    test('isFibonacci', () {
      const fib = [0, 1, 2, 3, 5, 8, 13, 21, 144];
      const notFib = [4, 6, 7, 10, 100, -1, -8];
      for (final v in fib) {
        expect(n(v).isFibonacci(), isTrue, reason: '$v');
      }
      for (final v in notFib) {
        expect(n(v).isFibonacci(), isFalse, reason: '$v');
      }
      expect(n(null).isFibonacci(), isFalse);
      expect(n(3.2).isFibonacci(), isFalse);
    });

    test('isPowerOf', () {
      expect(n(8).isPowerOf(2), isTrue);
      expect(n(1).isPowerOf(3), isTrue);
      expect(n(81).isPowerOf(3), isTrue);
      expect(n(12).isPowerOf(2), isFalse);
      expect(n(0).isPowerOf(2), isFalse);
      expect(n(-8).isPowerOf(2), isFalse);
      expect(n(null).isPowerOf(2), isFalse);
      expect(n(8.5).isPowerOf(2), isFalse);
      expect(() => n(8).isPowerOf(1), throwsArgumentError);
    });
  });

  group('MyNumOperators', () {
    test('safeDivide', () {
      expect(n(10).safeDivide(2), 5);
      expect(n(0).safeDivide(0), 0);
      expect(n(0).safeDivide(0, whenBothZero: 1), 1);
      expect(n(10).safeDivide(0), double.infinity);
      expect(n(10).safeDivide(0, whenDivByZero: -1), -1);
      expect(n(10).safeDivide(0, returnNaNOnDivByZero: true), isNaN);
      expect(n(null).safeDivide(5), 0);
    });

    test('rounding to multiples', () {
      expect(n(7).roundToNearestMultiple(5), 5);
      expect(n(8).roundToNearestMultiple(5), 10);
      expect(n(11).roundUpToMultiple(5), 15);
      expect(n(10).roundUpToMultiple(5), 10);
      expect(n(14).roundDownToMultiple(5), 10);
      expect(n(0.37).roundToNearestMultiple(0.25), 0.25);
      for (final f in <num Function()>[
        () => n(1).roundToNearestMultiple(0),
        () => n(1).roundUpToMultiple(0),
        () => n(1).roundDownToMultiple(0),
      ]) {
        expect(f, throwsArgumentError);
      }
    });

    test('primeFactors', () {
      expect(n(60).primeFactors(), [2, 2, 3, 5]);
      expect(n(13).primeFactors(), [13]);
      expect(n(1).primeFactors(), isEmpty);
      expect(n(0).primeFactors(), isEmpty);
      expect(n(-12).primeFactors(), [2, 2, 3]);
      expect(n(double.nan).primeFactors(), isEmpty);
      expect(n(null).primeFactors(), isEmpty);
    });

    test('factorial', () {
      expect(n(0).factorial(), 1);
      expect(n(null).factorial(), 1);
      expect(n(1).factorial(), 1);
      expect(n(5).factorial(), 120);
      expect(n(10).factorial(), 3628800);
      expect(() => n(-1).factorial(), throwsArgumentError);
      expect(n(20).factorial(), 2432902008176640000);
      expect(() => n(21).factorial(), throwsArgumentError);
    });

    test('gcd and lcm', () {
      expect(n(12).gcd(18), 6);
      expect(n(-12).gcd(18), 6);
      expect(n(0).gcd(5), 5);
      expect(n(4).lcm(6), 12);
      expect(n(-4).lcm(6), 12);
      expect(n(0).lcm(6), 0);
      expect(n(4).lcm(0), 0);
    });

    test('scaleBetween', () {
      expect(n(5).scaleBetween(0, 10), 0.5);
      expect(n(15).scaleBetween(0, 10), 1.5);
      expect(() => n(5).scaleBetween(1, 1), throwsArgumentError);
    });

    test('MyNumbers.gcd', () {
      expect(MyNumbers.gcd(-12, 18), 6);
      expect(MyNumbers.gcd(0, 0), 0);
    });

    test('String.fromRomanNumeral', () {
      expect(' xiv '.fromRomanNumeral, 14);
      expect('MMXXIV'.fromRomanNumeral, 2024);
      expect(() => ''.fromRomanNumeral, throwsArgumentError);
      expect(() => 'IIII'.fromRomanNumeral, throwsArgumentError);
      expect(() => 'ABC'.fromRomanNumeral, throwsArgumentError);
    });
  });
}
