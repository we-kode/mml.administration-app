import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));

  Future<List<bool?>> open(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final results = <bool?>[];
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => results.add(
              await showSideSheet<bool>(
                context: context,
                builder: (context) => FormPane(
                  title: 'Edit group',
                  onClose: () => Navigator.pop(context, false),
                  onSave: () => Navigator.pop(context, true),
                  child: const TextField(),
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return results;
  }

  testWidgets('the sheet sits at the right on wide windows', (tester) async {
    final results = await open(tester, const Size(1600, 900));

    final rect = tester.getRect(find.byType(FormPane));
    expect(rect.right, 1600);
    expect(rect.width, lessThan(800));
    expect(find.text('Edit group'), findsOneWidget);

    await tester.tap(find.byType(TextField));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Jazz');
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    await tester.tap(find.text(locales.save));
    await tester.pumpAndSettle();
    expect(results, [true]);
  });

  testWidgets('the sheet fills narrow windows and closes with escape', (
    tester,
  ) async {
    final results = await open(tester, const Size(700, 900));

    expect(tester.getRect(find.byType(FormPane)).width, 700);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(results, [false]);
  });
}
