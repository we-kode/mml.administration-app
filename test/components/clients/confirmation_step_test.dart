import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/clients/confirmation_step.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/clients/client.dart';
import 'package:mml_admin/types/clients/client_confirmation.dart';

void main() {
  late List<(String?, bool)> confirmed;
  late int rejected;

  Future<void> show(
    WidgetTester tester,
    ClientConfirmation confirmation, {
    bool showsCode = true,
    bool isWrong = false,
  }) async {
    confirmed = [];
    rejected = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: ConfirmationStep(
            client: Client(
              clientId: 'new',
              displayName: 'Phone',
              confirmation: confirmation,
              confirmationCode: confirmation == ClientConfirmation.compare
                  ? '0427'
                  : null,
              showsCode: showsCode,
            ),
            isWrong: isWrong,
            onConfirm: ({code, withoutCode = false}) async =>
                confirmed.add((code, withoutCode)),
            onReject: () => rejected++,
          ),
        ),
      ),
    );
  }

  testWidgets('compares the shown code', (tester) async {
    await show(tester, ClientConfirmation.compare);
    expect(find.text('0 4 2 7'), findsOne);

    await tester.tap(find.text('Matches'));
    await tester.pump();
    await tester.tap(find.text('Does not match'));

    expect(confirmed, [(null, false)]);
    expect(rejected, 1);
  });

  testWidgets('goes on by itself after the last digit', (tester) async {
    await show(tester, ClientConfirmation.enter);

    expect(find.byType(FilledButton), findsNothing);

    await tester.enterText(find.byType(TextField), '042');
    await tester.pump();
    for (final digit in ['0', '4', '2']) {
      expect(find.text(digit), findsOne);
    }
    expect(confirmed, isEmpty);

    await tester.enterText(find.byType(TextField), '0a4271');
    await tester.pump();
    expect(confirmed, [('0427', false)]);
  });

  testWidgets('explains a wrong code', (tester) async {
    await show(tester, ClientConfirmation.enter, isWrong: true);

    expect(find.textContaining('The code is wrong'), findsOne);

    await tester.enterText(find.byType(TextField), '1111');
    await tester.pumpAndSettle();
    expect(find.text('1'), findsNothing);
    expect(find.textContaining('The code is wrong'), findsOne);

    await tester.enterText(find.byType(TextField), '0');
    await tester.pump();
    expect(find.textContaining('The code is wrong'), findsNothing);
  });

  testWidgets('asks to check the person, if the app shows no code', (
    tester,
  ) async {
    await show(tester, ClientConfirmation.enter, showsCode: false);
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.text('Person checked'));
    await tester.pump();

    expect(confirmed, [(null, true)]);
  });
}
