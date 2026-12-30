import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/clients/client_tag_filter.dart';
import 'package:mml_admin/views/clients/client_tag_filter.dart';

void main() {
  testWidgets('shows the number of devices first and starts on the left', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: ClientTagFilterView(
            tagFilter: ClientTagFilter(),
            clients: 1234,
          ),
        ),
      ),
    );

    final count = find.text('1,234');
    expect(count, findsOneWidget);
    expect(
      find.ancestor(of: count, matching: find.byType(Chip)),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(find.byIcon(Symbols.phone_android_rounded)).dx,
      lessThan(tester.getTopLeft(find.byIcon(Symbols.vibration)).dx),
    );
    expect(tester.getTopLeft(find.byType(Chip).first).dx, lessThan(50));
  });
  testWidgets('the list shows the count of the rebuilt filter', (tester) async {
    final filter = ClientTagFilter();
    Widget app(int clients) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: AsyncListView(
        deleteItems: null,
        editItem: null,
        subfilter: ClientTagFilterView(tagFilter: filter, clients: clients),
        loadData: ({filter, offset, take, subfilter}) async =>
            ModelList([], 0, 0),
      ),
    );
    await tester.pumpWidget(app(0));
    await tester.pumpAndSettle();

    await tester.pumpWidget(app(7));
    await tester.pump();

    expect(find.text('7'), findsOneWidget);
  });
}
