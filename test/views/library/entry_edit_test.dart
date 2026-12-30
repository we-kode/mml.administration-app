import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/lib_color_schemes.g.dart';
import 'package:mml_admin/models/roles/admin_permissions.dart';
import 'package:mml_admin/services/library/library.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/theme/wkd_theme.dart';
import 'package:mml_admin/types/library/library_section.dart';
import 'package:mml_admin/view_models/library/entry_edit.dart';
import 'package:mml_admin/views/library/entry_edit.dart';

import '../../util/fake_api.dart';

void main() {
  late FakeApi api;
  final locales = lookupAppLocalizations(const Locale('en'));

  Map<String, Object?> entry(String id, String name, {int rules = 0}) => {
    'id': id,
    'name': name,
    'records': 3,
    'shareRules': rules,
    'isDeletable': false,
  };

  setUp(() {
    api = FakeApi();
    api.answers['/media/library/genres/a'] = (200, entry('a', 'Predgt'));
  });

  tearDown(
    () => PermissionService.getInstance().permissions.value =
        const AdminPermissions(),
  );

  Future<void> show(
    WidgetTester tester,
    List<String> permissions, {
    String? id = 'a',
  }) async {
    PermissionService.getInstance().permissions.value = AdminPermissions(
      permissions: permissions,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: wkdTheme(lightColorScheme, lightStatusColors),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: LibraryEntryEditDialog(
            section: LibrarySection.genres,
            id: id,
            viewModel: LibraryEntryEditViewModel(
              LibrarySection.genres,
              id,
              service: LibraryService.withApi(api),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Waits for the dialog, while the save button shows its progress.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  testWidgets('offers to merge a name, which exists already', (tester) async {
    await show(tester, ['genres.view', 'genres.edit']);
    api.answers['/media/library/genres/a'] = (409, [entry('b', 'Predigt')]);

    api.answers['/media/library/genres'] = (
      200,
      {
        'items': [entry('a', 'Predgt'), entry('b', 'Predigt')],
        'totalCount': 2,
      },
    );
    await tester.tap(find.byType(TextFormField));
    await tester.enterText(find.byType(TextFormField), 'Pred');
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('Predigt'), findsOneWidget);
    expect(find.text('Predgt'), findsNothing);

    await tester.enterText(find.byType(TextFormField), 'predigt');
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.tap(find.text(locales.save));
    await settle(tester);

    expect(find.text(locales.mergeQuestion('Predigt')), findsOneWidget);
    await tester.tap(find.text(locales.cancel));
    await settle(tester);
    expect(api.requests.where((r) => r.path.contains('merge')), isEmpty);

    await tester.tap(find.text(locales.save));
    await settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, locales.merge));
    await settle(tester);
    expect(api.requests.last.path, '/media/library/genres/a/merge/b');
  });

  testWidgets('adds a new name and rejects an existing one', (tester) async {
    await show(tester, ['genres.view', 'genres.create'], id: null);
    expect(find.text(locales.createGenre), findsOneWidget);
    expect(find.text(locales.usage), findsNothing);

    api.answers['/media/library/genres'] = (409, [entry('b', 'Song')]);
    await tester.tap(find.byType(TextFormField));
    await tester.enterText(find.byType(TextFormField), 'song');
    await settle(tester);
    await tester.tap(find.text(locales.save));
    await settle(tester);
    expect(find.text(locales.libraryNameExists), findsOneWidget);

    api.answers.remove('/media/library/genres');
    await tester.enterText(find.byType(TextFormField), 'Poem');
    // The form checks its fields after key presses and clicks.
    await tester.tap(find.byType(TextFormField));
    await settle(tester);
    expect(find.text(locales.libraryNameExists), findsNothing);
    await tester.tap(find.text(locales.save));
    await settle(tester);
    expect(api.requests.where((r) => r.data != null).last.data, {
      'name': 'Poem',
    });
  });

  testWidgets('names usages the admin may not open', (tester) async {
    api.answers['/media/library/genres/a'] = (
      200,
      entry('a', 'Song', rules: 2),
    );
    await show(tester, ['genres.view']);

    expect(find.text(locales.genre), findsOneWidget);
    expect(find.text(locales.save), findsNothing);
    expect(find.byType(Tab), findsNothing);
    expect(
      find.text('${locales.usageRecords(3)} · ${locales.usageShareRules(2)}'),
      findsOneWidget,
    );
    expect(find.text(locales.usageHidden), findsOneWidget);
  });
}
