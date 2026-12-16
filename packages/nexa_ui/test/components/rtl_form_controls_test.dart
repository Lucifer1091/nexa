import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

/// Wraps [child] in a right-to-left [Directionality].
Widget _rtl(Widget child) =>
    Directionality(textDirection: TextDirection.rtl, child: child);

/// Pumps [child] under right-to-left reading direction.
Future<void> _pumpRtl(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(400, 800),
}) => pumpApp(tester, _rtl(child), size: size);

double _x(WidgetTester tester, Finder finder) => tester.getCenter(finder).dx;

/// Whether [finder] has a [Transform] ancestor that mirrors it horizontally.
bool _isMirrored(WidgetTester tester, Finder finder) {
  final transforms = tester.widgetList<Transform>(
    find.ancestor(of: finder, matching: find.byType(Transform)),
  );
  return transforms.any((t) => t.transform.storage[0] == -1);
}

void main() {
  group('RTL', () {
    testWidgets('MyInput puts the leading widget on the right', (tester) async {
      await _pumpRtl(
        tester,
        const Center(
          child: SizedBox(
            width: 300,
            child: MyInput(
              placeholder: 'Search',
              leading: Icon(Icons.search, key: ValueKey('lead')),
            ),
          ),
        ),
      );
      expect(
        _x(tester, find.byKey(const ValueKey('lead'))),
        greaterThan(_x(tester, find.byType(EditableText))),
      );
      final padding = tester.widget<Padding>(
        find
            .ancestor(
              of: find.byKey(const ValueKey('lead')),
              matching: find.byType(Padding),
            )
            .first,
      );
      expect(
        padding.padding,
        const EdgeInsetsDirectional.only(start: 12, end: 4),
      );
      await disposeApp(tester);
    });

    testWidgets('MyTextarea resize grip sits at the bottom-left, mirrored', (
      tester,
    ) async {
      await _pumpRtl(
        tester,
        const Center(child: SizedBox(width: 300, child: MyTextarea())),
      );
      final grip = find.byType(MyDefaultResizeGrip);
      expect(_x(tester, grip), lessThan(_x(tester, find.byType(MyTextarea))));
      final painted = find.descendant(
        of: grip,
        matching: find.byType(CustomPaint),
      );
      expect(_isMirrored(tester, painted), isTrue);
      await disposeApp(tester);
    });

    testWidgets('MyOtp lays slots out right to left and maps arrow keys', (
      tester,
    ) async {
      await _pumpRtl(
        tester,
        const Center(
          child: MyOtp(
            maxLength: 3,
            children: [
              MyOtpGroup(children: [MyOtpSlot(), MyOtpSlot(), MyOtpSlot()]),
            ],
          ),
        ),
      );
      final slots = find.byType(MyOtpSlot);
      expect(_x(tester, slots.at(0)), greaterThan(_x(tester, slots.at(1))));
      expect(_x(tester, slots.at(1)), greaterThan(_x(tester, slots.at(2))));

      // The first slot rounds its start (right) corners, the last its end
      // (left) corners.
      BorderRadiusGeometry? radiusOf(int i) {
        final input = tester.widget<MyInput>(
          find.descendant(of: slots.at(i), matching: find.byType(MyInput)),
        );
        return input.decoration?.border?.radius;
      }

      final first = radiusOf(0)!.resolve(TextDirection.rtl);
      expect(first.topRight, isNot(Radius.zero));
      expect(first.topLeft, Radius.zero);
      final last = radiusOf(2)!.resolve(TextDirection.rtl);
      expect(last.topLeft, isNot(Radius.zero));
      expect(last.topRight, Radius.zero);

      // The left arrow moves to the next slot (further left).
      await tester.tap(find.byType(EditableText).at(0));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      final second = tester.widget<EditableText>(
        find.byType(EditableText).at(1),
      );
      expect(second.focusNode.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      final firstField = tester.widget<EditableText>(
        find.byType(EditableText).at(0),
      );
      expect(firstField.focusNode.hasFocus, isTrue);
      await disposeApp(tester);
    });

    testWidgets('MyPhoneInput anchors the country popup at the right', (
      tester,
    ) async {
      await _pumpRtl(
        tester,
        Center(
          child: SizedBox(
            width: 320,
            child: MyPhoneInput(
              initialCountry: MyCountry.fromCountryCode('ID'),
              placeholder: 'Phone',
            ),
          ),
        ),
      );
      final select = tester.widget<MySelect<MyCountry>>(
        find.byType(MySelect<MyCountry>),
      );
      final anchor = select.anchor! as MyAnchorAuto;
      expect(anchor.followerAnchor, Alignment.topRight);
      expect(anchor.targetAnchor, Alignment.bottomRight);
      expect(anchor.offset, const Offset(12, 8));
      expect(select.padding, const EdgeInsetsDirectional.only(end: 4));
      await disposeApp(tester);
    });

    testWidgets('MySelect option shows its check mark on the right', (
      tester,
    ) async {
      await _pumpRtl(
        tester,
        const Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: MySelect<String>(
              minWidth: 200,
              initialValue: 'Apple',
              placeholder: Text('Pick'),
              options: [
                MyOption(value: 'Apple', child: Text('Apple')),
                MyOption(value: 'Pear', child: Text('Pear')),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.byType(MySelect<String>));
      await tester.pumpAndSettle();
      final check = find.byIcon(LucideIcons.check);
      expect(check, findsWidgets);
      final option = find.ancestor(
        of: check.first,
        matching: find.byType(MyOption<String>),
      );
      final label = find.descendant(of: option, matching: find.text('Apple'));
      expect(_x(tester, check.first), greaterThan(_x(tester, label)));
      await disposeApp(tester);
    });

    testWidgets('MyMultiPicker puts cancel on the right and confirm on the '
        'left', (tester) async {
      await _pumpRtl(
        tester,
        Align(
          alignment: Alignment.bottomCenter,
          child: MyMultiPicker(
            title: null,
            pickerHeight: 200,
            pickerItemCount: 5,
            data: const [
              ['a', 'b'],
            ],
            leadingText: 'Cancel',
            trailingText: 'OK',
            startPadding: 20,
            onConfirm: (_) {},
          ),
        ),
      );
      expect(
        _x(tester, find.text('Cancel')),
        greaterThan(_x(tester, find.text('OK'))),
      );
      // startPadding applies on the reading start (right) side.
      final picker = tester.getRect(find.byType(MyMultiPicker));
      final cancel = tester.getRect(
        find.ancestor(of: find.text('Cancel'), matching: find.byType(MyButton)),
      );
      expect(picker.right - cancel.right, 20);
      await disposeApp(tester);
    });

    testWidgets('MyCheckbox content directions and card corner follow RTL', (
      tester,
    ) async {
      Widget indicator(BuildContext context, bool? checked) =>
          const SizedBox(key: ValueKey('ind'), width: 20, height: 20);
      await _pumpRtl(
        tester,
        Column(
          children: [
            MyCheckbox(title: 'After', customIconBuilder: indicator),
            MyCheckbox(
              title: 'Before',
              contentDirection: MyContentDirection.start,
              customIconBuilder: (context, checked) =>
                  const SizedBox(key: ValueKey('ind2'), width: 20, height: 20),
            ),
            const SizedBox(
              width: 200,
              height: 60,
              child: MyCheckbox(title: 'Card', cardMode: true, checked: true),
            ),
          ],
        ),
      );
      // MyContentDirection.end: indicator at the start (right), text after.
      expect(
        _x(tester, find.byKey(const ValueKey('ind'))),
        greaterThan(_x(tester, find.text('After'))),
      );
      // MyContentDirection.start: text at the start (right), indicator after.
      expect(
        _x(tester, find.byKey(const ValueKey('ind2'))),
        lessThan(_x(tester, find.text('Before'))),
      );
      // The card corner mark sits in the top-right corner, mirrored.
      final corner = find.byType(MyRadioCornerIcon);
      final card = tester.getRect(
        find
            .ancestor(of: find.text('Card'), matching: find.byType(MyCheckbox))
            .first,
      );
      expect(_x(tester, corner), greaterThan(card.center.dx));
      expect(tester.getTopRight(corner).dx, closeTo(card.right, 3));
      expect(
        _isMirrored(
          tester,
          find.descendant(of: corner, matching: find.byType(CustomPaint)),
        ),
        isTrue,
      );
      await disposeApp(tester);
    });

    testWidgets('MyRadio puts its indicator on the right', (tester) async {
      await _pumpRtl(
        tester,
        MyRadioGroup(
          selectId: 'a',
          direction: Axis.vertical,
          radios: [
            MyRadio(
              id: 'a',
              title: 'Alpha',
              customIconBuilder: (context, checked) =>
                  const SizedBox(key: ValueKey('dot'), width: 20, height: 20),
            ),
          ],
        ),
      );
      expect(
        _x(tester, find.byKey(const ValueKey('dot'))),
        greaterThan(_x(tester, find.text('Alpha'))),
      );
      await disposeApp(tester);
    });

    testWidgets('MySwitch turns on when dragged towards the left', (
      tester,
    ) async {
      final changes = <bool>[];
      await _pumpRtl(
        tester,
        Center(
          child: MySwitch(
            onChanged: (value) {
              changes.add(value);
              return false;
            },
          ),
        ),
      );
      final center = tester.getCenter(find.byType(MySwitch));
      // Dragging right (towards the RTL "off" side) keeps it off.
      await tester.dragFrom(center, const Offset(40, 0));
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
      await tester.dragFrom(center, const Offset(-40, 0));
      await tester.pumpAndSettle();
      expect(changes, [true]);
      await disposeApp(tester);
    });

    testWidgets('MySlider thumb text comes from the value', (tester) async {
      final formatted = <double>[];
      late MySliderThemeData theme;
      await _pumpRtl(
        tester,
        Builder(
          builder: (context) {
            theme = MySliderThemeData(
              context: context,
              showThumbValue: true,
              max: 100,
              scaleFormatter: (v) {
                formatted.add(v);
                return v.toStringAsFixed(0);
              },
            );
            return MySlider(
              value: 25,
              leadingLabel: 'min',
              trailingLabel: 'max',
              sliderThemeData: theme,
              onChanged: (_) {},
            );
          },
        ),
      );
      expect(formatted.last, 25);
      // Value 25 sits on the right (reading-start) side of the track; the
      // recorded rect is in the slider's local coordinates.
      final slider = tester.getRect(find.byType(Slider));
      expect(
        theme.sliderMeasureData.thumbTextRect!.center.dx,
        greaterThan(slider.width / 2),
      );
      // The leading label is on the right.
      expect(
        _x(tester, find.text('min')),
        greaterThan(_x(tester, find.text('max'))),
      );
      await disposeApp(tester);
    });

    testWidgets('MySlider capsule thumb text comes from the value', (
      tester,
    ) async {
      final formatted = <double>[];
      await _pumpRtl(
        tester,
        Builder(
          builder: (context) => MySlider(
            value: 0.75,
            sliderThemeData: MySliderThemeData.capsule(
              context: context,
              showThumbValue: true,
              scaleFormatter: (v) {
                formatted.add(v);
                return '$v';
              },
            ),
            onChanged: (_) {},
          ),
        ),
      );
      expect(formatted.last, 0.75);
      await disposeApp(tester);
    });

    testWidgets('MyRangeSlider thumb texts and taps follow the reading '
        'direction', (tester) async {
      final formatted = <double>[];
      final taps = <(MySliderThumb, double)>[];
      await _pumpRtl(
        tester,
        Builder(
          builder: (context) => MyRangeSlider(
            value: const RangeValues(20, 60),
            sliderThemeData: MySliderThemeData(
              context: context,
              showThumbValue: true,
              max: 100,
              scaleFormatter: (v) {
                formatted.add(v);
                return v.toStringAsFixed(0);
              },
            ),
            onChanged: (_) {},
            onTap: (thumb, offset, value) => taps.add((thumb, value)),
          ),
        ),
      );
      expect(formatted, containsAll(<double>[20, 60]));

      // A tap near the physical left end of the track is near the maximum,
      // so it is closest to the end thumb.
      final track = tester.getRect(find.byType(RangeSlider));
      await tester.tapAt(Offset(track.left + 30, track.center.dy));
      await tester.pump();
      expect(taps.last.$1, MySliderThumb.end);
      expect(taps.last.$2, greaterThan(85));

      // Tapping the start thumb (value 20, on the right) reports it.
      taps.clear();
      final rangeBox = tester.renderObject<RenderBox>(find.byType(RangeSlider));
      // Track inset is half the 20px thumb (no overlay).
      const inset = 10.0;
      final width = rangeBox.size.width - inset * 2;
      final startX = track.left + inset + (1 - 0.2) * width;
      await tester.tapAt(Offset(startX, track.center.dy));
      await tester.pump();
      expect(taps.first.$1, MySliderThumb.start);
      expect(taps.first.$2, 20);
      await disposeApp(tester);
    });

    testWidgets('MyRatingBar half steps are measured from the right', (
      tester,
    ) async {
      final ratings = <double>[];
      await _pumpRtl(
        tester,
        Center(
          child: MyRatingBar(
            iconSize: 40,
            spacing: 0,
            onRatingChanged: ratings.add,
          ),
        ),
      );
      final bar = tester.getRect(find.byType(MyRatingBar));
      // The first star is the rightmost; its right half is the first half.
      await tester.tapAt(Offset(bar.right - 10, bar.top + 20));
      await tester.pumpAndSettle();
      expect(ratings.last, 0.5);
      await tester.tapAt(Offset(bar.right - 30, bar.top + 20));
      await tester.pumpAndSettle();
      expect(ratings.last, 1);
      await tester.tapAt(Offset(bar.right - 50, bar.top + 20));
      await tester.pumpAndSettle();
      expect(ratings.last, 1.5);
      // The half-filled second star is clipped from its right edge.
      final half = tester
          .widgetList<ClipRect>(find.byType(ClipRect))
          .map((c) => c.clipper)
          .whereType<CustomClipper<Rect>>()
          .elementAt(1)
          .getClip(const Size(40, 40));
      expect(half, const Rect.fromLTRB(20, 0, 40, 40));
      await disposeApp(tester);
    });

    testWidgets('MyStepper puts remove on the right with outer radii', (
      tester,
    ) async {
      await _pumpRtl(
        tester,
        const Center(child: MyStepper(value: 1, theme: MyStepperTheme.filled)),
      );
      final remove = find.byWidgetPredicate(
        (w) => w is MyStepperIconButton && w.type == MyStepperIconType.remove,
      );
      final add = find.byWidgetPredicate(
        (w) => w is MyStepperIconButton && w.type == MyStepperIconType.add,
      );
      expect(_x(tester, remove), greaterThan(_x(tester, add)));
      BorderRadius radiusOf(Finder button) {
        final box = tester.widget<DecoratedBox>(
          find
              .descendant(of: button, matching: find.byType(DecoratedBox))
              .first,
        );
        return (box.decoration as BoxDecoration).borderRadius!.resolve(
          TextDirection.rtl,
        );
      }

      expect(radiusOf(remove).topRight, MyRadi.small);
      expect(radiusOf(remove).topLeft, Radius.zero);
      expect(radiusOf(add).topLeft, MyRadi.small);
      expect(radiusOf(add).topRight, Radius.zero);
      await disposeApp(tester);
    });

    testWidgets('MyCell puts the leading icon on the right and mirrors the '
        'chevron', (tester) async {
      await _pumpRtl(
        tester,
        const MyCell(
          title: 'Title',
          leadingIcon: Icons.home,
          trailingIcon: Icons.info,
          arrow: true,
        ),
      );
      final title = _x(tester, find.text('Title'));
      expect(_x(tester, find.byIcon(Icons.home)), greaterThan(title));
      expect(_x(tester, find.byIcon(Icons.info)), lessThan(title));
      final chevron = find.byIcon(Icons.chevron_right_rounded);
      expect(
        _x(tester, chevron),
        lessThan(_x(tester, find.byIcon(Icons.info))),
      );
      expect(
        _isMirrored(
          tester,
          find.descendant(of: chevron, matching: find.byType(RichText)),
        ),
        isTrue,
      );
      await disposeApp(tester);
    });

    testWidgets('MyButton icon positions follow RTL and the icon mirrors', (
      tester,
    ) async {
      await _pumpRtl(
        tester,
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MyButton(key: ValueKey('start'), text: 'Start', icon: Icons.home),
            MyButton(
              key: ValueKey('end'),
              text: 'Next',
              icon: Icons.arrow_forward,
              iconPosition: MyButtonIconPosition.end,
            ),
          ],
        ),
      );
      Finder glyph(IconData icon) => find.byWidgetPredicate(
        (w) =>
            w is RichText &&
            w.text.toPlainText() == String.fromCharCode(icon.codePoint),
      );
      final home = glyph(Icons.home);
      final arrow = glyph(Icons.arrow_forward);
      expect(_x(tester, home), greaterThan(_x(tester, find.text('Start'))));
      expect(_x(tester, arrow), lessThan(_x(tester, find.text('Next'))));
      // arrow_forward sets matchTextDirection, so it is mirrored; home is not.
      expect(_isMirrored(tester, arrow), isTrue);
      expect(_isMirrored(tester, home), isFalse);
      await disposeApp(tester);
    });
  });
}
