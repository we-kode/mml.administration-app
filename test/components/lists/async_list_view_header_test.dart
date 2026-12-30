import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/components/lists/list_add_button.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/view_models/main/page_header.dart';
import 'package:provider/provider.dart';

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));

  Widget app(Widget home) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: home,
  );

  AsyncListView list(List<String?> filters, {bool show = true}) =>
      AsyncListView(
        deleteItems: <T>(List<T> items) async => false,
        editItem: (item, subfilter) async => false,
        actions: [
          if (show) IconButton(onPressed: () {}, icon: const Icon(Icons.add)),
        ],
        loadData: ({filter, offset, take, subfilter}) async {
          filters.add(filter);
          return ModelList([], 0, 0);
        },
      );

  testWidgets('without a page header the list shows its own filter', (
    tester,
  ) async {
    await tester.pumpWidget(app(list([])));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    expect(find.byTooltip(locales.reload), findsOneWidget);
  });

  testWidgets('the page header shows the search and actions of the list', (
    tester,
  ) async {
    final header = PageHeaderViewModel();
    final filters = <String?>[];
    await tester.pumpWidget(
      app(ChangeNotifierProvider.value(value: header, child: list(filters))),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNothing);
    expect(header.search, isNotNull);
    expect(header.actions, hasLength(3));
    expect(header.actions.last, isA<ListAddButton>());

    header.search!.text = 'abc';
    header.onSearch!('abc');
    await tester.pumpAndSettle();

    expect(filters.last, 'abc');

    await tester.pumpWidget(app(const SizedBox()));
    await tester.pumpAndSettle();

    expect(header.search, isNull);
    expect(header.actions, isEmpty);
  });

  testWidgets('the add action is tonal like the main actions of other areas', (
    tester,
  ) async {
    final header = PageHeaderViewModel();
    await tester.pumpWidget(
      app(
        ChangeNotifierProvider.value(
          value: header,
          child: Column(
            children: [
              Expanded(
                child: AsyncListView(
                  deleteItems: <T>(List<T> items) async => false,
                  editItem: (item, subfilter) async => false,
                  addItem: () async => false,
                  loadData: ({filter, offset, take, subfilter}) async =>
                      ModelList([], 0, 0),
                ),
              ),
              Consumer<PageHeaderViewModel>(
                builder: (context, header, _) => Row(children: header.actions),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final add = find.widgetWithText(FilledButton, locales.add);
    final surface = tester.widget<Material>(
      find.descendant(of: add, matching: find.byType(Material)).first,
    );
    expect(
      surface.color,
      Theme.of(tester.element(add)).colorScheme.secondaryContainer,
    );
  });

  testWidgets('a request adds an item once the list shows and later again', (
    tester,
  ) async {
    final requested = ValueNotifier(true);
    var added = 0;
    await tester.pumpWidget(
      app(
        AsyncListView(
          deleteItems: <T>(List<T> items) async => false,
          editItem: (item, subfilter) async => false,
          addItem: () async {
            added++;
            return false;
          },
          addRequested: requested,
          loadData: ({filter, offset, take, subfilter}) async =>
              ModelList([], 0, 0),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(added, 1);
    expect(requested.value, isFalse);

    requested.value = true;
    await tester.pumpAndSettle();
    expect(added, 2);
  });
}
