import 'dart:async';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/storage_status.dart';
import 'package:mml_admin/services/api.dart';

/// Service that loads the usage of the server storages.
class StorageService {
  /// Instance of the storage service.
  static final StorageService _instance = StorageService._();

  /// Key of the server setting which stores the warning threshold.
  static const String thresholdSettingKey = 'StorageWarningThreshold';

  /// Interval in which the usage is reloaded.
  static const Duration refreshInterval = Duration(minutes: 30);

  /// [ApiService] used to send requests to the server.
  final ApiService _apiService = ApiService.getInstance();

  /// Last loaded usage, null if not loaded or not supported by the server.
  final ValueNotifier<StorageStatus?> status = ValueNotifier(null);

  Timer? _timer;
  int _session = 0;

  /// Private constructor of the service.
  StorageService._();

  /// Returns the singleton instance of the [StorageService].
  static StorageService getInstance() {
    return _instance;
  }

  /// Forgets the usage of the last session, loads it now and then
  /// periodically until [stop] is called. Can be called while widgets are
  /// built, the listeners are notified afterwards.
  void start() {
    _timer?.cancel();
    _session++;
    Future.microtask(() => status.value = null);
    _timer = Timer.periodic(refreshInterval, (_) => refresh());
    refresh();
  }

  /// Stops the periodic loading. Requests still running are ignored. Does not
  /// notify listeners, so it can be called while widgets are disposed.
  void stop() {
    _timer?.cancel();
    _timer = null;
    _session++;
  }

  /// Loads the usage of the storages. Servers without storage usage answer
  /// with another format, then the usage is null.
  Future<void> refresh() async {
    var session = _session;
    try {
      var response = await _apiService.request(
        '/media/settings/storage',
        options: Options(method: 'GET'),
      );
      if (session != _session) {
        return;
      }

      status.value = response.data is Map<String, dynamic>
          ? StorageStatus.fromJson(response.data)
          : null;
    } catch (e) {
      // Catch all errors and do nothing, since handled by api service!
    }
  }

  /// Sets the usage in [percent] from which storages should be extended.
  Future<void> setThreshold(int percent) async {
    await _apiService.request(
      '/media/settings/$thresholdSettingKey',
      data: {'value': percent.toString()},
      options: Options(method: 'POST', contentType: Headers.jsonContentType),
    );
    await refresh();
  }
}
