import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/backup/backup_warning_banner.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/backup/backup_entry.dart';
import 'package:mml_admin/models/backup/backup_status.dart';
import 'package:mml_admin/models/backup/record_backup.dart';
import 'package:mml_admin/models/records/id3_tag_filter.dart';
import 'package:mml_admin/models/roles/admin_permissions.dart';
import 'package:mml_admin/services/backup/backup.dart';
import 'package:mml_admin/services/backup/backup_link_exception.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/services/settings/appearance.dart';
import 'package:mml_admin/types/backup/backup_file_state.dart';
import 'package:mml_admin/types/backup/backup_link_error.dart';
import 'package:mml_admin/types/backup/record_backup_state.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/view_models/records/record_backup.dart';
import 'package:mml_admin/views/records/record_backup_view.dart';

class _Backups extends BackupService {
  RecordBackup backup;
  final List<String> calls = [];
  BackupLinkError? error;

  _Backups(this.backup) : super.withApi(ApiService.getInstance());

  @override
  Future<void> refresh() async {}

  @override
  Future<RecordBackup> record(String recordId) async => backup;

  @override
  Future<void> create(List<String> recordIds) async =>
      calls.add('create $recordIds');

  @override
  Future<void> link(
    String recordId,
    String path, {
    required bool existing,
  }) async {
    calls.add('${existing ? 'link' : 'new'} $path');
    if (error != null) {
      throw BackupLinkException(error!);
    }
  }

  @override
  Future<void> unlink(String recordId) async => calls.add('unlink');

  @override
  Future<void> retry(String recordId) async => calls.add('retry');

  @override
  Future<void> rename(String recordId) async => calls.add('rename');

