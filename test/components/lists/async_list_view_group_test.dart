import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/components/common/expandable_fab.dart';
import 'package:mml_admin/components/lists/list_subfilter_view.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/records/id3_tag_filter.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/records/record.dart';

class _TagFilter extends ListSubfilterView {
  const _TagFilter(ID3TagFilter filter) : super(filter: filter);

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

void main() {
  late ID3TagFilter tagFilter;
  late List<String?> loads;

  Record record({String? albumId}) => Record.fromJson({
    'recordId': 'r1',
    'title': 'Title',
    'duration': 1000,
    'groups': [],
    'date': '2026-11-04T10:00:00Z',
    'album': 'Album',
    'albumId': ?albumId,
  });

  Future<void> show(WidgetTester tester, Record item) async {
    tester.view.physicalSize = const Size(2560, 1440);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: AsyncListView(
          subfilter: _TagFilter(tagFilter),
          availableTags: ModelList([], 0, 0),
          onChangedAvailableTags: (item, tags) async {},
          deleteItems: <T>(List<T> items) async => false,
          editItem: (item, subfilter) async => false,
          loadData: ({String? filter, int? offset, int? take, subfilter}) {
            loads.add(filter);
            return Future.value(ModelList([item], offset ?? 0, 1));
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() {
    tagFilter = ID3TagFilter(artists: ['old']);
    loads = [];
  });

  testWidgets('tap on a group replaces all filters and reloads once', (
    tester,
  ) async {
    await show(tester, record(albumId: 'a1'));
    await tester.enterText(find.byType(TextField), 'text');
    await tester.pumpAndSettle();
    loads.clear();

    // only the filter button of the header filters
    await tester.tap(find.textContaining(': Album'));
    await tester.pumpAndSettle();
    expect(loads, isEmpty);

    await tester.tap(find.byTooltip('Filter by this group'));
    await tester.pumpAndSettle();

    expect(tagFilter.albums, ['a1']);
    expect(tagFilter.artists, isEmpty);
    expect(find.text('text'), findsNothing);
    expect(loads, [null]);
  });

  testWidgets('keeps the chosen filter, when the page builds the list again', (
    tester,
  ) async {
    final subfilters = <Object?>[];
    final grouping = ValueNotifier(0);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: ValueListenableBuilder<int>(
          valueListenable: grouping,
          builder: (context, value, _) => AsyncListView(
            subfilter: _TagFilter(ID3TagFilter()),
            groupOf: (item) => '$value',
            deleteItems: <T>(List<T> items) async => false,
            editItem: (item, subfilter) async => false,
            loadData: ({String? filter, int? offset, int? take, subfilter}) {
              subfilters.add(subfilter);
              return Future.value(ModelList([record()], offset ?? 0, 1));
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final first = subfilters.last as ID3TagFilter;

    grouping.value = 1;
    await tester.pumpAndSettle();
    first.artists = ['a1'];
    first.notifyListeners();
    await tester.pumpAndSettle();

    expect(identical(subfilters.last, first), isTrue);
    expect((subfilters.last as ID3TagFilter).artists, ['a1']);
  });

  testWidgets('a group of an own grouping filters with its filter', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(2560, 1440);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: AsyncListView(
          subfilter: _TagFilter(tagFilter),
          groupOf: (item) => 'Artist',
          groupFilterOf: (item) => ID3TagFilter(artists: ['x1']),
          deleteItems: <T>(List<T> items) async => false,
          editItem: (item, subfilter) async => false,
          loadData: ({String? filter, int? offset, int? take, subfilter}) =>
              Future.value(ModelList([record()], offset ?? 0, 1)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Filter by this group'));
    await tester.pumpAndSettle();

    expect(tagFilter.artists, ['x1']);
  });

  testWidgets('groups, which can not be filtered, are not tappable', (
    tester,
  ) async {
    await show(tester, record());

    expect(find.textContaining(': Album'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.textContaining(': Album'),
        matching: find.byType(InkWell),
      ),
      findsNothing,
    );
  });

  testWidgets('reloads the list only when a sub action asks for it', (
    tester,
  ) async {
    var reload = false;
    var loadCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: AsyncListView(
          subactions: [
            ActionButton(
              icon: const Icon(Icons.upload),
              onPressed: () async => reload,
            ),
            ActionButton(icon: const Icon(Icons.folder), onPressed: null),
          ],
          deleteItems: <T>(List<T> items) async => false,
          editItem: (item, subfilter) async => false,
          loadData: ({String? filter, int? offset, int? take, subfilter}) {
            loadCount++;
            return Future.value(ModelList([], 0, 0));
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    loadCount = 0;

    await tester.tap(find.byIcon(Icons.upload));
    await tester.pumpAndSettle();
    expect(loadCount, 0);

    reload = true;
    await tester.tap(find.byIcon(Icons.upload));
    await tester.pumpAndSettle();
    expect(loadCount, 1);
  });

  testWidgets('list header fits beside a navigation rail', (tester) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Row(
          children: [
            const SizedBox(width: 200),
            Expanded(
              child: AsyncListView(
                enableFastActionSwitch: true,
                deleteItems: <T>(List<T> items) async => false,
                editItem: (item, subfilter) async => false,
                loadData:
                    ({String? filter, int? offset, int? take, subfilter}) =>
                        Future.value(ModelList([], 0, 0)),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('rows of groups form blocks without dividers', (tester) async {
    Record dated(String id, String date) => Record.fromJson({
      'recordId': id,
      'title': id,
      'duration': 1000,
      'groups': [],
      'date': date,
    });
    tester.view.physicalSize = const Size(2560, 1440);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final items = [
      dated('r1', '2026-11-04T10:00:00Z'),
      dated('r2', '2026-11-03T10:00:00Z'),
    ];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: AsyncListView(
          deleteItems: <T>(List<T> items) async => false,
          editItem: (item, subfilter) async => false,
          loadData: ({String? filter, int? offset, int? take, subfilter}) =>
              Future.value(ModelList(items, 0, items.length)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widgetList<Divider>(find.byType(Divider))
          .where((divider) => divider.height == 1),
      isEmpty,
    );
    expect(
      find.ancestor(of: find.text('r1'), matching: find.byType(ClipRRect)),
      findsWidgets,
    );
    expect(
      find.descendant(
        of: find.byType(ListTile),
        matching: find.byType(DecoratedBox),
      ),
      findsNothing,
    );
  });
}
