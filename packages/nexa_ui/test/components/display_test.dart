import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

class _TriangleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => Path()
    ..moveTo(size.width / 2, 0)
    ..lineTo(size.width, size.height)
    ..lineTo(0, size.height)
    ..close();

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

const _content = SizedBox(width: 80, height: 40, child: Text('content'));

void main() {
  testWidgets('MyBorderBeam animates its border and keeps its child', (
    tester,
  ) async {
    Widget build(Duration d) => Center(
      child: MyBorderBeam(
        duration: d,
        padding: const EdgeInsets.all(4),
        child: _content,
      ),
    );
    await pumpApp(tester, build(const Duration(seconds: 1)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('content'), findsOneWidget);
    await tester.pumpWidget(buildTestApp(build(const Duration(seconds: 2))));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 900));
    await disposeApp(tester);
  });

  testWidgets('MyBorderBeam keeps the full loop after a duration change', (
    tester,
  ) async {
    Widget build(Duration d) => Center(
      child: MyBorderBeam(duration: d, child: _content),
    );
    await pumpApp(tester, build(const Duration(seconds: 1)));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpWidget(buildTestApp(build(const Duration(seconds: 2))));
    final paint = tester.widget<CustomPaint>(
      find
          .descendant(
            of: find.byType(MyBorderBeam),
            matching: find.byType(CustomPaint),
          )
          .first,
    );
    // ignore: avoid_dynamic_calls
    final progress = (paint.painter! as dynamic).progress as Animation<double>;
    var lowest = 1.0;
    for (var i = 0; i < 25; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      if (progress.value < lowest) lowest = progress.value;
    }
    expect(lowest, lessThan(0.3));
    await disposeApp(tester);
  });

  testWidgets('decorative wrappers render their child', (tester) async {
    await pumpApp(
      tester,
      SingleChildScrollView(
        child: Column(
          children: [
            MyClipShadow(
              boxShadow: const [BoxShadow(blurRadius: 4, offset: Offset(2, 2))],
              clipper: _TriangleClipper(),
              child: const SizedBox(width: 60, height: 60, child: Text('clip')),
            ),
            const MyDottedBorder(
              radius: 8,
              padding: EdgeInsets.all(4),
              child: Text('dotted'),
            ),
            const MyDottedBorder(color: Color(0xFFFF0000), child: Text('d2')),
            const MyGradientBorder(
              gradient: LinearGradient(
                colors: [Color(0xFFFF0000), Color(0xFF0000FF)],
              ),
              strokeWidth: 2,
              padding: 4,
              borderRadius: 6,
              child: Text('gradient border'),
            ),
            const MyGradientWidget(
              gradient: LinearGradient(
                colors: [Color(0xFFFF0000), Color(0xFF0000FF)],
              ),
              opacity: 0.5,
              child: Text('gradient'),
            ),
            const MyBlur(
              blur: 4,
              elevation: 2,
              height: 40,
              width: 100,
              borderRadius: BorderRadius.all(Radius.circular(4)),
              child: Text('blur'),
            ),
            const MyBlur(blur: 0, child: Text('no blur')),
          ],
        ),
      ),
    );
    for (final text in [
      'clip',
      'dotted',
      'd2',
      'gradient border',
      'gradient',
      'blur',
      'no blur',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(find.byType(ShaderMask), findsOneWidget);
    await disposeApp(tester);
  });
}
