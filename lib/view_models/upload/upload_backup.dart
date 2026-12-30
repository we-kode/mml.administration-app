import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/backup/backup_status.dart';
import 'package:mml_admin/models/backup/upload_backup.dart';
import 'package:mml_admin/services/backup/backup.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';

/// View model of the fields, which choose the backup of the raw files of a
/// session.
class UploadBackupViewModel extends ChangeNotifier with DisposableNotifier {
  final BackupService _service;
  final BackupStatus? _status;

  /// Whether the files are backed up, which is chosen by default.
  late bool enabled = isAvailable;

  /// Number of the session or null, if it is not valid.
  int? session;

  /// Name of the session.
  String sessionName = '';

  /// Initializes the view model. A custom [service] can be passed for tests.
  UploadBackupViewModel({BackupService? service})
    : this._(service ?? BackupService.getInstance());

  UploadBackupViewModel._(this._service) : _status = _service.status.value;

  /// Whether the server offers a backup.
  bool get isAvailable => _status?.isSetUp ?? false;

  /// Whether the number of the session is asked.
  bool get needsSession => enabled && _status!.usesSession;

  /// Whether the name of the session is asked.
  bool get needsSessionName => enabled && _status!.usesSessionName;

  /// The request for the uploads or null without a backup.
  UploadBackup? get request => enabled
      ? UploadBackup(
          session: needsSession ? session : null,
          sessionName: needsSessionName && sessionName.trim().isNotEmpty
              ? sessionName.trim()
              : null,
        )
      : null;

  /// Loads the number of the next session of today.
  Future<void> load() async {
    if (!isAvailable || !_status!.usesSession) {
      return;
    }

    try {
      session = await _service.nextSession(DateTime.now());
    } catch (_) {
      // The error is shown by the api service, the first session is assumed.
      session = 1;
    }
  }

  /// Turns the backup on or off.
  void toggle(bool value) {
    enabled = value;
    notifyListeners();
  }
}
