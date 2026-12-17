import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

/// Pumps [child] like [pumpApp], with [update] applied to the ambient
/// [MediaQueryData] (for large text or reduced motion).
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  MediaQueryData Function(MediaQueryData data)? update,
  Size size = const Size(800, 1200),
}) {
  return pumpApp(
    tester,
    update == null
        ? child
        : Builder(
            builder: (context) =>
                MediaQuery(data: update(MediaQuery.of(context)), child: child),
          ),
    size: size,
  );
}

MediaQueryData _largeText(MediaQueryData data) =>
    data.copyWith(textScaler: const TextScaler.linear(2));

MediaQueryData _reducedMotion(MediaQueryData data) =>
    data.copyWith(disableAnimations: true);

/// Runs the tap target, label and contrast guidelines on the current screen.
Future<void> _meetsGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

SemanticsNode _node(WidgetTester tester, String label) =>
    tester.getSemantics(find.bySemanticsLabel(label));

const _icons = [Icons.home, Icons.star, Icons.favorite];

void main() {
  group('MyAvatar', () {
    testWidgets('single avatars are labelled images or decorative', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const Column(
          children: [
            MyAvatar(type: MyAvatarType.initials, initials: 'AB'),
            MyAvatar(avatar: Icons.person, semanticLabel: 'Jane Doe'),
            MyAvatar(type: MyAvatarType.icon),
          ],
        ),
      );
      expect(_node(tester, 'AB'), matchesSemantics(label: 'AB', isImage: true));
      expect(
        _node(tester, 'Jane Doe'),
        matchesSemantics(label: 'Jane Doe', isImage: true),
      );
      // The unlabelled icon avatar is decorative.
      expect(find.bySemanticsLabel(RegExp('.')), findsNWidgets(2));
      handle.dispose();
    });

    testWidgets('a tappable avatar is a 48dp labelled, focusable button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await _pump(
        tester,
        Center(
          child: MyAvatar(
            type: MyAvatarType.icon,
            size: MyAvatarSize.small,
            semanticLabel: 'Profile',
            onTap: () => taps++,
          ),
        ),
      );
      expect(
        _node(tester, 'Profile'),
        matchesSemantics(
          label: 'Profile',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(taps, 1);
      await _meetsGuidelines(tester);
      handle.dispose();
    });

    testWidgets('stacks are summarised and the add button is labelled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        Column(
          children: [
            const MyAvatar(
              type: MyAvatarType.display,
              avatars: _icons,
              infoText: '+5',
            ),
            MyAvatar(
              type: MyAvatarType.operation,
              avatars: _icons.sublist(0, 2),
              onTap: () {},
            ),
          ],
        ),
      );
      expect(
        _node(tester, '3 avatars, +5 more'),
        matchesSemantics(label: '3 avatars, +5 more'),
      );
      expect(_node(tester, '2 avatars'), isSemantics(label: '2 avatars'));
      expect(
        _node(tester, 'Add'),
        isSemantics(label: 'Add', isButton: true, hasTapAction: true),
      );
      handle.dispose();
    });
  });

  group('MyBadge', () {
    testWidgets('the count is merged into the wrapped child', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        Column(
          children: [
            MyBadgeWrapper(
              top: 0,
              end: 0,
              badge: const MyBadge(
                MyBadgeType.message,
                count: 3,
                semanticsLabel: '{count} notifications',
              ),
              child: TextButton(onPressed: () {}, child: const Text('Inbox')),
            ),
            const MyBadgeWrapper(
              badge: MyBadge(MyBadgeType.redPoint),
              child: Text('Updates'),
            ),
            const MyBadge(MyBadgeType.message, count: 0, showZero: false),
          ],
        ),
      );
      expect(
        tester.getSemantics(find.byType(MyBadgeWrapper).first),
        isSemantics(label: 'Inbox\n3 notifications', isButton: true),
      );
      expect(
        tester.getSemantics(find.byType(MyBadgeWrapper).last),
        isSemantics(label: 'Updates\nNew'),
      );
      // A hidden zero badge is not read.
      expect(find.bySemanticsLabel('0'), findsNothing);
      handle.dispose();
    });

    testWidgets('badges grow with large text instead of overflowing', (
      tester,
    ) async {
      await _pump(
        tester,
        const Column(
          children: [
            MyBadge(MyBadgeType.message, count: 3),
            MyBadge(MyBadgeType.message, count: 120),
            MyBadge(MyBadgeType.bubble, message: 'new'),
            MyBadge(MyBadgeType.square, message: 'hot'),
          ],
        ),
        update: _largeText,
      );
      expect(tester.takeException(), isNull);
      final text = tester.getSize(find.text('3'));
      final badge = tester.getSize(
        find.ancestor(of: find.text('3'), matching: find.byType(Container)),
      );
      expect(badge.height, greaterThanOrEqualTo(text.height));
    });
  });

  group('MyTag', () {
    testWidgets('the close button is a labelled button', (tester) async {
      final handle = tester.ensureSemantics();
      var closed = 0;
      await _pump(
        tester,
        Center(
          child: MyTag(
            'Design',
            needCloseIcon: true,
            onCloseTap: () => closed++,
          ),
        ),
      );
      expect(
        _node(tester, 'Remove Design'),
        matchesSemantics(
          label: 'Remove Design',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(closed, 1);
      handle.dispose();
    });

    testWidgets('a select tag is a button that reports selection', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final changes = <bool>[];
      await _pump(
        tester,
        Center(
          child: Wrap(
            spacing: 8,
            children: [
              MySelectTag('Music', onSelectChanged: changes.add),
              const MySelectTag('Off', enable: false),
            ],
          ),
        ),
      );
      expect(
        _node(tester, 'Music'),
        isSemantics(
          label: 'Music',
          isButton: true,
          hasSelectedState: true,
          isSelected: false,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      expect(
        _node(tester, 'Off'),
        isSemantics(isButton: true, isEnabled: false, hasTapAction: false),
      );
      await tester.tap(find.text('Music'));
      await tester.pump();
      expect(_node(tester, 'Music'), isSemantics(isSelected: true));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(changes, [true, false]);
      await _meetsGuidelines(tester);
      handle.dispose();
    });
  });

  group('MyImage', () {
    testWidgets('labels pass through and decorative images are skipped', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const Column(
          children: [
            MyImage(source: Icons.pets, semanticLabel: 'Dog'),
            MyImage(
              source: Icons.star,
              semanticLabel: 'Ignored',
              excludeFromSemantics: true,
            ),
            MyImage(semanticLabel: 'Avatar photo'),
            MyImage(excludeFromSemantics: true),
          ],
        ),
      );
      expect(find.bySemanticsLabel('Dog'), findsOneWidget);
      expect(find.bySemanticsLabel('Ignored'), findsNothing);
      // An image that cannot be shown reads its label and the error.
      expect(
        _node(tester, 'Avatar photo, Something went wrong.'),
        matchesSemantics(
          label: 'Avatar photo, Something went wrong.',
          isImage: true,
        ),
      );
      expect(find.bySemanticsLabel('Something went wrong.'), findsNothing);
      handle.dispose();
    });
  });

  group('MyImageViewer', () {
    testWidgets('thumbnails are labelled, selectable buttons', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const SizedBox(width: 400, child: MyImageViewer(images: _icons)),
        update: _reducedMotion,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Image 1 of 3').last),
        isSemantics(
          isButton: true,
          isSelected: true,
          isFocusable: true,
          hasTapAction: true,
        ),
      );
      final second = find.bySemanticsLabel('Image 2 of 3').last;
      expect(
        tester.getSemantics(second),
        isSemantics(isButton: true, isSelected: false),
      );
      tester
          .getSemantics(second)
          .owner!
          .performAction(tester.getSemantics(second).id, SemanticsAction.tap);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Image 2 of 3').last),
        isSemantics(isSelected: true),
      );
      await _meetsGuidelines(tester);
      handle.dispose();
    });

    testWidgets('grid tiles are labelled and the last one counts the rest', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        MyImageGrid(
          images: const [..._icons, Icons.add, Icons.remove],
          onTap: (_, _) {},
        ),
      );
      expect(
        _node(tester, 'Image 1 of 5'),
        isSemantics(isButton: true, hasTapAction: true),
      );
      expect(
        _node(tester, 'Image 3 of 5, +3 more'),
        isSemantics(isButton: true, hasTapAction: true),
      );
      expect(find.bySemanticsLabel('+3'), findsNothing);
      handle.dispose();
    });
  });

  group('MyDivider and MyFooter', () {
    testWidgets('a divider reads only its text and survives large text', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const Column(
          children: [
            MyDivider(),
            MyDivider(text: 'or'),
            // A rotated label needs room for its scaled length; the parent
            // decides the height.
            SizedBox(
              height: 300,
              child: MyDivider(
                text: 'Section',
                direction: Axis.vertical,
                height: 120,
              ),
            ),
          ],
        ),
        update: _largeText,
      );
      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel('or'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('footer links are links and the logo is labelled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        Column(
          children: [
            MyFooter(
              MyFooterType.link,
              text: 'Copyright 2026',
              links: [
                MyLink(text: 'Privacy', onTap: (_) {}),
                MyLink(text: 'Terms', onTap: (_) {}),
              ],
            ),
            const MyFooter(
              MyFooterType.brand,
              logo: 'assets/missing_logo.png',
              logoSemanticLabel: 'Nexa',
            ),
          ],
        ),
      );
      expect(
        _node(tester, 'Privacy'),
        isSemantics(isLink: true, hasTapAction: true),
      );
      expect(_node(tester, 'Terms'), isSemantics(isLink: true));
      expect(find.bySemanticsLabel(RegExp('^Nexa')), findsOneWidget);
      handle.dispose();
    });
  });

  group('text', () {
    const long =
        'Flutter is an open source framework for building beautiful, '
        'natively compiled, multi-platform applications from a single '
        'codebase.';

    testWidgets('read more is a focusable disclosure button', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const SizedBox(
          width: 300,
          child: MyReadMoreText(long, trimLength: 20, selectable: false),
        ),
      );
      final collapsed = find.bySemanticsLabel(RegExp('^Flutter is an open'));
      expect(
        tester.getSemantics(collapsed),
        matchesSemantics(
          label: 'Flutter is an open s…',
          isButton: true,
          hasExpandedState: true,
          isExpanded: false,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
          onTapHint: '...read more',
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(
        tester.getSemantics(collapsed),
        isSemantics(label: long, isExpanded: true),
      );
      handle.dispose();
    });

    testWidgets('read more in line mode survives large text', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const SizedBox(
          width: 300,
          child: MyReadMoreText(long, trimMode: MyTrimMode.line),
        ),
        update: _largeText,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Flutter'))),
        isSemantics(isButton: true, isExpanded: false),
      );
      handle.dispose();
    });

    testWidgets('drop cap and circular text read as one string', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        Column(
          children: [
            const SizedBox(
              width: 300,
              child: MyDropCapText(
                'Once **upon** a time there was a widget.',
                parseInlineMarkdown: true,
              ),
            ),
            MyCircularText(
              radius: 60,
              children: [
                MyCircularTextItem(text: const MyText('HELLO')),
                MyCircularTextItem(text: const MyText('WORLD')),
              ],
            ),
          ],
        ),
      );
      expect(
        find.bySemanticsLabel('Once upon a time there was a widget.'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('nce upon a time'), findsNothing);
      expect(find.bySemanticsLabel('HELLO WORLD'), findsOneWidget);
      handle.dispose();
    });
  });

  group('chat', () {
    testWidgets('a bubble reads sender, time and content in order', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const SizedBox(
          width: 400,
          child: MyChatGroup(
            children: [
              MyChatReaction(
                semanticsLabel: 'Reacted with a heart',
                reaction: MyChatReactionContainer(child: Text('❤️')),
                child: MyChatBubble(
                  semanticsSender: 'Alice',
                  semanticsTime: '10:42',
                  child: Text('Hello there'),
                ),
              ),
              MyChatBubble(child: Text('Second')),
            ],
          ),
        ),
      );
      expect(
        find.bySemanticsLabel('Alice, 10:42\nHello there'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Reacted with a heart'), findsOneWidget);
      expect(find.bySemanticsLabel('❤️'), findsNothing);
      expect(find.bySemanticsLabel('Second'), findsOneWidget);
      handle.dispose();
    });
  });

  group('MyProgress', () {
    testWidgets('linear and circular progress expose their value', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        SizedBox(
          width: 400,
          child: Column(
            children: [
              MyProgress(
                type: MyProgressType.linear,
                value: 0.4,
                semanticsLabel: 'Upload',
              ),
              MyProgress(
                type: MyProgressType.circular,
                value: 0.75,
                semanticsLabel: 'Storage',
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        _node(tester, 'Upload'),
        matchesSemantics(label: 'Upload', value: '40%'),
      );
      expect(
        _node(tester, 'Storage'),
        matchesSemantics(label: 'Storage', value: '75%'),
      );
      expect(find.bySemanticsLabel('40%'), findsNothing);
      handle.dispose();
    });

    testWidgets('reduced motion jumps to the value', (tester) async {
      await _pump(
        tester,
        SizedBox(
          width: 400,
          child: MyProgress(type: MyProgressType.linear, value: 0.5),
        ),
        update: _reducedMotion,
      );
      expect(tester.hasRunningAnimations, isFalse);
      // The bar is drawn at its value at once: half of the 400 track.
      expect(
        find.byWidgetPredicate(
          (w) => w is Container && w.constraints?.maxWidth == 200,
        ),
        findsOneWidget,
      );
    });

    testWidgets('a tappable micro progress is a 48dp button', (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await _pump(
        tester,
        Center(
          child: MyProgress(
            type: MyProgressType.micro,
            value: 0.2,
            semanticsLabel: 'Sync',
            onTap: () => taps++,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        _node(tester, 'Sync'),
        isSemantics(
          label: 'Sync',
          value: '20%',
          isButton: true,
          hasTapAction: true,
          isFocusable: true,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(taps, 1);
      await _meetsGuidelines(tester);
      handle.dispose();
    });
  });

  group('loading', () {
    testWidgets('a skeleton reads Loading and hides its shapes', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        SizedBox(
          width: 400,
          child: Column(
            children: [
              MySkeleton(),
              MySkeleton.card(semanticsLabel: 'Loading article'),
              MySkeleton.lines(excludeFromSemantics: true),
            ],
          ),
        ),
        update: _reducedMotion,
      );
      expect(find.bySemanticsLabel('Loading…'), findsOneWidget);
      expect(find.bySemanticsLabel('Loading article'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a loader is a labelled live region', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const Column(
          children: [
            MyLoader(),
            MyLoader(text: 'Fetching orders'),
            MyLoader(icon: MyLoaderIcon.dots, semanticsLabel: 'Syncing'),
          ],
        ),
      );
      expect(
        _node(tester, 'Loading…'),
        matchesSemantics(label: 'Loading…', isLiveRegion: true),
      );
      expect(
        _node(tester, 'Fetching orders'),
        matchesSemantics(label: 'Fetching orders', isLiveRegion: true),
      );
      expect(
        _node(tester, 'Syncing'),
        matchesSemantics(label: 'Syncing', isLiveRegion: true),
      );
      handle.dispose();
    });

    testWidgets('loaders stand still with reduced motion', (tester) async {
      await _pump(
        tester,
        const Wrap(
          children: [
            MyLoader(),
            MyLoader(icon: MyLoaderIcon.dots),
            MyLoader(icon: MyLoaderIcon.spin),
            MyLoader(icon: MyLoaderIcon.clock),
            MyLoader(icon: MyLoaderIcon.trefoil),
          ],
        ),
        update: _reducedMotion,
      );
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  group('MyResult and MyError', () {
    testWidgets('icons are skipped and titles are headers', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const SingleChildScrollView(
          child: Column(
            children: [
              MyResult(
                theme: MyResultTheme.success,
                icon: Icon(Icons.check, semanticLabel: 'Check mark'),
                title: 'Paid',
                subtitle: 'Receipt sent',
              ),
              MyError.noInternet(),
            ],
          ),
        ),
      );
      expect(
        _node(tester, 'Paid'),
        matchesSemantics(label: 'Paid', isHeader: true, isLiveRegion: true),
      );
      expect(
        tester.getSemantics(
          find.bySemanticsLabel(RegExp('internet', caseSensitive: false)).first,
        ),
        isSemantics(isHeader: true),
      );
      expect(find.bySemanticsLabel('Check mark'), findsNothing);
      handle.dispose();
    });

    testWidgets('result and error survive large text', (tester) async {
      await _pump(
        tester,
        SingleChildScrollView(
          child: Column(
            children: [
              const MyResult(title: 'Done', subtitle: 'All set'),
              MyError.generic(onAction: () {}),
            ],
          ),
        ),
        update: _largeText,
      );
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('a screen of the components meets the guidelines', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MyAvatar(
                type: MyAvatarType.initials,
                initials: 'JD',
                onTap: () {},
              ),
              MyBadgeWrapper(
                top: 0,
                end: 0,
                badge: const MyBadge(MyBadgeType.message, count: 2),
                child: TextButton(onPressed: () {}, child: const Text('Inbox')),
              ),
              MySelectTag('Music', onSelectChanged: (_) {}),
              const SizedBox(width: 400, child: MyImageViewer(images: _icons)),
              const MyResult(title: 'Saved'),
              const MyLoader(text: 'Loading'),
              SizedBox(
                width: 400,
                child: MyProgress(type: MyProgressType.linear, value: 0.6),
              ),
            ],
          ),
        ),
      ),
      update: _reducedMotion,
    );
    await tester.pumpAndSettle();
    await _meetsGuidelines(tester);
    handle.dispose();
  });
}
