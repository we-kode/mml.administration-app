import 'package:flutter/foundation.dart';
import 'package:mml_admin/models/backup/upload_backup.dart';
import 'package:mml_admin/models/records/record_validation.dart';
import 'package:mml_admin/services/common/secure_storage.dart';
import 'package:mml_admin/services/settings/record_settings.dart';
import 'package:mml_admin/services/upload/tagging_session.dart';
import 'package:mml_admin/types/common/storage_key.dart';

/// Service that keeps the tagging session, while the admin uses other pages.
class TaggingService {
  static final TaggingService _instance = TaggingService._();

  TaggingService._();

  /// Returns the singleton instance of the [TaggingService].
  static TaggingService getInstance() => _instance;

  /// The running session or null.
  final ValueNotifier<TaggingSession?> session = ValueNotifier(null);

  /// Returns the source folder of the last session on this device or null.
  Future<String?> lastFolder() =>
      SecureStorageService.getInstance().get(StorageKey.taggingFolder);

  /// Starts a new session with the files of the [folder], whose records are
  /// assigned to the [groups] and have the [date] or, without it, the day of
  /// their file. The [backup] requests the backup of its records. Uploads of
  /// the previous session go on.
  Future<void> start(
    String folder,
    List<String> groups,
    DateTime? date,
    UploadBackup? backup,
  ) async {
    await SecureStorageService.getInstance().set(
      StorageKey.taggingFolder,
      folder,
    );
    var validation = RecordValidation();
    try {
      validation = await RecordSettingsService.getInstance()
          .getValidationSettings();
    } catch (_) {
      // The server validates the uploads as well.
    }

    var started = TaggingSession(
      folder: folder,
      groups: groups,
      date: date,
      backup: backup,
      validation: validation,
    );
    session.value = started;
    await started.refresh();
  }
}
