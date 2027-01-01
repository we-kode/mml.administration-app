import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/library/library_entry.dart';

void main() {
  testWidgets('used entries can be selected but not deleted', (tester) async {
    final locales = lookupAppLocalizations(const Locale('en'));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: AsyncListView(
          loadData: ({filter, offset, take, subfilter}) async => ModelList(
            [
              LibraryEntry(
                id: 'a',
                name: 'Used',
                records: 2,
                isDeletable: false,
              ),
              LibraryEntry(
                id: 'b',
                name: 'Shared',
                shareRules: 1,
                isDeletable: false,
              ),
              LibraryEntry(id: 'c', name: 'Free'),
            ],
            0,
            3,
          ),
          deleteItems: <T>(items) async => false,
          editItem: (_, _) async => false,
        ),
      ),
    );
    await tester.pumpAndSettle();
    IconButton delete() => tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Symbols.delete),
    );

    await tester.longPress(find.text('Free'));
    await tester.pumpAndSettle();
    expect(delete().onPressed, isNotNull);

    await tester.tap(find.text('Used'));
    await tester.pumpAndSettle();
    expect(find.text(locales.selectedCount(2)), findsOneWidget);
    expect(delete().onPressed, isNull);
    expect(delete().tooltip, locales.stillUsed(locales.usageRecords(2)));

    await tester.tap(find.text('Shared'));
    await tester.pumpAndSettle();
    expect(delete().tooltip, locales.selectedStillUsed(2));
  });
}
