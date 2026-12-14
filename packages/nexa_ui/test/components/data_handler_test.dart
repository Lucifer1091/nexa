import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/src/network/ui/data_handler.dart';

import '../support/pump.dart';

void main() {
  test('refresh keeps the result of the latest call', () async {
    final handler = DataHandler<String>();
    addTearDown(handler.dispose);
    final slow = Completer<String>();
    final fast = Completer<String>();

    final first = handler.refresh(() => slow.future);
    final second = handler.refresh(() => fast.future);
    fast.complete('new');
    await second;
    slow.complete('old');
    await first;

    expect(handler.data, 'new');
    expect(handler.hasSuccess, isTrue);
  });

  test('refresh completing after dispose does not notify', () async {
    final handler = DataHandler<String>();
    final pending = Completer<String>();
    final refreshing = handler.refresh(() => pending.future);
    handler.dispose();
    pending.complete('late');
    await expectLater(refreshing, completes);
  });

  testWidgets('whenList shows the empty state for an empty list', (
    tester,
  ) async {
    final handler = DataHandler<List<int>>(const []);
    addTearDown(handler.dispose);
    await pumpApp(
      tester,
      handler.whenList(
        onSuccess: (list) => Text('items ${list.length}'),
        onEmptyList: (message) => const Text('nothing here'),
      ),
    );
    expect(find.text('nothing here'), findsOneWidget);

    handler.updateData(const [1, 2]);
    await tester.pump();
    expect(find.text('items 2'), findsOneWidget);
    await disposeApp(tester);
  });
}
