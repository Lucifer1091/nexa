import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../example/main.dart';

void main() {
  testWidgets('the example signs up and shows a toast', (tester) async {
    await tester.pumpWidget(const UiExample());
    await tester.pump(); // MyUILayer loads its translations asynchronously.

    await tester.enterText(find.byType(EditableText), 'ada@example.com');
    await tester.tap(find.text('Sign up'));
    await tester.pump();
    expect(find.text('Welcome, ada@example.com'), findsOneWidget);

    await tester.tap(find.byType(MySwitch));
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });
}
