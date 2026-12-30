import 'package:mml_admin/models/upload/tagging_draft.dart';
import 'package:mml_admin/models/upload/upload_item.dart';
import 'package:mml_admin/types/upload/tagging_state.dart';
import 'package:mml_admin/types/upload/upload_errors.dart';
import 'package:mml_admin/types/upload/upload_state.dart';

/// Raw file of a tagging session.
class TaggingFile {
  /// Path of the file.
  final String path;

  /// Path of the file within the source folder.
  final String name;

  /// Size of the file in bytes, when it was read last.
  int size;

  /// Time of the last change, when the file was read last.
  DateTime modified;

  /// Whether the file was uploaded in this or an earlier session.
  bool processed;

  /// The saved values or null, if the file was not saved in this session.
  TaggingDraft? saved;

  /// The upload of the saved file or null.
  UploadItem? upload;

  /// Initializes the file.
  TaggingFile({
    required this.path,
    required this.name,
    required this.size,
    required this.modified,
    this.processed = false,
  });

  /// Identifies the content of the file without reading it.
  String get version => '$size|${modified.millisecondsSinceEpoch}';

  /// Whether the upload was refused, because the library has the file.
  static bool isKnown(UploadItem item) =>
      item.errors.contains(UploadErrors.exists);

  /// State of the file.
  TaggingState get state {
    var item = upload;
    if (processed) {
      return TaggingState.done;
    }

    return item == null
        ? TaggingState.open
        : !item.state.finished
        ? TaggingState.uploading
        : item.state == UploadState.done
        ? TaggingState.done
        : TaggingState.failed;
  }
}
