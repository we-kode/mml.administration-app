import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/dialogs/delete_dialog.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/backup/backup.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/services/settings/storage.dart';
import 'package:mml_admin/types/backup/backup_target_state.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';

/// View model of the backup of the records to a folder of the server.
class SettingsBackupViewModel extends ChangeNotifier with DisposableNotifier {
  final BackupService _service = BackupService.getInstance();

  /// Whether the folder is checked at the moment.
  bool connecting = false;

  /// Reason, why the folder could not be used at the last attempt, or null.
  BackupTargetState? problem;

  /// Turns the backup on, which checks, whether the server can write in the
  /// folder, or off.
  Future<void> setEnabled(bool enabled) => _change(() async {
    if (enabled) {
      return _service.connect();
    }

    await _service.disconnect();
    return null;
  });

  /// Checks the folder again. Asks before another drive than the connected one
  /// is used.
  Future<void> connect(BuildContext context) async {
    var locales = AppLocalizations.of(context)!;
    var isOther = _service.status.value?.state == BackupTargetState.otherFolder;
    if (!isOther ||
        await showConfirmDialog(
          context,
          title: locales.backupReplaceTitle,
          message: locales.backupReplaceInfo,
          action: locales.backupConnect,
        )) {
      await _change(() => _service.connect(replace: isOther));
    }
  }

  Future<void> _change(Future<BackupTargetState?> Function() change) async {
    connecting = true;
    notifyListeners();
    try {
      var state = await change();
      problem = state == BackupTargetState.connected ? null : state;
      if (PermissionService.getInstance().can([Permissions.settingsStorage])) {
        await StorageService.getInstance().refresh();
      }
    } catch (_) {
      // Errors are shown by the api service.
    }
    connecting = false;
    notifyListeners();
  }
}
