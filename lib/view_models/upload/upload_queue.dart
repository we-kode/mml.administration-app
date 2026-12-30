import 'package:flutter/foundation.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/upload/upload_item.dart';
import 'package:mml_admin/services/upload/upload.dart';
import 'package:mml_admin/services/upload/upload_formats.dart';
import 'package:mml_admin/view_models/upload/upload_list_item.dart';

/// View model of the queue of the uploads. It keeps no state of its own, so
/// widgets create it, whenever they are built.
class UploadQueueViewModel {
  final UploadService _service;
  final UploadFormatsService _formats = UploadFormatsService.getInstance();

  /// Initializes the view model. A custom [service] can be passed for tests.
  UploadQueueViewModel({UploadService? service})
    : _service = service ?? UploadService.getInstance();

  /// Notifies about changes of the queue.
  Listenable get changes => _service;

  /// Notifies about changes of the formats, which the server accepts.
  Listenable get formatChanges =>
      Listenable.merge([_formats.extensions, _formats.supportsTagging]);

  /// Extensions of the files, which can be uploaded.
  List<String> get extensions => _formats.extensions.value;

  /// Whether the server supports the tagging of raw files.
  bool get supportsTagging => _formats.supportsTagging.value;

  /// Files of the queue in the order they were added.
  List<UploadItem> get items => _service.items;

  /// Whether files are uploading or waiting.
  bool get running => _service.running;

  /// Number of files, whose upload is finished.
  int get finished => _service.finished;

  /// Share of the queue in percent, which is done.
  int get percent => (_service.progress * 100).round();

  /// Number of files, which were not uploaded because of an error.
  int get errors => _service.errors;

  /// Whether the queue is finished with errors.
  bool get failed => !running && errors > 0;

  /// Returns the files, whose names contain the [text].
  ModelList files(String? text) {
    var search = text?.trim().toLowerCase() ?? '';
    var files = [
      for (var item in items)
        if (item.name.toLowerCase().contains(search)) UploadListItem(item),
    ];
    return ModelList(files, 0, files.length);
  }

  /// Stops the upload and cancels the waiting files.
  void cancel() => _service.cancel();

  /// Removes the finished files from the queue.
  void clear() => _service.clear();
}
