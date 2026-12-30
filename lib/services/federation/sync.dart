// Service that handles the instance data of the server.

import 'package:dio/dio.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/extensions/common/dio_exception.dart';

class SyncService {
  /// Instance of the sync service.
  static final SyncService _instance = SyncService._();

  /// Instance of the [ApiService] to access the server with.
  final ApiService _apiService = ApiService.getInstance();

  /// Private constructor of the service.
  SyncService._();

  /// Returns the singleton instance of the [SyncService].
  static SyncService getInstance() {
    return _instance;
  }

  /// Loads the instance data from the server.
  ///
  /// Returns the instance data or null if the server does not support the
  /// synchronization.
  Future<String?> get() async {
    try {
      var response = await _apiService.get('/media/sync/instance');

      return response.data;
    } on DioException catch (e) {
      if (e.isNotFound) {
        return null;
      }
      rethrow;
    }
  }
}
