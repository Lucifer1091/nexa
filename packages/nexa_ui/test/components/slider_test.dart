import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

const _surface = Size(800, 1200);

/// Pumps [builder]'s slider; the builder gets a context below MyUILayer so
/// MySliderThemeData can read the theme.
Future<void> _pumpSlider(
  WidgetTester tester,
  Widget Function(BuildContext context) builder,
) async {
  setSurface(tester, _surface);
  await pumpApp(tester, Center(child: Builder(builder: builder)));
}

Finder get _slider => find.byType(Slider);
Finder get _rangeSlider => find.byType(RangeSlider);

void main() {
  group('MySlider', () {
    testWidgets('dragging reports values and start/end', (tester) async {
      final changes = <double>[];
      double? start;
      double? end;
      await _pumpSlider(
        tester,
        (context) => MySlider(
          sliderThemeData: MySliderThemeData(
            context: context,
            min: 0,
            max: 100,
          ),
          value: 10,
          leadingLabel: '0',
          trailingLabel: '100',
          onChanged: changes.add,
          onChangeStart: (value) => start = value,
          onChangeEnd: (value) => end = value,
        ),
      );
      expect(find.text('0'), findsOneWidget);
      expect(find.text('100'), findsOneWidget);

      final rect = tester.getRect(_slider);
      await tester.dragFrom(
        rect.centerLeft + Offset(rect.width * 0.1, 0),
        Offset(rect.width * 0.5, 0),
      );
      await tester.pumpAndSettle();

      expect(changes, isNotEmpty);
      expect(changes.last, greaterThan(40));
      expect(start, isNotNull);
      expect(end, changes.last);
      expect(tester.widget<Slider>(_slider).value, changes.last);
      await disposeApp(tester);
    });

    testWidgets('tapping reports the offset and jumps the value', (
      tester,
    ) async {
      final changes = <double>[];
      Offset? tapOffset;
      await _pumpSlider(
        tester,
        (context) => MySlider(
          sliderThemeData: MySliderThemeData(
            context: context,
            min: 0,
            max: 100,
            showThumbValue: true,
            showScaleValue: true,
            scaleFormatter: (value) => '${value.round()}%',
          ),
          value: 40,
          onChanged: changes.add,
          onTap: (offset, value) => tapOffset = offset,
        ),
      );
      await tester.tap(_slider);
      await tester.pumpAndSettle();
      expect(tapOffset, isNotNull);
      expect(changes.single, closeTo(50, 2));
      await disposeApp(tester);
    });

    testWidgets('divisions snap the value', (tester) async {
      final changes = <double>[];
      await _pumpSlider(
        tester,
        (context) => MySlider(
          sliderThemeData: MySliderThemeData(
            context: context,
            min: 0,
            max: 100,
            divisions: 5,
            showScaleValue: true,
          ),
          value: 60,
          onChanged: changes.add,
        ),
      );
      final rect = tester.getRect(_slider);
      await tester.tapAt(rect.centerLeft + Offset(rect.width * 0.27, 0));
      await tester.pumpAndSettle();
      expect(changes, isNotEmpty);
      expect(changes.last % 20, 0);
      await disposeApp(tester);
    });

    testWidgets('without onChanged it is disabled', (tester) async {
      var taps = 0;
      await _pumpSlider(
        tester,
        (context) => MySlider(
          sliderThemeData: MySliderThemeData(
            context: context,
            min: 0,
            max: 100,
            showThumbValue: true,
            divisions: 4,
          ),
          value: 50,
          leadingLabel: 'min',
          trailingLabel: 'max',
          onTap: (_, _) => taps++,
        ),
      );
      await tester.tap(_slider);
      await tester.pumpAndSettle();
      expect(taps, 0);
      expect(tester.widget<Slider>(_slider).onChanged, isNull);
      expect(tester.widget<Slider>(_slider).value, 50);
      await disposeApp(tester);
    });

    testWidgets('capsule style renders and drags', (tester) async {
      final changes = <double>[];
      await _pumpSlider(
        tester,
        (context) => MySlider(
          sliderThemeData: MySliderThemeData.capsule(
            context: context,
            min: 0,
            max: 100,
            showThumbValue: true,
            showScaleValue: true,
            divisions: 10,
          ),
          value: 30,
          onChanged: changes.add,
        ),
      );
      final rect = tester.getRect(_slider);
      await tester.dragFrom(
        rect.centerLeft + Offset(rect.width * 0.3, 0),
        Offset(rect.width * 0.3, 0),
      );
      await tester.pumpAndSettle();
      expect(changes.last, greaterThan(30));
      await disposeApp(tester);
    });

    testWidgets('capsule style disabled renders', (tester) async {
      await _pumpSlider(
        tester,
        (context) => MySlider(
          sliderThemeData: MySliderThemeData.capsule(
            context: context,
            min: 0,
            max: 100,
            showThumbValue: true,
            showScaleValue: true,
            divisions: 4,
          ),
          value: 30,
        ),
      );
      expect(_slider, findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('a new value from the parent replaces the state', (
      tester,
    ) async {
      Widget build(double value) => Center(
        child: Builder(
          builder: (context) => MySlider(
            sliderThemeData: MySliderThemeData(
              context: context,
              min: 0,
              max: 100,
            ),
            value: value,
            onChanged: (_) {},
          ),
        ),
      );
      setSurface(tester, _surface);
      await pumpApp(tester, build(10));
      expect(tester.widget<Slider>(_slider).value, 10);
      await tester.pumpWidget(buildTestApp(build(70)));
      await tester.pump();
      expect(tester.widget<Slider>(_slider).value, 70);
      await disposeApp(tester);
    });

    testWidgets('copyWith keeps unspecified fields', (tester) async {
      late MySliderThemeData copy;
      await _pumpSlider(tester, (context) {
        final data = MySliderThemeData(
          context: context,
          min: 5,
          max: 50,
          divisions: 9,
        );
        copy = data.copyWith(showThumbValue: true);
        return MySlider(sliderThemeData: copy, value: 5, onChanged: (_) {});
      });
      expect(copy.min, 5);
      expect(copy.max, 50);
      expect(copy.divisions, 9);
      expect(copy.showThumbValue, isTrue);
      await disposeApp(tester);
    });
  });

  group('MyRangeSlider', () {
    testWidgets('dragging the end thumb changes the end', (tester) async {
      final changes = <RangeValues>[];
      RangeValues? start;
      RangeValues? end;
      await _pumpSlider(
        tester,
        (context) => MyRangeSlider(
          sliderThemeData: MySliderThemeData(
            context: context,
            min: 0,
            max: 100,
            showThumbValue: true,
          ),
          value: const RangeValues(10, 60),
          leadingLabel: '0',
          trailingLabel: '100',
          onChanged: changes.add,
          onChangeStart: (value) => start = value,
          onChangeEnd: (value) => end = value,
        ),
      );
      final box = tester.renderObject<RenderBox>(_rangeSlider);
      final rect = tester.getRect(_rangeSlider);
      // Start the drag where the end thumb (60%) is drawn.
      final from = box.localToGlobal(Offset(0, box.size.height / 2));
      final trackStart = from.dx;
      final endThumb = Offset(trackStart + _trackX(box, 0.6), rect.center.dy);
      await tester.dragFrom(endThumb, Offset(rect.width * 0.2, 0));
      await tester.pumpAndSettle();
      expect(changes, isNotEmpty);
      expect(changes.last.start, 10);
      expect(changes.last.end, greaterThan(60));
      expect(start, isNotNull);
      expect(end, changes.last);
      await disposeApp(tester);
    });

    testWidgets('onTap reports the nearest thumb and value', (tester) async {
      final taps = <(MySliderThumb, double)>[];
      await _pumpSlider(
        tester,
        (context) => MyRangeSlider(
          sliderThemeData: MySliderThemeData(
            context: context,
            min: 0,
            max: 100,
          ),
          value: const RangeValues(20, 80),
          onChanged: (_) {},
          onTap: (position, offset, value) => taps.add((position, value)),
        ),
      );
      final rect = tester.getRect(_rangeSlider);
      await tester.tapAt(rect.centerLeft + Offset(rect.width * 0.1, 0));
      await tester.pumpAndSettle();
      await tester.tapAt(rect.centerLeft + Offset(rect.width * 0.95, 0));
      await tester.pumpAndSettle();
      expect(taps, hasLength(2));
      expect(taps[0].$1, MySliderThumb.start);
      expect(taps[1].$1, MySliderThumb.end);
      expect(taps[0].$2, lessThan(taps[1].$2));
      await disposeApp(tester);
    });

    testWidgets('onTap uses the default bounds without theme data', (
      tester,
    ) async {
      final taps = <double>[];
      await _pumpSlider(
        tester,
        (context) => MyRangeSlider(
          value: const RangeValues(0.2, 0.8),
          onChanged: (_) {},
          onTap: (position, offset, value) => taps.add(value),
        ),
      );
      final rect = tester.getRect(_rangeSlider);
      await tester.tapAt(rect.center);
      await tester.pumpAndSettle();
      // The default MySliderThemeData range is 0..1.
      expect(taps.single, inInclusiveRange(0, 1));
      await disposeApp(tester);
    });

    testWidgets('divisions, capsule style and disabled state', (tester) async {
      await _pumpSlider(
        tester,
        (context) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MyRangeSlider(
              sliderThemeData: MySliderThemeData(
                context: context,
                min: 0,
                max: 100,
                divisions: 5,
                showScaleValue: true,
                showThumbValue: true,
              ),
              value: const RangeValues(40, 70),
              onChanged: (_) {},
            ),
            MyRangeSlider(
              sliderThemeData: MySliderThemeData.capsule(
                context: context,
                min: 0,
                max: 100,
                divisions: 5,
                showScaleValue: true,
                showThumbValue: true,
              ),
              value: const RangeValues(20, 60),
              onChanged: (_) {},
            ),
            MyRangeSlider(
              sliderThemeData: MySliderThemeData.capsule(
                context: context,
                min: 0,
                max: 100,
                showThumbValue: true,
              ),
              value: const RangeValues(20, 60),
            ),
            MyRangeSlider(
              sliderThemeData: MySliderThemeData(
                context: context,
                min: 0,
                max: 100,
                showThumbValue: true,
              ),
              leadingLabel: '0',
              trailingLabel: '100',
              value: const RangeValues(20, 60),
            ),
          ],
        ),
      );
      expect(_rangeSlider, findsNWidgets(4));
      expect(tester.widget<RangeSlider>(_rangeSlider.at(2)).onChanged, isNull);

      final rect = tester.getRect(_rangeSlider.at(1));
      await tester.dragFrom(
        rect.centerLeft + Offset(rect.width * 0.6, 0),
        Offset(rect.width * 0.2, 0),
      );
      await tester.pumpAndSettle();
      await disposeApp(tester);
    });
  });

  group('prop updates', () {
    testWidgets('a dragged MySlider value survives a same-prop rebuild', (
      tester,
    ) async {
      Widget build(double value) => Center(
        child: Builder(
          builder: (context) => MySlider(
            sliderThemeData: MySliderThemeData(
              context: context,
              min: 0,
              max: 100,
            ),
            value: value,
            onChanged: (_) {},
          ),
        ),
      );
      setSurface(tester, _surface);
      await pumpApp(tester, build(10));
      final rect = tester.getRect(_slider);
      await tester.dragFrom(
        rect.centerLeft + Offset(rect.width * 0.1, 0),
        Offset(rect.width * 0.5, 0),
      );
      await tester.pumpAndSettle();
      final dragged = tester.widget<Slider>(_slider).value;
      expect(dragged, greaterThan(40));

      await tester.pumpWidget(buildTestApp(build(10)));
      await tester.pump();
      expect(tester.widget<Slider>(_slider).value, dragged);

      await tester.pumpWidget(buildTestApp(build(20)));
      await tester.pump();
      expect(tester.widget<Slider>(_slider).value, 20);
      await disposeApp(tester);
    });

    testWidgets('a dragged MyRangeSlider survives a same-prop rebuild', (
      tester,
    ) async {
      Widget build(RangeValues value) => Center(
        child: Builder(
          builder: (context) => MyRangeSlider(
            sliderThemeData: MySliderThemeData(
              context: context,
              min: 0,
              max: 100,
            ),
            value: value,
            onChanged: (_) {},
          ),
        ),
      );
      setSurface(tester, _surface);
      await pumpApp(tester, build(const RangeValues(10, 60)));
      final box = tester.renderObject<RenderBox>(_rangeSlider);
      final rect = tester.getRect(_rangeSlider);
      final from = box.localToGlobal(Offset(0, box.size.height / 2));
      final endThumb = Offset(from.dx + _trackX(box, 0.6), rect.center.dy);
      await tester.dragFrom(endThumb, Offset(rect.width * 0.2, 0));
      await tester.pumpAndSettle();
      final dragged = tester.widget<RangeSlider>(_rangeSlider).values;
      expect(dragged.end, greaterThan(60));

      await tester.pumpWidget(buildTestApp(build(const RangeValues(10, 60))));
      await tester.pump();
      expect(tester.widget<RangeSlider>(_rangeSlider).values, dragged);

      await tester.pumpWidget(buildTestApp(build(const RangeValues(20, 30))));
      await tester.pump();
      expect(
        tester.widget<RangeSlider>(_rangeSlider).values,
        const RangeValues(20, 30),
      );
      await disposeApp(tester);
    });
  });
}

/// X position of [fraction] along the slider track inside [box]. The track
/// is inset by the thumb radius on both sides.
double _trackX(RenderBox box, double fraction) {
  const inset = 10.0;
  return inset + (box.size.width - 2 * inset) * fraction;
}
