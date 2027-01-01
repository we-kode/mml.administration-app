import 'package:flutter/foundation.dart';
import 'package:mml_admin/models/backup/backup_status.dart';
import 'package:mml_admin/models/settings/storage_usage.dart';
import 'package:mml_admin/services/backup/backup.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/services/settings/storage.dart';
import 'package:mml_admin/types/roles/permissions.dart';

/// View model of the banners, which warn admins about problems of the server.
/// It keeps no state of its own, so widgets create it, whenever they are
/// built.
class WarningsViewModel {
  final StorageService _storage = StorageService.getInstance();
  final BackupService _backup = BackupService.getInstance();

  /// Notifies about changes of the [fullStorages].
  Listenable get storageChanges => _storage.status;

  /// Storages, whose usage reached the warning threshold.
  List<StorageUsage> get fullStorages => _storage.status.value?.full ?? [];

  /// Notifies about changes of the [backup].
  Listenable get backupChanges => _backup.status;

  /// State of the backup, if it has problems, which the admin can solve, or
  /// null.
  BackupStatus? get backup {
    var status = _backup.status.value;
    var hasWarning =
        status != null && (status.isDelayed || status.problems > 0);
    return hasWarning &&
            PermissionService.getInstance().can([
              Permissions.recordsBackup,
              Permissions.settingsBackup,
            ])
        ? status
        : null;
  }
}
