import 'dart:io';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/extensions/upload/upload_error.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/records/record_validation.dart';
import 'package:mml_admin/models/upload/upload_item.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/records/record.dart';
import 'package:mml_admin/services/settings/record_settings.dart';
import 'package:mml_admin/services/upload/upload_formats.dart';
import 'package:mml_admin/types/upload/upload_errors.dart';
import 'package:mml_admin/types/upload/upload_state.dart';

/// Uploads audio files one after another in the background, so admins can go
/// on working while the files upload.
class UploadService extends ChangeNotifier {
  static final UploadService _instance = UploadService.withDependencies(
    service: RecordService.getInstance(),
    settings: RecordSettingsService.getInstance(),
    onFailed: (item) {
      var messenger = MessengerService.getInstance();
      var context = messenger.snackbarKey.currentContext;
      if (context == null) {
        return;
      }

      var locales = AppLocalizations.of(context)!;
      messenger.showMessage(
        item.errors.contains(UploadErrors.tooLarge)
            ? locales.toLargeFile(item.name)
            : locales.uploadingFileFailed(
                item.name,
                locales.uploadError(item.errors.first),
              ),
      );
    },
  );

  final RecordService _service;
  final RecordSettingsService _settings;
  final UploadFormatsService _formats;
  final void Function(UploadItem item) _onFailed;
  final List<UploadItem> _items = [];
  CancelToken _cancelToken = CancelToken();
  bool _running = false;

  /// Initializes the service, which uploads with the [service] and reports
  /// failed uploads to [onFailed]. The [settings] tell, which files are
  /// valid, and the [formats], which files the server accepts.
  @visibleForTesting
  UploadService.withDependencies({
    required RecordService service,
    required RecordSettingsService settings,
    required void Function(UploadItem item) onFailed,
    UploadFormatsService? formats,
  }) : _service = service,
       _settings = settings,
       _formats = formats ?? UploadFormatsService.getInstance(),
       _onFailed = onFailed;

  /// Number of finished queues, which uploaded at least one file. Lists
  /// listen to it to load the new records.
  final ValueNotifier<int> uploaded = ValueNotifier(0);

  /// Returns the instance of the service.
  static UploadService getInstance() => _instance;

  /// Files of the queue in the order they were added.
  List<UploadItem> get items => List.unmodifiable(_items);

  /// Whether files are uploading or waiting.
  bool get running => _items.any((item) => !item.state.finished);

  /// Number of files, whose upload is finished.
  int get finished => _items.where((item) => item.state.finished).length;

  /// Share of the queue, which is done, between 0 and 1.
  double get progress => _items.isEmpty
      ? 0
      : _items
                .map((item) => item.state.finished ? 1.0 : item.progress)
                .reduce((a, b) => a + b) /
            _items.length;

  /// Number of files, which were not uploaded because of an error.
  int get errors => _items
      .where(
        (item) =>
            item.state == UploadState.invalid ||
            item.state == UploadState.failed,
      )
      .length;

  /// Adds the audio files of the [paths] to the queue and uploads them with
  /// the [groups]. Folders are searched for audio files recursively.
  Future<void> add(List<String> paths, List<String> groups) async {
    for (var path in paths) {
      if (await FileSystemEntity.isDirectory(path)) {
        await for (var entity in Directory(path).list(recursive: true)) {
          if (entity is File && _formats.accepts(entity.path)) {
            _items.add(UploadItem(entity.path, groups));
          }
        }
      } else if (_formats.accepts(path)) {
        _items.add(UploadItem(path, groups));
      }
    }

    notifyListeners();
    await _run();
  }

  /// Adds the [item] to the queue and uploads it.
  Future<void> addItem(UploadItem item) async {
    _items.add(item);
    notifyListeners();
    await _run();
  }

  /// Stops the upload and cancels the waiting files.
  void cancel() {
    _cancelToken.cancel();
    _cancelToken = CancelToken();
    var waiting = [
      for (var item in _items)
        if (item.state == UploadState.waiting) item,
    ];
    for (var item in _items.where((item) => !item.state.finished)) {
      item.state = UploadState.cancelled;
    }

    notifyListeners();
    // The running upload finishes itself.
    for (var item in waiting) {
      item.onFinished?.call(item);
    }
  }

  /// Removes the finished files from the queue.
  void clear() {
    _items.removeWhere((item) => item.state.finished);
    notifyListeners();
  }

  Future<void> _run() async {
    if (_running) {
      return;
    }

    _running = true;
    var done = false;
    try {
      RecordValidation? validation;
      UploadItem? item;
      while ((item = _next()) != null) {
        if (item!.tags == null) {
          validation ??= await _validation();
        }
        await _upload(item, validation);
        done |= item.state == UploadState.done;
      }
    } finally {
      _running = false;
      if (done) {
        uploaded.value++;
      }
    }
  }

  UploadItem? _next() =>
      _items.where((item) => item.state == UploadState.waiting).firstOrNull;

  Future<RecordValidation?> _validation() async {
    try {
      return await _settings.getValidationSettings();
    } catch (_) {
      // Errors of the request are shown by the api service.
      return null;
    }
  }

  Future<void> _upload(UploadItem item, RecordValidation? validation) async {
    var token = _cancelToken;
    item.state = UploadState.uploading;
    notifyListeners();
    try {
      var file = File(item.path);
      if (item.tags == null && validation == null) {
        _fail(item, [UploadErrors.unexpected]);
      } else if (item.tags == null &&
          !await validation!.isValid(
            item.name,
            file,
            defaults: _service.uploadDefaults,
          )) {
        item.state = UploadState.invalid;
        item.errors = List.of(validation.validationErrors);
      } else if (!token.isCancelled) {
        await _service.upload(
          file,
          item.name,
          item.groups,
          tags: item.tags,
          backup: item.backup,
          cancelToken: token,
          onSendProgress: (sent, total) {
            var progress = total <= 0 ? 0.0 : sent / total;
            if (progress - item.progress >= _progressStep || progress == 1) {
              item.progress = progress;
              notifyListeners();
            }
          },
        );
        item.progress = 1;
        item.state = UploadState.done;
      }
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        item.state = UploadState.cancelled;
      } else {
        var data = e.response?.data;
        _fail(item, [
          switch (e.response?.statusCode) {
            HttpStatus.requestEntityTooLarge => UploadErrors.tooLarge,
            HttpStatus.conflict => UploadErrors.exists,
            HttpStatus.badRequest when data is String => data,
            _ => UploadErrors.unexpected,
          },
        ]);
      }
    } catch (_) {
      _fail(item, [UploadErrors.unexpected]);
    }

    notifyListeners();
    item.onFinished?.call(item);
  }

  void _fail(UploadItem item, List<String> errors) {
    item.state = UploadState.failed;
    item.errors = errors;
    _onFailed(item);
  }
}

/// Change of the progress of a file, from which listeners are notified.
const double _progressStep = 0.01;
