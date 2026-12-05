import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../example/main.dart';

void main() {
  testWidgets('the example toggles brightness', (tester) async {
    await tester.pumpWidget(const ThemeExample());
    BuildContext context() => tester.element(find.text('nexa_theme'));
    expect(context().theme.colorScheme.brightness, Brightness.light);

    await tester.tap(find.text('Toggle brightness'));
    await tester.pumpAndSettle();
    expect(context().theme.colorScheme.brightness, Brightness.dark);
  });
}
