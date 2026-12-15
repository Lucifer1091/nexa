import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

const _surface = Size(1200, 2000);

/// Pumps a button that runs [open] with a context below MyUILayer. Returns a
/// holder whose `value` is set once the future returned by [open] completes.
Future<_Result<T>> _pumpLauncher<T>(
  WidgetTester tester,
  Future<T> Function(BuildContext context) open,
) async {
  final result = _Result<T>();
  await _pumpRouted(
    tester,
    Builder(
      builder: (context) => Center(
        child: TextButton(
          onPressed: () {
            unawaited(
              open(context).then((value) {
                result
                  ..value = value
                  ..done = true;
              }),
            );
          },
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return result;
}

/// Like pumpApp, but [child] is the Navigator's home route, so dialogs and
/// bottom sheets can be pushed from its context (pumpApp puts the child above
/// the Navigator).
Future<void> _pumpRouted(WidgetTester tester, Widget child) =>
    pumpApp(tester, child, size: _surface);

/// Loads the real Geist and Lucide fonts. The default test font draws every
/// glyph one em wide (about twice a proportional font), so text in the
/// fixed-size calendar cells would overflow where the shipped font fits.
Future<void> _loadFonts() async {
  final geist = FontLoader('packages/nexa_theme/Geist')
    ..addFont(
      rootBundle.load('packages/nexa_theme/lib/fonts/geist/Geist-Variable.ttf'),
    );
  final lucide = FontLoader('packages/lucide_icons_flutter/Lucide')
    ..addFont(
      rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'),
    );
  await geist.load();
  await lucide.load();
}

class _Result<T> {
  T? value;
  bool done = false;
}

/// Finds a MyButton icon (drawn as a RichText glyph, not an Icon widget).
Finder _icon(IconData icon) => find.byWidgetPredicate(
  (widget) =>
      widget is RichText &&
      widget.text.toPlainText() == String.fromCharCode(icon.codePoint),
);

Future<void> _tapIcon(WidgetTester tester, IconData icon) async {
  await tester.tap(_icon(icon));
  await tester.pumpAndSettle();
}

/// Finds the day [day] of the month on show, skipping the faded days that
/// belong to the previous or next month.
Finder _inMonthDay(int day) {
  final inMonth = find.text('$day').evaluate().where((element) {
    var outside = false;
    element.visitAncestorElements((ancestor) {
      final widget = ancestor.widget;
      if (widget is Opacity && widget.opacity < 1) {
        outside = true;
        return false;
      }
      return true;
    });
    return !outside;
  });
  expect(inMonth, hasLength(1), reason: 'day $day');
  return find.byElementPredicate((e) => e == inMonth.single);
}

/// Taps the day [day] of the month on show.
Future<void> _tapDay(WidgetTester tester, int day) async {
  await tester.tap(_inMonthDay(day));
  await tester.pumpAndSettle();
}

/// Material localizations that start the week on Monday and name months in
/// German, like flutter_localizations does for `de`.
class _GermanMaterialLocalizations extends DefaultMaterialLocalizations {
  const _GermanMaterialLocalizations();

  @override
  int get firstDayOfWeekIndex => 1;

  @override
  String formatMonthYear(DateTime date) => DateFormat.yMMMM('de').format(date);
}

/// Provides [localizations] for any locale.
class _FixedDelegate<T> extends LocalizationsDelegate<T> {
  const _FixedDelegate(this.localizations);

  final T localizations;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<T> load(Locale locale) => SynchronousFuture(localizations);

  @override
  bool shouldReload(_FixedDelegate<T> old) => false;
}

/// Opens the date picker on 10 March 2024 in an app running in [locale].
Future<void> _pumpLocalizedPicker(
  WidgetTester tester,
  Locale locale,
  MaterialLocalizations localizations,
) async {
  setSurface(tester, _surface);
  await tester.pumpWidget(
    MaterialApp(
      // The app stays English (WidgetsApp would warn about delegates for a
      // locale it can't fully support); the override below switches the
      // locale and Material localizations for everything under it.
      builder: (context, navigator) => Localizations.override(
        context: context,
        locale: locale,
        delegates: [_FixedDelegate<MaterialLocalizations>(localizations)],
        child: MyUILayer(
          theme: MyColorScheme.fromName('blue'),
          child: navigator!,
        ),
      ),
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () => unawaited(
                MyDatePicker.date(
                  context: context,
                  initial: DateTime(2024, 3, 10),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

/// Horizontal centre of the widget [finder] finds.
double _x(WidgetTester tester, Finder finder) => tester.getCenter(finder).dx;

Finder _byTypeName(String name) =>
    find.byWidgetPredicate((widget) => widget.runtimeType.toString() == name);

double _sin(double radians) => math.sin(radians);
double _cos(double radians) => math.cos(radians);

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(_loadFonts);

  group('MyDatePicker.date', () {
    testWidgets('OK returns the tapped day', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) =>
            MyDatePicker.date(context: context, initial: DateTime(2024, 3, 10)),
      );
      expect(find.text('Select date'), findsOneWidget);
      expect(find.text('March 2024'), findsOneWidget);

      await _tapDay(tester, 15);
      await _tapText(tester, 'OK');

      expect(result.done, isTrue);
      expect(result.value, DateTime(2024, 3, 15));
      expect(find.text('Select date'), findsNothing);
      await disposeApp(tester);
    });

    testWidgets('Cancel returns null', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) =>
            MyDatePicker.date(context: context, initial: DateTime(2024, 3, 10)),
      );
      await _tapText(tester, 'Cancel');
      expect(result.done, isTrue);
      expect(result.value, isNull);
      await disposeApp(tester);
    });

    testWidgets('tapping the selected day deselects it', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) =>
            MyDatePicker.date(context: context, initial: DateTime(2024, 3, 10)),
      );
      await _tapDay(tester, 10);
      await _tapText(tester, 'OK');
      expect(result.done, isTrue);
      expect(result.value, isNull);
      await disposeApp(tester);
    });

    testWidgets('arrows page months, header drills into month and year', (
      tester,
    ) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.date(
          context: context,
          initial: DateTime(2024, 3, 10),
          showOutsideDays: false,
        ),
      );

      await _tapIcon(tester, LucideIcons.arrowRight);
      expect(find.text('April 2024'), findsOneWidget);
      await _tapIcon(tester, LucideIcons.arrowLeft);
      await _tapIcon(tester, LucideIcons.arrowLeft);
      expect(find.text('February 2024'), findsOneWidget);

      // Header -> month view.
      await _tapText(tester, 'February 2024');
      expect(find.text('2024'), findsOneWidget);
      await _tapIcon(tester, LucideIcons.arrowRight);
      expect(find.text('2025'), findsOneWidget);
      await _tapIcon(tester, LucideIcons.arrowLeft);

      // Month view header -> year view.
      await _tapText(tester, '2024');
      expect(find.text('2030'), findsOneWidget);
      await _tapIcon(tester, LucideIcons.arrowRight);
      expect(find.text('2040'), findsOneWidget);
      await _tapIcon(tester, LucideIcons.arrowLeft);

      // Pick a year, then a month, then a day.
      await _tapText(tester, '2030');
      expect(find.text('2030'), findsOneWidget);
      await _tapText(tester, 'Jun');
      expect(find.text('June 2030'), findsOneWidget);
      await _tapDay(tester, 20);
      await _tapText(tester, 'OK');

      expect(result.value, DateTime(2030, 6, 20));
      await disposeApp(tester);
    });

    testWidgets('days outside first/last date are disabled', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.date(
          context: context,
          initial: DateTime(2024, 3, 10),
          firstDate: DateTime(2024, 3, 5),
          lastDate: DateTime(2024, 3, 20),
          stateBuilder: (date) =>
              date.day == 12 ? MyDateState.disabled : MyDateState.enabled,
        ),
      );

      // Paging is blocked at both ends.
      await _tapIcon(tester, LucideIcons.arrowLeft);
      expect(find.text('March 2024'), findsOneWidget);
      await _tapIcon(tester, LucideIcons.arrowRight);
      expect(find.text('March 2024'), findsOneWidget);

      await _tapDay(tester, 25); // after lastDate: ignored
      await _tapDay(tester, 12); // disabled by stateBuilder: ignored
      await _tapText(tester, 'OK');
      expect(result.value, DateTime(2024, 3, 10));
      await disposeApp(tester);
    });

    testWidgets('month and year views respect bounds', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.date(
          context: context,
          initial: DateTime(2010, 1, 1),
          firstDate: DateTime(2020, 3, 1),
          lastDate: DateTime(2021, 10, 31),
        ),
      );
      // Initial view clamps to firstDate.
      expect(find.text('March 2020'), findsOneWidget);
      await _tapText(tester, 'March 2020');
      await _tapIcon(tester, LucideIcons.arrowLeft);
      expect(find.text('2020'), findsOneWidget);
      await _tapIcon(tester, LucideIcons.arrowRight);
      await _tapIcon(tester, LucideIcons.arrowRight);
      expect(find.text('2021'), findsOneWidget);
      await _tapText(tester, '2021');
      // 16-year window 2016..2031: paging is clamped both ways.
      await _tapIcon(tester, LucideIcons.arrowLeft);
      await _tapIcon(tester, LucideIcons.arrowRight);
      expect(find.text('2016'), findsOneWidget);
      await _tapText(tester, '2025'); // out of range: ignored
      await _tapText(tester, '2020');
      await _tapText(tester, 'Apr');
      expect(find.text('April 2020'), findsOneWidget);
      await _tapText(tester, 'Cancel');
      expect(result.value, isNull);
      await disposeApp(tester);
    });
  });

  group('MyDatePicker.dates', () {
    testWidgets('collects several days and deselects', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.dates(
          context: context,
          initial: [DateTime(2024, 3, 1)],
        ),
      );
      await _tapDay(tester, 5);
      await _tapDay(tester, 7);
      await _tapDay(tester, 1);
      await _tapText(tester, 'OK');
      expect(result.value, [DateTime(2024, 3, 5), DateTime(2024, 3, 7)]);
      await disposeApp(tester);
    });

    testWidgets('max caps the number of days', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.dates(
          context: context,
          initial: [DateTime(2024, 3, 1)],
          max: 2,
        ),
      );
      await _tapDay(tester, 5);
      await _tapDay(tester, 7); // over max: ignored
      await _tapText(tester, 'OK');
      expect(result.value, [DateTime(2024, 3, 1), DateTime(2024, 3, 5)]);
      await disposeApp(tester);
    });

    testWidgets('min only limits removing days, not adding them', (
      tester,
    ) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.dates(
          context: context,
          initial: [DateTime(2024, 3, 1), DateTime(2024, 3, 2)],
          min: 2,
        ),
      );
      await _tapDay(tester, 2); // would drop below min: ignored
      await _tapDay(tester, 9); // adding is always allowed
      await _tapText(tester, 'OK');
      expect(result.value, [
        DateTime(2024, 3, 1),
        DateTime(2024, 3, 2),
        DateTime(2024, 3, 9),
      ]);
      await disposeApp(tester);
    });
  });

  group('MyDatePicker.month and year', () {
    testWidgets('month picker returns the chosen month', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.month(
          context: context,
          initialMonth: DateTime(2024, 3),
          firstDate: DateTime(2023),
          lastDate: DateTime(2025, 12),
        ),
      );
      expect(find.text('Select month'), findsOneWidget);
      await _tapIcon(tester, LucideIcons.arrowRight);
      await _tapIcon(tester, LucideIcons.arrowRight);
      expect(find.text('2025'), findsOneWidget);
      await _tapIcon(tester, LucideIcons.arrowLeft);
      await _tapIcon(tester, LucideIcons.arrowLeft);
      await _tapIcon(tester, LucideIcons.arrowLeft);
      expect(find.text('2023'), findsOneWidget);
      await _tapText(tester, 'Aug');
      await _tapText(tester, 'OK');
      expect(result.value, DateTime(2023, 8));
      await disposeApp(tester);
    });

    testWidgets('month picker cancel returns null', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.month(context: context),
      );
      await _tapText(tester, 'Cancel');
      expect(result.done, isTrue);
      expect(result.value, isNull);
      await disposeApp(tester);
    });

    testWidgets('year picker pages and returns the chosen year', (
      tester,
    ) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.year(
          context: context,
          initialYear: 2024,
          firstDate: DateTime(2010),
          lastDate: DateTime(2040),
          stateBuilder: (date) =>
              date.year == 2021 ? MyDateState.disabled : MyDateState.enabled,
        ),
      );
      expect(find.text('Select year'), findsOneWidget);
      expect(find.text('2016 – 2031'), findsOneWidget);
      await _tapIcon(tester, LucideIcons.arrowRight);
      expect(find.text('2032 – 2047'), findsOneWidget);
      await _tapIcon(tester, LucideIcons.arrowRight);
      expect(find.text('2032 – 2047'), findsOneWidget);
      await _tapIcon(tester, LucideIcons.arrowLeft);
      await _tapIcon(tester, LucideIcons.arrowLeft);
      expect(find.text('2000 – 2015'), findsOneWidget);
      await _tapIcon(tester, LucideIcons.arrowLeft);
      expect(find.text('2000 – 2015'), findsOneWidget);
      await _tapText(tester, '2005'); // before firstDate: ignored
      await _tapText(tester, '2012');
      await _tapText(tester, 'OK');
      expect(result.value, 2012);
      await disposeApp(tester);
    });

    testWidgets('year picker cancel returns null', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.year(context: context),
      );
      await _tapText(tester, 'Cancel');
      expect(result.done, isTrue);
      expect(result.value, isNull);
      await disposeApp(tester);
    });
  });

  group('MyDatePicker.time', () {
    testWidgets('OK returns the initial time', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.time(
          context: context,
          initial: const TimeOfDay(hour: 9, minute: 30),
        ),
      );
      expect(find.text('Select time'), findsOneWidget);
      await _tapText(tester, 'OK');
      expect(result.value, const TimeOfDay(hour: 9, minute: 30));
      await disposeApp(tester);
    });

    testWidgets('switching to PM and picking a minute', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.time(
          context: context,
          initial: const TimeOfDay(hour: 9, minute: 30),
        ),
      );
      await _tapText(tester, 'PM');
      // Switch to minutes by tapping the minute control.
      await _tapText(tester, '30');
      await _tapText(tester, 'OK');
      expect(result.value?.period, DayPeriod.pm);
      expect(result.value?.hour, 21);
      await disposeApp(tester);
    });

    testWidgets('24 hour format and cancel', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.time(
          context: context,
          initial: const TimeOfDay(hour: 18, minute: 5),
          use24HrFormat: true,
        ),
      );
      expect(find.text('18'), findsWidgets);
      await _tapText(tester, 'Cancel');
      expect(result.done, isTrue);
      expect(result.value, isNull);
      await disposeApp(tester);
    });
  });

  group('time dial', () {
    testWidgets('tapping the dial picks an hour then a minute', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.time(
          context: context,
          initial: const TimeOfDay(hour: 9, minute: 30),
        ),
      );
      final dial = _byTypeName('_Dial');
      final rect = tester.getRect(dial);
      // Tap at three o'clock: hour 3, then the picker moves to minutes.
      await tester.tapAt(rect.centerRight - const Offset(20, 0));
      await tester.pumpAndSettle();
      // Twelve o'clock on the minute dial is minute 0.
      await tester.tapAt(rect.topCenter + const Offset(0, 20));
      await tester.pumpAndSettle();
      await _tapText(tester, 'OK');
      expect(result.value, const TimeOfDay(hour: 3, minute: 0));
      await disposeApp(tester);
    });

    testWidgets('dragging the dial moves the hand', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.time(
          context: context,
          initial: const TimeOfDay(hour: 13, minute: 0),
          use24HrFormat: true,
        ),
      );
      final rect = tester.getRect(_byTypeName('_Dial'));
      final gesture = await tester.startGesture(
        rect.topCenter + const Offset(0, 20),
      );
      await tester.pump();
      await gesture.moveTo(rect.centerRight - const Offset(20, 0));
      await tester.pump();
      await gesture.moveTo(rect.bottomCenter - const Offset(0, 20));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      // Switch to minutes with the minute control and drag there too.
      await _tapText(tester, '00');
      final minuteGesture = await tester.startGesture(
        rect.centerLeft + const Offset(20, 0),
      );
      await tester.pump();
      await minuteGesture.moveTo(rect.topCenter + const Offset(0, 20));
      await tester.pump();
      await minuteGesture.up();
      await tester.pumpAndSettle();
      await _tapText(tester, 'OK');
      expect(result.value, isNotNull);
      expect(result.value!.minute, 0);
      await disposeApp(tester);
    });

    testWidgets('time range auto adjusts the end after the start', (
      tester,
    ) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.timeRange(
          context: context,
          startTime: const TimeOfDay(hour: 8, minute: 0),
          endTime: const TimeOfDay(hour: 9, minute: 0),
        ),
      );
      // Move the start to PM: later than the end, so the end follows.
      await _tapText(tester, 'PM');
      await _tapText(tester, 'Next');
      await _tapText(tester, 'OK');
      expect(result.value?.start, const TimeOfDay(hour: 20, minute: 0));
      expect(result.value?.end.hour, 20);
      await disposeApp(tester);
    });
  });

  group('duration dial', () {
    testWidgets('dragging a quarter turn adds fifteen minutes', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.duration(context: context),
      );
      expect(find.text('Select duration'), findsOneWidget);
      final rect = tester.getRect(_byTypeName('_Dial'));
      final gesture = await tester.startGesture(
        rect.topCenter + const Offset(0, 30),
      );
      await tester.pump();
      for (final angle in [0.1, 0.2, 0.3, 0.4, 0.5]) {
        await gesture.moveTo(
          rect.center +
              Offset(
                rect.width / 2.5 * _sin(angle * math.pi),
                -rect.height / 2.5 * _cos(angle * math.pi),
              ),
        );
        await tester.pump();
      }
      await gesture.up();
      await tester.pumpAndSettle();
      await _tapText(tester, 'OK');
      expect(result.value, const Duration(minutes: 15));
      await disposeApp(tester);
    });

    testWidgets('tapping the dial, bounds and cancel', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.duration(
          context: context,
          initial: const Duration(hours: 1, minutes: 10),
          baseUnit: MyBaseUnit.second,
          upperBound: const Duration(minutes: 90),
          lowerBound: const Duration(minutes: 1),
          snapTo: 5,
        ),
      );
      final rect = tester.getRect(_byTypeName('_Dial'));
      await tester.tapAt(rect.centerRight - const Offset(30, 0));
      await tester.pumpAndSettle();
      await _tapText(tester, 'Cancel');
      expect(result.done, isTrue);
      expect(result.value, isNull);
      await disposeApp(tester);
    });

    for (final unit in [MyBaseUnit.millisecond, MyBaseUnit.hour]) {
      testWidgets('renders base unit $unit', (tester) async {
        final result = await _pumpLauncher(
          tester,
          (context) => MyDatePicker.duration(
            context: context,
            initial: const Duration(hours: 2),
            baseUnit: unit,
          ),
        );
        final rect = tester.getRect(_byTypeName('_Dial'));
        await tester.tapAt(rect.centerLeft + const Offset(30, 0));
        await tester.pumpAndSettle();
        await _tapText(tester, 'OK');
        expect(result.value, isNotNull);
        await disposeApp(tester);
      });
    }
  });

  group('MyDatePicker.timeRange', () {
    testWidgets('Next, Back and OK return a range', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.timeRange(
          context: context,
          startTime: const TimeOfDay(hour: 8, minute: 0),
          endTime: const TimeOfDay(hour: 10, minute: 0),
        ),
      );
      expect(find.text('Select time range'), findsOneWidget);
      await _tapText(tester, 'Next');
      await _tapText(tester, 'Back');
      await _tapText(tester, 'Next');
      await _tapText(tester, 'OK');
      expect(result.value?.start, const TimeOfDay(hour: 8, minute: 0));
      expect(result.value?.end, const TimeOfDay(hour: 10, minute: 0));
      await disposeApp(tester);
    });

    testWidgets('Cancel returns null', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) =>
            MyDatePicker.timeRange(context: context, use24HrFormat: true),
      );
      await _tapText(tester, 'Cancel');
      expect(result.done, isTrue);
      expect(result.value, isNull);
      await disposeApp(tester);
    });
  });

  group('MyDatePicker.dateTime', () {
    testWidgets('date then time combine into one value', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.dateTime(
          context: context,
          initial: DateTime(2024, 3, 10, 14, 45),
        ),
      );
      await _tapDay(tester, 12);
      await _tapText(tester, 'OK');
      expect(find.text('Select time'), findsOneWidget);
      await _tapText(tester, 'OK');
      expect(result.value, DateTime(2024, 3, 12, 14, 45));
      await disposeApp(tester);
    });
  });

  group('MyDatePicker.range', () {
    testWidgets('opens and cancels', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.range(
          context: context,
          firstDate: DateTime(1990),
          lastDate: DateTime(2099),
          initialDateRange: DateTimeRange(
            start: DateTime(2024, 3, 4),
            end: DateTime(2024, 3, 8),
          ),
        ),
      );
      expect(find.text('Select range'), findsOneWidget);
      await _tapText(tester, 'Cancel');
      expect(result.done, isTrue);
      expect(result.value, isNull);
      await disposeApp(tester);
    });

    testWidgets('tapping a start and an end day returns the range', (
      tester,
    ) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.range(
          context: context,
          firstDate: DateTime(2024, 3),
          lastDate: DateTime(2024, 4, 30),
          currentDate: DateTime(2024, 3, 15),
          showQuickSelector: false,
        ),
      );
      await tester.tap(find.text('4').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('8').first);
      await tester.pumpAndSettle();
      await _tapText(tester, 'OK');
      expect(
        result.value,
        DateTimeRange(start: DateTime(2024, 3, 4), end: DateTime(2024, 3, 8)),
      );
      await disposeApp(tester);
    });

    testWidgets('a day before the start restarts the range', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.range(
          context: context,
          firstDate: DateTime(2024, 3),
          lastDate: DateTime(2024, 4, 30),
          showQuickSelector: false,
        ),
      );
      await tester.tap(find.text('10').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('6').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('9').first);
      await tester.pumpAndSettle();
      // A third tap starts a new range.
      await tester.tap(find.text('2').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('3').first);
      await tester.pumpAndSettle();
      await _tapText(tester, 'OK');
      expect(
        result.value,
        DateTimeRange(start: DateTime(2024, 3, 2), end: DateTime(2024, 3, 3)),
      );
      await disposeApp(tester);
    });

    testWidgets('min and max range days limit the end day', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.range(
          context: context,
          firstDate: DateTime(2024, 3),
          lastDate: DateTime(2024, 4, 30),
          minRangeDays: 3,
          maxRangeDays: 5,
          selectableDayPredicate: (day, start, end) => day.day != 13,
          showQuickSelector: false,
        ),
      );
      await tester.tap(find.text('10').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('11').first); // too short: ignored
      await tester.pumpAndSettle();
      await tester.tap(find.text('13').first); // predicate: ignored
      await tester.pumpAndSettle();
      await tester.tap(find.text('20').first); // too long: ignored
      await tester.pumpAndSettle();
      await tester.tap(find.text('12').first);
      await tester.pumpAndSettle();
      await _tapText(tester, 'OK');
      expect(
        result.value,
        DateTimeRange(start: DateTime(2024, 3, 10), end: DateTime(2024, 3, 12)),
      );
      await disposeApp(tester);
    });

    testWidgets('quick selector presets fill and clear the range', (
      tester,
    ) async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.range(context: context),
      );
      expect(find.text('Last 7 days'), findsOneWidget);
      await _tapText(tester, 'Last 3 days');
      await _tapText(tester, 'Clear');
      await _tapText(tester, 'Last 7 days');
      await _tapText(tester, 'OK');
      expect(
        result.value,
        DateTimeRange(
          start: today.subtract(const Duration(days: 7)),
          end: today.subtract(const Duration(days: 1)),
        ),
      );
      await disposeApp(tester);
    });
  });

  group('MyDateField', () {
    testWidgets('date mode shows the placeholder, then the picked date', (
      tester,
    ) async {
      final changes = <DateTime?>[];
      await _pumpRouted(
        tester,
        MyDateField(
          placeholder: 'Pick a date',
          selected: null,
          firstDate: DateTime(2024, 3),
          lastDate: DateTime(2024, 3, 31),
          selectableDayPredicate: (day) => day.day != 15,
          trailing: const Icon(Icons.expand_more),
          leading: const Icon(Icons.calendar_today),
          onChanged: changes.add,
        ),
      );
      expect(find.text('Pick a date'), findsOneWidget);
      await tester.tap(find.text('Pick a date'));
      await tester.pumpAndSettle();
      expect(find.text('March 2024'), findsOneWidget);
      await _tapDay(tester, 15); // disabled by selectableDayPredicate
      await _tapDay(tester, 14);
      await _tapText(tester, 'OK');
      expect(changes, [DateTime(2024, 3, 14)]);
      expect(find.text('Mar 14, 2024'), findsOneWidget);

      // Reopening starts from the current value; cancel keeps it.
      await tester.tap(find.text('Mar 14, 2024'));
      await tester.pumpAndSettle();
      await _tapText(tester, 'Cancel');
      expect(changes, hasLength(1));
      expect(find.text('Mar 14, 2024'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('custom formatDate and onTap override', (tester) async {
      var taps = 0;
      await _pumpRouted(
        tester,
        MyDateField(
          selected: DateTime(2024, 1, 2),
          formatDate: (date) => 'day ${date.day}',
          onTap: () => taps++,
        ),
      );
      expect(find.text('day 2'), findsOneWidget);
      await tester.tap(find.text('day 2'));
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(find.text('Select date'), findsNothing);
      await disposeApp(tester);
    });

    testWidgets('disabled field does not open the picker', (tester) async {
      await _pumpRouted(
        tester,
        const MyDateField(placeholder: 'Disabled', enabled: false),
      );
      await tester.tap(find.text('Disabled'));
      await tester.pumpAndSettle();
      expect(find.text('Select date'), findsNothing);
      await disposeApp(tester);
    });

    testWidgets('time mode', (tester) async {
      final changes = <DateTime?>[];
      await _pumpRouted(
        tester,
        MyDateField(
          mode: MyDateTimeFieldPickerMode.time,
          selected: DateTime(2024, 1, 1, 9, 30),
          onChanged: changes.add,
        ),
      );
      expect(find.text('09:30 AM'), findsOneWidget);
      await tester.tap(find.text('09:30 AM'));
      await tester.pumpAndSettle();
      await _tapText(tester, 'PM');
      await _tapText(tester, 'OK');
      expect(changes.single?.hour, 21);
      expect(changes.single?.minute, 30);
      await disposeApp(tester);
    });

    testWidgets('dateTime mode', (tester) async {
      final changes = <DateTime?>[];
      await _pumpRouted(
        tester,
        MyDateField(
          mode: MyDateTimeFieldPickerMode.dateTime,
          selected: DateTime(2024, 3, 10, 8, 15),
          onChanged: changes.add,
        ),
      );
      expect(find.text('Mar 10, 2024 08:15 AM'), findsOneWidget);
      await tester.tap(find.text('Mar 10, 2024 08:15 AM'));
      await tester.pumpAndSettle();
      await _tapDay(tester, 11);
      await _tapText(tester, 'OK');
      await _tapText(tester, 'OK');
      expect(changes, [DateTime(2024, 3, 11, 8, 15)]);
      await disposeApp(tester);
    });

    testWidgets('month, monthYear and year modes', (tester) async {
      final changes = <DateTime?>[];
      await _pumpRouted(
        tester,
        Column(
          children: [
            MyDateField(
              mode: MyDateTimeFieldPickerMode.month,
              selected: DateTime(2024, 3),
              onChanged: changes.add,
            ),
            MyDateField(
              mode: MyDateTimeFieldPickerMode.monthYear,
              selected: DateTime(2024, 5),
              onChanged: changes.add,
            ),
            MyDateField(
              mode: MyDateTimeFieldPickerMode.year,
              selected: DateTime(2024),
              onChanged: changes.add,
            ),
          ],
        ),
      );
      expect(find.text('March'), findsOneWidget);
      expect(find.text('May, 2024'), findsOneWidget);
      expect(find.text('2024'), findsOneWidget);

      await tester.tap(find.text('March'));
      await tester.pumpAndSettle();
      await _tapText(tester, 'Jul');
      await _tapText(tester, 'OK');
      expect(find.text('July'), findsOneWidget);

      await tester.tap(find.text('May, 2024'));
      await tester.pumpAndSettle();
      await _tapText(tester, 'Feb');
      await _tapText(tester, 'OK');
      expect(find.text('February, 2024'), findsOneWidget);

      await tester.tap(find.text('2024'));
      await tester.pumpAndSettle();
      await _tapText(tester, '2027');
      await _tapText(tester, 'OK');
      expect(find.text('2027'), findsOneWidget);

      expect(changes, [DateTime(2024, 7), DateTime(2024, 2), DateTime(2027)]);
      await disposeApp(tester);
    });

    testWidgets('range mode reports the range and keeps it on cancel', (
      tester,
    ) async {
      final changes = <DateTimeRange?>[];
      await _pumpRouted(
        tester,
        MyDateField(
          mode: MyDateTimeFieldPickerMode.range,
          placeholder: 'From - To',
          firstDate: DateTime(2024, 3),
          lastDate: DateTime(2024, 4, 30),
          onRangeChanged: changes.add,
        ),
      );
      await tester.tap(find.text('From - To'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('4').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('6').first);
      await tester.pumpAndSettle();
      await _tapText(tester, 'OK');
      expect(changes, [
        DateTimeRange(start: DateTime(2024, 3, 4), end: DateTime(2024, 3, 6)),
      ]);
      expect(find.text('Mar 4, 2024 - Mar 6, 2024'), findsOneWidget);

      await tester.tap(find.text('Mar 4, 2024 - Mar 6, 2024'));
      await tester.pumpAndSettle();
      await _tapText(tester, 'Cancel');
      expect(changes, hasLength(1));
      expect(find.text('Mar 4, 2024 - Mar 6, 2024'), findsOneWidget);
      await disposeApp(tester);
    });
  });

  group('form fields', () {
    testWidgets('MyDateFormField validates and accepts a date', (tester) async {
      final formKey = GlobalKey<MyFormState>();
      DateTime? changed;
      await _pumpRouted(
        tester,
        MyForm(
          key: formKey,
          child: Column(
            children: [
              MyDateFormField(
                id: 'dob',
                placeholder: 'Birthday',
                label: const Text('Date of birth'),
                description: const Text('Used for your age'),
                initialValue: null,
                onChanged: (value) => changed = value,
                validator: (value) => value == null ? 'Required' : null,
              ),
            ],
          ),
        ),
      );
      expect(find.text('Date of birth'), findsOneWidget);
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Required'), findsOneWidget);

      await tester.tap(find.text('Birthday'));
      await tester.pumpAndSettle();
      await _tapText(tester, 'OK'); // today is preselected
      expect(changed, isNotNull);
      expect(formKey.currentState!.validate(), isTrue);
      await tester.pump();
      expect(find.text('Required'), findsNothing);
      await disposeApp(tester);
    });

    testWidgets('MyDateRangeFormField validates', (tester) async {
      final formKey = GlobalKey<MyFormState>();
      await _pumpRouted(
        tester,
        MyForm(
          key: formKey,
          child: MyDateRangeFormField(
            id: 'range',
            placeholder: 'Pick range',
            label: const Text('Range'),
            validator: (value) => value == null ? 'Range required' : null,
          ),
        ),
      );
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Range required'), findsOneWidget);
      await tester.tap(find.text('Pick range'));
      await tester.pumpAndSettle();
      await _tapText(tester, 'Last 7 days');
      await _tapText(tester, 'OK');
      expect(formKey.currentState!.validate(), isTrue);
      await tester.pump();
      expect(find.text('Range required'), findsNothing);
      await disposeApp(tester);
    });
  });

  group('MyDatePicker.duration', () {
    testWidgets('opens and confirms', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.duration(
          context: context,
          initial: const Duration(minutes: 15),
        ),
      );
      await _tapText(tester, 'OK');
      expect(result.value, const Duration(minutes: 15));
      await disposeApp(tester);
    });
  });

  group('MyDatePicker.date localisation', () {
    setUpAll(() => initializeDateFormatting('de'));

    testWidgets('English starts the week on Sunday', (tester) async {
      await _pumpLauncher(
        tester,
        (context) =>
            MyDatePicker.date(context: context, initial: DateTime(2024, 3, 10)),
      );
      const header = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
      for (var i = 1; i < header.length; i++) {
        expect(
          _x(tester, find.text(header[i - 1])),
          lessThan(_x(tester, find.text(header[i]))),
          reason: header[i],
        );
      }
      // 1 March 2024 was a Friday.
      expect(
        _x(tester, _inMonthDay(1)),
        moreOrLessEquals(_x(tester, find.text('Fri')), epsilon: 1),
      );
    });

    testWidgets('German names, Monday first', (tester) async {
      await _pumpLocalizedPicker(
        tester,
        const Locale('de'),
        const _GermanMaterialLocalizations(),
      );
      expect(find.text('März 2024'), findsOneWidget);
      const header = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
      for (var i = 1; i < header.length; i++) {
        expect(
          _x(tester, find.text(header[i - 1])),
          lessThan(_x(tester, find.text(header[i]))),
          reason: header[i],
        );
      }
      expect(
        _x(tester, _inMonthDay(1)),
        moreOrLessEquals(_x(tester, find.text('Fr')), epsilon: 1),
      );
      // Sunday the 31st ends the last row instead of starting a new one.
      expect(
        _x(tester, _inMonthDay(31)),
        moreOrLessEquals(_x(tester, find.text('So')), epsilon: 1),
      );

      await _tapText(tester, 'März 2024');
      expect(find.text('Mär'), findsOneWidget);
      expect(find.text('Dez'), findsOneWidget);
    });

    testWidgets('a locale without date data falls back to English names', (
      tester,
    ) async {
      await _pumpLocalizedPicker(
        tester,
        const Locale('xx'),
        const DefaultMaterialLocalizations(),
      );
      expect(find.text('March 2024'), findsOneWidget);
      expect(find.text('Sun'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('regressions', () {
    testWidgets('multi selection copies the value and deselects by day', (
      tester,
    ) async {
      final changes = <MyCalendarValue?>[];
      // An unmodifiable list, with a selected date that isn't midnight.
      final initial = MyCalendarValue.multi(
        List.unmodifiable([DateTime(2024, 3, 1), DateTime(2024, 3, 5, 10, 30)]),
      );
      await _pumpLauncher(
        tester,
        (context) => MyDialog.show<MyCalendarValue?>(
          context: context,
          builder: (_) => MyCalendarPickerDialog(
            selectionMode: MyCalendarSelectionMode.multi,
            initial: initial,
            onChanged: changes.add,
          ),
        ),
      );
      await _tapDay(tester, 7);
      expect(tester.takeException(), isNull);
      expect(initial.dates, hasLength(2));
      expect(changes.last, isNot(initial));
      await _tapDay(tester, 5);
      expect((changes.last! as MyMultiCalendarValue).dates, [
        DateTime(2024, 3, 1),
        DateTime(2024, 3, 7),
      ]);
      await _tapText(tester, 'Cancel');
      await disposeApp(tester);
    });

    test('equal multi values have equal hash codes', () {
      final a = MyCalendarValue.multi([DateTime(2024, 3, 1)]);
      final b = MyCalendarValue.multi([DateTime(2024, 3, 1)]);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    testWidgets('bounds with a time of day keep their own day', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.date(
          context: context,
          initial: DateTime(2024, 3, 12),
          firstDate: DateTime(2024, 3, 10, 15),
          lastDate: DateTime(2024, 3, 20, 8),
        ),
      );
      await _tapDay(tester, 20);
      await _tapDay(tester, 10);
      await _tapText(tester, 'OK');
      expect(result.value, DateTime(2024, 3, 10));
      await disposeApp(tester);
    });

    testWidgets('month view compares bounds by month', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.month(
          context: context,
          initialMonth: DateTime(2024, 5),
          firstDate: DateTime(2024, 3, 31, 12),
          lastDate: DateTime(2024, 12),
        ),
      );
      await _tapText(tester, 'Mar');
      await _tapText(tester, 'OK');
      expect(result.value, DateTime(2024, 3));
      await disposeApp(tester);
    });

    testWidgets('month view disables a month only when all its days are', (
      tester,
    ) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.month(
          context: context,
          initialMonth: DateTime(2024, 5),
          // Weekends and all of July are disabled; June 1st is a Saturday.
          stateBuilder: (date) =>
              date.weekday >= DateTime.saturday || date.month == 7
              ? MyDateState.disabled
              : MyDateState.enabled,
        ),
      );
      await _tapText(tester, 'Jul'); // ignored
      await _tapText(tester, 'Jun');
      await _tapText(tester, 'OK');
      expect(result.value, DateTime(2024, 6));
      await disposeApp(tester);
    });

    testWidgets('default initial date is clamped to the bounds', (
      tester,
    ) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.date(
          context: context,
          firstDate: DateTime(2020),
          lastDate: DateTime(2020, 1, 15),
        ),
      );
      await _tapText(tester, 'OK');
      expect(result.value, DateTime(2020, 1, 15));
      await disposeApp(tester);
    });

    testWidgets('month dialog paging stays within firstDate', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.month(
          context: context,
          initialMonth: DateTime(2024, 3),
          firstDate: DateTime(2023, 6),
          lastDate: DateTime(2024, 12),
        ),
      );
      await _tapIcon(tester, LucideIcons.arrowLeft);
      await _tapText(tester, 'OK');
      expect(result.value, DateTime(2023, 6));
      await disposeApp(tester);
    });

    testWidgets('dates: deselecting all returns an empty list', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.dates(
          context: context,
          initial: [DateTime(2024, 3, 1)],
        ),
      );
      await _tapDay(tester, 1);
      await _tapText(tester, 'OK');
      expect(result.done, isTrue);
      expect(result.value, isEmpty);
      await disposeApp(tester);
    });

    testWidgets('dates: OK waits until min dates are selected', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.dates(
          context: context,
          initial: [DateTime(2024, 3, 1)],
          min: 2,
        ),
      );
      await _tapText(tester, 'OK'); // one date: ignored
      expect(result.done, isFalse);
      await _tapDay(tester, 4);
      await _tapText(tester, 'OK');
      expect(result.value, [DateTime(2024, 3, 1), DateTime(2024, 3, 4)]);
      await disposeApp(tester);
    });

    testWidgets('range length counts calendar days', (tester) async {
      // 9 to 11 March 2024 spans the US daylight saving change; run with
      // TZ=America/New_York to exercise it.
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.range(
          context: context,
          firstDate: DateTime(2024, 3),
          lastDate: DateTime(2024, 3, 31),
          minRangeDays: 3,
          maxRangeDays: 3,
          showQuickSelector: false,
        ),
      );
      await tester.tap(find.text('9').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('11').first);
      await tester.pumpAndSettle();
      await _tapText(tester, 'OK');
      expect(
        result.value,
        DateTimeRange(start: DateTime(2024, 3, 9), end: DateTime(2024, 3, 11)),
      );
      await disposeApp(tester);
    });

    testWidgets('quick ranges that break the rules are not offered', (
      tester,
    ) async {
      await _pumpLauncher(
        tester,
        (context) => MyDatePicker.range(context: context, minRangeDays: 10),
      );
      expect(find.text('Last 3 days'), findsNothing);
      expect(find.text('Last 7 days'), findsNothing);
      expect(find.text('Last 15 days'), findsOneWidget);
      await _tapText(tester, 'Cancel');
      await disposeApp(tester);
    });

    testWidgets('time range auto adjust compares minutes', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.timeRange(
          context: context,
          startTime: const TimeOfDay(hour: 10, minute: 45),
          endTime: const TimeOfDay(hour: 11, minute: 30),
        ),
      );
      await _tapText(tester, 'PM'); // start 22:45, after the end
      await _tapText(tester, 'Next');
      await _tapText(tester, 'OK');
      expect(result.value?.start, const TimeOfDay(hour: 22, minute: 45));
      expect(result.value?.end, const TimeOfDay(hour: 22, minute: 45));
      await disposeApp(tester);
    });

    testWidgets('time range without an end never ends before the start', (
      tester,
    ) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.timeRange(
          context: context,
          startTime: const TimeOfDay(hour: 23, minute: 59),
        ),
      );
      await _tapText(tester, 'Next');
      await _tapText(tester, 'OK');
      expect(result.value?.end, const TimeOfDay(hour: 23, minute: 59));
      await disposeApp(tester);
    });

    testWidgets('tapping the duration dial changes the value', (tester) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.duration(context: context),
      );
      final rect = tester.getRect(_byTypeName('_Dial'));
      await tester.tapAt(rect.centerRight - const Offset(30, 0));
      await tester.pumpAndSettle();
      await _tapText(tester, 'OK');
      expect(result.value, const Duration(minutes: 15));
      await disposeApp(tester);
    });

    testWidgets('dragging the duration dial back past zero stays at zero', (
      tester,
    ) async {
      final result = await _pumpLauncher(
        tester,
        (context) => MyDatePicker.duration(
          context: context,
          initial: const Duration(minutes: 15),
        ),
      );
      final rect = tester.getRect(_byTypeName('_Dial'));
      Offset at(double turns) =>
          rect.center +
          Offset(
            rect.width / 2.5 * _sin(turns * 2 * math.pi),
            -rect.height / 2.5 * _cos(turns * 2 * math.pi),
          );
      // From 3 o'clock (15 minutes) straight back to 11 o'clock: twenty
      // minutes counter-clockwise, past zero.
      final gesture = await tester.startGesture(at(0.25));
      await tester.pump();
      await gesture.moveTo(at(0.245));
      await tester.pump();
      await gesture.moveTo(at(-1 / 12));
      await tester.pump();
      await gesture.moveTo(at(-1 / 12 - 0.002));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      await _tapText(tester, 'OK');
      expect(result.value, Duration.zero);
      await disposeApp(tester);
    });

    testWidgets('date field removed while its dialog is open', (tester) async {
      late StateSetter setOuter;
      var show = true;
      final changes = <DateTime?>[];
      await _pumpRouted(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            setOuter = setState;
            return show
                ? MyDateField(
                    placeholder: 'Pick',
                    selected: DateTime(2024, 3, 10),
                    formatDate: (date) => 'Pick',
                    onChanged: changes.add,
                  )
                : const SizedBox();
          },
        ),
      );
      await tester.tap(find.text('Pick'));
      await tester.pumpAndSettle();
      setOuter(() => show = false);
      await tester.pumpAndSettle();
      await _tapDay(tester, 12);
      await _tapText(tester, 'OK');
      expect(tester.takeException(), isNull);
      expect(changes, isEmpty);
      await disposeApp(tester);
    });
  });

  group('prop updates', () {
    testWidgets('MyDateFormField clears on reset', (tester) async {
      final formKey = GlobalKey<MyFormState>();
      await _pumpRouted(
        tester,
        MyForm(
          key: formKey,
          child: MyDateFormField(
            id: 'dob',
            placeholder: 'Birthday',
            formatDate: (date) => 'picked ${date.day}',
          ),
        ),
      );
      await tester.tap(find.text('Birthday'));
      await tester.pumpAndSettle();
      await _tapText(tester, 'OK');
      expect(find.text('Birthday'), findsNothing);

      formKey.currentState!.reset();
      await tester.pumpAndSettle();
      expect(find.text('Birthday'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('MyDateField follows a changed selectedRange', (tester) async {
      Widget build(DateTimeRange? range) => MyDateField(
        mode: MyDateTimeFieldPickerMode.range,
        placeholder: 'Pick range',
        selectedRange: range,
        formatDateRange: (range) => 'range ${range.start.day}',
      );
      await _pumpRouted(tester, build(null));
      expect(find.text('Pick range'), findsOneWidget);

      final range = DateTimeRange(
        start: DateTime(2024, 3, 4),
        end: DateTime(2024, 3, 8),
      );
      await tester.pumpWidget(buildTestApp(build(range)));
      await tester.pump();
      expect(find.text('range 4'), findsOneWidget);

      await tester.pumpWidget(buildTestApp(build(null)));
      await tester.pump();
      expect(find.text('Pick range'), findsOneWidget);
      await disposeApp(tester);
    });
  });
}
