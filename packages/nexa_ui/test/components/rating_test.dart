import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

void main() {
  testWidgets('tapping a star reports the rating', (tester) async {
    final ratings = <double>[];
    await pumpApp(
      tester,
      Center(
        child: MyRatingBar(
          allowHalfRating: false,
          showRatingText: true,
          onRatingChanged: ratings.add,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('0'), findsOneWidget);

    final stars = find.byIcon(Icons.star_border_rounded);
    await tester.tap(stars.at(2));
    await tester.pumpAndSettle();
    expect(ratings.last, 3);
    expect(find.text('3'), findsOneWidget);

    await tester.tap(stars.at(4));
    await tester.pumpAndSettle();
    expect(ratings.last, 5);
    await disposeApp(tester);
  });

  testWidgets('half ratings and dragging', (tester) async {
    final ratings = <double>[];
    await pumpApp(
      tester,
      Center(
        child: MyRatingBar(
          initialRating: 1,
          iconSize: 40,
          spacing: 0,
          onRatingChanged: ratings.add,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final first = tester.getRect(find.byIcon(Icons.star_border_rounded).at(1));
    // The left part of the second star is half a star.
    await tester.tapAt(Offset(first.left + 5, first.center.dy));
    await tester.pumpAndSettle();
    expect(ratings.last, 1.5);

    await tester.drag(find.byType(MyRatingBar), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(ratings.last, 5);
    await disposeApp(tester);
  });

  testWidgets('non-interactive bars ignore taps; vertical and builder', (
    tester,
  ) async {
    final ratings = <double>[];
    await pumpApp(
      tester,
      Column(
        children: [
          MyRatingBar(
            initialRating: 2,
            isInteractive: false,
            onRatingChanged: ratings.add,
          ),
          MyRatingBar(
            initialRating: 2,
            direction: Axis.vertical,
            maxRating: 3,
            onRatingChanged: ratings.add,
            itemBuilder: (context, position, active, fill) =>
                Text('star $position', key: ValueKey('star $position')),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(MyRatingBar).first);
    await tester.pumpAndSettle();
    expect(ratings, isEmpty);
    expect(find.byKey(const ValueKey('star 1')), findsOneWidget);
    await tester.drag(find.byType(MyRatingBar).last, const Offset(0, 200));
    await tester.pumpAndSettle();
    expect(ratings.last, 3);
    await disposeApp(tester);
  });

  testWidgets('a new initialRating animates to it', (tester) async {
    Widget bar(double rating) =>
        Center(child: MyRatingBar(initialRating: rating, showRatingText: true));
    await pumpApp(tester, bar(1));
    await tester.pumpAndSettle();
    expect(find.text('1.0'), findsOneWidget);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, navigator) =>
            MyUILayer(theme: MyColorScheme.fromName('blue'), child: navigator!),
        home: Scaffold(body: bar(4)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('4.0'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('a tapped rating survives a same-prop rebuild', (tester) async {
    Widget bar(double rating) => Center(
      child: MyRatingBar(
        initialRating: rating,
        allowHalfRating: false,
        showRatingText: true,
      ),
    );
    await pumpApp(tester, bar(1));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.star_border_rounded).at(2));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);

    await tester.pumpWidget(buildTestApp(bar(1)));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);
    await disposeApp(tester);
  });
}
