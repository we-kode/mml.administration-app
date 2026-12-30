import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:mml_admin/extensions/common/dio_exception.dart';
import 'package:mml_admin/models/backup/backup_entry.dart';
import 'package:mml_admin/models/backup/backup_preview.dart';
import 'package:mml_admin/models/backup/backup_rule.dart';
import 'package:mml_admin/models/backup/backup_settings.dart';
import 'package:mml_admin/models/backup/backup_status.dart';
import 'package:mml_admin/models/backup/record_backup.dart';
import 'package:mml_admin/services/backup/backup_link_exception.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/types/backup/backup_link_error.dart';
import 'package:mml_admin/types/backup/backup_target_state.dart';

/// Service of the backup of records to a folder of the server.
class BackupService {
  static final BackupService _instance = BackupService.withApi(
    ApiService.getInstance(),
  );

  /// Interval in which the state is reloaded.
  static const Duration refreshInterval = Duration(minutes: 5);

  final ApiService _api;

  Timer? _timer;

  /// Last loaded state, null as long as it is not loaded or if the server does
  /// not support the backup.
  final ValueNotifier<BackupStatus?> status = ValueNotifier(null);

  /// Creates a service, that accesses the server with the [_api].
  @visibleForTesting
  BackupService.withApi(this._api);

  /// Returns the singleton instance of the [BackupService].
  static BackupService getInstance() => _instance;

  /// Loads the state. Older servers answer with not found.
  Future<void> refresh() async {
    try {
      var response = await _api.get('/media/backup/status');
      status.value = BackupStatus.fromJson(response.data);
    } on DioException catch (e) {
      if (e.isNotFound || e.response?.statusCode == 403) {
        status.value = null;
      }
    } catch (_) {
      // Unknown answers keep the last state.
    }
  }

  /// Connects the mounted folder and checks, whether files can be written.
  /// Another folder than the connected one is only accepted with [replace].
  /// Returns the state, which tells the reason, if it was not possible.
  Future<BackupTargetState> connect({bool replace = false}) async {
    var response = await _api.post(
      '/media/backup/connect',
      queryParameters: {'replace': replace},
    );
    await refresh();
    return BackupStatus.fromJson(response.data).state;
  }

  /// Stops the backup and keeps its files and links.
  Future<void> disconnect() async {
    await _api.post('/media/backup/disconnect');
    await refresh();
  }

  /// Loads the settings.
  Future<BackupSettings> settings() async =>
      BackupSettings.fromJson((await _api.get('/media/backup/settings')).data);

  /// Saves the [settings].
  Future<void> save(BackupSettings settings) async {
    await _api.post('/media/backup/settings', data: settings.toJson());
    await refresh();
  }

  /// Returns the path, which a record with the [values] gets with the [rule].
  Future<BackupPreview> preview(
    BackupRule rule,
    Map<String, dynamic> values,
  ) async => BackupPreview.fromJson(
    (await _api.post(
      '/media/backup/preview',
      data: {'rule': rule.toJson(), 'values': values},
    )).data,
  );

  /// Returns the number of the next session of the day.
  Future<int> nextSession(DateTime date) async => (await _api.get(
    '/media/backup/session',
    queryParameters: {'date': DateFormat('yyyy-MM-dd', 'en').format(date)},
  )).data;

  /// Loads the state now and then periodically until [stop] is called.
  void start() {
    _timer?.cancel();
    _timer = Timer.periodic(refreshInterval, (_) => refresh());
    refresh();
  }

  /// Stops the periodic loading.
  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Loads the backup of the record.
  Future<RecordBackup> record(String recordId) async => RecordBackup.fromJson(
    (await _api.get('/media/backup/records/$recordId')).data,
  );

  /// Backs the records up, which have no backup yet.
  Future<void> create(List<String> recordIds) =>
      _api.post('/media/backup/records', data: {'items': recordIds});

  /// Backs the record up to a new or an [existing] file at the [path]. Throws
  /// a [BackupLinkException], if it is not possible.
  Future<void> link(
    String recordId,
    String path, {
    required bool existing,
  }) async {
    try {
      await _api.post(
        '/media/backup/records/$recordId',
        data: {'path': path, 'existing': existing},
        options: Options(extra: {ApiService.silentKey: true}),
      );
    } on DioException catch (e) {
      throw BackupLinkException(_error(e));
    }
  }

  /// Removes the link of the record and keeps the file.
  Future<void> unlink(String recordId) =>
      _api.delete('/media/backup/records/$recordId');

  /// Writes the file of the record again.
  Future<void> retry(String recordId) =>
      _api.post('/media/backup/records/$recordId/retry');

  /// Moves the file of the record to the path of the current rule.
  Future<void> rename(String recordId) =>
      _api.post('/media/backup/records/$recordId/rename');

  /// Returns the folders and MP3 files of the [folder] or null, if it does not
  /// exist. Throws a [BackupLinkException], if it is not reachable.
  Future<List<BackupEntry>?> browse(String folder) async {
    try {
      var response = await _api.get(
        '/media/backup/browse',
        queryParameters: {'path': folder},
        options: Options(extra: {ApiService.silentKey: true}),
      );
      return [for (var entry in response.data) BackupEntry.fromJson(entry)];
    } on DioException catch (e) {
      if (e.isNotFound) {
        return null;
      }
      throw BackupLinkException(_error(e));
    }
  }

  static BackupLinkError _error(DioException e) =>
      switch (e.response?.statusCode) {
        HttpStatus.badRequest => BackupLinkError.path,
        HttpStatus.notFound => BackupLinkError.notFound,
        HttpStatus.conflict => BackupLinkError.conflict,
        HttpStatus.serviceUnavailable => BackupLinkError.unreachable,
        _ => BackupLinkError.failed,
      };
}
