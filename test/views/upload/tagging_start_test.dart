import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/backup/backup_status.dart';
import 'package:mml_admin/models/backup/upload_backup.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/services/backup/backup.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/view_models/records/upload.dart';
import 'package:mml_admin/view_models/upload/upload_backup.dart';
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

class _Backups extends BackupService {
  _Backups(BackupStatus? status) : super.withApi(ApiService.getInstance()) {
    this.status.value = status;
  }

  @override
  Future<int> nextSession(DateTime date) async => 3;
}

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));
  late List<(String, List<String>, DateTime?)> started;
  late List<UploadBackup?> backups;

  setUp(() {
    started = [];
    backups = [];
    BackupService.getInstance().status.value = null;
  });

  Future<void> pump(
    WidgetTester tester,
    String? lastFolder, {
    UploadBackupViewModel? backup,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TaggingStartDialog(
            viewModel: _Groups(),
            backup: backup,
            lastFolder: () async => lastFolder,
            onStart: (folder, groups, date, backup) async {
              started.add((folder, groups, date));
              backups.add(backup);
            },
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

  Future<void> start(WidgetTester tester) async {
    await tester.tap(find.text(locales.next));
    await tester.pumpAndSettle();
    await tester.tap(find.text(locales.taggingStart));
    await tester.pumpAndSettle();
  }

  UploadBackupViewModel backupOf(BackupStatus? status) =>
      UploadBackupViewModel(service: _Backups(status));

  testWidgets('hides the backup, if the server offers none', (tester) async {
    await pump(tester, '/raw', backup: backupOf(const BackupStatus()));
    expect(find.text(locales.backupUpload), findsNothing);
    await start(tester);

    expect(backups.single, isNull);
  });

  testWidgets('backs raw files up with the suggested session', (tester) async {
    await pump(
      tester,
      '/raw',
      backup: backupOf(
        const BackupStatus(
          isSetUp: true,
          usesSession: true,
          usesSessionName: true,
        ),
      ),
    );
    expect(find.widgetWithText(TextFormField, '3'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, locales.backupSessionName),
      ' Evening ',
    );
    await start(tester);

    expect(backups.single!.toJson(), {'session': 3, 'sessionName': 'Evening'});
  });

  testWidgets('needs a session only, if the names contain it', (tester) async {
    await pump(
      tester,
      '/raw',
      backup: backupOf(const BackupStatus(isSetUp: true, usesSession: true)),
    );
    await tester.enterText(find.widgetWithText(TextFormField, '3'), '');
    await tester.pumpAndSettle();
    await tester.tap(find.text(locales.next));
    await tester.pumpAndSettle();
    expect(find.text(locales.taggingStart), findsNothing);

    await tester.tap(find.text(locales.backupUpload));
    await tester.pumpAndSettle();
    await start(tester);

    expect(backups.single, isNull);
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
