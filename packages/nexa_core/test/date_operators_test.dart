import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  group('DateTimeOperators', () {
    final a = DateTime(2024, 3, 15, 10);
    final b = DateTime(2024, 3, 15, 12);

    test('comparison operators compare moments', () {
      expect(a < b, isTrue);
      expect(b < a, isFalse);
      expect(b > a, isTrue);
      expect(a > b, isFalse);
      expect(a <= b, isTrue);
      expect(a <= a.toUtc(), isTrue);
      expect(b <= a, isFalse);
      expect(b >= a, isTrue);
      expect(a >= a.toUtc(), isTrue);
      expect(a >= b, isFalse);
    });

    test('+ and - add and subtract durations', () {
      expect(a + const Duration(hours: 2), b);
      expect(b - const Duration(hours: 2), a);
    });
  });

  group('DateTimeOperations', () {
    final cases = <String, (DateTime, DateTime)>{
      'addYears': (DateTime(2020, 12, 31).addYears(2), DateTime(2022, 12, 31)),
      'addYears from leap day clamps to Feb 28': (
        DateTime(2020, 2, 29).addYears(1),
        DateTime(2021, 2, 28),
      ),
      'addMonths clamps to the end of a shorter month': (
        DateTime(2020, 12, 31).addMonths(2),
        DateTime(2021, 2, 28),
      ),
      'addMonths into a leap February': (
        DateTime(2024, 1, 31).addMonths(1),
        DateTime(2024, 2, 29),
      ),
      'addMonths keeps the time and crosses years backwards': (
        DateTime(2024, 3, 31, 8, 30).addMonths(-13),
        DateTime(2023, 2, 28, 8, 30),
      ),
      'subtractMonths clamps': (
        DateTime(2024, 3, 31).subtractMonths(1),
        DateTime(2024, 2, 29),
      ),
      'subtractYears from leap day': (
        DateTime(2024, 2, 29).subtractYears(1),
        DateTime(2023, 2, 28),
      ),
      'addMonths': (DateTime(2020, 12, 31).addMonths(1), DateTime(2021, 1, 31)),
      'addMonths negative': (
        DateTime(2021, 1, 15).addMonths(-1),
        DateTime(2020, 12, 15),
      ),
      'addQuarters 1': (
        DateTime(2020, 12, 31).addQuarters(1),
        DateTime(2021, 3, 31),
      ),
      'addQuarters 2': (
        DateTime(2020, 12, 31).addQuarters(2),
        DateTime(2021, 6, 30),
      ),
      'addWeeks 1': (DateTime(2020, 12, 31).addWeeks(1), DateTime(2021, 1, 7)),
      'addWeeks 14': (
        DateTime(2020, 12, 31).addWeeks(14),
        DateTime(2021, 4, 8),
      ),
      'addDays 2': (DateTime(2020, 12, 31).addDays(2), DateTime(2021, 1, 2)),
      'addDays 14': (DateTime(2020, 12, 31).addDays(14), DateTime(2021, 1, 14)),
      'addDays keeps time': (
        DateTime(2024, 3, 15, 10, 30).addDays(1),
        DateTime(2024, 3, 16, 10, 30),
      ),
      'addWorkingDays': (
        DateTime(2024, 5, 1).addWorkingDays(10),
        DateTime(2024, 5, 15),
      ),
      'addWorkingDays from Friday': (
        DateTime(2024, 3, 15).addWorkingDays(1),
        DateTime(2024, 3, 18),
      ),
      'addWorkingDays zero': (
        DateTime(2024, 3, 16).addWorkingDays(0),
        DateTime(2024, 3, 16),
      ),
      'addHours': (
        DateTime(2020, 12, 31, 23).addHours(5),
        DateTime(2021, 1, 1, 4),
      ),
      'addMinutes': (
        DateTime(2020, 12, 31, 23, 45).addMinutes(15),
        DateTime(2021),
      ),
      'subtractYears': (
        DateTime(2022, 12, 31).subtractYears(2),
        DateTime(2020, 12, 31),
      ),
      'subtractYears 1': (
        DateTime(2021, 2, 28).subtractYears(1),
        DateTime(2020, 2, 28),
      ),
      'subtractMonths 2': (
        DateTime(2021, 2, 28).subtractMonths(2),
        DateTime(2020, 12, 28),
      ),
      'subtractMonths 1': (
        DateTime(2021, 1, 31).subtractMonths(1),
        DateTime(2020, 12, 31),
      ),
      'subtractQuarters 1': (
        DateTime(2021, 3, 31).subtractQuarters(1),
        DateTime(2020, 12, 31),
      ),
      'subtractQuarters 2': (
        DateTime(2021, 6, 30).subtractQuarters(2),
        DateTime(2020, 12, 30),
      ),
      'subtractDays 2': (
        DateTime(2021, 1, 2).subtractDays(2),
        DateTime(2020, 12, 31),
      ),
      'subtractDays 14': (
        DateTime(2021, 1, 15).subtractDays(14),
        DateTime(2021, 1, 1),
      ),
      'subtractWorkingDays': (
        DateTime(2024, 5, 31).subtractWorkingDays(10),
        DateTime(2024, 5, 17),
      ),
      'subtractWorkingDays from Monday': (
        DateTime(2024, 3, 18).subtractWorkingDays(1),
        DateTime(2024, 3, 15),
      ),
      'subtractHours': (
        DateTime(2021, 1, 1, 4).subtractHours(5),
        DateTime(2020, 12, 31, 23),
      ),
      'subtractMinutes': (
        DateTime(2020, 12, 31, 23, 59).subtractMinutes(15),
        DateTime(2020, 12, 31, 23, 44),
      ),
    };
    cases.forEach((name, pair) {
      test(name, () => expect(pair.$1, pair.$2));
    });

    test('UTC mode is preserved', () {
      final utc = DateTime.utc(2024, 3, 15);
      expect(utc.addYears(1).isUtc, isTrue);
      expect(utc.addMonths(1).isUtc, isTrue);
      expect(utc.addDays(1).isUtc, isTrue);
      expect(utc.subtractDays(1).isUtc, isTrue);
    });
  });
}
