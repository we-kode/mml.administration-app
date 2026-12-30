import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mml_admin/models/backup/upload_backup.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/common/toggle_filter.dart';
import 'package:mml_admin/services/backup/backup.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/upload/tagging.dart';
import 'package:mml_admin/services/upload/tagging_session.dart';
import 'package:mml_admin/services/upload/upload_formats.dart';
import 'package:mml_admin/types/upload/tagging_state.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';
import 'package:mml_admin/view_models/upload/tagging_list_item.dart';
import 'package:mml_admin/view_models/upload/upload.dart';

/// View model of the page with the raw files of the tagging session.
class TaggingViewModel extends ChangeNotifier with DisposableNotifier {
  final TaggingService _tagging = TaggingService.getInstance();
  final BackupService _backup = BackupService.getInstance();
  TaggingSession? _session;

  /// Follows the number of records waiting for the backup.
  late final Timer _backupTimer;

  /// Filter for the files, which are not part of the library yet.
  final ToggleFilter filter = ToggleFilter(active: true);

  /// Initializes the view model.
  TaggingViewModel() {
    _session = _tagging.session.value?..addListener(notifyListeners);
    _tagging.session.addListener(_onSession);
    _backup.status.addListener(notifyListeners);
    _backupTimer = Timer.periodic(_backupInterval, (_) {
      if (_session?.backup != null) {
        _backup.refresh();
      }
    });
  }

  /// The running session or null.
  TaggingSession? get session => _session;

  /// Number of records waiting for the backup, 0 if the session has none.
  int get waitingBackups =>
      _session?.backup == null ? 0 : _backup.status.value?.waiting ?? 0;

  /// Shows the tagging session on the upload page, if the server supports it
  /// and [openUpload] could open the page. Returns whether a session has to be
  /// started.
  static Future<bool> open(Future<bool> Function()? openUpload) async {
    if (!UploadFormatsService.getInstance().supportsTagging.value ||
        openUpload == null ||
        !await openUpload()) {
      return false;
    }

    UploadViewModel.showsTagging.value = true;
    return TaggingService.getInstance().session.value == null;
  }

  /// Returns the source folder of the last session on this device or null.
  static Future<String?> lastFolder() =>
      TaggingService.getInstance().lastFolder();

  /// Starts a new session, see [TaggingService.start].
  static Future<void> start(
    String folder,
    List<String> groups,
    DateTime? date,
    UploadBackup? backup,
  ) => TaggingService.getInstance().start(folder, groups, date, backup);

  /// Shows the ways to upload files again.
  void close() => UploadViewModel.showsTagging.value = false;

  /// Returns the files, whose names contain the [text] and which match the
  /// [filter].
  ModelList files(String? text) {
    var search = text?.trim().toLowerCase() ?? '';
    var files = [
      for (var file in _session!.files)
        if ((!filter.active || file.state != TaggingState.done) &&
            file.name.toLowerCase().contains(search))
          TaggingListItem(file),
    ];
    // All files are known, so no row is ever loaded later.
    return ModelList(files, 0, files.length);
  }

  /// Shows the [message] to the admin.
  void showMessage(String message) =>
      MessengerService.getInstance().showMessage(message);

  void _onSession() {
    _session?.removeListener(notifyListeners);
    _session = _tagging.session.value?..addListener(notifyListeners);
    notifyListeners();
  }

  @override
  void dispose() {
    _backupTimer.cancel();
    _session?.removeListener(notifyListeners);
    _tagging.session.removeListener(_onSession);
    _backup.status.removeListener(notifyListeners);
    filter.dispose();
    super.dispose();
  }
}

/// Interval in which the state of the backup is loaded.
const Duration _backupInterval = Duration(seconds: 30);
