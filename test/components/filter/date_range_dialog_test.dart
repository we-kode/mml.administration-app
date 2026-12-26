import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/filter/date_range_dialog.dart';
import 'package:mml_admin/components/dialogs/dialog_primary_button.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));

  Future<Future<DateTimeRange?>> show(
    WidgetTester tester, {
    DateTimeRange? initial,
  }) async {
    late Future<DateTimeRange?> result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                result = showDateRangeDialog(context, initial: initial),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('is a dialog of the app with its buttons', (tester) async {
    final result = await show(tester);

    expect(tester.takeException(), isNull);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.descendant(
              of: find.byType(DialogPrimaryButton),
              matching: find.byType(FilledButton),
            ),
          )
          .onPressed,
      isNull,
    );

    await tester.tap(find.text(locales.cancel));
    await tester.pumpAndSettle();
    expect(await result, isNull);
  });

  testWidgets('applies the initial range', (tester) async {
    final range = DateTimeRange(
      start: DateTime(2026, 12, 1),
      end: DateTime(2026, 12, 3),
    );
    final result = await show(tester, initial: range);

    await tester.tap(find.text(locales.apply));
    await tester.pumpAndSettle();

    expect(await result, range);
  });
}
