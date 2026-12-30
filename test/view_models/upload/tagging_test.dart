import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/models/backup/backup_status.dart';
import 'package:mml_admin/models/backup/upload_backup.dart';
import 'package:mml_admin/models/records/record_validation.dart';
import 'package:mml_admin/models/upload/tagging_file.dart';
import 'package:mml_admin/services/backup/backup.dart';
import 'package:mml_admin/services/upload/tagging.dart';
import 'package:mml_admin/services/upload/tagging_session.dart';
import 'package:mml_admin/services/upload/upload_formats.dart';
import 'package:mml_admin/types/backup/backup_target_state.dart';
import 'package:mml_admin/view_models/upload/tagging.dart';
import 'package:mml_admin/view_models/upload/upload.dart';

TaggingSession _session({UploadBackup? backup}) =>
    TaggingSession(
        folder: 'raw',
        groups: const [],
        validation: RecordValidation(),
        backup: backup,
      )
      ..files = [
        for (var name in ['Song.wav', 'song 2.wav', 'Other.wav'])
          TaggingFile(
            path: name,
            name: name,
            size: 1,
            modified: DateTime(2026),
            processed: name == 'Song.wav',
          ),
      ];

void main() {
  var current = TaggingService.getInstance().session;
  var status = BackupService.getInstance().status;

  tearDown(() {
    current.value = null;
    status.value = null;
    UploadFormatsService.getInstance().supportsTagging.value = false;
    UploadViewModel.showsTagging.value = false;
  });

  test('follows the session and the backup', () {
    var vm = TaggingViewModel();
    var changes = 0;
    vm.addListener(() => changes++);
    expect(vm.session, isNull);

    var first = _session(backup: const UploadBackup());
    current.value = first;
    expect((vm.session, changes), (first, 1));
    status.value = const BackupStatus(
      state: BackupTargetState.connected,
      waiting: 3,
    );
    expect((vm.waitingBackups, changes), (3, 2));

    // The previous session no longer changes the page.
    current.value = _session();
    first.toggleKept('genre');
    expect((vm.waitingBackups, changes), (0, 3));

    vm.dispose();
    current.value = null;
    status.value = null;
    expect(changes, 3);
  });

  test('finds the open files by their name', () {
    current.value = _session();
    var vm = TaggingViewModel();
    addTearDown(vm.dispose);

    expect(vm.files(null).totalCount, 2);
    expect(vm.files(' SONG ').totalCount, 1);
  });

  test('opens the page and asks for a missing session', () async {
    Future<bool> openUpload() async => true;
    expect(await TaggingViewModel.open(openUpload), isFalse);

    UploadFormatsService.getInstance().supportsTagging.value = true;
    expect(await TaggingViewModel.open(null), isFalse);
    expect(await TaggingViewModel.open(() async => false), isFalse);
    expect(UploadViewModel.showsTagging.value, isFalse);

    expect(await TaggingViewModel.open(openUpload), isTrue);
    expect(UploadViewModel.showsTagging.value, isTrue);
    current.value = _session();
    expect(await TaggingViewModel.open(openUpload), isFalse);
  });
}
