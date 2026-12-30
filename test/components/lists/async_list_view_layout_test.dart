import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/groups/group.dart';

class _Record extends ModelBase {
  @override
  String getDisplayDescription() => 'Record';

  @override
  dynamic getIdentifier() => 'r';

  @override
  String? getSubtitle(BuildContext context) => 'Artist';

  @override
  String? getDisplayDescriptionSuffix(BuildContext context) => '192 kbit/s';

  @override
  Widget? getAvatar(BuildContext context) => const SizedBox.expand();

  @override
  String? getGroup(BuildContext context) => 'Album';

  @override
  List<ModelBase>? getTags() => [Group(id: 'g', name: 'Group')];
}

class _Announcement extends ModelBase {
  @override
  String getDisplayDescription() => 'Maintenance';

  @override
  dynamic getIdentifier() => 'a';

  @override
  String? getSubtitle(BuildContext context) => 'Active';

  @override
  Icon? getPrefixIcon(BuildContext context) => const Icon(Icons.build);

  @override
  List<ModelBase>? getTags() => [Group(id: 'g', name: 'Group')];
}

void main() {
  testWidgets('a prefix icon is centered beside title and subtitle above '
      'tags', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: AsyncListView(
          availableTags: ModelList([Group(id: 'g', name: 'Group')], 0, 1),
          onChangedAvailableTags: (item, tags) async {},
          deleteItems: null,
          editItem: (item, subfilter) async => false,
          loadData: ({filter, offset, take, subfilter}) async =>
              ModelList([_Announcement()], 0, 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final title = tester.getRect(find.text('Maintenance'));
    final subtitle = tester.getRect(find.text('Active'));
    expect(
      tester.getCenter(find.byIcon(Icons.build)).dy,
      moreOrLessEquals((title.top + subtitle.bottom) / 2, epsilon: 6),
    );
  });

  testWidgets('a row with caption and tags fits, its group starts left', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: AsyncListView(
          availableTags: ModelList([Group(id: 'g', name: 'Group')], 0, 1),
          onChangedAvailableTags: (item, tags) async {},
          deleteItems: null,
          editItem: (item, subfilter) async => false,
          loadData: ({filter, offset, take, subfilter}) async =>
              ModelList([_Record()], 0, 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('192 kbit/s'), findsOneWidget);
    final list = tester.getRect(find.byType(AsyncListView));
    expect(tester.getTopLeft(find.text('Album')).dx, lessThan(list.center.dx));
  });
}
