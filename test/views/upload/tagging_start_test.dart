import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/group.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/view_models/records/upload.dart';
import 'package:mml_admin/views/upload/tagging_start.dart';

class _Groups extends RecordsUploadDialogViewModel {
  @override
  Future<ModelList> getGroups() async => ModelList(
    [
      Group(id: '1', name: 'Default', isDefault: true),
      Group(id: '2', name: 'Other'),
    ],
    0,
    2,
  );
}

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));
  late List<(String, List<String>, DateTime?)> started;

  setUp(() => started = []);

  Future<void> pump(WidgetTester tester, String? lastFolder) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TaggingStartDialog(
            viewModel: _Groups(),
            lastFolder: () async => lastFolder,
            onStart: (folder, groups, date) async =>
                started.add((folder, groups, date)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('starts with the last folder, the date of the session and the '
      'default groups', (tester) async {
    await pump(tester, '/raw');
    expect(find.text(locales.taggingStart), findsNothing);
    await tester.tap(find.text(locales.next));
    await tester.pumpAndSettle();
    await tester.tap(find.text(locales.taggingStart));
    await tester.pumpAndSettle();

    var (folder, groups, date) = started.single;
    expect(folder, '/raw');
    expect(groups, ['1']);
    expect(date, isNotNull);
  });

  testWidgets('starts with the dates of the files', (tester) async {
    await pump(tester, '/raw');
    await tester.tap(find.text(locales.taggingDateFile));
    await tester.pumpAndSettle();
    expect(find.text(locales.taggingStart), findsNothing);
    await tester.tap(find.text(locales.next));
    await tester.pumpAndSettle();
    await tester.tap(find.text(locales.taggingStart));
    await tester.pumpAndSettle();

    expect(started.single.$3, isNull);
  });

  testWidgets('needs a folder', (tester) async {
    await pump(tester, null);

    expect(find.text(locales.taggingSourceMissing), findsOneWidget);
    await tester.tap(find.text(locales.next));
    await tester.pumpAndSettle();

    expect(find.text(locales.taggingStart), findsNothing);
    expect(started, isEmpty);
  });
}
