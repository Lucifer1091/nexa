import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

/// Runs [body] with semantics enabled, releasing the handle afterwards.
Future<void> _withSemantics(
  WidgetTester tester,
  Future<void> Function() body,
) async {
  final handle = tester.ensureSemantics();
  try {
    await body();
  } finally {
    handle.dispose();
  }
}

/// Checks the tap target and label guidelines on the current screen.
Future<void> _meetsTapGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
}

/// Pumps [child] with the text scaled by 2 and returns the first exception.
Future<Object?> _pumpLargeText(WidgetTester tester, Widget child) async {
  await pumpApp(
    tester,
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(2)),
        child: child,
      ),
    ),
    size: const Size(800, 1400),
  );
  await tester.pumpAndSettle();
  return tester.takeException();
}

Widget _padded(Widget child) => Padding(
  padding: const EdgeInsets.all(24),
  child: Align(alignment: Alignment.topCenter, child: child),
);

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

void main() {
  group('MyButton', () {
    testWidgets('is a labelled button with a 48px tap area', (tester) async {
      await _withSemantics(tester, () async {
        var taps = 0;
        await pumpApp(
          tester,
          _padded(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                MyButton(text: 'Save', onTap: () => taps++),
                const SizedBox(width: 8),
                MyButton(
                  icon: LucideIcons.plus,
                  shape: MyButtonShape.square,
                  size: MyButtonSize.small,
                  semanticLabel: 'Add',
                  onTap: () {},
                ),
              ],
            ),
          ),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel('Save')),
          isSemantics(
            label: 'Save',
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
          ),
        );
        // Icon-only: named by semanticLabel, the glyph is not read.
        expect(
          tester.getSemantics(find.bySemanticsLabel('Add')),
          matchesSemantics(
            label: 'Add',
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
        expect(tester.getSize(find.byType(MyButton).last).height, 48);
        await _meetsTapGuidelines(tester);
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        // Space activates the focused button.
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await _key(tester, LogicalKeyboardKey.space);
        expect(taps, 1);
        await disposeApp(tester);
      });
    });

    testWidgets('a disabled button is announced as a disabled button', (
      tester,
    ) async {
      await _withSemantics(tester, () async {
        await pumpApp(
          tester,
          _padded(const MyButton(text: 'Send', enabled: false)),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel('Send')),
          matchesSemantics(
            label: 'Send',
            isButton: true,
            hasEnabledState: true,
          ),
        );
        await disposeApp(tester);
      });
    });

    testWidgets('shrinkWrap keeps the tap area to the painted size', (
      tester,
    ) async {
      await pumpApp(
        tester,
        _padded(
          MyButton(
            text: 'Dense',
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            onTap: () {},
          ),
        ),
      );
      expect(tester.getSize(find.byType(MyButton)).height, 36);
      await disposeApp(tester);
    });

    testWidgets('large text grows the button instead of clipping', (
      tester,
    ) async {
      final error = await _pumpLargeText(
        tester,
        _padded(MyButton(text: 'Continue', onTap: () {})),
      );
      expect(error, isNull);
      await disposeApp(tester);
    });

    testWidgets('MyFavoriteButton is a labelled toggle', (tester) async {
      await _withSemantics(tester, () async {
        await pumpApp(tester, _padded(const MyFavoriteButton(selected: true)));
        expect(
          tester.getSemantics(find.bySemanticsLabel('Favorite')),
          isSemantics(
            label: 'Favorite',
            isButton: true,
            hasToggledState: true,
            isToggled: true,
          ),
        );
        await _meetsTapGuidelines(tester);
        await disposeApp(tester);
      });
    });
  });

  group('links', () {
    testWidgets('MyLink is a link with its uri', (tester) async {
      await _withSemantics(tester, () async {
        final uri = Uri.parse('https://example.com/terms');
        await pumpApp(
          tester,
          _padded(MyLink(text: 'Terms', uri: uri, onTap: (_) {})),
        );
        final node = tester.getSemantics(find.bySemanticsLabel('Terms'));
        expect(
          node,
          isSemantics(label: 'Terms', isLink: true, hasTapAction: true),
        );
        expect(node.getSemanticsData().linkUrl, uri);
        await _meetsTapGuidelines(tester);
        await disposeApp(tester);
      });
    });

    testWidgets('MyLinkText exposes each url as a link', (tester) async {
      await _withSemantics(tester, () async {
        await pumpApp(
          tester,
          _padded(MyLinkText('See https://example.com now', onLinkTap: (_) {})),
        );
        // Each link span is its own node.
        expect(
          find.semantics.byLabel('https://example.com'),
          isSemantics(isLink: true, hasTapAction: true),
        );
        await disposeApp(tester);
      });
    });
  });

  group('MyCell', () {
    testWidgets('a tappable cell is one keyboard-operable button', (
      tester,
    ) async {
      await _withSemantics(tester, () async {
        var taps = 0;
        await pumpApp(
          tester,
          MyCell(
            title: 'Notifications',
            note: 'On',
            arrow: true,
            onTap: (_) => taps++,
          ),
        );
        expect(
          tester.getSemantics(find.byType(MyCell)),
          matchesSemantics(
            label: 'Notifications\nOn',
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
        await _meetsTapGuidelines(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await _key(tester, LogicalKeyboardKey.enter);
        expect(taps, 1);
        await disposeApp(tester);
      });
    });

    testWidgets('a cell without onTap is not a button', (tester) async {
      await _withSemantics(tester, () async {
        await pumpApp(tester, const MyCell(title: 'Version', note: '1.0'));
        expect(
          tester.getSemantics(find.byType(MyCell)),
          matchesSemantics(label: 'Version\n1.0'),
        );
        await disposeApp(tester);
      });
    });

    testWidgets('height is a minimum under large text', (tester) async {
      final error = await _pumpLargeText(
        tester,
        MyCell(
          title: 'A long title',
          description: 'And a description',
          height: 48,
          onTap: (_) {},
        ),
      );
      expect(error, isNull);
      await disposeApp(tester);
    });
  });

  group('MyCheckbox and MyRadio', () {
    testWidgets('a checkbox is one node with its state and title', (
      tester,
    ) async {
      await _withSemantics(tester, () async {
        bool? value = false;
        await pumpApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) => MyCheckbox(
              title: 'Accept',
              tristate: true,
              checked: value,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        );
        final node = find.bySemanticsLabel('Accept');
        expect(
          tester.getSemantics(node),
          isSemantics(
            label: 'Accept',
            hasCheckedState: true,
            isChecked: false,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
          ),
        );
        await _meetsTapGuidelines(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await _key(tester, LogicalKeyboardKey.space);
        expect(value, isTrue);
        expect(tester.getSemantics(node), isSemantics(isChecked: true));
        await disposeApp(tester);
      });
    });

    testWidgets('a tristate checkbox announces mixed', (tester) async {
      await _withSemantics(tester, () async {
        await pumpApp(
          tester,
          const MyCheckbox(title: 'All', tristate: true, checked: null),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel('All')),
          isSemantics(isCheckStateMixed: true, isChecked: false),
        );
        await disposeApp(tester);
      });
    });

    testWidgets('radios are a mutually exclusive group moved by arrows', (
      tester,
    ) async {
      await _withSemantics(tester, () async {
        String? selected = 'a';
        await pumpApp(
          tester,
          MyRadioGroup(
            selectId: 'a',
            direction: Axis.vertical,
            onRadioGroupChange: (id) => selected = id,
            radios: const [
              MyRadio(id: 'a', title: 'Apple'),
              MyRadio(id: 'b', title: 'Banana'),
              MyRadio(id: 'c', title: 'Cherry'),
            ],
          ),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel('Apple')),
          isSemantics(
            isInMutuallyExclusiveGroup: true,
            hasCheckedState: true,
            isChecked: true,
          ),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await _key(tester, LogicalKeyboardKey.arrowDown);
        expect(selected, 'b');
        await _key(tester, LogicalKeyboardKey.arrowDown);
        expect(selected, 'c');
        // Wraps around.
        await _key(tester, LogicalKeyboardKey.arrowDown);
        expect(selected, 'a');
        await _key(tester, LogicalKeyboardKey.arrowUp);
        expect(selected, 'c');
        expect(
          tester.getSemantics(find.bySemanticsLabel('Cherry')),
          isSemantics(isChecked: true, isFocused: true),
        );
        await _meetsTapGuidelines(tester);
        await disposeApp(tester);
      });
    });
  });

  group('MySwitch', () {
    testWidgets('is a labelled toggle with a 48px tap area and keys', (
      tester,
    ) async {
      await _withSemantics(tester, () async {
        await pumpApp(
          tester,
          _padded(
            const MySwitch(semanticLabel: 'Wi-Fi', type: MySwitchType.text),
          ),
        );
        final node = find.bySemanticsLabel('Wi-Fi');
        expect(
          tester.getSemantics(node),
          matchesSemantics(
            label: 'Wi-Fi',
            hasToggledState: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
        await _meetsTapGuidelines(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await _key(tester, LogicalKeyboardKey.space);
        expect(tester.getSemantics(node), isSemantics(isToggled: true));
        await disposeApp(tester);
      });
    });

    testWidgets('a disabled switch is announced as disabled', (tester) async {
      await _withSemantics(tester, () async {
        await pumpApp(
          tester,
          _padded(const MySwitch(semanticLabel: 'Sync', enable: false)),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel('Sync')),
          matchesSemantics(
            label: 'Sync',
            hasToggledState: true,
            hasEnabledState: true,
          ),
        );
        await disposeApp(tester);
      });
    });
  });

  group('sliders', () {
    testWidgets('MySlider has a label, value and arrow keys', (tester) async {
      await _withSemantics(tester, () async {
        var value = 0.5;
        await pumpApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) => MySlider(
              value: value,
              semanticLabel: 'Volume',
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel('Volume')),
          isSemantics(
            label: 'Volume',
            isSlider: true,
            value: '50%',
            hasIncreaseAction: true,
            hasDecreaseAction: true,
          ),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await _key(tester, LogicalKeyboardKey.arrowRight);
        expect(value, greaterThan(0.5));
        await _meetsTapGuidelines(tester);
        await disposeApp(tester);
      });
    });

    testWidgets('MyRangeSlider exposes both thumbs', (tester) async {
      await _withSemantics(tester, () async {
        await pumpApp(
          tester,
          MyRangeSlider(
            value: const RangeValues(0.2, 0.8),
            semanticFormatterCallback: (v) => '${(v * 10).round()}',
            onChanged: (_) {},
          ),
        );
        final thumbs = find.semantics.byPredicate(
          (node) => node.getSemanticsData().flagsCollection.isSlider,
        );
        expect(thumbs.evaluate().map((n) => n.getSemanticsData().value), [
          '2',
          '8',
        ]);
        for (final thumb in thumbs.evaluate()) {
          expect(
            thumb,
            isSemantics(hasIncreaseAction: true, hasDecreaseAction: true),
          );
        }
        await disposeApp(tester);
      });
    });
  });

  group('MyRatingBar', () {
    testWidgets('is an adjustable value with keyboard support', (tester) async {
      await _withSemantics(tester, () async {
        double? rating;
        await pumpApp(
          tester,
          _padded(
            MyRatingBar(
              initialRating: 3,
              semanticLabel: 'Rating',
              onRatingChanged: (v) => rating = v,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final node = find.bySemanticsLabel('Rating');
        expect(
          tester.getSemantics(node),
          matchesSemantics(
            label: 'Rating',
            isSlider: true,
            isFocusable: true,
            value: '3 of 5',
            increasedValue: '3.5 of 5',
            decreasedValue: '2.5 of 5',
            hasIncreaseAction: true,
            hasDecreaseAction: true,
            hasFocusAction: true,
          ),
        );
        tester.semantics.performAction(
          find.semantics.byLabel('Rating'),
          SemanticsAction.increase,
        );
        await tester.pumpAndSettle();
        expect(rating, 3.5);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await _key(tester, LogicalKeyboardKey.arrowLeft);
        expect(rating, 3);
        await _key(tester, LogicalKeyboardKey.end);
        expect(rating, 5);
        await _key(tester, LogicalKeyboardKey.home);
        expect(rating, 0);
        await disposeApp(tester);
      });
    });

    testWidgets('read-only has no adjust actions', (tester) async {
      await _withSemantics(tester, () async {
        await pumpApp(
          tester,
          _padded(
            const MyRatingBar(
              initialRating: 4,
              isInteractive: false,
              semanticLabel: 'Score',
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.getSemantics(find.bySemanticsLabel('Score')),
          matchesSemantics(
            label: 'Score',
            isSlider: true,
            isReadOnly: true,
            value: '4 of 5',
          ),
        );
        await disposeApp(tester);
      });
    });

    testWidgets('reduced motion skips the fill animation', (tester) async {
      await pumpApp(
        tester,
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: const MyRatingBar(initialRating: 2, showRatingText: true),
          ),
        ),
      );
      // One frame: no 300ms tween from 0.
      await tester.pump();
      expect(find.text('2.0'), findsOneWidget);
      await disposeApp(tester);
    });
  });

  group('MyStepper', () {
    testWidgets('labels its buttons, exposes and announces the value', (
      tester,
    ) async {
      await _withSemantics(tester, () async {
        final announcements = <String>[];
        tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<
          dynamic
        >(SystemChannels.accessibility, (message) async {
          final data = (message as Map)['data'] as Map;
          if (data['message'] != null) announcements.add('${data['message']}');
        });
        addTearDown(
          () => tester.binding.defaultBinaryMessenger
              .setMockDecodedMessageHandler<dynamic>(
                SystemChannels.accessibility,
                null,
              ),
        );
        int? value;
        await pumpApp(
          tester,
          _padded(
            MyStepper(
              value: 2,
              // The inline number field is smaller than 48px (see report);
              // without typing, every tap target is a button.
              disableInput: true,
              semanticLabel: 'Quantity',
              onChange: (v) => value = v,
            ),
          ),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel('Increase')),
          matchesSemantics(
            label: 'Increase',
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel('Quantity')),
          isSemantics(
            value: '2',
            increasedValue: '3',
            decreasedValue: '1',
            hasIncreaseAction: true,
            hasDecreaseAction: true,
          ),
        );
        await _meetsTapGuidelines(tester);

        await tester.tap(find.bySemanticsLabel('Increase'));
        await tester.pumpAndSettle();
        expect(value, 3);
        expect(announcements, ['3']);

        tester.semantics.performAction(
          find.semantics.byLabel('Quantity'),
          SemanticsAction.decrease,
        );
        await tester.pumpAndSettle();
        expect(value, 2);
        await disposeApp(tester);
      });
    });

    testWidgets('large text does not clip the value', (tester) async {
      final error = await _pumpLargeText(
        tester,
        _padded(const MyStepper(value: 5)),
      );
      expect(error, isNull);
      await disposeApp(tester);
    });
  });

  group('text fields', () {
    testWidgets('MyInput keeps its text field node and semanticLabel', (
      tester,
    ) async {
      await _withSemantics(tester, () async {
        await pumpApp(
          tester,
          const MyInput(placeholder: 'Search', semanticLabel: 'Products'),
        );
        expect(
          tester.getSemantics(find.byType(EditableText)),
          isSemantics(
            isTextField: true,
            label: 'Products\nSearch',
            isEnabled: true,
          ),
        );
        await disposeApp(tester);
      });
    });

    testWidgets('a form error is announced and marks the field invalid', (
      tester,
    ) async {
      await _withSemantics(tester, () async {
        final formKey = GlobalKey<MyFormState>();
        await pumpApp(
          tester,
          MyForm(
            key: formKey,
            child: MyInputFormField(
              id: 'email',
              placeholder: 'Email',
              validator: (v) => v.isEmpty ? 'Required' : null,
            ),
          ),
        );
        formKey.currentState!.validate();
        await tester.pumpAndSettle();
        expect(
          tester.getSemantics(find.text('Required')),
          isSemantics(label: 'Required', isLiveRegion: true),
        );
        final data = tester
            .getSemantics(find.byType(EditableText))
            .getSemanticsData();
        expect(data.validationResult, SemanticsValidationResult.invalid);
        await disposeApp(tester);
      });
    });

    testWidgets('MyTextarea under large text does not throw', (tester) async {
      final error = await _pumpLargeText(
        tester,
        const MyTextarea(placeholder: 'Notes'),
      );
      expect(error, isNull);
      await disposeApp(tester);
    });

    testWidgets('MyOtp labels each slot with its position', (tester) async {
      await _withSemantics(tester, () async {
        await pumpApp(
          tester,
          _padded(
            const MyOtp(
              maxLength: 4,
              children: [
                MyOtpGroup(
                  children: [
                    MyOtpSlot(),
                    MyOtpSlot(),
                    MyOtpSlot(),
                    MyOtpSlot(),
                  ],
                ),
              ],
            ),
          ),
        );
        for (var i = 1; i <= 4; i++) {
          expect(
            tester.getSemantics(find.bySemanticsLabel('Digit $i of 4')),
            isSemantics(isTextField: true),
          );
        }
        await disposeApp(tester);
      });
    });

    testWidgets('MyPhoneInput names the country selector', (tester) async {
      await _withSemantics(tester, () async {
        await pumpApp(
          tester,
          _padded(
            SizedBox(
              width: 300,
              child: MyPhoneInput(
                initialCountry: MyCountry.fromCountryCode('GB'),
              ),
            ),
          ),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel('Country: United Kingdom')),
          matchesSemantics(
            label: 'Country: United Kingdom',
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasExpandedState: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
        await disposeApp(tester);
      });
    });
  });

  group('MySelect', () {
    testWidgets('the trigger is expanded while open; options are selected', (
      tester,
    ) async {
      await _withSemantics(tester, () async {
        await pumpApp(
          tester,
          _padded(
            MySelect<String>(
              minWidth: 200,
              semanticLabel: 'Fruit',
              initialValue: 'Banana',
              placeholder: const Text('Pick'),
              options: const [
                MyOption(value: 'Apple', child: Text('Apple')),
                MyOption(value: 'Banana', child: Text('Banana')),
              ],
            ),
          ),
        );
        final trigger = find.bySemanticsLabel(RegExp('^Fruit'));
        expect(
          tester.getSemantics(trigger),
          isSemantics(
            label: 'Fruit\nBanana',
            isButton: true,
            hasExpandedState: true,
            isExpanded: false,
          ),
        );
        await tester.tap(find.text('Banana'));
        await tester.pumpAndSettle();
        expect(tester.getSemantics(trigger), isSemantics(isExpanded: true));
        expect(
          tester.getSemantics(find.bySemanticsLabel('Apple')),
          isSemantics(isButton: true, isSelected: false),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel('Banana').last),
          isSemantics(isButton: true, isSelected: true),
        );
        await disposeApp(tester);
      });
    });
  });

  group('MyMultiPicker', () {
    testWidgets('each column is an adjustable value', (tester) async {
      await _withSemantics(tester, () async {
        await pumpApp(
          tester,
          MyMultiPicker(
            title: 'City',
            data: const [
              ['Paris', 'Rome', 'Oslo'],
            ],
            pickerHeight: 200,
            pickerItemCount: 5,
            onConfirm: (_) {},
          ),
        );
        final column = find.semantics.byValue('Paris');
        expect(
          column,
          isSemantics(
            value: 'Paris',
            increasedValue: 'Rome',
            hasIncreaseAction: true,
            hasDecreaseAction: false,
          ),
        );
        tester.semantics.performAction(column, SemanticsAction.increase);
        await tester.pumpAndSettle();
        expect(find.semantics.byValue('Rome'), findsOne);
        await disposeApp(tester);
      });
    });
  });
}
