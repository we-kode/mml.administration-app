import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/components/lists/item_action.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/groups/group.dart';

class _Item extends ModelBase {
  _Item(this.name, {this.onAction, bool? deletable, this.tags})
    : super(isDeletable: deletable ?? onAction == null);

  final String name;

  final VoidCallback? onAction;

  final List<ModelBase>? tags;

  @override
  List<ModelBase>? getTags() => tags;

  @override
  List<(IconData, String, VoidCallback)> getItemActions(BuildContext context) =>
      [if (onAction != null) (Icons.replay, 'Retry', onAction!)];

  @override
  String getDisplayDescription() => name;

  @override
  dynamic getIdentifier() => name;
}

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));

  Future<List<String>> show(WidgetTester tester) async {
    final opened = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: AsyncListView(
          deleteItems: <T>(List<T> items) async => false,
          editItem: (item, subfilter) async {
            opened.add(item.getDisplayDescription());
            return false;
          },
          loadData: ({filter, offset, take, subfilter}) async =>
              ModelList([_Item('First'), _Item('Second')], 0, 2),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return opened;
  }

  Future<void> openMenu(WidgetTester tester, String row) async {
    await tester.tap(find.text(row), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
  }

  testWidgets('the context menu opens a row', (tester) async {
    final opened = await show(tester);

    await openMenu(tester, 'Second');
    expect(find.text(locales.remove), findsOneWidget);

    await tester.tap(find.text(locales.edit));
    await tester.pumpAndSettle();

    expect(opened, ['Second']);
  });

  testWidgets('the context menu starts the selection with the row', (
    tester,
  ) async {
    await show(tester);

    await openMenu(tester, 'First');
    await tester.tap(find.text(locales.select));
    await tester.pumpAndSettle();

    expect(find.text(locales.selectedCount(1)), findsOneWidget);
    expect(find.text(locales.selectLoaded), findsOneWidget);
  });

  testWidgets('a row without form offers only its own actions', (tester) async {
    var retried = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: AsyncListView(
          deleteItems: null,
          editItem: null,
          loadData: ({filter, offset, take, subfilter}) async =>
              ModelList([_Item('Job', onAction: () => retried++)], 0, 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.widget<ListTile>(find.byType(ListTile)).onTap, isNull);

    await openMenu(tester, 'Job');
    expect(find.text(locales.edit), findsNothing);
    expect(find.text(locales.select), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(retried, 1);
  });
  testWidgets('the selection of one row offers the actions of the row', (
    tester,
  ) async {
    var runs = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: AsyncListView(
          deleteItems: <T>(List<T> items) async => false,
          editItem: (item, subfilter) async => false,
          loadData: ({filter, offset, take, subfilter}) async => ModelList(
            [
              _Item('First', onAction: () => runs++, deletable: true),
              _Item('Second', onAction: () {}, deletable: true),
            ],
            0,
            2,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await openMenu(tester, 'First');
    await tester.tap(find.text(locales.select));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Retry'));
    expect(runs, 1);

    await tester.tap(find.text(locales.selectLoaded));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Retry'), findsNothing);
  });

  testWidgets('all tag chips have the icon of their kind, assigned ones a '
      'check', (tester) async {
    final rock = Group(id: '1', name: 'Rock');
    final jazz = Group(id: '2', name: 'Jazz');
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: AsyncListView(
          deleteItems: null,
          editItem: null,
          availableTags: ModelList([rock, jazz], 0, 2),
          loadData: ({filter, offset, take, subfilter}) async => ModelList(
            [
              _Item('Song', tags: [rock]),
            ],
            0,
            1,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Finder chipIcon(String tag, IconData icon) => find.descendant(
      of: find.ancestor(of: find.text(tag), matching: find.byType(Row)).first,
      matching: find.byIcon(icon),
    );
    expect(chipIcon('Rock', Symbols.check), findsOneWidget);
    expect(chipIcon('Jazz', Symbols.vibration), findsOneWidget);
  });
  testWidgets('the own actions of a row are on top of its menu', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: AsyncListView(
          deleteItems: <T>(List<T> items) async => false,
          editItem: (item, subfilter) async => false,
          loadData: ({filter, offset, take, subfilter}) async => ModelList(
            [_Item('First', onAction: () {}, deletable: true)],
            0,
            1,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await openMenu(tester, 'First');

    expect(
      tester.getTopLeft(find.text('Retry')).dy,
      lessThan(tester.getTopLeft(find.text(locales.edit)).dy),
    );
  });
  testWidgets('quick tag changes of a row show at once and save one after '
      'another, a failed save throws nothing', (tester) async {
    final rock = Group(id: '1', name: 'Rock');
    final jazz = Group(id: '2', name: 'Jazz');
    final saves = <List<String>>[];
    final pending = <Completer<void>>[];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: AsyncListView(
          deleteItems: null,
          editItem: null,
          availableTags: ModelList([rock, jazz], 0, 2),
          enableFastActionSwitch: true,
          onChangedAvailableTags: (item, tags) {
            saves.add([for (var tag in tags) tag.getDisplayDescription()]);
            pending.add(Completer());
            return pending.last.future;
          },
          loadData: ({filter, offset, take, subfilter}) async =>
              ModelList([_Item('Song', tags: [])], 0, 1),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Symbols.edit));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Rock'));
    await tester.pump();
    await tester.tap(find.text('Jazz'));
    await tester.pump();

    expect(find.byIcon(Symbols.check), findsNWidgets(2));
    expect(saves, [
      ['Rock'],
    ]);

    pending.first.completeError(Exception('500'));
    await tester.pump();
    expect(saves.last, ['Rock', 'Jazz']);
    pending.last.complete();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('tag chips have an outline only while they can be clicked', (
    tester,
  ) async {
    final rock = Group(id: '1', name: 'Rock');
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: AsyncListView(
          deleteItems: null,
          editItem: null,
          enableFastActionSwitch: true,
          availableTags: ModelList([rock], 0, 1),
          onChangedAvailableTags: (item, tags) async {},
          loadData: ({filter, offset, take, subfilter}) async =>
              ModelList([_Item('Song', tags: [])], 0, 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    BorderSide side() =>
        (tester
                    .widget<Material>(
                      find
                          .ancestor(
                            of: find.text('Rock'),
                            matching: find.byType(Material),
                          )
                          .first,
                    )
                    .shape!
                as RoundedRectangleBorder)
            .side;
    expect(side(), BorderSide.none);

    await tester.tap(find.byTooltip(locales.fastActions));
    await tester.pumpAndSettle();
    expect(side(), isNot(BorderSide.none));
  });

  testWidgets('the context menu offers an action only for its items', (
    tester,
  ) async {
    final run = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: AsyncListView(
          deleteItems: <T>(List<T> items) async => false,
          editItem: (item, subfilter) async => false,
          itemActions: [
            ItemAction(
              icon: Symbols.sync,
              label: 'Sync',
              offeredFor: (item) => item.getDisplayDescription() == 'First',
              run: <T>(List<T> items) async {
                run.addAll(items.map((e) => (e as _Item).name));
                return false;
              },
            ),
          ],
          loadData: ({filter, offset, take, subfilter}) async =>
              ModelList([_Item('First'), _Item('Second')], 0, 2),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await openMenu(tester, 'Second');
    expect(find.text('Sync'), findsNothing);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();

    await openMenu(tester, 'First');
    await tester.tap(find.text('Sync'));
    await tester.pumpAndSettle();
    expect(run, ['First']);
  });
}
