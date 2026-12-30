import 'package:mml_admin/models/backup/upload_backup.dart';
import 'package:mml_admin/models/upload/upload_tags.dart';
import 'package:mml_admin/types/upload/upload_state.dart';

/// File in the upload queue.
class UploadItem {
  /// Path of the file.
  final String path;

  /// Ids of the groups the uploaded record is assigned to.
  final List<String> groups;

  /// Metadata, which replace the tags of the file, or null.
  final UploadTags? tags;

  /// Requests the backup of the record or null.
  final UploadBackup? backup;

  /// Called when the upload is finished, also if it failed or was cancelled.
  final void Function(UploadItem item)? onFinished;

  /// State of the upload.
  UploadState state = UploadState.waiting;

  /// Share of the file, which was sent, between 0 and 1.
  double progress = 0;

  /// Keys of the reasons why the file was not uploaded.
  List<String> errors = const [];

  /// Initializes the item of the file at [path].
  UploadItem(this.path, this.groups, {this.tags, this.backup, this.onFinished});

  /// Name of the file.
  String get name => path.split(RegExp(r'[\\/]')).last;
}