  @override
  Future<List<BackupEntry>?> browse(String folder) async => switch (folder) {
    '' => const [
      BackupEntry('240511', isFolder: true),
      BackupEntry('used.mp3', isLinked: true),
      BackupEntry('root.mp3'),
    ],
    '240511' => const [BackupEntry('song.mp3'), BackupEntry('sermon.mp3')],
    _ => null,
  };
}

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));
  late _Backups service;

  late RecordBackupViewModel vm;
  late int saves;

  Future<void> pump(
    WidgetTester tester,
    RecordBackup backup, {
    List<String> permissions = const [Permissions.recordsBackup],
  }) async {
    PermissionService.getInstance().permissions.value = AdminPermissions(
      permissions: permissions,
    );
    saves = 0;
    service = _Backups(backup);
    var reloads = ValueNotifier(0);
    vm = RecordBackupViewModel(
      '1',
      service: service,
      onReloaded: () => reloads.value++,
    );
    await vm.load();
    await tester.pumpWidget(
      MaterialApp(
        key: ValueKey(backup),
        theme: AppearanceService.getInstance().theme(Brightness.light),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: FormPane(
            title: 'Record',
            reloads: reloads,
            onSave: () async {
              saves++;
              if (await vm.save()) {
                await vm.load(saved: true);
              }
            },
            child: RecordBackupView(viewModel: vm),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, List<String> names) async {
    await tester.tap(find.byTooltip(locales.backupLink));
    await tester.pumpAndSettle();
    for (var name in names) {
      await tap(tester, name);
    }
  }

  const missing = RecordBackup(rulePath: '240511/a/006_Song.mp3');
  final saved = RecordBackup(
    rulePath: 'new.mp3',
    isLinked: true,
    path: 'old.mp3',
    state: RecordBackupState.saved,
    writtenAt: DateTime(2026, 12, 29, 12),
    matchesRule: false,
  );

  testWidgets('saves nothing without a change', (tester) async {
    for (var backup in [missing, saved]) {
      await pump(tester, backup);
      await tap(tester, locales.save);
      expect(saves, 0);
      expect(vm.hasChanges, isFalse);
    }
  });

  testWidgets('creates a file by the rule or at a typed path', (tester) async {
    await pump(tester, missing);
    expect(find.byType(TextFormField), findsNothing);
    await tap(tester, locales.backupUpload);
    expect(find.text(missing.rulePath), findsOneWidget);
    await tap(tester, locales.save);
    expect(service.calls, ['create [1]']);

    // The server of the test did not store the backup.
    await tap(tester, locales.backupUpload);
    service.error = BackupLinkError.conflict;
    await tester.enterText(find.byType(TextFormField), 'other.mp3');
    await tester.pumpAndSettle();
    await tap(tester, locales.save);
    expect(find.text(locales.backupErrorConflict), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'free.mp3');
    // The form checks its fields after a key was pressed.
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(find.text(locales.backupErrorConflict), findsNothing);
    service.error = null;
    await tap(tester, locales.save);
    expect(service.calls.last, 'new free.mp3');
  });

  testWidgets('links a chosen file, when the form is saved', (tester) async {
    await pump(tester, missing);
    await tap(tester, locales.backupUpload);
    await tester.tap(find.byTooltip(locales.backupLink));
    await tester.pumpAndSettle();
    // The missing folder a of the rule is skipped.
    expect(find.text('/240511'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'SER');
    await tester.pumpAndSettle();
    expect(find.text('song.mp3'), findsNothing);
    await tap(tester, 'sermon.mp3');
    expect(service.calls, isEmpty);
    expect(find.text('240511/sermon.mp3'), findsOneWidget);
    expect(find.text(locales.backupReplacesTags), findsOneWidget);
    await tap(tester, locales.save);

    expect(service.calls, ['link 240511/sermon.mp3']);
  });

  testWidgets('replaces the file of a link and resets the choice', (
    tester,
  ) async {
    await pump(tester, saved);
    await choose(tester, ['root.mp3']);
    await tester.tap(find.byTooltip(locales.backupResetPath));
    await tester.pumpAndSettle();
    expect(find.text('old.mp3'), findsOneWidget);
    expect(vm.hasChanges, isFalse);

    await choose(tester, ['root.mp3']);
    await tap(tester, locales.save);
    expect(service.calls, ['link root.mp3']);
  });

  testWidgets('linked files cannot be chosen', (tester) async {
    await pump(tester, saved);
    await choose(tester, ['used.mp3']);
    expect(find.text(locales.backupFileLinked), findsOneWidget);

    await tap(tester, '240511');
    expect(find.text('song.mp3'), findsOneWidget);
  });

  testWidgets('removes the link with the switch and keeps the file', (
    tester,
  ) async {
    await pump(tester, saved);
    await tap(tester, locales.backupUpload);
    expect(find.text(locales.backupUnlinkInfo), findsOneWidget);
    await tap(tester, locales.save);

    expect(service.calls, ['unlink']);
  });

  testWidgets('renames on demand', (tester) async {
    await pump(tester, saved);
    expect(find.text(locales.backupRulePath('new.mp3')), findsOneWidget);
    await tap(tester, locales.backupRename);

    expect(service.calls, ['rename']);
    expect(saves, 0);
  });

  testWidgets('offers the matching action for every problem', (tester) async {
    RecordBackup problem({BackupFileState? file, String? error}) =>
        RecordBackup(
          rulePath: 'a.mp3',
          isLinked: true,
          state: RecordBackupState.problem,
          fileState: file ?? BackupFileState.linked,
          error: error,
          nextAttemptAt: DateTime(2026),
        );
    for (var (backup, action, message) in [
      (
        problem(file: BackupFileState.changed),
        locales.backupOverwrite,
        locales.backupFileChanged,
      ),
      (
        problem(file: BackupFileState.missing),
        locales.backupCreate,
        locales.backupFileMissing,
      ),
      (
        problem(error: 'DISK_FULL'),
        locales.backupRetry,
        locales.backupStateDiskFull,
      ),
    ]) {
      await pump(tester, backup);
      expect(find.textContaining(message), findsOneWidget);
      await tap(tester, action);
      expect(service.calls, ['retry']);
    }
  });

  testWidgets('only shows the state without the permission', (tester) async {
    await pump(tester, saved, permissions: const [Permissions.recordsView]);

    expect(find.text('old.mp3'), findsOneWidget);
    expect(find.byTooltip(locales.backupLink), findsNothing);
    expect(find.text(locales.backupRename), findsNothing);
    await tap(tester, locales.backupUpload);
    expect(vm.enabled, isTrue);
  });

  testWidgets('follows the state after the form was saved', (tester) async {
    await pump(tester, missing);
    await tap(tester, locales.backupUpload);
    await choose(tester, ['song.mp3']);
    RecordBackup linked(RecordBackupState state) => RecordBackup(
      rulePath: missing.rulePath,
      isLinked: true,
      path: '240511/song.mp3',
      state: state,
      writtenAt: DateTime(2026, 12, 29, 12),
    );
    service.backup = linked(RecordBackupState.waiting);
    await tap(tester, locales.save);
    expect(find.text(locales.backupWaitingInfo), findsOneWidget);
    expect(find.text(locales.backupReplacesTags), findsNothing);
    expect(vm.hasChanges, isFalse);

    service.backup = linked(RecordBackupState.saved);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text(locales.backupWaitingInfo), findsNothing);
    expect(find.byIcon(Symbols.check_circle), findsOneWidget);
  });

  testWidgets('follows the state, while the record waits', (tester) async {
    await pump(
      tester,
      const RecordBackup(
        rulePath: 'a.mp3',
        isLinked: true,
        state: RecordBackupState.waiting,
      ),
    );
    expect(find.text(locales.backupWaitingInfo), findsOneWidget);
    service.backup = saved;
    await tester.pump(const Duration(seconds: 11));
    await tester.pumpAndSettle();

    expect(find.text(locales.backupWaitingInfo), findsNothing);
    expect(find.text('old.mp3'), findsOneWidget);
    await tap(tester, locales.save);
    expect(saves, 0);
  });

  testWidgets('warns only admins, who can solve the problem', (tester) async {
    var status = BackupService.getInstance().status;
    addTearDown(() => status.value = null);
    status.value = const BackupStatus(isSetUp: true, problems: 2);
    for (var (permission, matcher) in [
      (Permissions.recordsBackup, findsOneWidget),
      (Permissions.recordsView, findsNothing),
    ]) {
      PermissionService.getInstance().permissions.value = AdminPermissions(
        permissions: [permission],
      );
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(permission),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const BackupWarningBanner(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(locales.backupProblems(2)), matcher);
    }
  });

  test('reads the backup of the server', () {
    var backup = RecordBackup.fromJson({
      'link': {
        'path': 'a.mp3',
        'state': 3,
        'fileState': 2,
        'error': null,
        'writtenAt': '2026-12-29T12:00:00Z',
        'nextAttemptAt': '2026-12-29T12:00:00Z',
      },
      'rulePath': 'b.mp3',
      'matchesRule': false,
    });
    expect(backup.state, RecordBackupState.problem);
    expect(backup.fileState, BackupFileState.missing);
    expect(backup.writtenAt!.isUtc, isTrue);
    expect(
      RecordBackup.fromJson({
        'link': null,
        'rulePath': 'b.mp3',
        'matchesRule': true,
      }).isLinked,
      isFalse,
    );
  });

  test('the filter sends and clears the states', () {
    var filter = ID3TagFilter()..[ID3TagFilters.backupStates] = [3];
    expect(filter.toJson()['backupStates'], [3]);
    expect(filter.hasFilters, isTrue);
    filter.clearFilters();
    expect(filter.hasFilters, isFalse);
  });
}
