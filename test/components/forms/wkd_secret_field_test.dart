import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/wkd_secret_field.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));

  Future<List<String>> show(
    WidgetTester tester, {
    bool stored = true,
    VoidCallback? onRemove,
  }) async {
    final values = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: WkdSecretField(
            stored: stored,
            decoration: const InputDecoration(labelText: 'Token'),
            onChanged: values.add,
            onRemove: onRemove,
            removeLabel: 'Remove token',
          ),
        ),
      ),
    );
    return values;
  }

  testWidgets('shows a stored value masked', (tester) async {
    await show(tester);

    expect(find.text('••••••••'), findsOneWidget);
    expect(find.text(locales.secretStored), findsOneWidget);
    expect(find.byTooltip(locales.showPassword), findsNothing);
  });

  testWidgets('replaces a stored value and keeps it on cancel', (tester) async {
    final values = await show(tester);

    await tester.tap(find.byTooltip(locales.edit));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'new');
    await tester.tap(find.byTooltip(locales.cancel));
    await tester.pump();

    expect(values, ['new', '']);
    expect(find.text('••••••••'), findsOneWidget);
  });

  testWidgets('removes a stored value', (tester) async {
    var removed = false;
    await show(tester, onRemove: () => removed = true);

    await tester.tap(find.byTooltip('Remove token'));

    expect(removed, isTrue);
  });

  testWidgets('takes a new value without a stored one', (tester) async {
    final values = await show(tester, stored: false);

    await tester.enterText(find.byType(TextField), 'secret');

    expect(values, ['secret']);
    expect(find.byTooltip(locales.showPassword), findsOneWidget);
  });
}
