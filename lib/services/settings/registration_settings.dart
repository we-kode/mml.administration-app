import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/types/clients/client_confirmation.dart';

/// Service for the global settings of the registration of devices.
class RegistrationSettingsService {
  /// Instance of the service.
  static final RegistrationSettingsService _instance =
      RegistrationSettingsService._(ApiService.getInstance());

  static const String _path = '/identity/settings/registration';

  final ApiService _apiService;

  /// How the code of a new device is confirmed, or null, if the server does
  /// not support it.
  final ValueNotifier<ClientConfirmation?> confirmation = ValueNotifier(null);

  /// Private constructor of the service.
  RegistrationSettingsService._(this._apiService);

  /// Creates a service, that accesses the server with the [_apiService].
  @visibleForTesting
  RegistrationSettingsService.withApi(this._apiService);

  /// Returns the singleton instance of the [RegistrationSettingsService].
  static RegistrationSettingsService getInstance() {
    return _instance;
  }

  /// Loads the settings.
  Future<void> refresh() async {
    try {
      final response = await _apiService.get(_path);
      confirmation.value = ClientConfirmation.fromValue(
        response.data['confirmation'] as String?,
      );
    } on DioException {
      confirmation.value = null;
    }
  }

  /// Stores how the code of a new device is confirmed.
  Future<void> setConfirmation(ClientConfirmation value) async {
    await _apiService.put(
      _path,
      data: {'confirmation': value.name},
      options: Options(contentType: Headers.jsonContentType),
    );
    confirmation.value = value;
  }
}
