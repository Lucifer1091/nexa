import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';
import 'package:nexa_ui/src/widgets/components/swiper/my_swiper.dart'
    show ScaleTransformBuilder;
import 'package:nexa_ui/src/widgets/components/swiper/src/page_indicator.dart';
import 'package:nexa_ui/src/widgets/components/toast/widgets/toast_position_widget.dart';

import '../support/pump.dart';

/// A transformer that marks every page it transforms with [key].
class _MarkingTransformer extends MyPageTransformer {
  _MarkingTransformer(this.key);

  final Key key;

  @override
  Widget transform(Widget child, MyPageTransformInfo info) =>
      KeyedSubtree(key: key, child: child);
}

Widget _page(BuildContext context, int index) => ColoredBox(
  color: Colors.blue,
  child: Center(child: Text('Page $index')),
);

Widget _box(Widget child) =>
    Center(child: SizedBox(width: 400, height: 200, child: child));

void main() {
  group('MySwiper transformer', () {
    const marker = Key('marked');

    testWidgets('wins over the default scale of MySwiper.children', (
      tester,
    ) async {
      await pumpApp(
        tester,
        _box(
          MySwiper.children(
            transformer: _MarkingTransformer(marker),
            children: const [Text('a'), Text('b')],
          ),
        ),
      );
      // The page view measures itself after the first frame.
      await tester.pump();
      expect(find.byKey(marker), findsWidgets);
      await disposeApp(tester);
    });

    testWidgets('wins over the default scale of MySwiper.list', (tester) async {
      await pumpApp(
        tester,
        _box(
          MySwiper.list(
            list: const ['a', 'b'],
            transformer: _MarkingTransformer(marker),
            builder: (context, data, index) => Text(data),
          ),
        ),
      );
      // The page view measures itself after the first frame.
      await tester.pump();
      expect(find.byKey(marker), findsWidgets);
      await disposeApp(tester);
    });

    testWidgets('wins over explicit scale and fade', (tester) async {
      await pumpApp(
        tester,
        _box(
          MySwiper(
            itemCount: 2,
            scale: 0.5,
            fade: 0.5,
            transformer: _MarkingTransformer(marker),
            itemBuilder: _page,
          ),
        ),
      );
      // The page view measures itself after the first frame.
      await tester.pump();
      expect(find.byKey(marker), findsWidgets);
      await disposeApp(tester);
    });
  });

  group('MySwiperArrowPagination without loop', () {
    Future<void> pumpArrows(
      WidgetTester tester, {
      required bool autoHide,
      int index = 0,
    }) => pumpApp(
      tester,
      _box(
        MySwiper(
          itemCount: 3,
          loop: false,
          index: index,
          pagination: MySwiperPagination(
            alignment: Alignment.center,
            builder: MySwiperArrowPagination(autoHideWhenAtBoundary: autoHide),
          ),
          itemBuilder: _page,
        ),
      ),
    );

    final back = find.byIcon(Icons.arrow_back_ios_outlined);
    final forward = find.byIcon(Icons.arrow_forward_ios_outlined);

    double opacityOf(WidgetTester tester, Finder icon) => tester
        .widget<Opacity>(
          find.ancestor(of: icon, matching: find.byType(Opacity)).first,
        )
        .opacity;

    testWidgets('shows both arrows, disabling the unusable one', (
      tester,
    ) async {
      await pumpArrows(tester, autoHide: false);
      expect(back, findsOneWidget);
      expect(forward, findsOneWidget);
      expect(opacityOf(tester, back), lessThan(1));
      expect(opacityOf(tester, forward), 1);

      // The disabled previous arrow does nothing.
      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(find.text('Page 0'), findsOneWidget);

      await tester.tap(forward);
      await tester.pumpAndSettle();
      expect(opacityOf(tester, back), 1);
      expect(opacityOf(tester, forward), 1);

      await tester.tap(forward);
      await tester.pumpAndSettle();
      expect(opacityOf(tester, back), 1);
      expect(opacityOf(tester, forward), lessThan(1));
      await disposeApp(tester);
    });

    testWidgets('hides only the arrow at the boundary by default', (
      tester,
    ) async {
      await pumpArrows(tester, autoHide: true);
      expect(back, findsNothing);
      expect(forward, findsOneWidget);
      await disposeApp(tester);

      await pumpArrows(tester, autoHide: true, index: 1);
      expect(back, findsOneWidget);
      expect(forward, findsOneWidget);
      await disposeApp(tester);

      await pumpArrows(tester, autoHide: true, index: 2);
      expect(back, findsOneWidget);
      expect(forward, findsNothing);
      await disposeApp(tester);
    });
  });

  testWidgets('MyFractionPagination applies color and activeColor', (
    tester,
  ) async {
    const red = Color(0xFFFF0000);
    const green = Color(0xFF00FF00);
    await pumpApp(
      tester,
      _box(
        MySwiper(
          itemCount: 3,
          pagination: const MySwiperPagination(
            builder: MyFractionPagination(
              width: 120,
              color: red,
              activeColor: green,
            ),
          ),
          itemBuilder: _page,
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('1')).style?.color, green);
    expect(tester.widget<Text>(find.text(' / 3')).style?.color, red);
    // The default style is kept for the rest.
    expect(tester.widget<Text>(find.text('1')).style?.fontSize, 12);
    await disposeApp(tester);
  });

  testWidgets('MyFractionPagination keeps the text style colors by default', (
    tester,
  ) async {
    const blue = Color(0xFF0000FF);
    await pumpApp(
      tester,
      _box(
        MySwiper(
          itemCount: 3,
          pagination: const MySwiperPagination(
            builder: MyFractionPagination(
              width: 120,
              activeTextStyle: TextStyle(color: blue, fontSize: 14),
            ),
          ),
          itemBuilder: _page,
        ),
      ),
    );
    final active = tester.widget<Text>(find.text('1')).style!;
    expect(active.color, blue);
    expect(active.fontSize, 14);
    expect(tester.widget<Text>(find.text(' / 3')).style?.color, Colors.white);
    await disposeApp(tester);
  });

  test('ScaleTransformBuilder scales around its alignment', () {
    final transform = ScaleTransformBuilder(
      values: [0.5],
      alignment: Alignment.topLeft,
    ).build(0, 0.5, const SizedBox()) as Transform;
    expect(transform.alignment, Alignment.topLeft);
  });

  testWidgets('MySwiperCustomLayout.addScale passes its alignment on', (
    tester,
  ) async {
    await pumpApp(
      tester,
      _box(
        MySwiper(
          itemCount: 3,
          layout: MySwiperLayout.custom,
          itemWidth: 300,
          itemHeight: 150,
          customLayout: MySwiperCustomLayout(
            startIndex: 0,
            stateCount: 1,
          ).addScale([0.5], Alignment.bottomRight),
          itemBuilder: _page,
        ),
      ),
    );
    // The custom layout measures itself after the first frame.
    await tester.pump();
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Transform && widget.alignment == Alignment.bottomRight,
      ),
      findsOneWidget,
    );
    await disposeApp(tester);
  });

  group('SwiperPageIndicator.activeSize', () {
    Future<void> pumpIndicator(
      WidgetTester tester,
      MyPageIndicatorLayout layout, {
      double? activeSize,
    }) => pumpApp(
      tester,
      Center(
        child: SwiperPageIndicator(
          count: 3,
          size: 6,
          space: 4,
          activeSize: activeSize,
          layout: layout,
        ),
      ),
    );

    Finder painter() => find.descendant(
      of: find.byType(SwiperPageIndicator),
      matching: find.byType(CustomPaint),
    );

    for (final layout in [
      MyPageIndicatorLayout.none,
      MyPageIndicatorLayout.slide,
      MyPageIndicatorLayout.color,
      MyPageIndicatorLayout.scale,
    ]) {
      testWidgets('draws the active dot larger in $layout', (tester) async {
        await pumpIndicator(tester, layout, activeSize: 12);
        expect(
          painter(),
          paints..something(
            (method, args) => method == #drawCircle && args[1] == 6.0,
          ),
        );
        await disposeApp(tester);
      });
    }

    testWidgets('makes room for a larger active dot', (tester) async {
      await pumpIndicator(tester, MyPageIndicatorLayout.slide, activeSize: 12);
      // 3 dots of 6 with 2 gaps of 4, plus 6 for the larger dot.
      expect(tester.getSize(painter()), const Size(32, 12));
      await disposeApp(tester);
    });

    testWidgets('defaults to size', (tester) async {
      await pumpIndicator(tester, MyPageIndicatorLayout.slide);
      expect(tester.getSize(painter()), const Size(26, 6));
      expect(painter(), paints..circle(radius: 3));
      await disposeApp(tester);
    });
  });

  group('ToastPositionWidget height', () {
    Future<void> pumpToast(WidgetTester tester, {double? maxHeight}) => pumpApp(
      tester,
      ToastPositionWidget(
        alignment: Alignment.center,
        padding: EdgeInsets.zero,
        newMaxHeight: maxHeight,
        child: const SizedBox(key: Key('toast'), height: 1000),
      ),
      size: const Size(800, 600),
    );

    testWidgets('is limited to maxHeight', (tester) async {
      await pumpToast(tester, maxHeight: 100);
      expect(tester.getSize(find.byKey(const Key('toast'))).height, 100);
      await disposeApp(tester);
    });

    testWidgets('accepts a maxHeight below the minimum height', (tester) async {
      await pumpToast(tester, maxHeight: 10);
      expect(tester.getSize(find.byKey(const Key('toast'))).height, 10);
      await disposeApp(tester);
    });

    testWidgets('defaults to 40% of the screen height', (tester) async {
      await pumpToast(tester);
      expect(tester.getSize(find.byKey(const Key('toast'))).height, 240);
      await disposeApp(tester);
    });
  });

  testWidgets('MyToast honours MySlidingToastSetting.maxHeight', (
    tester,
  ) async {
    final context = await pumpNavContext(tester, size: const Size(800, 600));
    MyToast.show(
      context: context,
      title: const SizedBox(key: Key('tall'), height: 1000),
      toastSetting: const MySlidingToastSetting(maxHeight: 120),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    final box = find.ancestor(
      of: find.byKey(const Key('tall')),
      matching: find.byType(ConstrainedBox),
    );
    expect(
      tester
          .widgetList<ConstrainedBox>(box)
          .any((b) => b.constraints.maxHeight == 120),
      isTrue,
    );
    MyToast.closeAll(context);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    await disposeApp(tester);
  });

  testWidgets('MySwipeCellAction applies iconColor', (tester) async {
    const red = Color(0xFFFF0000);
    await pumpApp(
      tester,
      SizedBox(
        height: 50,
        child: Row(
          children: [
            MySwipeCellAction(
              icon: Icons.delete,
              iconColor: red,
              label: 'x',
              labelStyle: const TextStyle(color: Color(0xFF00FF00)),
              onPressed: (_) {},
            ),
          ],
        ),
      ),
    );
    expect(tester.widget<Icon>(find.byIcon(Icons.delete)).color, red);
    await disposeApp(tester);
  });

  group('MySliderThemeData.copyWith', () {
    testWidgets('keeps the capsule style', (tester) async {
      final context = await pumpNavContext(tester);
      final copy = MySliderThemeData.capsule(context: context).copyWith(max: 2);
      expect(copy.max, 2);
      expect(copy.sliderThemeData.trackHeight, 24);
      expect(copy.sliderThemeData.thumbShape, isA<MyCapsuleSliderThumbShape>());
      await disposeApp(tester);
    });

    testWidgets('uses the given slider theme', (tester) async {
      final context = await pumpNavContext(tester);
      const custom = SliderThemeData(trackHeight: 7);
      final copy = MySliderThemeData(context: context)
          .copyWith(sliderThemeData: custom);
      expect(copy.sliderThemeData, same(custom));
      await disposeApp(tester);
    });

    testWidgets('keeps the slider theme and updates of the original', (
      tester,
    ) async {
      final context = await pumpNavContext(tester);
      const custom = SliderThemeData(trackHeight: 7);
      final explicit = MySliderThemeData(
        context: context,
        sliderThemeData: custom,
      ).copyWith(min: -1);
      expect(explicit.sliderThemeData, same(custom));

      final updated = MySliderThemeData(context: context)
        ..updateSliderThemeData((data) => data.copyWith(trackHeight: 9));
      final copy = updated.copyWith(showThumbValue: true);
      expect(copy.showThumbValue, isTrue);
      expect(copy.sliderThemeData.trackHeight, 9);
      // The copy's shapes measure into the copy, not into the original.
      final track =
          copy.sliderThemeData.trackShape! as MyRoundedRectSliderTrackShape;
      expect(track.themeData, same(copy));
      await disposeApp(tester);
    });
  });
}
