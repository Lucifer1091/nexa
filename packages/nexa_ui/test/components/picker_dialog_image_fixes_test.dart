import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';
import 'package:nexa_ui/src/widgets/components/image_viewer/my_gallery_view_wrapper.dart';

import '../support/pump.dart';

const _icons = <Object?>[Icons.looks_one, Icons.looks_two, Icons.looks_3];

/// Pumps a page whose context is below the Navigator, runs [open] with it
/// and pumps the first frame of the route it pushes.
Future<void> _open(
  WidgetTester tester,
  void Function(BuildContext context) open,
) async {
  final context = await pumpNavContext(tester, size: const Size(800, 1200));
  open(context);
  await tester.pump();
}

/// The animation of the route holding the widget found by [finder].
Animation<double> _routeAnimation(WidgetTester tester, Finder finder) =>
    ModalRoute.of(tester.element(finder))!.animation!;

void main() {
  group('bottom sheet durations', () {
    testWidgets('MyPicker.showMultiPicker applies duration', (tester) async {
      await _open(
        tester,
        (context) => unawaited(
          MyPicker.showMultiPicker<void>(
            context,
            onConfirm: null,
            data: const [
              ['a', 'b'],
            ],
            duration: const Duration(seconds: 2),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      final animation = _routeAnimation(tester, find.byType(MyMultiPicker));
      expect(animation.status, AnimationStatus.forward);
      await tester.pump(const Duration(milliseconds: 1100));
      expect(animation.status, AnimationStatus.completed);
      await disposeApp(tester);
    });

    testWidgets('MyPicker.showMultiLinkedPicker applies duration', (
      tester,
    ) async {
      await _open(
        tester,
        (context) => unawaited(
          MyPicker.showMultiLinkedPicker(
            context,
            onConfirm: null,
            data: const {
              'a': ['x', 'y'],
            },
            columnNum: 2,
            initialData: const ['a', 'x'],
            duration: const Duration(seconds: 2),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      final animation = _routeAnimation(
        tester,
        find.byType(MyMultiLinkedPicker),
      );
      expect(animation.status, AnimationStatus.forward);
      await tester.pump(const Duration(milliseconds: 1100));
      expect(animation.status, AnimationStatus.completed);
      await disposeApp(tester);
    });

    testWidgets('MyBottomSheet.show applies duration', (tester) async {
      await _open(
        tester,
        (context) => unawaited(
          MyBottomSheet.show<void>(
            context,
            bottomSheet: const Text('sheet body'),
            duration: const Duration(seconds: 2),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      final animation = _routeAnimation(tester, find.text('sheet body'));
      expect(animation.status, AnimationStatus.forward);
      await tester.pump(const Duration(milliseconds: 1100));
      expect(animation.status, AnimationStatus.completed);
      await disposeApp(tester);
    });
  });

  testWidgets('MyDurationPickerDialog paints its decoration', (tester) async {
    const decoration = BoxDecoration(color: Color(0xFF123456));
    await _open(
      tester,
      (context) => unawaited(
        MyDatePicker.duration(context: context, decoration: decoration),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (widget) => widget is DecoratedBox && widget.decoration == decoration,
      ),
      findsOneWidget,
    );
    await disposeApp(tester);
  });

  group('MyDialog slide directions', () {
    Future<double> midSlideDx(
      WidgetTester tester,
      MyDialogAnimation animation,
    ) async {
      await _open(
        tester,
        (context) => unawaited(
          MyDialog.show<void>(
            context: context,
            duration: const Duration(seconds: 1),
            dialogAnimation: animation,
            builder: (_) => const Text('slide body'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      final slide = tester.widget<SlideTransition>(
        find
            .ancestor(
              of: find.text('slide body'),
              matching: find.byType(SlideTransition),
            )
            .first,
      );
      final dx = slide.position.value.dx;
      await tester.pumpAndSettle();
      await disposeApp(tester);
      return dx;
    }

    testWidgets('slideLeftRight comes in from the left', (tester) async {
      expect(
        await midSlideDx(tester, MyDialogAnimation.slideLeftRight),
        lessThan(0),
      );
    });

    testWidgets('slideRightLeft comes in from the right', (tester) async {
      expect(
        await midSlideDx(tester, MyDialogAnimation.slideRightLeft),
        greaterThan(0),
      );
    });
  });

  group('image viewer', () {
    testWidgets('MyImageGrid applies reverse', (tester) async {
      await pumpApp(tester, const MyImageGrid(images: _icons, reverse: true));
      expect(tester.widget<GridView>(find.byType(GridView)).reverse, isTrue);
      await disposeApp(tester);
    });

    testWidgets('MyImageViewer draws circular thumbnails', (tester) async {
      await pumpApp(
        tester,
        const SizedBox(
          width: 400,
          child: MyImageViewer(
            images: _icons,
            thumbnailShape: MyThumbnailShape.circle,
          ),
        ),
        size: const Size(800, 1000),
      );
      final thumbnails = tester
          .widgetList<MyImage>(find.byType(MyImage))
          .where((image) => image.type == MyImageType.circle);
      expect(thumbnails, hasLength(_icons.length));
      await disposeApp(tester);
    });

    testWidgets('GalleryImageViewWrapper applies radius', (tester) async {
      const radius = BorderRadius.all(Radius.circular(12));
      await pumpApp(
        tester,
        GalleryImageViewWrapper(
          galleryItems: [
            for (var i = 0; i < _icons.length; i++)
              MyImageModel(heroTag: 'hero$i', source: _icons[i], index: i),
          ],
          minScale: 1,
          maxScale: 3,
          radius: radius,
          reverse: false,
          showListInGalley: true,
          showAppBar: false,
          closeWhenSwipeUp: false,
          closeWhenSwipeDown: false,
        ),
        size: const Size(800, 1000),
      );
      expect(
        find.byWidgetPredicate(
          (widget) => widget is ClipRRect && widget.borderRadius == radius,
        ),
        findsWidgets,
      );
      final thumbnails = tester
          .widgetList<MyImage>(find.byType(MyImage))
          .where((image) => image.width != null);
      expect(thumbnails, isNotEmpty);
      for (final thumbnail in thumbnails) {
        expect(thumbnail.borderRadius, radius);
      }
      await disposeApp(tester);
    });
  });

  testWidgets('MyChatCollapsible collapses its child', (tester) async {
    Widget build({required bool collapsed}) => Align(
      alignment: Alignment.topLeft,
      child: MyChatCollapsible(
        collapsed: collapsed,
        child: const SizedBox(width: 100, height: 50, child: Text('message')),
      ),
    );

    await pumpApp(tester, build(collapsed: false));
    expect(tester.getSize(find.byType(MyChatCollapsible)).height, 50);

    await pumpApp(tester, build(collapsed: true));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(MyChatCollapsible)).height, 0);

    await pumpApp(tester, build(collapsed: false));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(MyChatCollapsible)).height, 50);
    await disposeApp(tester);
  });
}
