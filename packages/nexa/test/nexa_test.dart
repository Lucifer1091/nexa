import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa/nexa.dart';

import '../example/main.dart';

void main() {
  test('one import reaches every nexa package', () {
    // One public API from each package, resolved through package:nexa only.
    expect(MyGuid.uuid(), hasLength(36)); // nexa_core
    expect(MyRetryPolicy.standard, isA<MyRetryPolicy>()); // nexa_network
    expect(MyColorScheme.fromName('blue'), isA<MyColorScheme>()); // nexa_theme
    expect(const MyButton(text: 'x'), isA<Widget>()); // nexa_ui
    expect(const MyPlatformServices(), isA<MyPlatformDelegate>()); // services
  });

  testWidgets('the example app renders with the platform services', (
    tester,
  ) async {
    await tester.pumpWidget(const ExampleApp());
    // MyUILayer loads its localizations asynchronously.
    await tester.pump();

    expect(find.text('Say hello'), findsOneWidget);
    expect(
      MyPlatformScope.maybeOf(tester.element(find.byType(HomePage))),
      isA<MyPlatformServices>(),
    );
  });
}
