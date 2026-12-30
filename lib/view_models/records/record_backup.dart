import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/backup/record_backup.dart';
import 'package:mml_admin/services/backup/backup.dart';
import 'package:mml_admin/services/backup/backup_link_exception.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/backup/backup_link_error.dart';
import 'package:mml_admin/types/backup/record_backup_state.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';

/// View model of the backup of a record, whose changes are saved with the
/// record. It follows the state, while the record waits for its backup.
class RecordBackupViewModel extends ChangeNotifier with DisposableNotifier {
  static const Duration _interval = Duration(seconds: 5);

  final BackupService _service;
  final VoidCallback? _onReloaded;
  Timer? _timer;

  /// Id of the record.
  final String recordId;

  /// The backup as stored on the server.
  RecordBackup backup = const RecordBackup(rulePath: '');

  /// Whether the record is backed up after saving.
  bool enabled = false;

  /// Controller of the path of the file.
  final TextEditingController path = TextEditingController();

  /// Whether the path belongs to a file chosen in the backup folder.
  bool isExisting = false;

  /// Reason, why the last changes could not be saved, or null.
  BackupLinkError? error;

  /// Whether an action runs.
  bool busy = false;

  /// Initializes the view model. The [onReloaded] is called after the fields
  /// got new values from the server. A custom [service] can be passed for
  /// tests.
  RecordBackupViewModel(
    this.recordId, {
    BackupService? service,
    VoidCallback? onReloaded,
  }) : _service = service ?? BackupService.getInstance(),
       _onReloaded = onReloaded;

  /// Whether the admin may change the backup.
  bool get canEdit =>
      PermissionService.getInstance().can([Permissions.recordsBackup]);

  /// The service of the backup.
  BackupService get service => _service;

  String get _storedPath => backup.path ?? backup.rulePath;

  /// Whether another file than the stored one is entered or chosen.
  bool get hasOtherPath => path.text.trim() != _storedPath;

  /// Whether the changes have to be saved.
  bool get hasChanges =>
      enabled != backup.isLinked || (enabled && hasOtherPath);

  /// Loads the backup. Unsaved changes are kept, unless they were [saved].
  Future<void> load({bool saved = false}) async {
    try {
      var loaded = await _service.record(recordId);
      if (disposed) {
        return;
      }

      var keepsChanges = !saved && hasChanges;
      backup = loaded;
      if (!keepsChanges) {
        enabled = loaded.isLinked;
        reset();
      }
      _timer?.cancel();
      _timer = loaded.state == RecordBackupState.waiting
          ? Timer(_interval, load)
          : null;
      _onReloaded?.call();
      notifyListeners();
    } catch (_) {
      // The error is shown by the api service, the last state is kept.
    }
  }

  /// Turns the backup on or off. The stored path is shown again.
  void toggle(bool value) {
    enabled = value;
    reset();
  }

  /// Uses the existing file at the [value].
  void choose(String value) {
    path.text = value;
    isExisting = hasOtherPath;
    error = null;
    notifyListeners();
  }

  /// Shows the stored path again.
  void reset() {
    path.text = _storedPath;
    isExisting = false;
    error = null;
    notifyListeners();
  }

  /// Notifies, that a path was typed.
  void typed() {
    isExisting = false;
    error = null;
    notifyListeners();
  }

  /// Saves the changes. Returns whether it was possible, otherwise [error] is
  /// set.
  Future<bool> save() async {
    if (!hasChanges) {
      return true;
    }

    var value = path.text.trim();
    try {
      if (!enabled) {
        await _service.unlink(recordId);
      } else if (isExisting || value != backup.rulePath) {
        await _service.link(recordId, value, existing: isExisting);
      } else {
        await _service.create([recordId]);
      }
      unawaited(_service.refresh());
      return true;
    } on BackupLinkException catch (e) {
      error = e.error;
    } catch (_) {
      error = BackupLinkError.failed;
    }
    notifyListeners();
    return false;
  }

  /// Writes the file again.
  Future<void> retry() => _run(() => _service.retry(recordId));

  /// Moves the file to the path of the current rule.
  Future<void> rename() => _run(() => _service.rename(recordId));

  Future<void> _run(Future<void> Function() action) async {
    busy = true;
    notifyListeners();
    try {
      await action();
    } catch (_) {
      // The error is shown by the api service.
    }
    await load();
    unawaited(_service.refresh());
    if (!disposed) {
      busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    path.dispose();
    super.dispose();
  }
}
