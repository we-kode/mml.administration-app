import 'package:flutter/foundation.dart';
import 'package:mml_admin/models/backup/backup_entry.dart';
import 'package:mml_admin/services/backup/backup.dart';
import 'package:mml_admin/services/backup/backup_link_exception.dart';
import 'package:mml_admin/types/backup/backup_link_error.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';

/// View model of the dialog to choose a file of the backup folder.
class BackupFilesViewModel extends ChangeNotifier with DisposableNotifier {
  final BackupService _service;

  /// The shown folder, empty for the top one.
  String folder;

  /// Folders and files of the [folder] or null, while they are loaded.
  List<BackupEntry>? entries;

  /// Reason, why the folder could not be loaded, or null.
  BackupLinkError? error;

  int _request = 0;

  /// Initializes the view model and shows the [folder] or, if it does not
  /// exist, the next existing folder above it.
  BackupFilesViewModel(this._service, this.folder) {
    open(folder);
  }

  /// Returns the path of the [entry] in the shown folder.
  String pathOf(BackupEntry entry) =>
      folder.isEmpty ? entry.name : '$folder/${entry.name}';

  /// Shows the folder above.
  Future<void> openParent() => open(_parent(folder));

  /// Shows the folder with the [path].
  Future<void> open(String path) async {
    var request = ++_request;
    entries = null;
    error = null;
    notifyListeners();
    BackupLinkError? failure;
    List<BackupEntry>? loaded;
    try {
      loaded = await _service.browse(path);
      while (loaded == null && path.isNotEmpty) {
        path = _parent(path);
        loaded = await _service.browse(path);
      }
    } on BackupLinkException catch (e) {
      failure = e.error;
    }
    if (request == _request) {
      folder = path;
      entries = loaded ?? const [];
      error = failure;
      notifyListeners();
    }
  }

  static String _parent(String path) =>
      path.contains('/') ? path.substring(0, path.lastIndexOf('/')) : '';
}
