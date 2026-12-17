import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

// Accessibility tests for the foundation widgets: gesture detector, theme
// picker, overlays, animations, form, lists and extensions.

/// Wraps [child] in a [MediaQuery] changed by [update].
Widget _withMediaQuery(
  MediaQueryData Function(MediaQueryData data) update,
  Widget child,
) => Builder(
  builder: (context) =>
      MediaQuery(data: update(MediaQuery.of(context)), child: child),
);

/// Wraps [child] so the platform asks to reduce motion.
Widget _reducedMotion(Widget child) =>
    _withMediaQuery((data) => data.copyWith(disableAnimations: true), child);

/// Wraps [child] with text scaled to twice the normal size.
Widget _largeText(Widget child) => _withMediaQuery(
  (data) => data.copyWith(textScaler: const TextScaler.linear(2)),
  child,
);

Future<void> _expectTapGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
}

Future<void> _pressKey(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}

void main() {
  group('MyGestureDetector', () {
    testWidgets('focusable: Tab focuses it and Enter or Space taps it', (
      tester,
    ) async {
      var taps = 0;
      await pumpApp(
        tester,
        Center(
          child: MyGestureDetector(
            focusable: true,
            onTap: () => taps++,
            child: const SizedBox(width: 60, height: 60),
          ),
        ),
      );
      await _pressKey(tester, LogicalKeyboardKey.tab);
      await _pressKey(tester, LogicalKeyboardKey.enter);
      await _pressKey(tester, LogicalKeyboardKey.space);
      expect(taps, 2);
    });

    testWidgets('is not a tab stop by default', (tester) async {
      var taps = 0;
      await pumpApp(
        tester,
        Center(
          child: MyGestureDetector(
            onTap: () => taps++,
            child: const SizedBox(width: 60, height: 60),
          ),
        ),
      );
      await _pressKey(tester, LogicalKeyboardKey.tab);
      await _pressKey(tester, LogicalKeyboardKey.enter);
      expect(taps, 0);
    });

    testWidgets('semanticsButton and semanticsLabel describe the target', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        Center(
          child: MyGestureDetector(
            focusable: true,
            semanticsButton: true,
            semanticsLabel: 'Close',
            onTap: () {},
            child: const SizedBox(width: 48, height: 48),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Close')),
        isSemantics(
          label: 'Close',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
        ),
      );
      await _expectTapGuidelines(tester);
      handle.dispose();
    });

    testWidgets('a semantic button without onTap is disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        const Center(
          child: MyGestureDetector(
            semanticsButton: true,
            semanticsLabel: 'Close',
            child: SizedBox(width: 48, height: 48),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Close')),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
      handle.dispose();
    });

    testWidgets('clickable(focusable, semanticsLabel) is a keyboard button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await pumpApp(
        tester,
        Center(
          child: const SizedBox(width: 48, height: 48).clickable(
            onTap: () => taps++,
            focusable: true,
            semanticsLabel: 'Open',
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Open')),
        isSemantics(isButton: true, hasTapAction: true),
      );
      await _pressKey(tester, LogicalKeyboardKey.tab);
      await _pressKey(tester, LogicalKeyboardKey.enter);
      expect(taps, 1);
      handle.dispose();
    });
  });

  group('MyFocusableControlBuilder', () {
    testWidgets('a labelled control reports its enabled state', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        Center(
          child: MyFocusableControlBuilder(
            semanticButtonLabel: 'Save',
            enabled: false,
            onPressed: () {},
            builder: (context, control) =>
                const SizedBox(width: 48, height: 48),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Save')),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
      handle.dispose();
    });
  });

  group('MyAnimatedOnTap', () {
    testWidgets('Tab and Enter activate it', (tester) async {
      var taps = 0;
      await pumpApp(
        tester,
        Center(
          child: MyAnimatedOnTap(
            onTap: () => taps++,
            child: const SizedBox(width: 60, height: 60),
          ),
        ),
      );
      await _pressKey(tester, LogicalKeyboardKey.tab);
      await _pressKey(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('does not scale while pressed when motion is reduced', (
      tester,
    ) async {
      await pumpApp(
        tester,
        _reducedMotion(
          Center(
            child: MyAnimatedOnTap(
              onTap: () {},
              child: const SizedBox(width: 60, height: 60),
            ),
          ),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(MyAnimatedOnTap)),
      );
      await tester.pump(const Duration(milliseconds: 200));
      final scale = tester.widget<ScaleTransition>(
        find.descendant(
          of: find.byType(MyAnimatedOnTap),
          matching: find.byType(ScaleTransition),
        ),
      );
      expect(scale.scale.value, 1);
      await gesture.up();
      await tester.pumpAndSettle();
    });
  });

  group('MyThemePicker', () {
    Widget picker() => SingleChildScrollView(
      child: MyThemePicker(
        selectedMode: ThemeMode.light,
        selectedBaseColor: MyColorScheme.baseColors.first,
        selectedAccentColor: null,
        onModeChanged: (_) {},
        onBaseColorChanged: (_) {},
        onAccentColorChanged: (_) {},
        onClose: () {},
      ),
    );

    testWidgets('meets the tap target and label guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester, picker(), size: const Size(560, 1400));
      await _expectTapGuidelines(tester);
      handle.dispose();
    });

    testWidgets('modes are selectable buttons read once', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester, picker(), size: const Size(560, 1400));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Light theme mode')),
        isSemantics(
          label: 'Light theme mode',
          isButton: true,
          isSelected: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Close theme picker')),
        isSemantics(isButton: true, hasTapAction: true),
      );
      expect(
        tester.getSemantics(find.text('Theme')),
        isSemantics(isHeader: true),
      );
      handle.dispose();
    });

    testWidgets('every color choice is at least 48 px square', (tester) async {
      await pumpApp(tester, picker(), size: const Size(330, 1800));
      final choices = find.byWidgetPredicate(
        (widget) =>
            widget.key is ValueKey<String> &&
            (widget.key! as ValueKey<String>).value.startsWith(
              'my_theme_picker.',
            ),
      );
      expect(choices, findsWidgets);
      for (final element in choices.evaluate()) {
        final size = (element.renderObject! as RenderBox).size;
        expect(size.width, greaterThanOrEqualTo(kMinInteractiveDimension));
        expect(size.height, greaterThanOrEqualTo(kMinInteractiveDimension));
      }
    });

    testWidgets('lays out without overflow at 2x text', (tester) async {
      await pumpApp(tester, _largeText(picker()), size: const Size(400, 900));
      expect(tester.takeException(), isNull);
    });

    testWidgets('meets the text contrast guideline', (tester) async {
      await pumpApp(tester, picker(), size: const Size(560, 1400));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  });

  group('MyPageIndicator', () {
    testWidgets('without onTap it is hidden from screen readers', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester, const MyPageIndicator(length: 3, currentIndex: 1));
      expect(find.bySemanticsLabel(RegExp('Indicator')), findsNothing);
      handle.dispose();
    });

    testWidgets('with onTap it is one adjustable control', (tester) async {
      final handle = tester.ensureSemantics();
      final taps = <int>[];
      await pumpApp(
        tester,
        Center(
          child: MyPageIndicator(length: 3, currentIndex: 1, onTap: taps.add),
        ),
      );
      final node = tester.getSemantics(
        find.descendant(
          of: find.byType(MyPageIndicator),
          matching: find.byType(FocusableActionDetector),
        ),
      );
      expect(
        node,
        isSemantics(
          isSlider: true,
          value: 'Indicator 2 of 3',
          increasedValue: 'Indicator 3 of 3',
          decreasedValue: 'Indicator 1 of 3',
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      tester.semantics.increase(find.semantics.byValue('Indicator 2 of 3'));
      expect(taps, [2]);
      await _expectTapGuidelines(tester);
      handle.dispose();
    });

    testWidgets('arrow keys change the page', (tester) async {
      final taps = <int>[];
      await pumpApp(
        tester,
        Center(
          child: MyPageIndicator(length: 3, currentIndex: 1, onTap: taps.add),
        ),
      );
      await _pressKey(tester, LogicalKeyboardKey.tab);
      await _pressKey(tester, LogicalKeyboardKey.arrowRight);
      await _pressKey(tester, LogicalKeyboardKey.arrowLeft);
      await _pressKey(tester, LogicalKeyboardKey.home);
      expect(taps, [2, 0, 0]);
    });

    testWidgets('taps go to the nearest bar in a 48 px tall area', (
      tester,
    ) async {
      final taps = <int>[];
      await pumpApp(
        tester,
        Center(
          child: MyPageIndicator(
            length: 3,
            currentIndex: 0,
            onTap: taps.add,
            spacing: 4,
            width: 20,
          ),
        ),
      );
      final rect = tester.getRect(
        find.descendant(
          of: find.byType(MyPageIndicator),
          matching: find.byType(GestureDetector),
        ),
      );
      expect(rect.height, greaterThanOrEqualTo(kMinInteractiveDimension));
      // Bars are 20 wide with a 4 px gap, centered: 0..20, 24..44, 48..68.
      final left = rect.center.dx - 34;
      await tester.tapAt(Offset(left + 58, rect.top + 2));
      await tester.tapAt(Offset(left + 34, rect.center.dy));
      expect(taps, [2, 1]);
    });
  });

  group('MyMarqueeWidget', () {
    testWidgets('stays still when motion is reduced', (tester) async {
      await pumpApp(
        tester,
        _reducedMotion(
          const Center(
            child: SizedBox(
              width: 100,
              child: MyMarqueeWidget(
                pauseDuration: Duration(milliseconds: 10),
                animationDuration: Duration(milliseconds: 100),
                child: Text('A very long text that overflows the box'),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
      expect(scrollable.position.pixels, 0);
    });
  });

  group('MyStoryboard', () {
    Widget storyboard({ValueChanged<int>? onBuild}) => MyStoryboard(
      storyDuration: const Duration(milliseconds: 500),
      stories: [
        for (var i = 0; i < 3; i++)
          (context, controller, headerHeight) => Center(child: Text('S$i')),
      ],
    );

    testWidgets('does not auto-advance when motion is reduced', (tester) async {
      await pumpApp(tester, _reducedMotion(storyboard()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('S0'), findsOneWidget);
    });

    testWidgets('does not auto-advance while a screen reader runs', (
      tester,
    ) async {
      await pumpApp(
        tester,
        _withMediaQuery(
          (data) => data.copyWith(accessibleNavigation: true),
          storyboard(),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('S0'), findsOneWidget);
    });

    testWidgets('Next and Previous custom actions move between stories', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester, _reducedMotion(storyboard()));
      final story = find.semantics.byAction(SemanticsAction.customAction);
      tester.semantics.customAction(
        story,
        const CustomSemanticsAction(label: 'Next'),
      );
      await tester.pump();
      expect(find.text('S1'), findsOneWidget);
      tester.semantics.customAction(
        story,
        const CustomSemanticsAction(label: 'Previous'),
      );
      await tester.pump();
      expect(find.text('S0'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('arrow keys move between stories', (tester) async {
      await pumpApp(tester, _reducedMotion(storyboard()));
      await _pressKey(tester, LogicalKeyboardKey.tab);
      await _pressKey(tester, LogicalKeyboardKey.arrowRight);
      expect(find.text('S1'), findsOneWidget);
      await _pressKey(tester, LogicalKeyboardKey.arrowLeft);
      expect(find.text('S0'), findsOneWidget);
    });

    testWidgets('Space pauses and resumes auto-play', (tester) async {
      await pumpApp(tester, storyboard());
      await _pressKey(tester, LogicalKeyboardKey.tab);
      await _pressKey(tester, LogicalKeyboardKey.space);
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('S0'), findsOneWidget);
      await _pressKey(tester, LogicalKeyboardKey.space);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(find.text('S1'), findsOneWidget);
      await disposeApp(tester);
    });
  });

  group('MyTimerPageIndicator', () {
    testWidgets('reads the active step', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        const Center(child: MyTimerPageIndicator(totalLength: 4)),
      );
      expect(
        tester.getSemantics(find.byType(MyTimerPageIndicator)),
        isSemantics(value: 'Indicator 1 of 4'),
      );
      await disposeApp(tester);
      handle.dispose();
    });
  });

  group('looping animations settle when motion is reduced', () {
    final cases = <String, Widget>{
      'MyAnimatedShake': const MyAnimatedShake(child: Text('shake')),
      'MyBorderBeam': const MyBorderBeam(
        child: SizedBox(width: 100, height: 40),
      ),
      'MyRippleWave': const MyRippleWave(
        child: SizedBox(width: 40, height: 40),
      ),
      'MyRepeatedAnimationBuilder': MyRepeatedAnimationBuilder<double>(
        start: 0,
        end: 1,
        duration: const Duration(milliseconds: 300),
        builder: (context, value, child) => Opacity(opacity: value),
      ),
      'MyAnimatedBounce': const MyAnimatedBounce(child: Text('bounce')),
    };
    for (final entry in cases.entries) {
      testWidgets(entry.key, (tester) async {
        await pumpApp(
          tester,
          _reducedMotion(
            Center(
              child: SizedBox(width: 120, height: 120, child: entry.value),
            ),
          ),
        );
        // pumpAndSettle times out while an animation keeps scheduling frames.
        await tester.pumpAndSettle();
        expect(tester.hasRunningAnimations, isFalse);
      });
    }

    testWidgets('MyRepeatedAnimationBuilder can opt out', (tester) async {
      await pumpApp(
        tester,
        _reducedMotion(
          MyRepeatedAnimationBuilder<double>(
            start: 0,
            end: 1,
            duration: const Duration(milliseconds: 300),
            respectReduceMotion: false,
            builder: (context, value, child) => Opacity(opacity: value),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.hasRunningAnimations, isTrue);
      await disposeApp(tester);
    });
  });

  group('MyAnimatedHover', () {
    testWidgets('is a keyboard-activatable button when tappable', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await pumpApp(
        tester,
        Center(
          child: SizedBox(
            width: 120,
            height: 80,
            child: MyAnimatedHover(
              semanticsLabel: 'Card',
              onTap: () => taps++,
              builder: (context, hovered) => const SizedBox.expand(),
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Card')),
        isSemantics(isButton: true, hasTapAction: true),
      );
      await _pressKey(tester, LogicalKeyboardKey.tab);
      await _pressKey(tester, LogicalKeyboardKey.enter);
      expect(taps, 1);
      handle.dispose();
    });

    testWidgets('does not tilt when motion is reduced', (tester) async {
      await pumpApp(
        tester,
        _reducedMotion(
          Center(
            child: SizedBox(
              width: 120,
              height: 80,
              child: MyAnimatedHover(
                depth: 10,
                builder: (context, hovered) => const SizedBox.expand(),
              ),
            ),
          ),
        ),
      );
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(
        tester.getTopLeft(find.byType(MyAnimatedHover)) + const Offset(5, 5),
      );
      await tester.pump();
      final transform = tester.widget<Transform>(
        find
            .descendant(
              of: find.byType(MyAnimatedHover),
              matching: find.byType(Transform),
            )
            .first,
      );
      expect(transform.transform, Matrix4.identity()..setEntry(3, 2, 0.001));
    });
  });

  group('MyAnimatedTextKit', () {
    testWidgets('reads the whole text while it types', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        MyAnimatedTextKit(
          isRepeatingAnimation: false,
          texts: [
            MyAnimatedTypewriter(
              'Hello world',
              speed: const Duration(milliseconds: 100),
            ),
          ],
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.bySemanticsLabel('Hello world'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      handle.dispose();
    });

    testWidgets('shows the complete text when motion is reduced', (
      tester,
    ) async {
      await pumpApp(
        tester,
        _reducedMotion(
          MyAnimatedTextKit(
            isRepeatingAnimation: false,
            texts: [
              MyAnimatedTypewriter(
                'Hello world',
                speed: const Duration(milliseconds: 100),
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      expect(
        find.textContaining('Hello world', findRichText: true),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 3));
    });
  });

  group('MyBottomSheet', () {
    testWidgets('the title is a heading and the handle is hidden', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        SizedBox(
          height: 300,
          child: Builder(
            builder: (context) => MyBottomSheet.buildBottomSheetContent(
              context,
              title: 'Options',
              bottomSheet: const Text('Body'),
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Options')),
        isSemantics(label: 'Options', isHeader: true),
      );
      handle.dispose();
    });
  });

  group('MyForm', () {
    Widget form(GlobalKey<MyFormState> key) => MyForm(
      key: key,
      child: MyFormBuilderField<String>(
        id: 'name',
        validator: (value) =>
            value == null || value.isEmpty ? 'Required' : null,
        builder: (field) => const SizedBox(height: 48, width: 200),
      ),
    );

    testWidgets('the error is a live region', (tester) async {
      final handle = tester.ensureSemantics();
      final key = GlobalKey<MyFormState>();
      await pumpApp(tester, form(key));
      key.currentState!.validate();
      await tester.pump();
      expect(
        tester.getSemantics(find.text('Required')),
        isSemantics(label: 'Required', isLiveRegion: true),
      );
      handle.dispose();
    });

    testWidgets('validate announces the first error where supported', (
      tester,
    ) async {
      final messages = <Object?>[];
      tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(SystemChannels.accessibility, (
            message,
          ) async {
            messages.add(message);
            return null;
          });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockDecodedMessageHandler<Object?>(
              SystemChannels.accessibility,
              null,
            ),
      );
      final key = GlobalKey<MyFormState>();
      await pumpApp(
        tester,
        _withMediaQuery(
          (data) => data.copyWith(supportsAnnounce: true),
          form(key),
        ),
      );
      expect(key.currentState!.validate(), isFalse);
      await tester.pump();
      final announcements = messages.whereType<Map<Object?, Object?>>().where(
        (m) => m['type'] == 'announce',
      );
      expect(announcements, isNotEmpty);
      for (final announcement in announcements) {
        expect(
          (announcement['data']! as Map<Object?, Object?>)['message'],
          'Required',
        );
      }
    });
  });

  group('MyBulletList', () {
    testWidgets('bullets are hidden and numbers are read', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        const Column(
          children: [
            MyBulletList(children: [Text('Apples')]),
            MyBulletList(
              symbolType: MySymbolType.numbered,
              children: [Text('Pears')],
            ),
          ],
        ),
      );
      expect(find.bySemanticsLabel('•'), findsNothing);
      expect(find.bySemanticsLabel('1.'), findsOneWidget);
      handle.dispose();
    });
  });

  group('MyDismissKeyboard', () {
    testWidgets('does not add a tap action to the screen', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        const MyDismissKeyboard(child: Center(child: Text('Content'))),
      );
      expect(
        tester.getSemantics(find.text('Content')),
        isNot(isSemantics(hasTapAction: true)),
      );
      handle.dispose();
    });
  });

  group('large text (2x)', () {
    final cases = <String, Widget Function()>{
      'MyPageIndicator': () => Center(
        child: MyPageIndicator(length: 4, currentIndex: 1, onTap: (_) {}),
      ),
      'MyTimerPageIndicator': () =>
          const Center(child: MyTimerPageIndicator(totalLength: 4)),
      'MyStoryboard': () => MyStoryboard(
        autoPlay: false,
        stories: [
          (context, controller, headerHeight) =>
              const Center(child: Text('A story with a fairly long caption')),
        ],
      ),
      'MyBottomSheet content': () => SizedBox(
        height: 300,
        child: Builder(
          builder: (context) => MyBottomSheet.buildBottomSheetContent(
            context,
            title: 'Sheet title',
            bottomSheet: const Text('Body'),
          ),
        ),
      ),
      'MyBulletList': () => const MyBulletList(
        symbolType: MySymbolType.numbered,
        children: [Text('A long item that needs to wrap over several lines')],
      ),
      'MyMarqueeWidget': () => const SizedBox(
        width: 120,
        child: MyMarqueeWidget(child: Text('Scrolling headline text')),
      ),
    };
    for (final entry in cases.entries) {
      testWidgets(entry.key, (tester) async {
        await pumpApp(
          tester,
          _reducedMotion(_largeText(entry.value())),
          size: const Size(360, 640),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);
        await disposeApp(tester);
      });
    }
  });
}
