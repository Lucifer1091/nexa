import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

/// French strings for the components under test.
const _french = MyTranslations(
  cancel: 'Annuler',
  confirm: 'Valider',
  ok: 'D’accord',
  previous: 'Précédent',
  next: 'Suivant',
  firstPage: 'Première page',
  lastPage: 'Dernière page',
  switchOn: 'Oui',
  switchOff: 'Non',
  noInternetTitle: 'Pas de connexion',
  noInternetSubtitle: 'Vérifiez votre connexion.',
  tryAgain: 'Réessayer',
);

/// Pumps [builder] below the Navigator of an app whose [MyUILayer] provides
/// [_french], and waits for the translations to load.
Future<BuildContext> _pumpFrench(
  WidgetTester tester, {
  Widget child = const SizedBox.expand(),
}) async {
  setSurface(tester, const Size(1200, 1400));
  late BuildContext captured;
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, navigator) => MyUILayer(
        theme: MyColorScheme.fromName('blue'),
        translationsResolver: (_) => _french,
        child: navigator!,
      ),
      home: Scaffold(
        body: Builder(
          builder: (context) {
            captured = context;
            return child;
          },
        ),
      ),
    ),
  );
  // The translations load asynchronously.
  await tester.pump();
  return captured;
}

void main() {
  testWidgets('action sheet cancel button uses the translations', (
    tester,
  ) async {
    final context = await _pumpFrench(tester);
    MyActionSheet.showListActionSheet(
      context,
      items: [MyActionSheetItem(label: 'Option')],
    );
    await tester.pumpAndSettle();
    expect(find.text('Annuler'), findsOneWidget);
    expect(find.text('Cancel'), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('an explicit cancelText wins over the translations', (
    tester,
  ) async {
    final context = await _pumpFrench(tester);
    MyActionSheet.showListActionSheet(
      context,
      cancelText: 'Close sheet',
      items: [MyActionSheetItem(label: 'Option')],
    );
    await tester.pumpAndSettle();
    expect(find.text('Close sheet'), findsOneWidget);
    expect(find.text('Annuler'), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('dialog buttons use the translations', (tester) async {
    final context = await _pumpFrench(tester);
    unawaited(
      MyDialog.show<void>(
        context: context,
        builder: (_) => const MyAlertDialog(title: 'Sure?', content: 'Really'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Annuler'), findsOneWidget);
    expect(find.text('Valider'), findsOneWidget);

    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();
    unawaited(
      MyDialog.show<void>(
        context: context,
        builder: (_) => const MyInfoDialog(title: 'Info', content: 'Body'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('D’accord'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('pagination labels and tooltips use the translations', (
    tester,
  ) async {
    await _pumpFrench(
      tester,
      child: MyPagination(page: 50, totalPages: 100, onPageChanged: (_) {}),
    );
    expect(find.text('Précédent'), findsOneWidget);
    expect(find.text('Suivant'), findsOneWidget);
    expect(find.byTooltip('Première page'), findsOneWidget);
    expect(find.byTooltip('Dernière page'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('text switch labels use the translations', (tester) async {
    await _pumpFrench(
      tester,
      child: const Column(
        children: [
          MySwitch(isOn: true, type: MySwitchType.text),
          MySwitch(type: MySwitchType.text),
        ],
      ),
    );
    expect(find.text('Oui'), findsOneWidget);
    expect(find.text('Non'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('error states use the translations', (tester) async {
    await _pumpFrench(tester, child: MyError.noInternet(onAction: () {}));
    expect(find.text('Pas de connexion'), findsOneWidget);
    expect(find.text('Vérifiez votre connexion.'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('explicit error texts win over the translations', (tester) async {
    await _pumpFrench(
      tester,
      child: const MyError.noInternet(title: 'Offline', subtitle: 'Later'),
    );
    expect(find.text('Offline'), findsOneWidget);
    expect(find.text('Later'), findsOneWidget);
    expect(find.text('Pas de connexion'), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('without translations the English defaults are shown', (
    tester,
  ) async {
    await pumpApp(
      tester,
      MyPagination(page: 50, totalPages: 100, onPageChanged: (_) {}),
    );
    expect(find.text('Previous'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.byTooltip('First page'), findsOneWidget);
    await disposeApp(tester);
  });
}
