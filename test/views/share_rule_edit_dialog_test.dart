import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/view_models/share_rules/edit.dart';
import 'package:mml_admin/views/share_rules/edit.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('keeps the entered name when the criteria are hidden', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    final locales = lookupAppLocalizations(const Locale('en'));
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('en'),
        home: Scaffold(body: ShareRuleEditDialog(id: null)),
      ),
    );
    await tester.pump();

    final name = find.widgetWithText(TextFormField, locales.shareRuleName);
    expect(name, findsOneWidget);
    expect(find.text(locales.shareRuleNameHint), findsOneWidget);

    await tester.enterText(name, 'Choir');
    await tester.tap(find.byType(Switch));
    await tester.pump();

    final rule = tester.element(name).read<ShareRuleEditViewModel>().rule;
    expect(rule.name, 'Choir');
    expect(rule.allRecords, isTrue);
    expect(find.text('Choir'), findsOneWidget);

    // Lets the requests of the lists time out.
    await tester.pump(const Duration(minutes: 1));
  });
}
