import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mml_admin/types/common/storage_key.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/services/settings/appearance.dart';
import 'package:mml_admin/services/common/secure_storage.dart';

/// Service that stores the personal settings of the signed in admin on the
/// server, so they follow the admin to other devices.
class AdminSettingsService {
  /// Instance of the admin settings service.
  static final AdminSettingsService _instance = AdminSettingsService._(
    ApiService.getInstance().request,
  );

  /// Delay after the last change before the settings are sent.
  static const Duration _debounce = Duration(seconds: 1);

  final Future<Response<dynamic>> Function(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  })
  _request;

  final SecureStorageService _storage = SecureStorageService.getInstance();

  Timer? _timer;

  bool _applying = false;

  /// Private constructor of the service.
  AdminSettingsService._(this._request) {
    _listen();
  }

  /// Creates a service, which sends its requests with [request].
  @visibleForTesting
  AdminSettingsService.test(this._request) {
    _listen();
  }

  /// Returns the singleton instance of the [AdminSettingsService].
  static AdminSettingsService getInstance() {
    return _instance;
  }

  /// Loads the settings of the admin from the server and applies them. Settings
  /// missing there are reset on this device. If the server has none, the
  /// settings of this device are stored there. Servers without personal settings
  /// are ignored.
  Future<void> load() async {
    try {
      var response = await _request(
        '/identity/user/settings',
        options: Options(method: 'GET'),
      );
      if (response.statusCode == HttpStatus.noContent ||
          response.data is! Map) {
        await save();
        return;
      }

      await _apply(Map<String, dynamic>.from(response.data));
    } on DioException {
      // The local settings are kept.
    }
  }

  /// Sends the current personal settings of this device to the server.
  /// Shows no message, if the server does not accept them.
  Future<void> save() async {
    _timer?.cancel();
    if (!await _storage.has(StorageKey.accessToken)) {
      return;
    }

    var settings = <String, String>{};
    for (var key in _personal) {
      var value = await _storage.get(key);
      if (value != null) {
        settings[key.key] = value;
      }
    }

    try {
      await _request(
        '/identity/user/settings',
        data: settings,
        options: Options(
          method: 'PUT',
          contentType: Headers.jsonContentType,
          extra: {ApiService.silentKey: true},
        ),
      );
    } on DioException {
      // Sent again with the next change.
    }
  }

  Future<void> _apply(Map<String, dynamic> settings) async {
    var unknown = false;
    _applying = true;
    try {
      for (var key in _personal) {
        var value = settings[key.key];
        if (value != null) {
          await _storage.set(key, value.toString());
        } else if (key.newOnServer && await _storage.has(key)) {
          unknown = true;
        } else {
          await _storage.delete(key);
        }
      }
    } finally {
      _applying = false;
    }

    await AppearanceService.getInstance().reload();
    if (unknown) {
      await save();
    }
  }

  static Iterable<StorageKey> get _personal =>
      StorageKey.values.where((key) => key.personal);

  // Only the newest service sends the changes, like the singleton does.
  static StreamSubscription<StorageKey>? _subscription;

  void _listen() {
    _subscription?.cancel();
    _subscription = _storage.changes
        .where((key) => key.personal)
        .listen((_) => _onChanged());
  }

  void _onChanged() {
    if (_applying) {
      return;
    }

    _timer?.cancel();
    _timer = Timer(_debounce, save);
  }
}
